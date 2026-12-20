import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_theme.dart';
import '../core/current_user.dart';
import '../core/printing.dart';
import '../data/firestore_repository.dart';

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;


class ModulePages extends StatefulWidget {
  final int index;

  /// Open this page's "add" form as soon as the page appears
  /// (used by the dashboard's "New appointment" button).
  final bool openAddOnStart;
  const ModulePages({
    super.key,
    required this.index,
    this.openAddOnStart = false,
  });

  @override
  State<ModulePages> createState() => _ModulePagesState();
}

class _ModulePagesState extends State<ModulePages> {
  String query = '';
  Stream<QuerySnapshot<Map<String, dynamic>>>? _stream;
  Future<Map<String, List<Map<String, dynamic>>>>? _reportData;


  static const moduleFields = <int, List<String>>{
    1: ['name', 'patientId', 'age', 'department', 'status'],
    2: ['name', 'specialty', 'phone', 'status'],
    3: ['name', 'role', 'phone', 'status'],
    4: ['patient', 'doctor', 'time', 'type', 'status'],
    5: ['name', 'head', 'doctors', 'beds'],
    6: ['patient', 'diagnosis', 'date', 'doctor', 'status'],
    7: ['test', 'patient', 'priority', 'status', 'date'],
    8: ['medication', 'strength', 'stock', 'status'],
    9: ['invoice', 'patient', 'amount', 'status', 'date'],
    10: ['ward', 'capacity', 'occupied', 'status'],
    11: ['title', 'category', 'time', 'status'],
  };

  static const moduleNames = <int, String>{
    1: 'Patients',
    2: 'Doctors',
    3: 'Staff',
    4: 'Appointments',
    5: 'Departments',
    6: 'Medical Records',
    7: 'Laboratory',
    8: 'Pharmacy',
    9: 'Billing & Payments',
    10: 'Bed Management',
    11: 'Notifications',
  };

  static const moduleCollections = <int, String>{
    1: 'patients',
    2: 'doctors',
    3: 'staff',
    4: 'appointments',
    5: 'departments',
    6: 'medicalRecords',
    7: 'laboratory',
    8: 'pharmacy',
    9: 'billing',
    10: 'beds',
    11: 'notifications',
  };

  static const moduleDescriptions = <int, String>{
    1: 'Manage patient records and admissions',
    2: 'Specialists and medical team availability',
    3: 'Nurses, technicians and hospital operations team',
    4: 'Schedule and monitor hospital appointments',
    5: 'Clinical departments and operating capacity',
    6: 'Secure clinical history and treatment records',
    7: 'Track tests, samples, and diagnostic reports',
    8: 'Medication inventory and dispensing',
    9: 'Invoices, balances, and payment records',
    10: 'Live ward occupancy and room availability',
    11: 'Recent alerts and operational updates',
  };

  // Name of ONE record on each page (used in form titles and messages).
  static const moduleSingular = <int, String>{
    1: 'Patient',
    2: 'Doctor',
    3: 'Staff Member',
    4: 'Appointment',
    5: 'Department',
    6: 'Medical Record',
    7: 'Lab Test',
    8: 'Medication',
    9: 'Invoice',
    10: 'Bed / Ward',
    11: 'Notification',
  };

  // Each page has its own "add" button label.
  static const addLabels = <int, String>{
    1: 'Add Patient',
    2: 'Add Doctor',
    3: 'Add Staff Member',
    4: 'New Appointment',
    5: 'Add Department',
    6: 'Add Medical Record',
    7: 'Add Lab Test',
    8: 'Add Medication',
    9: 'Create Invoice',
    10: 'Add Bed / Ward',
    11: 'Add Notification',
  };

  // Pages whose records have a profile photo (shown as picture cards).
  static const photoModules = <int>{1, 2, 3};

  // Picture and how to crop it, for the banner at the top of each page.
  static const moduleBanners = <int, (String, Alignment)>{
    1: ('assets/images/photo2.jpg', Alignment.center),
    2: ('assets/images/photo3.jpg', Alignment(0, -0.55)),
    3: ('assets/images/photo6.jpg', Alignment(0, -0.45)),
    4: ('assets/images/photo4.jpg', Alignment(0, -0.6)),
    5: ('assets/images/photo1.jpg', Alignment(0, 0.1)),
    6: ('assets/images/photo5.jpg', Alignment.center),
    7: ('assets/images/photo3.jpg', Alignment(0, -0.55)),
    8: ('assets/images/photo5.jpg', Alignment(0, 0.3)),
    9: ('assets/images/photo1.jpg', Alignment(0, 0.1)),
    10: ('assets/images/photo2.jpg', Alignment(0, 0.2)),
    11: ('assets/images/photo1.jpg', Alignment(0, -0.2)),
    12: ('assets/images/photo1.jpg', Alignment(0, 0.1)),
    14: ('assets/images/photo2.jpg', Alignment.center),
  };

  static const moduleIcons = <int, IconData>{
    1: Icons.groups_2_rounded,
    2: Icons.medical_services_rounded,
    3: Icons.badge_rounded,
    4: Icons.calendar_month_rounded,
    5: Icons.apartment_rounded,
    6: Icons.description_rounded,
    7: Icons.science_rounded,
    8: Icons.medication_rounded,
    9: Icons.receipt_long_rounded,
    10: Icons.local_hotel_rounded,
    11: Icons.notifications_rounded,
    12: Icons.analytics_rounded,
    14: Icons.settings_rounded,
  };

