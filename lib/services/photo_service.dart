import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Envoie la photo sur Firebase Storage et renvoie son adresse.
Future<String> uploadPhoto(File file) async {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  final name = "$uid${DateTime.now().microsecondsSinceEpoch}.jpg";
  final ref = FirebaseStorage.instance.ref("animals/$name");
  await ref.putFile(file);
  return ref.getDownloadURL();
}
