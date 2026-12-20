import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';

String _text(Object? value) => value is String ? value.trim() : '';

/// The person who is signed in: name, email, phone and profile photo.
/// Comes from Firebase Authentication plus their own users/{uid} document.
class UserProfile {
  final String uid, name, email, phone, photo, role;
  final DateTime? memberSince;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.photo,
    this.role = 'user',
    this.memberSince,
  });

  /// Only accounts whose role is set to "admin" in Firebase are admins.
  bool get isAdmin => role.toLowerCase() == 'admin';

  /// Shown under the name: "Admin" or "User".
  String get roleLabel => isAdmin ? 'Admin' : 'User';

  String get firstName {
    final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
    return parts.isEmpty ? name : parts.first;
  }

  factory UserProfile.from(User? user, Map<String, dynamic>? data) {
    final docName = _text(data?['fullName']);
    final authName = _text(user?.displayName);
    final email = user?.email ?? _text(data?['email']);
    final name = docName.isNotEmpty
        ? docName
        : authName.isNotEmpty
        ? authName
        : email.contains('@')
        ? email.split('@').first
        : 'User';
    final registered = data?['registrationDate'];
    return UserProfile(
      uid: user?.uid ?? '',
      name: name,
      email: email,
      phone: _text(data?['phoneNumber']),
      photo: _text(data?['photo']),
      role: _text(data?['role']).isEmpty ? 'user' : _text(data?['role']),
      memberSince: registered is Timestamp
          ? registered.toDate()
          : user?.metadata.creationTime,
    );
  }
}

/// Rebuilds whenever the signed-in user's name or photo changes.
class CurrentUserBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, UserProfile profile) builder;
  const CurrentUserBuilder({super.key, required this.builder});

  @override
  State<CurrentUserBuilder> createState() => _CurrentUserBuilderState();
}

class _CurrentUserBuilderState extends State<CurrentUserBuilder> {
  late final Stream<User?> _authStream = FirebaseAuth.instance.userChanges();
  String? _uid;
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _docStream;

  Stream<DocumentSnapshot<Map<String, dynamic>>>? _profileStream(String? uid) {
    if (uid != _uid) {
      _uid = uid;
      _docStream = uid == null
          ? null
          : FirebaseFirestore.instance.collection('users').doc(uid).snapshots();
    }
    return _docStream;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _profileStream(user?.uid),
          builder: (context, docSnapshot) {
            final data = docSnapshot.hasError
                ? null
                : docSnapshot.data?.data();
            return widget.builder(context, UserProfile.from(user, data));
          },
        );
      },
    );
  }
}

/// Round profile picture: the user's own photo, or their initials.
class UserAvatar extends StatelessWidget {
  final UserProfile profile;
  final double size;
  const UserAvatar({super.key, required this.profile, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final initials = _initials();
    if (profile.photo.isNotEmpty) {
      try {
        final bytes = base64Decode(profile.photo);
        return ClipOval(
          child: Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (context, error, stack) => initials,
          ),
        );
      } catch (_) {
        // Not a valid picture: show initials instead.
      }
    }
    return initials;
  }

  Widget _initials() {
    final parts = profile.name
        .split(' ')
        .where((p) => p.isNotEmpty)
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
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.blue, AppTheme.teal],
        ),
      ),
      child: Text(
        letters,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

/// Saves changes to the signed-in user's own profile document.
/// Creates the document first if this account does not have one yet.
Future<void> saveMyProfile(Map<String, Object?> changes) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;
  final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
  final snapshot = await ref.get();
  if (!snapshot.exists) {
    // Only these fields are allowed when the document is created
    // (see firestore.rules).
    await ref.set({
      'fullName': user.displayName ?? '',
      'email': user.email ?? '',
      'phoneNumber': '',
      'registrationDate': FieldValue.serverTimestamp(),
      'role': 'user',
    });
  }
  await ref.update(changes);
}
