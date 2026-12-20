# LUNA CARE — Hospital Management System

LUNA CARE is a web application for running the day-to-day work of a hospital:
patients, doctors and staff, appointments, clinical records, laboratory,
pharmacy, wards and billing. It is built with **Flutter Web**, stores its data in
**Firebase** (Authentication + Cloud Firestore) and is hosted on **Vercel**.

## Features

**Accounts and privacy**
- Sign up and sign in with email and password (Firebase Authentication), with "Remember me".
- Each person has their own profile with their name, phone and profile photo.
- **Every user sees only the records they created.** This is enforced by the Firestore security rules on the server, not only by the app.
- **Admin role:** an admin account can see and manage the records of all users.

**Dashboard**
- Personal greeting ("Good morning, …") and a moving slideshow of hospital photos.
- Live numbers from the user's own data: patients (admitted), doctors (available), appointments (pending) and free beds (% occupied).
- Upcoming appointments, patients by department, recent activity, and a revenue chart for the week, month or year.

**Records (add, view, edit, delete)**
- Patients, Doctors, Staff (picture cards with profile photos).
- Appointments, Medical Records, Laboratory, Pharmacy, Departments, Beds, Billing and Notifications.
- Professional forms: patient and doctor dropdowns linked to existing records, dropdowns for status/type/priority, calendar and clock pickers, and checks for numbers and phone numbers.
- Automatic IDs for new patients (PT-…) and invoices (INV-…).
- **Patient history:** clicking a patient shows all their appointments, medical records, lab tests and invoices. Doctors show their appointments and records.
- **Printable invoices:** "Print invoice" opens a formatted invoice that can be printed or saved as PDF.

**Tools**
- **Search everything** from the top bar, across all pages at once.
- **Notification bell** with the number of new and urgent notifications; opening one marks it as read.
- **Reports & Analytics** calculated from live data: patients, appointments, bed occupancy, revenue collected, outstanding payments and lab tests, with bar charts.
- Settings: hospital information, notification preferences, password reset email, integrations and backup information.
- Sample records are added for every new user, so the app is never empty.

## Technologies

| Part | Technology |
|---|---|
| App | Flutter 3.47 (Dart 3.13), Material 3, compiled for the web |
| Login | Firebase Authentication |
| Database | Cloud Firestore with security rules |
| Hosting | Vercel (static site, built by `vercel-build.sh`) |

## Project structure

```
lib/
  main.dart                     App start, Firebase setup, login check
  firebase_options.dart         Firebase project settings (luna-care-9aa2c)
  core/
    app_theme.dart              Colours and theme
    current_user.dart           Signed-in user's name, role and photo
    printing.dart               Printable invoice
  data/
    firestore_repository.dart   Reading and writing Firestore records
    sample_records.dart         Sample records for new users
    demo_data.dart              Example data
  screens/
    auth_screen.dart            Sign in / sign up
    app_shell.dart              Sidebar, top bar, search, notifications bell
    dashboard_page.dart         Dashboard
    module_pages.dart           All record pages, reports, profile, settings
web/                            Web page, icons
assets/images/                  Photos
firestore.rules                 Database security rules
vercel.json, vercel-build.sh    Vercel build settings
```

## How privacy and roles work

Every record is saved with `createdBy` = the user's id. The app asks Firestore
only for the user's own records, and the security rules in `firestore.rules`
refuse any request for someone else's records. An admin (users/{uid} has
`role: "admin"`) is allowed to read and manage all records. Users can never
change their own role.

**To make an account an admin:** Firebase Console → Firestore Database →
`users` → the account's document → set the `role` field to `admin`.

## Deployment

1. Vercel settings: Framework Preset **Other**, Root Directory `./`.
   The build command (`bash vercel-build.sh`) and output folder (`build/web`)
   come from `vercel.json`.
2. `vercel-build.sh` installs Flutter 3.47.9, builds the web app and checks the output.
3. Firebase Console → Authentication → Settings → **Authorized domains**:
   add the Vercel address.
4. Firebase Console → Firestore Database → **Rules**: paste `firestore.rules` and publish.
