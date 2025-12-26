import 'dart:async';  // <-- Yeh important add karo
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/contact.dart';

class ContactProvider with ChangeNotifier {
  List<Contact> _contacts = [];
  bool _isLoading = true;

  List<Contact> get contacts => _contacts;
  bool get isLoading => _isLoading;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  ContactProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _startListening(user.uid);
      } else {
        _stopListening();
        _contacts = [];
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  void _startListening(String uid) {
    _stopListening();

    _isLoading = true;
    notifyListeners();

    _subscription = _firestore
        .collection('users')
        .doc(uid)
        .collection('contacts')
        .orderBy('name')
        .snapshots()
        .listen((snapshot) {
      _contacts = snapshot.docs.map((doc) => Contact.fromMap(doc.data(), doc.id)).toList();
      _sortContacts();
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      debugPrint('Error: $error');
      _isLoading = false;
      notifyListeners();
    });
  }

  void _stopListening() {
    _subscription?.cancel();
  }

  Future<void> addContact(Contact contact) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('contacts')
        .add(contact.toMap());
  }

  Future<void> updateContact(Contact contact) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || contact.id.isEmpty) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('contacts')
        .doc(contact.id)
        .update(contact.toMap());
  }

  Future<void> deleteContact(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('contacts')
        .doc(id)
        .delete();
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  void _sortContacts() {
    _contacts.sort((a, b) {
      if (a.isFavorite && !b.isFavorite) return -1;
      if (!a.isFavorite && b.isFavorite) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  }
}