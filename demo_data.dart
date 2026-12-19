class DemoPerson {
  final String name, role, status, image;
  DemoPerson(this.name, this.role, this.status, this.image);
}

class DemoData {
  static final patients = <Map<String, String>>[
    {
      'name': 'Olivia Martin',
      'id': 'PT-1001',
      'age': '28',
      'department': 'Cardiology',
      'status': 'Admitted',
      'phone': '(415) 555-0101',
      'image': 'assets/images/photo5.jpg',
    },
    {
      'name': 'Noah Williams',
      'id': 'PT-1002',
      'age': '45',
      'department': 'Neurology',
      'status': 'Outpatient',
      'phone': '(415) 555-0102',
      'image': 'assets/images/photo6.jpg',
    },
    {
      'name': 'Emma Thompson',
      'id': 'PT-1003',
      'age': '34',
      'department': 'Orthopedics',
      'status': 'Admitted',
      'phone': '(415) 555-0103',
      'image': 'assets/images/photo3.jpg',
    },
    {
      'name': 'Liam Anderson',
      'id': 'PT-1004',
      'age': '61',
      'department': 'Oncology',
      'status': 'Observation',
      'phone': '(415) 555-0104',
      'image': 'assets/images/photo4.jpg',
    },
    {
      'name': 'Sophia Davis',
      'id': 'PT-1005',
      'age': '23',
      'department': 'Pediatrics',
      'status': 'Outpatient',
      'phone': '(415) 555-0105',
      'image': 'assets/images/photo5.jpg',
    },
    {
      'name': 'James Wilson',
      'id': 'PT-1006',
      'age': '52',
      'department': 'Cardiology',
      'status': 'Admitted',
      'phone': '(415) 555-0106',
      'image': 'assets/images/photo6.jpg',
    },
    {
      'name': 'Ava Martinez',
      'id': 'PT-1007',
      'age': '39',
      'department': 'Dermatology',
      'status': 'Outpatient',
      'phone': '(415) 555-0107',
      'image': 'assets/images/photo3.jpg',
    },
    {
      'name': 'Benjamin Taylor',
      'id': 'PT-1008',
      'age': '67',
      'department': 'Neurology',
      'status': 'Admitted',
      'phone': '(415) 555-0108',
      'image': 'assets/images/photo4.jpg',
    },
    {
      'name': 'Mia Brown',
      'id': 'PT-1009',
      'age': '31',
      'department': 'Gynecology',
      'status': 'Outpatient',
      'phone': '(415) 555-0109',
      'image': 'assets/images/photo5.jpg',
    },
    {
      'name': 'Lucas Garcia',
      'id': 'PT-1010',
      'age': '42',
      'department': 'Orthopedics',
      'status': 'Observation',
      'phone': '(415) 555-0110',
      'image': 'assets/images/photo6.jpg',
    },
    {
      'name': 'Isabella Moore',
      'id': 'PT-1011',
      'age': '19',
      'department': 'Pediatrics',
      'status': 'Outpatient',
      'phone': '(415) 555-0111',
      'image': 'assets/images/photo3.jpg',
    },
    {
      'name': 'Ethan Clark',
      'id': 'PT-1012',
      'age': '56',
      'department': 'Cardiology',
      'status': 'Admitted',
      'phone': '(415) 555-0112',
      'image': 'assets/images/photo4.jpg',
    },
  ];

  static final doctors = <DemoPerson>[
    DemoPerson(
      'Dr. Sarah Mitchell',
      'Cardiology',
      'Available',
      'assets/images/photo3.jpg',
    ),
    DemoPerson(
      'Dr. James Carter',
      'Neurology',
      'In Surgery',
      'assets/images/photo4.jpg',
    ),
    DemoPerson(
      'Dr. Emily Chen',
      'Pediatrics',
      'Available',
      'assets/images/photo5.jpg',
    ),
    DemoPerson(
      'Dr. Michael Reed',
      'Orthopedics',
      'On Leave',
      'assets/images/photo6.jpg',
    ),
    DemoPerson(
      'Dr. Priya Shah',
      'Oncology',
      'Available',
      'assets/images/photo3.jpg',
    ),
    DemoPerson(
      'Dr. David Kim',
      'Dermatology',
      'Available',
      'assets/images/photo4.jpg',
    ),
    DemoPerson(
      'Dr. Laura Wilson',
      'Gynecology',
      'In Clinic',
      'assets/images/photo5.jpg',
    ),
    DemoPerson(
      'Dr. Robert Lewis',
      'General Surgery',
      'Available',
      'assets/images/photo6.jpg',
    ),
  ];

