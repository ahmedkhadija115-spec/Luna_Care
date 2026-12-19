// Sample records shown on each page so the app is never empty.
//
// The first time a signed-in user opens a page, these records are saved into
// that Firestore collection (see ModulePages). After that they are ordinary
// records: they can be viewed, edited and deleted like any other record, and
// they are not added again (a "_seeded" marker document is kept per collection).
//
// Field names match ModulePages.moduleFields exactly.
// 'photo' may be an asset path, a web address, or base64 text from an upload.

const _w = 'https://randomuser.me/api/portraits/women/';
const _m = 'https://randomuser.me/api/portraits/men/';

const sampleRecords = <String, List<Map<String, String>>>{
  'patients': [
    {'name': 'Olivia Martin', 'patientId': 'PT-1001', 'age': '28', 'department': 'Cardiology', 'status': 'Admitted', 'photo': '${_w}44.jpg'},
    {'name': 'Noah Williams', 'patientId': 'PT-1002', 'age': '45', 'department': 'Neurology', 'status': 'Outpatient', 'photo': '${_m}32.jpg'},
    {'name': 'Emma Thompson', 'patientId': 'PT-1003', 'age': '34', 'department': 'Orthopedics', 'status': 'Admitted', 'photo': '${_w}65.jpg'},
    {'name': 'Liam Anderson', 'patientId': 'PT-1004', 'age': '61', 'department': 'Oncology', 'status': 'Observation', 'photo': '${_m}75.jpg'},
    {'name': 'Sophia Davis', 'patientId': 'PT-1005', 'age': '23', 'department': 'Pediatrics', 'status': 'Outpatient', 'photo': '${_w}21.jpg'},
    {'name': 'James Wilson', 'patientId': 'PT-1006', 'age': '52', 'department': 'Cardiology', 'status': 'Admitted', 'photo': '${_m}46.jpg'},
    {'name': 'Ava Martinez', 'patientId': 'PT-1007', 'age': '39', 'department': 'Dermatology', 'status': 'Outpatient', 'photo': '${_w}68.jpg'},
    {'name': 'Benjamin Taylor', 'patientId': 'PT-1008', 'age': '67', 'department': 'Neurology', 'status': 'Admitted', 'photo': '${_m}85.jpg'},
    {'name': 'Mia Brown', 'patientId': 'PT-1009', 'age': '31', 'department': 'Gynecology', 'status': 'Outpatient', 'photo': '${_w}12.jpg'},
    {'name': 'Lucas Garcia', 'patientId': 'PT-1010', 'age': '42', 'department': 'Orthopedics', 'status': 'Observation', 'photo': '${_m}22.jpg'},
  ],
  'doctors': [
    {'name': 'Dr. Sarah Mitchell', 'specialty': 'Cardiology', 'phone': '(415) 555-0201', 'status': 'Available', 'photo': 'assets/images/photo3.jpg'},
    {'name': 'Dr. James Carter', 'specialty': 'Neurology', 'phone': '(415) 555-0202', 'status': 'In Surgery', 'photo': 'assets/images/photo4.jpg'},
    {'name': 'Dr. Ethan Brooks', 'specialty': 'Orthopedics', 'phone': '(415) 555-0203', 'status': 'Available', 'photo': 'assets/images/photo6.jpg'},
    {'name': 'Dr. Emily Chen', 'specialty': 'Pediatrics', 'phone': '(415) 555-0204', 'status': 'Available', 'photo': '${_w}57.jpg'},
    {'name': 'Dr. Priya Shah', 'specialty': 'Oncology', 'phone': '(415) 555-0205', 'status': 'In Clinic', 'photo': '${_w}79.jpg'},
    {'name': 'Dr. David Kim', 'specialty': 'Dermatology', 'phone': '(415) 555-0206', 'status': 'Available', 'photo': '${_m}52.jpg'},
    {'name': 'Dr. Laura Wilson', 'specialty': 'Gynecology', 'phone': '(415) 555-0207', 'status': 'In Clinic', 'photo': '${_w}33.jpg'},
    {'name': 'Dr. Robert Lewis', 'specialty': 'General Surgery', 'phone': '(415) 555-0208', 'status': 'On Leave', 'photo': '${_m}64.jpg'},
  ],
  'staff': [
    {'name': 'Angela White', 'role': 'Head Nurse', 'phone': '(415) 555-0301', 'status': 'On Duty', 'photo': '${_w}26.jpg'},
    {'name': 'Mark Evans', 'role': 'Senior Nurse', 'phone': '(415) 555-0302', 'status': 'On Duty', 'photo': '${_m}41.jpg'},
    {'name': 'Grace Hall', 'role': 'Lab Technician', 'phone': '(415) 555-0303', 'status': 'On Duty', 'photo': '${_w}50.jpg'},
    {'name': 'Daniel Scott', 'role': 'Pharmacist', 'phone': '(415) 555-0304', 'status': 'On Duty', 'photo': '${_m}36.jpg'},
    {'name': 'Helen Adams', 'role': 'Receptionist', 'phone': '(415) 555-0305', 'status': 'On Duty', 'photo': '${_w}72.jpg'},
    {'name': 'Victor Green', 'role': 'Ward Assistant', 'phone': '(415) 555-0306', 'status': 'On Break', 'photo': '${_m}11.jpg'},
    {'name': 'Rachel King', 'role': 'Radiographer', 'phone': '(415) 555-0307', 'status': 'On Duty', 'photo': '${_w}8.jpg'},
    {'name': 'Peter Walker', 'role': 'Billing Officer', 'phone': '(415) 555-0308', 'status': 'Off Duty', 'photo': '${_m}60.jpg'},
  ],
  'appointments': [
    {'patient': 'Olivia Martin', 'doctor': 'Dr. Sarah Mitchell', 'time': 'Dec 21, 09:00 AM', 'type': 'Consultation', 'status': 'Confirmed'},
    {'patient': 'Noah Williams', 'doctor': 'Dr. James Carter', 'time': 'Dec 21, 10:30 AM', 'type': 'Follow-up', 'status': 'Confirmed'},
    {'patient': 'Emma Thompson', 'doctor': 'Dr. Ethan Brooks', 'time': 'Dec 21, 11:15 AM', 'type': 'X-Ray Review', 'status': 'Pending'},
    {'patient': 'Sophia Davis', 'doctor': 'Dr. Emily Chen', 'time': 'Dec 21, 01:00 PM', 'type': 'Check-up', 'status': 'Confirmed'},
    {'patient': 'Liam Anderson', 'doctor': 'Dr. Priya Shah', 'time': 'Dec 22, 09:30 AM', 'type': 'Chemotherapy', 'status': 'Confirmed'},
    {'patient': 'Ava Martinez', 'doctor': 'Dr. David Kim', 'time': 'Dec 22, 11:00 AM', 'type': 'Skin Check', 'status': 'Pending'},
    {'patient': 'Benjamin Taylor', 'doctor': 'Dr. James Carter', 'time': 'Dec 22, 02:30 PM', 'type': 'Consultation', 'status': 'Cancelled'},
    {'patient': 'Mia Brown', 'doctor': 'Dr. Laura Wilson', 'time': 'Dec 23, 10:00 AM', 'type': 'Prenatal Visit', 'status': 'Confirmed'},
  ],
  'departments': [
    {'name': 'Cardiology', 'head': 'Dr. Sarah Mitchell', 'doctors': '9', 'beds': '32'},
    {'name': 'Neurology', 'head': 'Dr. James Carter', 'doctors': '7', 'beds': '24'},
    {'name': 'Orthopedics', 'head': 'Dr. Ethan Brooks', 'doctors': '6', 'beds': '28'},
    {'name': 'Pediatrics', 'head': 'Dr. Emily Chen', 'doctors': '8', 'beds': '30'},
    {'name': 'Oncology', 'head': 'Dr. Priya Shah', 'doctors': '5', 'beds': '20'},
    {'name': 'General Surgery', 'head': 'Dr. Robert Lewis', 'doctors': '10', 'beds': '36'},
  ],
  'medicalRecords': [
    {'patient': 'Olivia Martin', 'diagnosis': 'Atrial fibrillation', 'date': 'Dec 18, 2026', 'doctor': 'Dr. Sarah Mitchell', 'status': 'Active'},
    {'patient': 'Emma Thompson', 'diagnosis': 'Fractured radius', 'date': 'Dec 17, 2026', 'doctor': 'Dr. Ethan Brooks', 'status': 'Recovering'},
    {'patient': 'Liam Anderson', 'diagnosis': 'Stage II lymphoma', 'date': 'Dec 16, 2026', 'doctor': 'Dr. Priya Shah', 'status': 'In Treatment'},
    {'patient': 'Noah Williams', 'diagnosis': 'Migraine disorder', 'date': 'Dec 14, 2026', 'doctor': 'Dr. James Carter', 'status': 'Stable'},
    {'patient': 'Sophia Davis', 'diagnosis': 'Seasonal asthma', 'date': 'Dec 12, 2026', 'doctor': 'Dr. Emily Chen', 'status': 'Stable'},
    {'patient': 'Ava Martinez', 'diagnosis': 'Contact dermatitis', 'date': 'Dec 10, 2026', 'doctor': 'Dr. David Kim', 'status': 'Resolved'},
  ],
  'laboratory': [
    {'test': 'Complete Blood Count', 'patient': 'Olivia Martin', 'priority': 'Routine', 'status': 'Completed', 'date': 'Dec 19, 2026'},
    {'test': 'MRI Brain', 'patient': 'Noah Williams', 'priority': 'Urgent', 'status': 'In Progress', 'date': 'Dec 19, 2026'},
    {'test': 'Chest X-Ray', 'patient': 'James Wilson', 'priority': 'Routine', 'status': 'Completed', 'date': 'Dec 18, 2026'},
    {'test': 'HbA1c', 'patient': 'Ava Martinez', 'priority': 'Routine', 'status': 'Pending', 'date': 'Dec 19, 2026'},
    {'test': 'CT Abdomen', 'patient': 'Liam Anderson', 'priority': 'Urgent', 'status': 'Pending', 'date': 'Dec 20, 2026'},
    {'test': 'Lipid Panel', 'patient': 'Benjamin Taylor', 'priority': 'Routine', 'status': 'Completed', 'date': 'Dec 17, 2026'},
  ],
  'pharmacy': [
    {'medication': 'Amoxicillin', 'strength': '500 mg', 'stock': '1,240', 'status': 'In Stock'},
    {'medication': 'Paracetamol', 'strength': '500 mg', 'stock': '3,860', 'status': 'In Stock'},
    {'medication': 'Atorvastatin', 'strength': '20 mg', 'stock': '420', 'status': 'In Stock'},
    {'medication': 'Metformin', 'strength': '850 mg', 'stock': '95', 'status': 'Low Stock'},
    {'medication': 'Salbutamol Inhaler', 'strength': '100 mcg', 'stock': '60', 'status': 'Low Stock'},
    {'medication': 'Insulin Glargine', 'strength': '100 U/mL', 'stock': '0', 'status': 'Out of Stock'},
    {'medication': 'Omeprazole', 'strength': '20 mg', 'stock': '780', 'status': 'In Stock'},
    {'medication': 'Ibuprofen', 'strength': '400 mg', 'stock': '2,150', 'status': 'In Stock'},
  ],
  'billing': [
    {'invoice': 'INV-2048', 'patient': 'Olivia Martin', 'amount': '\$1,240', 'status': 'Paid', 'date': 'Dec 18, 2026'},
    {'invoice': 'INV-2049', 'patient': 'Emma Thompson', 'amount': '\$860', 'status': 'Pending', 'date': 'Dec 18, 2026'},
    {'invoice': 'INV-2050', 'patient': 'James Wilson', 'amount': '\$3,420', 'status': 'Paid', 'date': 'Dec 17, 2026'},
    {'invoice': 'INV-2051', 'patient': 'Mia Brown', 'amount': '\$575', 'status': 'Overdue', 'date': 'Dec 15, 2026'},
    {'invoice': 'INV-2052', 'patient': 'Liam Anderson', 'amount': '\$5,980', 'status': 'Pending', 'date': 'Dec 16, 2026'},
    {'invoice': 'INV-2053', 'patient': 'Sophia Davis', 'amount': '\$240', 'status': 'Paid', 'date': 'Dec 14, 2026'},
  ],
  'beds': [
    {'ward': 'Ward A - Cardiology', 'capacity': '32', 'occupied': '27', 'status': 'Available'},
    {'ward': 'Ward B - Neurology', 'capacity': '24', 'occupied': '24', 'status': 'Full'},
    {'ward': 'Ward C - Orthopedics', 'capacity': '28', 'occupied': '19', 'status': 'Available'},
    {'ward': 'Ward D - Pediatrics', 'capacity': '30', 'occupied': '26', 'status': 'Nearly Full'},
    {'ward': 'ICU', 'capacity': '12', 'occupied': '10', 'status': 'Nearly Full'},
    {'ward': 'Maternity', 'capacity': '18', 'occupied': '9', 'status': 'Available'},
  ],
  'notifications': [
    {'title': 'ICU occupancy above 80%', 'category': 'Beds', 'time': 'Today, 08:10 AM', 'status': 'New'},
    {'title': 'MRI Brain result ready for Noah Williams', 'category': 'Laboratory', 'time': 'Today, 07:45 AM', 'status': 'New'},
    {'title': 'Insulin Glargine is out of stock', 'category': 'Pharmacy', 'time': 'Yesterday, 05:20 PM', 'status': 'Urgent'},
    {'title': 'Invoice INV-2051 is overdue', 'category': 'Billing', 'time': 'Yesterday, 11:00 AM', 'status': 'Read'},
    {'title': 'Dr. Robert Lewis on leave until Jan 5', 'category': 'Staff', 'time': 'Dec 17, 09:00 AM', 'status': 'Read'},
    {'title': 'System backup completed', 'category': 'System', 'time': 'Dec 17, 02:00 AM', 'status': 'Read'},
  ],
};
