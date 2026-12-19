import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/current_user.dart';
import '../data/demo_data.dart';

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
          height: 400,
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
                        Color(0xE60F2A47),
                        Color(0xC70F2A47),
                        Color(0x800F2A47),
                        AppTheme.background,
                      ],
                      stops: [0.0, 0.45, 0.75, 1.0],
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
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Here is what is happening at LUNA CARE today.',
                      style: TextStyle(color: Color(0xFFD5E1EE)),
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
              _MetricCard(
                'Total patients',
                '1,284',
                '+8.2%',
                Icons.people_alt_outlined,
                const Color(0xFF246BFD),
                onTap: () => onOpen(1, 0, false),
              ),
              _MetricCard(
                'Total doctors',
                '48',
                '+3.1%',
                Icons.medical_services_outlined,
                const Color(0xFF12A594),
                onTap: () => onOpen(2, 0, false),
              ),
              _MetricCard(
                'Appointments',
                '156',
                '+12.5%',
                Icons.calendar_month_outlined,
                const Color(0xFF8B5CF6),
                onTap: () => onOpen(3, 0, false),
              ),
              _MetricCard(
                'Available beds',
                '42',
                '-2.4%',
                Icons.bed_outlined,
                const Color(0xFFE99A36),
                onTap: () => onOpen(5, 1, false),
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
/// zooms in, then fades smoothly into the next one.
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
  static const _showFor = Duration(seconds: 6);
  static const _fadeFor = Duration(milliseconds: 1600);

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
    // Load every photo in advance so the change is smooth, never blank.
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
        duration: _fadeFor,
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        layoutBuilder: (current, previous) => Stack(
          fit: StackFit.expand,
          children: [...previous, if (current != null) current],
        ),
        child: TweenAnimationBuilder<double>(
          key: ValueKey(_index),
          tween: Tween(begin: 1.0, end: 1.1),
          duration: _showFor + _fadeFor,
          curve: Curves.linear,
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: change.startsWith('+')
                      ? const Color(0xFFEAF8F2)
                      : const Color(0xFFFFF1E5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  change,
                  style: TextStyle(
                    color: change.startsWith('+')
                        ? const Color(0xFF29966F)
                        : const Color(0xFFC96D2A),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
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
      child: Column(
        children: DemoData.appointments
            .take(4)
            .map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TapRow(
                  onTap: () => onOpen(3, 0, false),
                  child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF1FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        a['time']!.split(' ')[0],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.blue,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a['patient']!,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            a['type']!,
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _StatusChip(a['status']!),
                  ],
                ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  final OpenPage onOpen;
  const _DepartmentCard({required this.onOpen});
  @override
  Widget build(BuildContext context) {
    const departments = [
      ['Cardiology', '124', '82%', Color(0xFF246BFD)],
      ['Neurology', '86', '68%', Color(0xFF8B5CF6)],
      ['Orthopedics', '72', '74%', Color(0xFF12A594)],
      ['Pediatrics', '98', '61%', Color(0xFFE99A36)],
    ];
    return _Card(
      title: 'Department overview',
      trailing: TextButton(
        onPressed: () => onOpen(6, 1, false),
        child: const Text('View report'),
      ),
      child: Column(
        children: departments
            .map(
              (d) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TapRow(
                  onTap: () => onOpen(5, 0, false),
                  child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: (d[3] as Color).withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        Icons.apartment_rounded,
                        color: d[3] as Color,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d[0] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value:
                                  double.parse(
                                    (d[2] as String).replaceAll('%', ''),
                                  ) /
                                  100,
                              minHeight: 5,
                              color: d[3] as Color,
                              backgroundColor: const Color(0xFFF0F3F7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      d[1] as String,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'patients',
                      style: TextStyle(color: AppTheme.muted, fontSize: 10),
                    ),
                  ],
                ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final OpenPage onOpen;
  const _ActivityCard({required this.onOpen});
  // Page and tab each activity opens (same order as the list below).
  static const _targets = [(1, 0), (4, 1), (6, 0), (3, 0)];
  @override
  Widget build(BuildContext context) {
    const activities = [
      [
        'New patient admitted',
        'Olivia Martin • Bed 204',
        'assets/images/photo5.jpg',
      ],
      [
        'Lab report completed',
        'Blood panel • PT-1001',
        'assets/images/photo1.jpg',
      ],
      ['Payment received', 'INV-2048 • \$1,240', 'assets/images/photo2.jpg'],
      [
        'Appointment confirmed',
        'Noah Williams • 10:30 AM',
        'assets/images/photo6.jpg',
      ],
    ];
    return _Card(
      title: 'Recent activity',
      trailing: IconButton(
        tooltip: 'All notifications',
        onPressed: () => onOpen(7, 0, false),
        icon: const Icon(Icons.more_horiz),
      ),
      child: Column(
        children: [
          for (var i = 0; i < activities.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _TapRow(
                onTap: () => onOpen(_targets[i].$1, _targets[i].$2, false),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.asset(
                        activities[i][2],
                        width: 42,
                        height: 42,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activities[i][0],
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            activities[i][1],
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
      ),
    );
  }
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
    final ok =
        status == 'Confirmed' ||
        status == 'Paid' ||
        status == 'Completed' ||
        status == 'Available' ||
        status == 'On Duty' ||
        status == 'Active';
    final warn =
        status == 'Pending' ||
        status == 'In Progress' ||
        status == 'Observation' ||
        status == 'In Clinic';
    final color = ok
        ? const Color(0xFF29966F)
        : warn
        ? const Color(0xFFC88721)
        : const Color(0xFFC84C4C);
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
