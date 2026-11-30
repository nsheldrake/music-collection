import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Statistics screen: saved-song total, genre distribution, top artists and
/// additions over time, all computed from the signed-in user's saved songs.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _SavedSong {
  const _SavedSong({
    required this.title,
    required this.artist,
    required this.genre,
    required this.savedAt,
  });

  final String title;
  final String artist;
  final String genre;
  final DateTime savedAt;
}

class _Bucket {
  _Bucket(this.label);
  final String label;
  int count = 0;
}

const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const _palette = <Color>[
  Color(0xFFC2255C),
  Color(0xFF1B7F8C),
  Color(0xFFE8A317),
  Color(0xFF5B4BC4),
  Color(0xFF3F8F4E),
  Color(0xFF9AA3B8),
];

class _StatisticsScreenState extends State<StatisticsScreen> {
  final _client = Supabase.instance.client;
  late Future<List<_SavedSong>> _future;
  bool _byMonth = true;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<_SavedSong>> _load() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw 'Sign in to see your stats.';
    }

    // Row level security already limits this to the current user;
    // the filter keeps the query explicit.
    final rows = await _client
        .from('saved_songs')
        .select('saved_at, songs(title, artist, genre)')
        .eq('user_id', uid);

    final songs = <_SavedSong>[];
    for (final row in (rows as List)) {
      final song = row['songs'];
      if (song == null) continue;
      songs.add(_SavedSong(
        title: song['title'] as String,
        artist: song['artist'] as String,
        genre: song['genre'] as String,
        savedAt: DateTime.parse(row['saved_at'] as String).toLocal(),
      ));
    }
    return songs;
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() => _future = next);
    try {
      await next;
    } catch (_) {}
  }

  // ---------- calculations ----------

  List<MapEntry<String, int>> _count(
      List<_SavedSong> songs, String Function(_SavedSong) key) {
    final map = <String, int>{};
    for (final s in songs) {
      map[key(s)] = (map[key(s)] ?? 0) + 1;
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  List<MapEntry<String, int>> _genreGroups(List<_SavedSong> songs) {
    final all = _count(songs, (s) => s.genre);
    if (all.length <= 6) return all;
    final top = all.take(5).toList();
    final rest = all.skip(5).fold<int>(0, (sum, e) => sum + e.value);
    return [...top, MapEntry('Other', rest)];
  }

  List<_Bucket> _additions(List<_SavedSong> songs, bool byMonth) {
    final now = DateTime.now();
    final n = byMonth ? 12 : 8;
    final buckets = <_Bucket>[];

    if (byMonth) {
      for (var i = n - 1; i >= 0; i--) {
        final d = DateTime(now.year, now.month - i, 1);
        buckets.add(_Bucket(_monthNames[d.month - 1]));
      }
      for (final s in songs) {
        final diff =
            (now.year - s.savedAt.year) * 12 + (now.month - s.savedAt.month);
        if (diff >= 0 && diff < n) buckets[n - 1 - diff].count++;
      }
    } else {
      for (var i = n - 1; i >= 0; i--) {
        final d = now.subtract(Duration(days: i * 7));
        buckets.add(_Bucket('${_monthNames[d.month - 1]} ${d.day}'));
      }
      for (final s in songs) {
        final weeksAgo = now.difference(s.savedAt).inDays ~/ 7;
        if (weeksAgo >= 0 && weeksAgo < n) buckets[n - 1 - weeksAgo].count++;
      }
    }
    return buckets;
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your library stats')),
      body: FutureBuilder<List<_SavedSong>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            final msg = snap.error is String
                ? snap.error as String
                : 'We couldn’t load your saved songs. Check your connection and try again.';
            return _Message(text: msg, onRetry: _refresh);
          }
          final songs = snap.data ?? [];
          if (songs.isEmpty) {
            return const _Message(
              text:
              'You haven’t saved any songs yet. Save a song and your stats will show up here.',
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _totalCard(context, songs),
                const SizedBox(height: 12),
                _genreCard(context, songs),
                const SizedBox(height: 12),
                _artistsCard(context, songs),
                const SizedBox(height: 12),
                _timeCard(context, songs),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _totalCard(BuildContext context, List<_SavedSong> songs) {
    final cs = Theme.of(context).colorScheme;
    final thisMonth = _additions(songs, true).last.count;
    final artists = _count(songs, (s) => s.artist).length;
    final genres = _count(songs, (s) => s.genre).length;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${songs.length}',
                    style: TextStyle(
                        fontSize: 56,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        color: cs.onPrimary)),
                const SizedBox(height: 4),
                Text('saved songs', style: TextStyle(color: cs.onPrimary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$thisMonth added this month',
                  style: TextStyle(color: cs.onPrimary)),
              Text('$artists artists, $genres genres',
                  style: TextStyle(color: cs.onPrimary.withValues(alpha: .8))),
            ],
          ),
        ],
      ),
    );
  }

  // Display the distribution of genres in the user's saved songs.
  Widget _genreCard(BuildContext context, List<_SavedSong> songs) {
    // Count the songs belonging to each genre.
    final groups = _genreGroups(songs);
    final total = songs.length;

    return _SectionCard(
      title: 'Genres',

      // LayoutBuilder allows the card to adapt to different screen sizes.
      child: LayoutBuilder(
        builder: (context, constraints) {

          // On smaller screens, display the chart and legend vertically.
          final isNarrow = constraints.maxWidth < 420;

          // Create the donut chart.
          final chart = SizedBox(
            width: 140,
            height: 140,
            child: CustomPaint(
              painter: _DonutPainter(
                values: groups.map((e) => e.value.toDouble()).toList(),
                colors: _palette,
                trackColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
              ),

              // Display the number of genres in the middle of the chart.
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${groups.length}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'genres',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          );

          // Create the genre legend with counts and percentages.
          final legend = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < groups.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Colored dot matching the donut chart.
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _palette[i % _palette.length],
                          shape: BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Display the name of the genre.
                      SizedBox(
                        width: 90,
                        child: Text(
                          groups[i].key,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Display the number of songs and percentage.
                      Text(
                        '${groups[i].value} · '
                        '${(groups[i].value / total * 100).round()}%',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
            ],
          );

          // Stack the chart and legend vertically on narrow screens.
          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: chart),
                const SizedBox(height: 20),
                legend,
              ],
            );
          }

          // Display the chart and legend beside each other
          // on wider screens, without pushing values to the far right.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              chart,
              const SizedBox(width: 24),
              legend,
            ],
          );
        },
      ),
    );
  }

  Widget _artistsCard(BuildContext context, List<_SavedSong> songs) {
    final top = _count(songs, (s) => s.artist).take(5).toList();
    final max = top.first.value;
    final cs = Theme.of(context).colorScheme;
    return _SectionCard(
      title: 'Top artists',
      child: Column(
        children: [
          for (final e in top)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(e.key, overflow: TextOverflow.ellipsis),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: e.value / max,
                        minHeight: 14,
                        backgroundColor: cs.surfaceContainerHighest,
                        color: cs.primary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    child: Text('${e.value}',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _timeCard(BuildContext context, List<_SavedSong> songs) {
    final buckets = _additions(songs, _byMonth);
    final max = buckets.map((b) => b.count).fold<int>(1, math.max);
    final cs = Theme.of(context).colorScheme;
    const chartHeight = 110.0;
    return _SectionCard(
      title: 'Added over time',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('8 weeks')),
              ButtonSegment(value: true, label: Text('12 months')),
            ],
            selected: {_byMonth},
            onSelectionChanged: (s) => setState(() => _byMonth = s.first),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: chartHeight + 40,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final b in buckets)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(b.count == 0 ? '' : '${b.count}',
                              style: const TextStyle(fontSize: 10)),
                          const SizedBox(height: 2),
                          Container(
                            height: chartHeight * b.count / max,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(b.label,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: const TextStyle(fontSize: 9)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});
  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.values,
    required this.colors,
    required this.trackColor,
  });

  final List<double> values;
  final List<Color> colors;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 22.0;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - stroke / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = trackColor;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint);

    final total = values.fold<double>(0, (a, b) => a + b);
    if (total == 0) return;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      paint.color = colors[i % colors.length];
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.values != values || old.colors != colors;
}
