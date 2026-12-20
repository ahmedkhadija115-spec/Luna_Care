import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/current_user.dart';
import '../data/firestore_repository.dart';
import 'dashboard_page.dart';
import 'module_pages.dart';

/// Shown in the sidebar so you can tell which version is live on Vercel.
const appVersionLabel = 'Version 7';

// Page number -> tabs shown on that page: (tab label, ModulePages index).
// Pages 0-6 are in the sidebar. Page 7 (Notifications) opens from the bell
// icon, and page 8 (Profile & Settings) opens from the profile picture.
const _pageTabs = <int, List<(String, int)>>{
  1: [('Patients', 1)],
  2: [('Doctors', 2), ('Staff', 3)],
  3: [('Appointments', 4)],
  4: [('Medical Records', 6), ('Laboratory', 7), ('Pharmacy', 8)],
  5: [('Departments', 5), ('Bed Management', 10)],
  6: [('Billing & Payments', 9), ('Reports & Analytics', 12)],
  7: [('Notifications', 11)],
  8: [('My Profile', 13), ('Settings', 14)],
};

const _sidebarItems = <(IconData, String)>[
  (Icons.space_dashboard_rounded, 'Dashboard'),
  (Icons.groups_2_rounded, 'Patients'),
  (Icons.medical_services_rounded, 'Doctors & Staff'),
  (Icons.calendar_month_rounded, 'Appointments'),
  (Icons.biotech_rounded, 'Clinical'),
  (Icons.local_hotel_rounded, 'Wards'),
  (Icons.receipt_long_rounded, 'Billing'),
];

const _pageTitles = <int, String>{
  0: 'Dashboard',
  1: 'Patients',
  2: 'Doctors & Staff',
  3: 'Appointments',
  4: 'Clinical',
  5: 'Wards & Departments',
  6: 'Billing & Reports',
  7: 'Notifications',
  8: 'My Account',
};

class AppShell extends StatefulWidget {
  final Future<void> Function() onLogout;
  const AppShell({super.key, required this.onLogout});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;
  int _tab = 0;
  bool _openAdd = false;
  int _visit = 0; // makes every navigation build a fresh page