  static final staff = <DemoPerson>[
    DemoPerson(
      'Angela White',
      'Head Nurse',
      'On Duty',
      'assets/images/photo5.jpg',
    ),
    DemoPerson(
      'Mark Evans',
      'Senior Nurse',
      'On Duty',
      'assets/images/photo6.jpg',
    ),
    DemoPerson(
      'Grace Hall',
      'Lab Technician',
      'On Duty',
      'assets/images/photo3.jpg',
    ),
    DemoPerson(
      'Daniel Scott',
      'Pharmacist',
      'On Duty',
      'assets/images/photo4.jpg',
    ),
    DemoPerson(
      'Helen Adams',
      'Receptionist',
      'On Duty',
      'assets/images/photo5.jpg',
    ),
    DemoPerson(
      'Victor Green',
      'Ward Assistant',
      'On Break',
      'assets/images/photo6.jpg',
    ),
    DemoPerson(
      'Rachel King',
      'Radiographer',
      'On Duty',
      'assets/images/photo3.jpg',
    ),
    DemoPerson(
      'Peter Walker',
      'Billing Officer',
      'On Duty',
      'assets/images/photo4.jpg',
    ),
  ];

  static const appointments = <Map<String, String>>[
    {
      'patient': 'Olivia Martin',
      'doctor': 'Dr. Sarah Mitchell',
      'time': '09:00 AM',
      'type': 'Consultation',
      'status': 'Confirmed',
    },
    {
      'patient': 'Noah Williams',
      'doctor': 'Dr. James Carter',
      'time': '10:30 AM',
      'type': 'Follow-up',
      'status': 'Confirmed',
    },
    {
      'patient': 'Emma Thompson',
      'doctor': 'Dr. Michael Reed',
      'time': '11:15 AM',
      'type': 'X-Ray Review',
      'status': 'Pending',
    },
    {
      'patient': 'Sophia Davis',
      'doctor': 'Dr. Emily Chen',
      'time': '01:00 PM',
      'type': 'Check-up',
      'status': 'Confirmed',
    },
    {
      'patient': 'Benjamin Taylor',
      'doctor': 'Dr. James Carter',
      'time': '02:30 PM',
      'type': 'Consultation',
      'status': 'Cancelled',
    },
  ];

  static const medicalRecords = <Map<String, String>>[
    {
      'patient': 'Olivia Martin',
      'diagnosis': 'Atrial fibrillation',
      'date': 'Dec 18, 2026',
      'doctor': 'Dr. Sarah Mitchell',
      'status': 'Active',
    },
    {
      'patient': 'Emma Thompson',
      'diagnosis': 'Fractured radius',
      'date': 'Dec 17, 2026',
      'doctor': 'Dr. Michael Reed',
      'status': 'Recovering',
    },
    {
      'patient': 'Liam Anderson',
      'diagnosis': 'Stage II lymphoma',
      'date': 'Dec 16, 2026',
      'doctor': 'Dr. Priya Shah',
      'status': 'In Treatment',
    },
    {
      'patient': 'Noah Williams',
      'diagnosis': 'Migraine disorder',
      'date': 'Dec 14, 2026',
      'doctor': 'Dr. James Carter',
      'status': 'Stable',
    },
  ];

  static const labTests = <Map<String, String>>[
    {
      'test': 'Complete Blood Count',
      'patient': 'Olivia Martin',
      'priority': 'Routine',
      'status': 'Completed',
      'date': 'Dec 19',
    },
    {
      'test': 'MRI Brain',
      'patient': 'Noah Williams',
      'priority': 'Urgent',
      'status': 'In Progress',
      'date': 'Dec 19',
    },
    {
      'test': 'X-Ray Chest',
      'patient': 'James Wilson',
      'priority': 'Routine',
      'status': 'Completed',
      'date': 'Dec 18',
    },
    {
      'test': 'HbA1c',
      'patient': 'Ava Martinez',
      'priority': 'Routine',
      'status': 'Pending',
      'date': 'Dec 19',
    },
  ];

  static const invoices = <Map<String, String>>[
    {
      'invoice': 'INV-2048',
      'patient': 'Olivia Martin',
      'amount': '\$1,240',
      'status': 'Paid',
      'date': 'Dec 18',
    },
    {
      'invoice': 'INV-2049',
      'patient': 'Emma Thompson',
      'amount': '\$860',
      'status': 'Pending',
      'date': 'Dec 18',
    },
    {
      'invoice': 'INV-2050',
      'patient': 'James Wilson',
      'amount': '\$3,420',
      'status': 'Paid',
      'date': 'Dec 17',
    },
    {
      'invoice': 'INV-2051',
      'patient': 'Mia Brown',
      'amount': '\$575',
      'status': 'Overdue',
      'date': 'Dec 15',
    },
  ];
}
