import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/current_user.dart';
import '../data/firestore_repository.dart';

/// Opens a page of the app: (page number, tab inside the page, open "add" form).
typedef OpenPage = void Function(int page, int tab, bool openAdd);

class DashboardPage extends StatelessWidget {
  final OpenPage onOpen;
  const DashboardPage({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Hospital photo behind the top of the dashboard. It fades into the
        // normal page colour so the cards below stay easy to read.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 430,
          child: IgnorePointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                const _BackgroundSlideshow(),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xB30F2A47),
                        Color(0x8C0F2A47),
                        Color(0x730F2A47),
                        AppTheme.background,
                      ],
                      stops: [0.0, 0.4, 0.72, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _content(context),
      ],
    );
  }

  /// "Good morning", "Good afternoon" or "Good evening", by the clock.
  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _content(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cross = width > 1500
        ? 4
        : width > 800
        ? 3
        : width > 540
        ? 2
        : 1;
    return SingleChildScrollView(
      padding: EdgeInsets.all(width < 700 ? 16 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CurrentUserBuilder(
                      builder: (context, me) => Text(
                        '${_greeting()}, ${me.firstName}',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          shadows: [
                            Shadow(color: Color(0x80000000), blurRadius: 10),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Here is what is happening at LUNA CARE today.',
                      style: TextStyle(
                        color: Color(0xFFE6EEF6),
                        shadows: [
                          Shadow(color: Color(0x80000000), blurRadius: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (width > 600)
                FilledButton.icon(
                  onPressed: () => onOpen(3, 0, true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.blue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New appointment'),
                ),
            ],
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: cross,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: cross == 1 ? 2.5 : 1.75,
            children: [
              _Live(
                'patients',
                builder: (context, r) => _MetricCard(
                  'Total patients',
                  _count(r),
                  r == null ? 'Loading' : '${_matching(r, 'admitted')} admitted',
                  Icons.people_alt_outlined,
                  const Color(0xFF246BFD),
                  onTap: () => onOpen(1, 0, false),
                ),
              ),
              _Live(
                'doctors',
                builder: (context, r) => _MetricCard(
                  'Total doctors',
                  _count(r),
                  r == null
                      ? 'Loading'
                      : '${_matching(r, 'available')} available',
                  Icons.medical_services_outlined,
                  const Color(0xFF12A594),
                  onTap: () => onOpen(2, 0, false),
                ),
              ),
              _Live(
                'appointments',
                builder: (context, r) => _MetricCard(
                  'Appointments',
                  _count(r),
                  r == null ? 'Loading' : '${_matching(r, 'pending')} pending',
                  Icons.calendar_month_outlined,
                  const Color(0xFF8B5CF6),
                  onTap: () => onOpen(3, 0, false),
                ),
              ),
              _Live(
                'beds',
                builder: (context, r) => _MetricCard(
                  'Available beds',
                  r == null ? '—' : '${_freeBeds(r)}',
                  r == null ? 'Loading' : '${_occupancy(r)}% occupied',
                  Icons.bed_outlined,
                  const Color(0xFFE99A36),
                  onTap: () => onOpen(5, 1, false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (_, c) {
              if (c.maxWidth < 950) {
                return Column(
                  children: [
                    const _RevenueCard(),
                    const SizedBox(height: 18),
                    _AppointmentsCard(onOpen: onOpen),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(flex: 6, child: _RevenueCard()),
                  const SizedBox(width: 18),
                  Expanded(flex: 4, child: _AppointmentsCard(onOpen: onOpen)),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (_, c) {
              if (c.maxWidth < 950) {
                return Column(
                  children: [
                    _DepartmentCard(onOpen: onOpen),
                    const SizedBox(height: 18),
                    _ActivityCard(onOpen: onOpen),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: _DepartmentCard(onOpen: onOpen)),
                  const SizedBox(width: 18),
                  Expanded(flex: 4, child: _ActivityCard(onOpen: onOpen)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Dashboard background: hospital photos that take turns. Each photo slowly
/// zooms in; then the next photo slides in from the right while the current
/// one slides out to the left.
class _BackgroundSlideshow extends StatefulWidget {
  const _BackgroundSlideshow();
  @override
  State<_BackgroundSlideshow> createState() => _BackgroundSlideshowState();
}

class _BackgroundSlideshowState extends State<_BackgroundSlideshow> {
  // Photo and the part of it to keep in view.
  static const _slides = <(String, Alignment)>[
    ('assets/images/photo1.jpg', Alignment(0, -0.3)), // hospital building
    ('assets/images/photo2.jpg', Alignment(0, 0.1)), // patient ward
    ('assets/images/photo5.jpg', Alignment.center), // stethoscope
  ];
  static const _showFor = Duration(seconds: 5);
  static const _slideFor = Duration(milliseconds: 1200);

  int _index = 0;
  Timer? _timer;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_showFor, (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % _slides.length);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load every photo in advance so each slide arrives ready, never blank.
    if (!_precached) {
      _precached = true;
      for (final slide in _slides) {
        precacheImage(AssetImage(slide.$1), context);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_index];
    return ClipRect(
      child: ColoredBox(
        color: AppTheme.navy,
        child: AnimatedSwitcher(
          duration: _slideFor,
          layoutBuilder: (current, previous) => Stack(
            fit: StackFit.expand,
            children: [...previous, if (current != null) current],
          ),
          // The new photo enters from the right; the old one leaves to the
          // left (its animation runs backwards, so it uses the left side).
          transitionBuilder: (child, animation) {
            final incoming = child.key == ValueKey<int>(_index);
            final offset = Tween<Offset>(
              begin: incoming ? const Offset(1, 0) : const Offset(-1, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic),
            );
            return SlideTransition(position: offset, child: child);
          },
          child: TweenAnimationBuilder<double>(
            key: ValueKey<int>(_index),
            tween: Tween(begin: 1.0, end: 1.15),
            duration: _showFor + _slideFor,
            curve: Curves.easeOut,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Image.asset(
              slide.$1,
              fit: BoxFit.cover,
              alignment: slide.$2,
              errorBuilder: (context, error, stack) => const SizedBox(),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title, value, change;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _MetricCard(
    this.title,
    this.value,
    this.change,
    this.icon,
    this.color, {
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: _body(),
        ),
      ),
    );
  }

  Widget _body() {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    change,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: const TextStyle(color: AppTheme.muted, fontSize: 13),
              ),
            ],
          ),
        ],
    );
  }
}

class _RevenueCard extends StatefulWidget {
  const _RevenueCard();
  @override
  State<_RevenueCard> createState() => _RevenueCardState();
}

class _RevenueCardState extends State<_RevenueCard> {
  // Period -> (total, change, chart points, labels under the chart).
  static const _periods = <String, (String, String, List<double>, List<String>)>{
    'This week': (
      '\$84,260',
      '+12.8%',
      [.58, .48, .66, .55, .72, .63, .82, .68, .88, .78, .92, .84],
      ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    ),
    'This month': (
      '\$342,910',
      '+8.4%',
      [.42, .50, .47, .61, .58, .55, .70, .66, .74, .71, .80, .77],
      ['Week 1', 'Week 2', 'Week 3', 'Week 4'],
    ),
    'This year': (
      '\$3.86M',
      '+15.2%',
      [.30, .38, .45, .41, .52, .60, .58, .66, .73, .70, .84, .90],
      ['Jan', 'Mar', 'May', 'Jul', 'Sep', 'Nov'],
    ),
  };
  String period = 'This week';

  @override
  Widget build(BuildContext context) {
    final data = _periods[period]!;
    return _Card(
      title: 'Revenue overview',
      trailing: PopupMenuButton<String>(
        tooltip: 'Choose period',
        initialValue: period,
        onSelected: (value) => setState(() => period = value),
        itemBuilder: (context) => [
          for (final p in _periods.keys)
            PopupMenuItem<String>(value: p, child: Text(p)),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('$period  ▾', style: const TextStyle(fontSize: 12)),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                data.$1,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                data.$2,
                style: const TextStyle(
                  color: AppTheme.green,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: CustomPaint(
              painter: _LineChartPainter(data.$3),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final label in data.$4)
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> points;
  const _LineChartPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppTheme.border
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final path = Path();
    for (var i = 0; i < points.length; i += 2) {
      final x = i / 10 * size.width;
      final y = size.height * (1 - points[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final paint = Paint()
      ..color = AppTheme.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      oldDelegate.points != points;
}

class _AppointmentsCard extends StatelessWidget {
  final OpenPage onOpen;
  const _AppointmentsCard({required this.onOpen});
  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Upcoming appointments',
      trailing: TextButton(
        onPressed: () => onOpen(3, 0, false),
        child: const Text('View all'),
      ),
      child: _Live(
        'appointments',
        builder: (context, records) {
          if (records == null) return const _Loading();
          final upcoming = records
              .where((a) => _text(a['status']) != 'Cancelled')
              .take(4)
              .toList();
          if (upcoming.isEmpty) {
            return _Empty(
              'No upcoming appointments',
              'New appointment',
              () => onOpen(3, 0, true),
            );
          }
          return Column(
            children: [
              for (final a in upcoming)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _TapRow(
                    onTap: () => onOpen(3, 0, false),
                    child: Row(
                      children: [
                        Container(
                          width: 66,
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF1FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _timeOf(_text(a['time'])),
                                maxLines: 1,
                                style: const TextStyle(
                                  color: AppTheme.blue,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _dayOf(_text(a['time'])),
                                maxLines: 1,
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _text(a['patient']),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${_text(a['type'])} • ${_text(a['doctor'])}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StatusChip(_text(a['status'])),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  final OpenPage onOpen;
  const _DepartmentCard({required this.onOpen});
  static const _palette = [
    Color(0xFF246BFD),
    Color(0xFF8B5CF6),
    Color(0xFF12A594),
    Color(0xFFE99A36),
    Color(0xFFE5484D),
  ];
  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Patients by department',
      trailing: TextButton(
        onPressed: () => onOpen(6, 1, false),
        child: const Text('View report'),
      ),
      child: _Live(
        'patients',
        builder: (context, records) {
          if (records == null) return const _Loading();
          final counts = <String, int>{};
          for (final p in records) {
            final department = _text(p['department']).trim();
            if (department.isEmpty) continue;
            counts[department] = (counts[department] ?? 0) + 1;
          }
          if (counts.isEmpty) {
            return _Empty('No patients yet', 'Add patient', () => onOpen(1, 0, true));
          }
          final shown = counts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final top = shown.take(5).toList();
          final most = top.first.value;
          return Column(
            children: [
              for (var i = 0; i < top.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TapRow(
                    onTap: () => onOpen(1, 0, false),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: _palette[i % _palette.length].withValues(
                              alpha: .10,
                            ),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            Icons.apartment_rounded,
                            color: _palette[i % _palette.length],
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                top[i].key,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 5),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: top[i].value / most,
                                  minHeight: 5,
                                  color: _palette[i % _palette.length],
                                  backgroundColor: const Color(0xFFF0F3F7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${top[i].value}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          top[i].value == 1 ? 'patient' : 'patients',
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final OpenPage onOpen;
  const _ActivityCard({required this.onOpen});

  static IconData _iconFor(String category) {
    switch (category.toLowerCase()) {
      case 'beds':
        return Icons.bed_outlined;
      case 'laboratory':
        return Icons.science_outlined;
      case 'pharmacy':
        return Icons.medication_outlined;
      case 'billing':
        return Icons.receipt_long_outlined;
      case 'staff':
        return Icons.badge_outlined;
      case 'appointments':
        return Icons.calendar_month_outlined;
      case 'system':
        return Icons.settings_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Recent activity',
      trailing: IconButton(
        tooltip: 'All notifications',
        onPressed: () => onOpen(7, 0, false),
        icon: const Icon(Icons.more_horiz),
      ),
      child: _Live(
        'notifications',
        builder: (context, records) {
          if (records == null) return const _Loading();
          if (records.isEmpty) {
            return _Empty('No activity yet', 'Open notifications', () => onOpen(7, 0, false));
          }
          final latest = records.take(4).toList();
          return Column(
            children: [
              for (final n in latest)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _TapRow(
                    onTap: () => onOpen(7, 0, false),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF1FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _iconFor(_text(n['category'])),
                            color: AppTheme.blue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _text(n['title']),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                '${_text(n['category'])} • ${_text(n['time'])}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: AppTheme.muted,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Live data helpers
// ---------------------------------------------------------------------------

/// Listens to one of the signed-in user's collections and rebuilds with its
/// records whenever they change (records is null while loading).
class _Live extends StatefulWidget {
  final String collection;
  final Widget Function(
    BuildContext context,
    List<Map<String, dynamic>>? records,
  )
  builder;
  const _Live(this.collection, {required this.builder});

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream =
      FirestoreRepository.instance.stream(widget.collection);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return widget.builder(context, const <Map<String, dynamic>>[]);
        }
        final snap = snapshot.data;
        if (snap == null) return widget.builder(context, null);
        FirestoreRepository.instance.ensureSamples(widget.collection, snap);
        final records = [
          for (final d in snap.docs)
            if (!FirestoreRepository.isMarker(d.id)) d.data(),
        ];
        return widget.builder(context, records);
      },
    );
  }
}

String _text(Object? value) => value?.toString() ?? '';

String _count(List<Map<String, dynamic>>? records) =>
    records == null ? '—' : '${records.length}';

/// How many records have a status containing [word] (e.g. "admitted").
int _matching(List<Map<String, dynamic>> records, String word) => records
    .where((r) => _text(r['status']).toLowerCase().contains(word))
    .length;

int _number(Object? value) =>
    int.tryParse(_text(value).replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

int _freeBeds(List<Map<String, dynamic>> wards) {
  var free = 0;
  for (final w in wards) {
    final left = _number(w['capacity']) - _number(w['occupied']);
    if (left > 0) free += left;
  }
  return free;
}

int _occupancy(List<Map<String, dynamic>> wards) {
  var capacity = 0;
  var occupied = 0;
  for (final w in wards) {
    capacity += _number(w['capacity']);
    occupied += _number(w['occupied']);
  }
  return capacity == 0 ? 0 : (occupied * 100 / capacity).round();
}

/// "Dec 21, 09:00 AM" -> "09:00 AM" and "Dec 21".
String _timeOf(String when) =>
    when.contains(',') ? when.substring(when.lastIndexOf(',') + 1).trim() : when;

String _dayOf(String when) =>
    when.contains(',') ? when.substring(0, when.indexOf(',')).trim() : '';

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 120,
    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
  );
}

class _Empty extends StatelessWidget {
  final String message, action;
  final VoidCallback onTap;
  const _Empty(this.message, this.action, this.onTap);
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 120,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: const TextStyle(color: AppTheme.muted)),
          const SizedBox(height: 6),
          TextButton(onPressed: onTap, child: Text(action)),
        ],
      ),
    ),
  );
}

/// A list row that responds to clicks, with a hover/press highlight.
class _TapRow extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  const _TapRow({required this.onTap, required this.child});
  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: child,
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  final String title;
  final Widget trailing, child;
  const _Card({
    required this.title,
    required this.trailing,
    required this.child,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppTheme.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.navy,
                ),
              ),
            ),
            trailing,
          ],
        ),
        const SizedBox(height: 16),
        child,
      ],
    ),
  );
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip(this.status);
  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    final Color color;
    if (s.contains('cancel') ||
        s.contains('overdue') ||
        s.contains('out of') ||
        s.contains('leave') ||
        s.contains('urgent') ||
        s == 'full') {
      color = const Color(0xFFC84C4C);
    } else if (s.contains('pending') ||
        s.contains('progress') ||
        s.contains('observation') ||
        s.contains('clinic') ||
        s.contains('low') ||
        s.contains('nearly')) {
      color = const Color(0xFFC88721);
    } else if (s.contains('confirm') ||
        s.contains('paid') ||
        s.contains('complete') ||
        s.contains('available') ||
        s.contains('on duty') ||
        s.contains('active')) {
      color = const Color(0xFF29966F);
    } else {
      color = AppTheme.blue;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