  /// Opens [page] at [tab]; with [openAdd] the page's "add" form opens too.
  void _open(int page, [int tab = 0, bool openAdd = false]) {
    setState(() {
      selected = page;
      _tab = tab;
      _openAdd = openAdd;
      _visit++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1100;
    final tablet = width >= 700;
    if (desktop) {
      return Scaffold(
        body: Row(
          children: [
            _Sidebar(
              selected: selected,
              onLogout: widget.onLogout,
              onSelected: (i) => _open(i),
            ),
            Expanded(child: _mainArea(false)),
          ],
        ),
      );
    }
    return Scaffold(
      drawer: Drawer(
        child: _Sidebar(
          selected: selected,
          drawerMode: true,
          onLogout: widget.onLogout,
          onSelected: (i) {
            _open(i);
            Navigator.pop(context);
          },
        ),
      ),
      body: _mainArea(!tablet),
    );
  }

  Widget _mainArea(bool mobile) => _MainArea(
    selected: selected,
    tab: _tab,
    openAdd: _openAdd,
    visit: _visit,
    onOpen: _open,
    mobile: mobile,
  );
}

class _Sidebar extends StatelessWidget {
  final int selected;
  final bool drawerMode;
  final ValueChanged<int> onSelected;
  final Future<void> Function() onLogout;
  const _Sidebar({
    required this.selected,
    required this.onSelected,
    required this.onLogout,
    this.drawerMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: drawerMode ? 270 : 252,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F2A47), Color(0xFF0B1F36)],
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF12A594)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LUNA CARE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Hospital Management',
                        style: TextStyle(
                          color: Color(0xFF8FA6BF),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 0, 22, 10),
              child: Text(
                'MENU',
                style: TextStyle(
                  color: Color(0xFF6F87A0),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _sidebarItems.length,
                itemBuilder: (_, i) {
                  final active = i == selected;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Material(
                      color: active ? AppTheme.blue : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => onSelected(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _sidebarItems[i].$1,
                                size: 21,
                                color: active
                                    ? Colors.white
                                    : const Color(0xFF9DB2C8),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Text(
                                  _sidebarItems[i].$2,
                                  style: TextStyle(
                                    color: active
                                        ? Colors.white
                                        : const Color(0xFFD5DFEA),
                                    fontSize: 14,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Signed-in person's card. Click it to open My Profile.
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: Material(
                color: const Color(0xFF1A3A5A),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onSelected(8),
                  child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CurrentUserBuilder(
                    builder: (context, me) => UserAvatar(profile: me, size: 38),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CurrentUserBuilder(
                      builder: (context, me) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            me.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            me.roleLabel,
                            style: const TextStyle(
                              color: Color(0xFFAAC0D4),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: onLogout,
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Colors.white70,
                      size: 19,
                    ),
                  ),
                ],
              ),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: Text(
                appVersionLabel,
                style: TextStyle(color: Color(0xFF5E7790), fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainArea extends StatelessWidget {
  final int selected, tab, visit;
  final bool openAdd;
  final OpenPage onOpen;
  final bool mobile;
  const _MainArea({
    required this.selected,
    required this.tab,
    required this.openAdd,
    required this.visit,
    required this.onOpen,
    this.mobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 72,
          padding: EdgeInsets.symmetric(horizontal: mobile ? 12 : 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: AppTheme.border)),
          ),
          child: Row(
            children: [
              if (mobile)
                IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              Expanded(
                child: Text(
                  _pageTitles[selected] ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Search everything',
                onPressed: () => _openSearch(context, onOpen),
                icon: const Icon(Icons.search_rounded),
              ),
              _NotificationBell(
                active: selected == 7,
                onTap: () => onOpen(7, 0, false),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: 'My profile & settings',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => onOpen(8, 0, false),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected == 8
                            ? AppTheme.blue
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: CurrentUserBuilder(
                      builder: (context, me) =>
                          UserAvatar(profile: me, size: 34),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: selected == 0
                ? DashboardPage(
                    key: ValueKey('dashboard-$visit'),
                    onOpen: onOpen,
                  )
                : _TabbedPage(
                    key: ValueKey('page-$selected-$visit'),
                    tabs: _pageTabs[selected] ?? const [('Patients', 1)],
                    initialTab: tab,
                    openAdd: openAdd,
                  ),
          ),
        ),
      ],
    );
  }
}

class _TabbedPage extends StatefulWidget {
  final List<(String, int)> tabs;
  final int initialTab;
  final bool openAdd;
  const _TabbedPage({
    super.key,
    required this.tabs,
    this.initialTab = 0,
    this.openAdd = false,
  });

  @override
  State<_TabbedPage> createState() => _TabbedPageState();
}

class _TabbedPageState extends State<_TabbedPage> {
  int tab = 0;
  bool _addPending = false;

  @override
  void initState() {
    super.initState();
    final t = widget.initialTab;
    tab = t >= 0 && t < widget.tabs.length ? t : 0;
    _addPending = widget.openAdd;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = width < 700 ? 16.0 : 28.0;
    final current = widget.tabs[tab].$2;
    return Column(
      children: [
        if (widget.tabs.length > 1)
          Padding(
            padding: EdgeInsets.fromLTRB(pad, 18, pad, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < widget.tabs.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(widget.tabs[i].$1),
                          selected: i == tab,
                          showCheckmark: false,
                          selectedColor: AppTheme.blue,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: i == tab ? AppTheme.blue : AppTheme.border,
                          ),
                          labelStyle: TextStyle(
                            color: i == tab ? Colors.white : AppTheme.navy,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                          onSelected: (_) => setState(() {
                            tab = i;
                            _addPending = false;
                          }),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: ModulePages(
            key: ValueKey(current),
            index: current,
            openAddOnStart: _takeAddPending(),
          ),
        ),
      ],
    );
  }

  /// The "add" form opens only once, on the first page shown.
  bool _takeAddPending() {
    final pending = _addPending;
    _addPending = false;
    return pending;
  }
}

/// Bell icon with the number of New and Urgent notifications.
/// The badge disappears when there is nothing unread.
class _NotificationBell extends StatefulWidget {
  final bool active;
  final VoidCallback onTap;
  const _NotificationBell({required this.active, required this.onTap});

  @override
  State<_NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<_NotificationBell> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream =
      FirestoreRepository.instance.stream('notifications');

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        final docs =
            snapshot.data?.docs ??
            const <QueryDocumentSnapshot<Map<String, dynamic>>>[];
        var unread = 0;
        for (final d in docs) {
          if (FirestoreRepository.isMarker(d.id)) continue;
          final status = (d.data()['status']?.toString() ?? '').toLowerCase();
          if (status == 'new' || status == 'urgent') unread++;
        }
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              tooltip: unread == 0
                  ? 'Notifications'
                  : '$unread unread notifications',
              onPressed: widget.onTap,
              icon: Icon(
                widget.active
                    ? Icons.notifications_rounded
                    : Icons.notifications_none_rounded,
                color: widget.active ? AppTheme.blue : null,
              ),
            ),
            if (unread > 0)
              Positioned(
                right: 4,
                top: 4,
                child: IgnorePointer(
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5484D),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      unread > 9 ? '9+' : '$unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// What search looks through: (collection, label, page, tab, title field,
// detail field). Clicking a result opens that page and tab.
const _searchSources = <(String, String, int, int, String, String)>[
  ('patients', 'Patient', 1, 0, 'name', 'department'),
  ('doctors', 'Doctor', 2, 0, 'name', 'specialty'),
  ('staff', 'Staff', 2, 1, 'name', 'role'),
  ('appointments', 'Appointment', 3, 0, 'patient', 'time'),
  ('medicalRecords', 'Medical record', 4, 0, 'patient', 'diagnosis'),
  ('laboratory', 'Lab test', 4, 1, 'test', 'patient'),
  ('pharmacy', 'Medication', 4, 2, 'medication', 'status'),
  ('departments', 'Department', 5, 0, 'name', 'head'),
  ('beds', 'Ward', 5, 1, 'ward', 'status'),
  ('billing', 'Invoice', 6, 0, 'invoice', 'patient'),
];

// Fields that are not shown to people, so search ignores them.
const _hiddenFields = {'photo', 'createdBy', 'createdAt', 'updatedAt'};

/// Search window: one box that searches every page at once.
void _openSearch(BuildContext context, OpenPage onOpen) {
  final everything = Future.wait(
    _searchSources.map((source) => FirestoreRepository.instance.list(source.$1)),
  );
  var query = '';
  showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: TextField(
          autofocus: true,
          onChanged: (value) => setDialogState(() => query = value),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded),
            hintText: 'Search patients, doctors, appointments, invoices...',
          ),
        ),
        content: SizedBox(
          width: 580,
          height: 420,
          child: FutureBuilder<List<List<Map<String, dynamic>>>>(
            future: everything,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Search is unavailable right now.'),
                );
              }
              final data = snapshot.data;
              if (data == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final q = query.trim().toLowerCase();
              if (q.isEmpty) {
                return const Center(
                  child: Text(
                    'Type a name, ID, diagnosis, test or invoice number.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.muted),
                  ),
                );
              }
              final hits = <(String, int, int, String, String)>[];
              for (var i = 0; i < _searchSources.length; i++) {
                final source = _searchSources[i];
                for (final record in data[i]) {
                  final matches = record.entries.any(
                    (e) =>
                        !_hiddenFields.contains(e.key) &&
                        e.value.toString().toLowerCase().contains(q),
                  );
                  if (matches) {
                    hits.add((
                      source.$2,
                      source.$3,
                      source.$4,
                      record[source.$5]?.toString() ?? '-',
                      record[source.$6]?.toString() ?? '',
                    ));
                  }
                }
              }
              if (hits.isEmpty) {
                return Center(
                  child: Text(
                    'No results for "${query.trim()}".',
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                );
              }
              final shown = hits.length > 50 ? 50 : hits.length;
              return ListView.separated(
                itemCount: shown,
                separatorBuilder: (context, i) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final hit = hits[i];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFEAF1FF),
                      child: Text(
                        hit.$1[0],
                        style: const TextStyle(
                          color: AppTheme.blue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(
                      hit.$4,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      hit.$5.isEmpty ? hit.$1 : '${hit.$1} · ${hit.$5}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.pop(dialogContext);
                      onOpen(hit.$2, hit.$3, false);
                    },
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    ),
  );
}