  @override
  void initState() {
    super.initState();
    final collection = moduleCollections[widget.index];
    if (widget.index == 12) _reportData = _loadReportData();
    if (collection != null) {
      _stream = FirestoreRepository.instance.stream(collection);
      if (widget.openAddOnStart) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _firestoreDialog(
            collection,
            moduleNames[widget.index]!,
            moduleFields[widget.index]!,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      padding: EdgeInsets.all(width < 700 ? 16 : 28),
      child: widget.index >= 1 && widget.index <= 11
          ? _firestoreModule(
              moduleCollections[widget.index]!,
              moduleNames[widget.index]!,
              moduleDescriptions[widget.index]!,
              moduleFields[widget.index]!,
            )
          : widget.index == 12
          ? _analytics()
          : widget.index == 13
          ? _profile()
          : widget.index == 14
          ? _settings()
          : const SizedBox(),
    );
  }

  // ---------------------------------------------------------------------------
  // Sample data
  // ---------------------------------------------------------------------------

  // ---------------------------------------------------------------------------
  // Record pages
  // ---------------------------------------------------------------------------

  Widget _firestoreModule(
    String collection,
    String title,
    String subtitle,
    List<String> fields,
  ) {
    final singular = moduleSingular[widget.index] ?? title;
    final addLabel = addLabels[widget.index] ?? 'Add $singular';
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        final snap = snapshot.data;
        if (snap != null) {
          FirestoreRepository.instance.ensureSamples(collection, snap);
        }
        final docs = (snap?.docs ?? const <_Doc>[])
            .where((d) => !FirestoreRepository.isMarker(d.id))
            .toList();
        final q = query.trim().toLowerCase();
        final filtered = q.isEmpty
            ? docs
            : docs.where((document) {
                final data = document.data();
                return fields.any(
                  (field) =>
                      (data[field]?.toString() ?? '').toLowerCase().contains(q),
                );
              }).toList();

        Widget body;
        if (snapshot.hasError) {
          body = _message(
            'Unable to load $title',
            snapshot.error.toString(),
            isError: true,
          );
        } else if (snap == null) {
          body = const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (filtered.isEmpty) {
          body = _message(
            q.isEmpty ? 'No ${title.toLowerCase()} yet' : 'No matches found',
            q.isEmpty
                ? 'Tap "$addLabel" to create the first one.'
                : 'Try a different search term.',
          );
        } else if (photoModules.contains(widget.index)) {
          body = _peopleGrid(collection, title, fields, filtered);
        } else {
          body = _recordTable(collection, title, fields, filtered);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _banner(
              title: title,
              subtitle: subtitle,
              countLabel: snap == null
                  ? null
                  : '${docs.length} ${docs.length == 1 ? 'record' : 'records'}',
              action: FilledButton.icon(
                onPressed: () => _firestoreDialog(collection, title, fields),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(addLabel),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.navy,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: TextField(
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, size: 20),
                  hintText: 'Search $title...',
                ),
              ),
            ),
            const SizedBox(height: 16),
            body,
          ],
        );
      },
    );
  }

  /// Large picture banner at the top of a page.
  Widget _banner({
    required String title,
    required String subtitle,
    String? countLabel,
    Widget? action,
  }) {
    final picture = moduleBanners[widget.index] ??
        ('assets/images/photo1.jpg', Alignment.center);
    final icon = moduleIcons[widget.index] ?? Icons.local_hospital_rounded;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final narrow = w < 640;
        return ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: w,
              maxWidth: w,
              minHeight: narrow ? 240 : 230,
            ),
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: Color(0xFF0F2A47)),
                ),
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  width: narrow ? w : w * 0.56,
                  child: Image.asset(
                    picture.$1,
                    fit: BoxFit.cover,
                    alignment: picture.$2,
                    errorBuilder: (context, error, stack) =>
                        const SizedBox(),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: narrow
                            ? const [Color(0xF00F2A47), Color(0xB30F2A47)]
                            : const [
                                Color(0xFF0F2A47),
                                Color(0xFF0F2A47),
                                Color(0x660F2A47),
                                Color(0x000F2A47),
                              ],
                        stops: narrow ? null : const [0.0, 0.42, 0.62, 0.9],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(narrow ? 20 : 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: const Color(0x33FFFFFF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: Colors.white, size: 22),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: narrow ? 24 : 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: narrow ? w : w * 0.5,
                        child: Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFC9D6E4),
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (countLabel != null || action != null) ...[
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (action != null) action,
                            if (countLabel != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x2EFFFFFF),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  countLabel,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Patients, doctors and staff: picture cards.
  Widget _peopleGrid(
    String collection,
    String title,
    List<String> fields,
    List<_Doc> docs,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final columns = w > 1250
            ? 4
            : w > 900
            ? 3
            : w > 560
            ? 2
            : 1;
        const gap = 16.0;
        final cardWidth = (w - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final document in docs)
              SizedBox(
                width: cardWidth,
                child: _personCard(collection, title, fields, document),
              ),
          ],
        );
      },
    );
  }

  Widget _personCard(
    String collection,
    String title,
    List<String> fields,
    _Doc document,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D102A43),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.border),
        ),
        child: InkWell(
          onTap: () => _viewMap(document, collection, title, fields),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: _personCardBody(collection, title, fields, document),
          ),
        ),
      ),
    );
  }

  Widget _personCardBody(
    String collection,
    String title,
    List<String> fields,
    _Doc document,
  ) {
    final data = document.data();
    final name = data[fields.first]?.toString() ?? '-';
    final secondField = fields.length > 1 ? fields[1] : null;
    final subtitle = secondField == null
        ? ''
        : (data[secondField]?.toString() ?? '');
    final details = [
      for (final f in fields.skip(2))
        if (f != 'status' && (data[f]?.toString() ?? '').isNotEmpty) f,
    ];
    final status = data['status']?.toString() ?? '';
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _photo(data['photo'], name, 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.blue,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final f in details)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(_fieldIcon(f), size: 16, color: AppTheme.muted),
                  const SizedBox(width: 8),
                  Text(
                    '${_fieldLabel(f)}: ',
                    style: const TextStyle(
                      color: AppTheme.muted,
                      fontSize: 12,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      data[f]?.toString() ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              if (status.isNotEmpty) _statusChip(status),
              const Spacer(),
              ..._actionButtons(collection, title, fields, document),
            ],
          ),
        ],
    );
  }

  /// All other pages: a table with coloured status labels.
  Widget _recordTable(
    String collection,
    String title,
    List<String> fields,
    List<_Doc> docs,
  ) {
    final icon = moduleIcons[widget.index] ?? Icons.description_rounded;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth < 760
                    ? 760
                    : constraints.maxWidth,
              ),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFF6F9FC),
                ),
                dataRowMinHeight: 58,
                dataRowMaxHeight: 64,
                columnSpacing: 28,
                columns: [
                  for (final field in fields)
                    DataColumn(
                      label: Text(
                        _fieldLabel(field),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: AppTheme.muted,
                        ),
                      ),
                    ),
                  const DataColumn(
                    label: Text(
                      'Actions',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: AppTheme.muted,
                      ),
                    ),
                  ),
                ],
                rows: [
                  for (final document in docs)
                    DataRow(
                      cells: [
                        for (final field in fields)
                          DataCell(
                            field == 'status'
                                ? _statusChip(
                                    document.data()[field]?.toString() ?? '-',
                                  )
                                : field == fields.first
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(7),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAF1FF),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Icon(
                                          icon,
                                          size: 17,
                                          color: AppTheme.blue,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        document.data()[field]?.toString() ??
                                            '-',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.navy,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    document.data()[field]?.toString() ?? '-',
                                  ),
                          ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: _actionButtons(
                              collection,
                              title,
                              fields,
                              document,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _actionButtons(
    String collection,
    String title,
    List<String> fields,
    _Doc document,
  ) {
    return [
      IconButton(
        tooltip: 'View',
        visualDensity: VisualDensity.compact,
        onPressed: () => _viewMap(document, collection, title, fields),
        icon: const Icon(Icons.visibility_outlined, size: 19),
      ),
      IconButton(
        tooltip: 'Edit',
        visualDensity: VisualDensity.compact,
        onPressed: () => _firestoreDialog(
          collection,
          title,
          fields,
          documentId: document.id,
          initial: document.data(),
        ),
        icon: const Icon(Icons.edit_outlined, size: 19),
      ),
      IconButton(
        tooltip: 'Delete',
        visualDensity: VisualDensity.compact,
        onPressed: () => _deleteRecord(
          collection,
          document.id,
          document.data()[fields.first]?.toString() ?? title,
        ),
        icon: const Icon(
          Icons.delete_outline,
          size: 19,
          color: Colors.redAccent,
        ),
      ),
    ];
  }

  Widget _statusChip(String status) {
    final s = status.toLowerCase();
    Color color;
    if (s.contains('cancel') ||
        s.contains('overdue') ||
        s.contains('out of') ||
        s.contains('leave') ||
        s.contains('urgent') ||
        s.contains('critical') ||
        s == 'full') {
      color = const Color(0xFFE5484D);
    } else if (s.contains('pending') ||
        s.contains('progress') ||
        s.contains('observation') ||
        s.contains('low') ||
        s.contains('nearly') ||
        s.contains('break') ||
        s.contains('clinic') ||
        s.contains('surgery') ||
        s.contains('treatment')) {
      color = const Color(0xFFE38B12);
    } else if (s.contains('available') ||
        s.contains('confirm') ||
        s.contains('complete') ||
        s.contains('paid') ||
        s.contains('active') ||
        s.contains('on duty') ||
        s.contains('in stock') ||
        s.contains('stable') ||
        s.contains('resolved') ||
        s.contains('recover') ||
        s.contains('routine')) {
      color = const Color(0xFF16A06B);
    } else if (s.contains('off') || s.contains('read')) {
      color = AppTheme.muted;
    } else {
      color = AppTheme.blue;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  IconData _fieldIcon(String field) {
    switch (field) {
      case 'age':
        return Icons.cake_outlined;
      case 'department':
        return Icons.apartment_outlined;
      case 'phone':
        return Icons.phone_outlined;
      default:
        return Icons.info_outline;
    }
  }

  Widget _message(String title, String message, {bool isError = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Icon(
            isError ? Icons.cloud_off_outlined : Icons.inventory_2_outlined,
            size: 38,
            color: isError ? Colors.redAccent : AppTheme.muted,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppTheme.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.muted),
          ),
        ],
      ),
    );
  }

  String _fieldLabel(String field) {
    final words = field.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (match) => '${match.group(1)} ${match.group(2)}',
    );
    return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
  }

  // ---------------------------------------------------------------------------
  // Photos
  // ---------------------------------------------------------------------------

  /// Round photo. [photo] can be an asset path (assets/...), a web address
  /// (https://...), or base64 text from an uploaded picture. Falls back to the
  /// person's initials if there is no photo or it cannot be loaded.
  Widget _photo(dynamic photo, String name, double size) {
    final fallback = _initials(name, size);
    Widget? image;
    if (photo is String && photo.isNotEmpty) {
      Widget onError(BuildContext context, Object error, StackTrace? stack) =>
          fallback;
      if (photo.startsWith('http')) {
        image = Image.network(
          photo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          errorBuilder: onError,
        );
      } else if (photo.startsWith('assets/')) {
        image = Image.asset(
          photo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.6),
          errorBuilder: onError,
        );
      } else {
        try {
          image = Image.memory(
            base64Decode(photo),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: onError,
          );
        } catch (_) {
          image = null;
        }
      }
    }
    if (image == null) return fallback;
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFE3ECFF),
      ),
      child: ClipOval(child: image),
    );
  }

  Widget _initials(String name, double size) {
    final parts = name
        .split(' ')
        .where((p) => p.isNotEmpty && !p.endsWith('.'))
        .toList();
    final letters = parts.isEmpty
        ? '?'
        : parts.take(2).map((p) => p[0].toUpperCase()).join();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFFDCE8FF), Color(0xFFC9F0E9)],
        ),
      ),
      child: Text(
        letters,
        style: TextStyle(
          color: AppTheme.blue,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
        ),
      ),
    );
  }

  // Lets the user pick a photo from the device. The picture is made small and
  // returned as base64 text so it can be saved inside the Firestore record.
  Future<String?> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 320,
        maxHeight: 320,
        imageQuality: 80,
      );
      if (file == null) return null;
      Uint8List bytes = await file.readAsBytes();
      if (bytes.length > 120 * 1024) bytes = await _shrink(bytes);
      if (bytes.length > 450 * 1024) {
        _snack('This photo is too large. Please choose a smaller image.');
        return null;
      }
      return base64Encode(bytes);
    } catch (_) {
      _snack('Could not load the photo. Please try another image.');
      return null;
    }
  }

  Future<Uint8List> _shrink(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 256);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    return data == null ? bytes : data.buffer.asUint8List();
  }

  // ---------------------------------------------------------------------------
  // Dialogs
  // ---------------------------------------------------------------------------

  Future<void> _firestoreDialog(
    String collection,
    String title,
    List<String> fields, {
    String? documentId,
    Map<String, dynamic>? initial,
  }) async {
    final singular = moduleSingular[widget.index] ?? title;
    final hasPhoto = photoModules.contains(widget.index);
    final choices = await _choicesFor(collection, fields);
    if (!mounted) return;
    final controllers = {
      for (final field in fields)
        field: TextEditingController(text: initial?[field]?.toString() ?? ''),
    };
    if (initial == null) {
      // Suggest an ID for new patients and invoices.
      final n = 1000 + DateTime.now().millisecondsSinceEpoch % 9000;
      if (controllers.containsKey('patientId')) {
        controllers['patientId']!.text = 'PT-$n';
      }
      if (controllers.containsKey('invoice')) {
        controllers['invoice']!.text = 'INV-$n';
      }
    }
    final existingPhoto = initial?['photo'];
    String? photo = existingPhoto is String && existingPhoto.isNotEmpty
        ? existingPhoto
        : null;
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, setDialogState) => AlertDialog(
          title: Text(
            documentId == null
                ? (addLabels[widget.index] ?? 'Add $singular')
                : 'Edit $singular',
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasPhoto) ...[
                    Row(
                      children: [
                        _photo(
                          photo,
                          controllers[fields.first]?.text ?? '',
                          68,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final picked = await _pickPhoto();
                                  if (picked != null && dialogContext.mounted) {
                                    setDialogState(() => photo = picked);
                                  }
                                },
                                icon: const Icon(
                                  Icons.photo_camera_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  photo == null
                                      ? 'Upload photo'
                                      : 'Change photo',
                                ),
                              ),
                              if (photo != null)
                                TextButton(
                                  onPressed: () =>
                                      setDialogState(() => photo = null),
                                  child: const Text('Remove'),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  for (final field in fields) ...[
                    _formField(field, controllers[field]!, choices[field]),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final data = <String, dynamic>{
                  for (final field in fields)
                    field: controllers[field]!.text.trim(),
                };
                if (data.values.any((value) => value.toString().isEmpty)) {
                  _snack('All fields are required');
                  return;
                }
                final problem = _checkValues(data);
                if (problem != null) {
                  _snack(problem);
                  return;
                }
                if (hasPhoto) data['photo'] = photo ?? '';
                try {
                  if (documentId == null) {
                    await FirestoreRepository.instance.add(collection, data);
                  } else {
                    await FirestoreRepository.instance.update(
                      collection,
                      documentId,
                      data,
                    );
                  }
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  _snack(
                    documentId == null
                        ? '$singular saved'
                        : '$singular updated',
                  );
                } on FirebaseException catch (error) {
                  _snack(error.message ?? 'Firestore operation failed');
                } catch (_) {
                  _snack('Firestore operation failed');
                }
              },
              child: Text(documentId == null ? 'Save' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Form inputs: dropdowns, date/time pickers and checks
  // ---------------------------------------------------------------------------

  static const _defaultDepartments = [
    'Cardiology', 'Neurology', 'Orthopedics', 'Pediatrics', 'Oncology',
    'Dermatology', 'Gynecology', 'General Surgery',
  ];

  // Fixed choices for fields, per collection.
  static const _fixedChoices = <String, Map<String, List<String>>>{
    'patients': {
      'status': ['Admitted', 'Outpatient', 'Observation', 'Discharged'],
    },
    'doctors': {
      'specialty': [
        'Cardiology', 'Neurology', 'Orthopedics', 'Pediatrics', 'Oncology',
        'Dermatology', 'Gynecology', 'General Surgery', 'Radiology',
        'Emergency Medicine',
      ],
      'status': ['Available', 'In Surgery', 'In Clinic', 'On Leave'],
    },
    'staff': {
      'role': [
        'Head Nurse', 'Senior Nurse', 'Nurse', 'Lab Technician', 'Pharmacist',
        'Radiographer', 'Receptionist', 'Ward Assistant', 'Billing Officer',
      ],
      'status': ['On Duty', 'Off Duty', 'On Break'],
    },
    'appointments': {
      'type': [
        'Consultation', 'Follow-up', 'Check-up', 'X-Ray Review', 'Surgery',
        'Prenatal Visit', 'Chemotherapy', 'Skin Check',
      ],
      'status': ['Confirmed', 'Pending', 'Completed', 'Cancelled'],
    },
    'medicalRecords': {
      'status': ['Active', 'In Treatment', 'Recovering', 'Stable', 'Resolved'],
    },
    'laboratory': {
      'priority': ['Routine', 'Urgent'],
      'status': ['Pending', 'In Progress', 'Completed'],
    },
    'pharmacy': {
      'status': ['In Stock', 'Low Stock', 'Out of Stock'],
    },
    'billing': {
      'status': ['Paid', 'Pending', 'Overdue'],
    },
    'beds': {
      'status': ['Available', 'Nearly Full', 'Full'],
    },
    'notifications': {
      'category': [
        'Appointments', 'Beds', 'Billing', 'Laboratory', 'Pharmacy', 'Staff',
        'System',
      ],
      'status': ['New', 'Urgent', 'Read'],
    },
  };

  static const _numberFields = {
    'age', 'capacity', 'occupied', 'doctors', 'beds', 'stock',
  };
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// Dropdown choices for this form: fixed lists plus the user's own
  /// patients, doctors and departments, so records link to each other.
  Future<Map<String, List<String>>> _choicesFor(
    String collection,
    List<String> fields,
  ) async {
    final result = <String, List<String>>{
      ...(_fixedChoices[collection] ?? const <String, List<String>>{}),
    };
    Future<List<String>> names(String from, String key) async {
      try {
        final rows = await FirestoreRepository.instance.list(from);
        return {
          for (final r in rows)
            if ((r[key]?.toString() ?? '').trim().isNotEmpty)
              r[key].toString().trim(),
        }.toList()
          ..sort();
      } catch (_) {
        return const <String>[];
      }
    }

    if (fields.contains('patient')) {
      result['patient'] = await names('patients', 'name');
    }
    if (fields.contains('doctor')) {
      result['doctor'] = await names('doctors', 'name');
    }
    if (collection == 'departments' && fields.contains('head')) {
      result['head'] = await names('doctors', 'name');
    }
    if (collection == 'patients' && fields.contains('department')) {
      final departments = await names('departments', 'name');
      result['department'] =
          departments.isEmpty ? _defaultDepartments : departments;
    }
    return result;
  }

  /// The input for one form field: a dropdown when there are choices, a
  /// calendar/clock picker for dates and times, otherwise a text box.
  Widget _formField(
    String field,
    TextEditingController controller,
    List<String>? options,
  ) {
    final label = _fieldLabel(field);
    if (options != null && options.isNotEmpty) {
      final current = controller.text.trim();
      // Keep an existing value even if it is not in the list any more.
      final items = <String>{
        ...options,
        if (current.isNotEmpty) current,
      }.toList();
      return DropdownButtonFormField<String>(
        initialValue: current.isEmpty ? null : current,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final option in items)
            DropdownMenuItem<String>(
              value: option,
              child: Text(option, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (value) => controller.text = value ?? '',
      );
    }
    if (field == 'date' || field == 'time') {
      return TextField(
        controller: controller,
        readOnly: true,
        onTap: () => _pickDateTime(controller, withTime: field == 'time'),
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Icon(
            field == 'time' ? Icons.schedule_rounded : Icons.event_outlined,
          ),
        ),
      );
    }
    final isNumber = _numberFields.contains(field) || field == 'amount';
    return TextField(
      controller: controller,
      keyboardType: field == 'phone'
          ? TextInputType.phone
          : isNumber
          ? TextInputType.number
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: field == 'amount' ? 'e.g. 1240' : null,
      ),
    );
  }

  /// Opens a calendar (and a clock for times) and writes the result as
  /// "Dec 21, 2026" or "Dec 21, 09:00 AM".
  Future<void> _pickDateTime(
    TextEditingController controller, {
    required bool withTime,
  }) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    final day = '${_months[date.month - 1]} ${date.day}';
    if (!withTime) {
      controller.text = '$day, ${date.year}';
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;
    final hour = time.hourOfPeriod.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    controller.text = '$day, $hour:$minute $period';
  }

  /// Checks numbers and phone numbers. Returns a message, or null if fine.
  /// Also tidies amounts into "\$1,240" form.
  String? _checkValues(Map<String, dynamic> data) {
    for (final field in _numberFields) {
      if (!data.containsKey(field)) continue;
      final number = int.tryParse(data[field].toString().replaceAll(',', ''));
      if (number == null || number < 0) {
        return '${_fieldLabel(field)} must be a whole number';
      }
      if (field == 'age' && number > 130) return 'Please enter a real age';
    }
    if (data.containsKey('capacity') && data.containsKey('occupied')) {
      final capacity = int.parse(data['capacity'].toString().replaceAll(',', ''));
      final occupied = int.parse(data['occupied'].toString().replaceAll(',', ''));
      if (occupied > capacity) return 'Occupied beds cannot be more than capacity';
    }
    if (data.containsKey('phone')) {
      final digits = data['phone'].toString().replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length < 7) return 'Please enter a valid phone number';
    }
    if (data.containsKey('amount')) {
      final raw = data['amount'].toString().replaceAll(RegExp(r'[\$,\s]'), '');
      final amount = double.tryParse(raw);
      if (amount == null || amount < 0) return 'Amount must be a number';
      data['amount'] = '\$${_withCommas(raw)}';
    }
    return null;
  }

  /// "1240" -> "1,240", "1240.5" -> "1,240.5".
  String _withCommas(String number) {
    final parts = number.split('.');
    final whole = parts.first;
    final out = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) out.write(',');
      out.write(whole[i]);
    }
    if (parts.length > 1 && parts[1].isNotEmpty) out.write('.${parts[1]}');
    return out.toString();
  }

  void _deleteRecord(String collection, String documentId, String label) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm delete'),
        content: Text('Delete $label? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              try {
                await FirestoreRepository.instance.delete(
                  collection,
                  documentId,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                _snack('$label deleted');
              } on FirebaseException catch (error) {
                _snack(error.message ?? 'Delete failed');
              } catch (_) {
                _snack('Delete failed');
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Details window for one record. For patients, doctors and staff it shows
  /// a profile with a large photo. Edit and Delete work from here too.
  void _viewMap(
    _Doc document,
    String collection,
    String title,
    List<String> fields,
  ) {
    final values = document.data();
    if (collection == 'notifications' &&
        (values['status']?.toString() ?? '').toLowerCase() == 'new') {
      _markRead(document.id);
    }
    final name = values[fields.first]?.toString() ?? '';
    final photo = values['photo'];
    final isPerson = photoModules.contains(widget.index);
    final secondField = fields.length > 1 ? fields[1] : null;
    final subtitle = secondField == null
        ? ''
        : (values[secondField]?.toString() ?? '');
    final status = values['status']?.toString() ?? '';
    final rows = [
      for (final field in fields)
        if (!isPerson || (field != fields.first && field != 'status')) field,
    ];
    // Patients and doctors also show their history from the other pages.
    final history = _historySpec[collection];
    final historyFuture = history == null || name.trim().isEmpty
        ? null
        : _loadHistory(history, name);
    final isInvoice = collection == 'billing';
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: isPerson ? null : Text(name.isEmpty ? 'Record details' : name),
        content: SizedBox(
          width: history == null ? 440 : 600,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isPerson) ...[
                  _photo(photo, name, 120),
                  const SizedBox(height: 14),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTheme.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (status.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _statusChip(status),
                  ],
                  const SizedBox(height: 18),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                ],
                for (final field in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 130,
                          child: Text(
                            _fieldLabel(field),
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            values[field]?.toString() ?? '-',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (history != null && historyFuture != null) ...[
                  const SizedBox(height: 6),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  FutureBuilder<List<List<Map<String, dynamic>>>>(
                    future: historyFuture,
                    builder: (context, snapshot) =>
                        _historyView(history, snapshot),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          if (isInvoice)
            OutlinedButton.icon(
              onPressed: () {
                final opened = printInvoice(
                  {
                    for (final f in fields) f: values[f]?.toString() ?? '',
                  },
                  issuedTo: values['patient']?.toString() ?? '-',
                  preparedBy:
                      FirebaseAuth.instance.currentUser?.displayName ??
                      'LUNA CARE',
                );
                if (!opened) {
                  _snack('Please allow pop-ups for this site to print');
                }
              },
              icon: const Icon(Icons.print_outlined, size: 18),
              label: const Text('Print invoice'),
            ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _deleteRecord(
                collection,
                document.id,
                name.isEmpty ? title : name,
              );
            },
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            label: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _firestoreDialog(
                collection,
                title,
                fields,
                documentId: document.id,
                initial: values,
              );
            },
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // History shown inside a patient's or doctor's details window:
  // (section title, collection, field that holds the name, fields to show).
  static const _historySpec = <String, List<(String, String, String, List<String>)>>{
    'patients': [
      ('Appointments', 'appointments', 'patient', ['time', 'doctor', 'type']),
      ('Medical records', 'medicalRecords', 'patient', ['date', 'diagnosis', 'doctor']),
      ('Lab tests', 'laboratory', 'patient', ['date', 'test', 'priority']),
      ('Invoices', 'billing', 'patient', ['date', 'invoice', 'amount']),
    ],
    'doctors': [
      ('Appointments', 'appointments', 'doctor', ['time', 'patient', 'type']),
      ('Medical records', 'medicalRecords', 'doctor', ['date', 'patient', 'diagnosis']),
    ],
  };

  Future<List<List<Map<String, dynamic>>>> _loadHistory(
    List<(String, String, String, List<String>)> spec,
    String name,
  ) {
    final wanted = name.trim().toLowerCase();
    return Future.wait(
      spec.map((section) async {
        final rows = await FirestoreRepository.instance.list(section.$2);
        return [
          for (final r in rows)
            if ((r[section.$3]?.toString() ?? '').trim().toLowerCase() ==
                wanted)
              r,
        ];
      }),
    );
  }

  Widget _historyView(
    List<(String, String, String, List<String>)> spec,
    AsyncSnapshot<List<List<Map<String, dynamic>>>> snapshot,
  ) {
    if (snapshot.hasError) {
      return const Text(
        'Could not load history.',
        style: TextStyle(color: AppTheme.muted),
      );
    }
    final data = snapshot.data;
    if (data == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'History',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppTheme.navy,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < spec.length; i++) ...[
          Text(
            '${spec[i].$1} (${data[i].length})',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppTheme.blue,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          if (data[i].isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'None yet',
                style: TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
            )
          else
            for (final r in data[i].take(5))
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${r[spec[i].$4[1]] ?? '-'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${r[spec[i].$4[0]] ?? '-'}  ·  ${r[spec[i].$4[2]] ?? '-'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if ((r['status']?.toString() ?? '').isNotEmpty)
                      _statusChip(r['status'].toString()),
                  ],
                ),
              ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Reports, profile, settings
  // ---------------------------------------------------------------------------

  Future<void> _markRead(String documentId) async {
    try {
      await FirestoreRepository.instance.update('notifications', documentId, {
        'status': 'Read',
      });
    } catch (_) {
      // Not important enough to bother the user.
    }
  }

  static const _reportCollections = [
    'patients',
    'appointments',
    'beds',
    'billing',
    'laboratory',
    'pharmacy',
  ];

  Future<Map<String, List<Map<String, dynamic>>>> _loadReportData() async {
    final lists = await Future.wait(
      _reportCollections.map((name) => FirestoreRepository.instance.list(name)),
    );
    return {
      for (var i = 0; i < _reportCollections.length; i++)
        _reportCollections[i]: lists[i],
    };
  }

  /// Reports page: numbers and charts calculated from the user's records.
  Widget _analytics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _banner(
          title: 'Reports & Analytics',
          subtitle: 'Live numbers calculated from your LUNA CARE records',
          action: FilledButton.icon(
            onPressed: () => setState(() => _reportData = _loadReportData()),
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: const Text('Refresh'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.navy,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 22),
        FutureBuilder<Map<String, List<Map<String, dynamic>>>>(
          future: _reportData,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _message(
                'Unable to load reports',
                snapshot.error.toString(),
                isError: true,
              );
            }
            final data = snapshot.data;
            if (data == null) {
              return const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _reportBody(data);
          },
        ),
      ],
    );
  }

  Widget _reportBody(Map<String, List<Map<String, dynamic>>> data) {
    String status(Map<String, dynamic> r) =>
        (r['status']?.toString() ?? '').toLowerCase();
    int count(String name, bool Function(Map<String, dynamic>) test) =>
        (data[name] ?? const []).where(test).length;
    int number(Object? v) =>
        int.tryParse((v?.toString() ?? '').replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;
    double money(Object? v) =>
        double.tryParse(
          (v?.toString() ?? '').replaceAll(RegExp(r'[^0-9.]'), ''),
        ) ??
        0;
    String dollars(double v) => '\$${_withCommas(v.round().toString())}';

    final patients = data['patients'] ?? const [];
    final appointments = data['appointments'] ?? const [];
    final beds = data['beds'] ?? const [];
    final billing = data['billing'] ?? const [];
    final lab = data['laboratory'] ?? const [];

    final capacity = beds.fold<int>(0, (t, w) => t + number(w['capacity']));
    final occupied = beds.fold<int>(0, (t, w) => t + number(w['occupied']));
    final occupancy = capacity == 0 ? 0 : (occupied * 100 / capacity).round();

    var collected = 0.0;
    var outstanding = 0.0;
    for (final invoice in billing) {
      if (status(invoice) == 'paid') {
        collected += money(invoice['amount']);
      } else {
        outstanding += money(invoice['amount']);
      }
    }

    final tiles = [
      (
        'Patients',
        '${patients.length}',
        '${count('patients', (r) => status(r) == 'admitted')} admitted · '
            '${count('patients', (r) => status(r) == 'outpatient')} outpatient',
        Icons.groups_2_rounded,
        AppTheme.blue,
      ),
      (
        'Appointments',
        '${appointments.length}',
        '${count('appointments', (r) => status(r) == 'completed')} completed · '
            '${count('appointments', (r) => status(r) == 'cancelled')} cancelled',
        Icons.calendar_month_rounded,
        const Color(0xFF7C5CFC),
      ),
      (
        'Bed occupancy',
        '$occupancy%',
        '$occupied of $capacity beds in use',
        Icons.local_hotel_rounded,
        AppTheme.green,
      ),
      (
        'Revenue collected',
        dollars(collected),
        '${count('billing', (r) => status(r) == 'paid')} paid invoices',
        Icons.payments_rounded,
        AppTheme.teal,
      ),
      (
        'Outstanding',
        dollars(outstanding),
        '${count('billing', (r) => status(r) == 'overdue')} overdue invoices',
        Icons.pending_actions_rounded,
        const Color(0xFFE5484D),
      ),
      (
        'Lab tests',
        '${count('laboratory', (r) => status(r) == 'completed')} / ${lab.length}',
        '${count('laboratory', (r) => (r['priority']?.toString() ?? '').toLowerCase() == 'urgent')} urgent',
        Icons.science_rounded,
        const Color(0xFFE38B12),
      ),
    ];

    Map<String, int> byField(String name, String field) {
      final result = <String, int>{};
      for (final r in data[name] ?? const <Map<String, dynamic>>[]) {
        final key = (r[field]?.toString() ?? '').trim();
        if (key.isEmpty) continue;
        result[key] = (result[key] ?? 0) + 1;
      }
      return result;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final columns = w > 900
            ? 3
            : w > 560
            ? 2
            : 1;
        final tileWidth = (w - 16 * (columns - 1)) / columns;
        final chartWidth = w > 900 ? (w - 16) / 2 : w;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final t in tiles)
                  SizedBox(
                    width: tileWidth,
                    child: _metricTile(t.$1, t.$2, t.$3, t.$4, t.$5),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: chartWidth,
                  child: _barChart(
                    'Patients by department',
                    byField('patients', 'department'),
                  ),
                ),
                SizedBox(
                  width: chartWidth,
                  child: _barChart(
                    'Appointments by status',
                    byField('appointments', 'status'),
                  ),
                ),
                SizedBox(
                  width: chartWidth,
                  child: _barChart(
                    'Invoices by status',
                    byField('billing', 'status'),
                  ),
                ),
                SizedBox(
                  width: chartWidth,
                  child: _barChart(
                    'Lab tests by status',
                    byField('laboratory', 'status'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Simple horizontal bar chart card.
  Widget _barChart(String title, Map<String, int> values) {
    const colors = [
      AppTheme.blue,
      Color(0xFF7C5CFC),
      AppTheme.teal,
      Color(0xFFE38B12),
      Color(0xFFE5484D),
      AppTheme.green,
    ];
    final entries = values.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final most = entries.isEmpty ? 1 : entries.first.value;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppTheme.navy,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            const Text('No data yet', style: TextStyle(color: AppTheme.muted)),
          for (var i = 0; i < entries.length && i < 6; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      entries[i].key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: entries[i].value / most,
                        minHeight: 10,
                        color: colors[i % colors.length],
                        backgroundColor: const Color(0xFFF0F3F7),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${entries[i].value}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _metricTile(
    String title,
    String value,
    String note,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppTheme.muted)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  note,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _profile() {
    return CurrentUserBuilder(builder: (context, me) => _profileCard(me));
  }

  Widget _profileCard(UserProfile me) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June', 'July',
      'August', 'September', 'October', 'November', 'December',
    ];
    final since = me.memberSince;
    final info = [
      (Icons.email_outlined, 'Email', me.email.isEmpty ? '-' : me.email),
      (Icons.phone_outlined, 'Phone', me.phone.isEmpty ? '-' : me.phone),
      (Icons.badge_outlined, 'Role', me.roleLabel),
      (
        Icons.event_outlined,
        'Member since',
        since == null ? '-' : '${months[since.month - 1]} ${since.year}',
      ),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 170,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/photo1.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        const ColoredBox(color: AppTheme.navy),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x330F2A47), Color(0xCC0F2A47)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 18,
                    runSpacing: 14,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: UserAvatar(profile: me, size: 96),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            me.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.navy,
                            ),
                          ),
                          Text(
                            me.isAdmin
                                ? 'Admin · can see all records'
                                : 'User',
                            style: const TextStyle(color: AppTheme.muted),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _changeMyPhoto(),
                        icon: const Icon(Icons.photo_camera_outlined, size: 18),
                        label: Text(
                          me.photo.isEmpty ? 'Add photo' : 'Change photo',
                        ),
                      ),
                      if (me.photo.isNotEmpty)
                        TextButton(
                          onPressed: () => _removeMyPhoto(),
                          child: const Text('Remove photo'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => _editName(me.name),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit name'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      for (final item in info)
                        Container(
                          width: 250,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.background,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(item.$1, color: AppTheme.blue, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.$2,
                                      style: const TextStyle(
                                        color: AppTheme.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      item.$3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.navy,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Lets the signed-in person pick their own profile picture.
  Future<void> _changeMyPhoto() async {
    final picked = await _pickPhoto();
    if (picked == null) return;
    try {
      await saveMyProfile({'photo': picked});
      _snack('Profile photo updated');
    } on FirebaseException catch (error) {
      _snack(error.message ?? 'Could not save the photo');
    }
  }

  Future<void> _removeMyPhoto() async {
    try {
      await saveMyProfile({'photo': ''});
      _snack('Profile photo removed');
    } on FirebaseException catch (error) {
      _snack(error.message ?? 'Could not remove the photo');
    }
  }

  Widget _settings() {
    const items = [
      (Icons.local_hospital_outlined, 'Hospital information', 'Name, address and contact details'),
      (Icons.notifications_active_outlined, 'Notification preferences', 'Choose which alerts you receive'),
      (Icons.lock_outline, 'Security and access', 'Password and user permissions'),
      (Icons.extension_outlined, 'Integrations', 'Connected services and devices'),
      (Icons.backup_outlined, 'System backup', 'Last backup: today, 02:00 AM'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _banner(
          title: 'Settings',
          subtitle: 'Manage how LUNA CARE works for your hospital',
        ),
        const SizedBox(height: 22),
        for (final item in items)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 6,
              ),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.$1, color: AppTheme.blue),
              ),
              title: Text(
                item.$2,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                item.$3,
                style: const TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openSetting(item.$2),
            ),
          ),
      ],
    );
  }

  // Notification preferences (kept while the app is open).
  static bool _notifyAppointments = true;
  static bool _notifyLab = true;
  static bool _notifyBilling = false;

  void _openSetting(String name) {
    switch (name) {
      case 'Hospital information':
        _infoDialog(name, const [
          ('Hospital', 'LUNA CARE General Hospital'),
          ('Address', '1200 Harbor Avenue, San Francisco, CA'),
          ('Phone', '(415) 555-0100'),
          ('Email', 'contact@lunacare.com'),
          ('Beds', '144 across 6 wards'),
        ]);
      case 'Notification preferences':
        _notificationSettings();
      case 'Security and access':
        _passwordReset();
      case 'Integrations':
        _infoDialog(name, const [
          ('Firebase Authentication', 'Connected'),
          ('Cloud Firestore', 'Connected'),
          ('Firebase project', 'luna-care-9aa2c'),
          ('Hosting', 'Vercel'),
        ]);
      case 'System backup':
        _infoDialog(name, const [
          ('Last backup', 'Today, 02:00 AM'),
          ('Data', 'Stored in Cloud Firestore'),
          ('Schedule', 'Every day at 02:00 AM'),
        ]);
    }
  }

  void _infoDialog(String title, List<(String, String)> rows) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 170,
                        child: Text(
                          row.$1,
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          row.$2,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _notificationSettings() {
    var appointments = _notifyAppointments;
    var lab = _notifyLab;
    var billing = _notifyBilling;
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, setDialogState) => AlertDialog(
          title: const Text('Notification preferences'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: const Text('Appointment updates'),
                  value: appointments,
                  onChanged: (v) => setDialogState(() => appointments = v),
                ),
                SwitchListTile(
                  title: const Text('Lab results ready'),
                  value: lab,
                  onChanged: (v) => setDialogState(() => lab = v),
                ),
                SwitchListTile(
                  title: const Text('Billing and payments'),
                  value: billing,
                  onChanged: (v) => setDialogState(() => billing = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                _notifyAppointments = appointments;
                _notifyLab = lab;
                _notifyBilling = billing;
                Navigator.pop(dialogContext);
                _snack('Notification preferences saved');
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  /// Sends a real Firebase password-reset email to the signed-in user.
  void _passwordReset() {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null || email.isEmpty) {
      _snack('No email address found for this account');
      return;
    }
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Security and access'),
        content: Text(
          'Send a password reset link to $email?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await FirebaseAuth.instance.sendPasswordResetEmail(
                  email: email,
                );
                _snack('Password reset email sent to $email');
              } on FirebaseAuthException catch (error) {
                _snack(error.message ?? 'Could not send the email');
              }
            },
            child: const Text('Send link'),
          ),
        ],
      ),
    );
  }

  /// Lets the signed-in user change the name shown on their profile.
  void _editName(String currentName) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit your name'),
        content: SizedBox(
          width: 380,
          child: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) {
                _snack('Name cannot be empty');
                return;
              }
              try {
                await user.updateDisplayName(name);
                await saveMyProfile({'fullName': name});
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                _snack('Name updated');
              } on FirebaseException catch (error) {
                _snack(error.message ?? 'Could not update your name');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
