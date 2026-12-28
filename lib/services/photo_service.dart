import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

const photoBucket = "animals";

/// Envoie la photo dans le dossier de l'utilisateur et renvoie son chemin.
Future<String> uploadPhoto(File file) async {
  final client = Supabase.instance.client;
  final source = file.path.toLowerCase();
  final (extension, type) = source.endsWith(".png")
      ? ("png", "image/png")
      : source.endsWith(".webp")
      ? ("webp", "image/webp")
      : ("jpg", "image/jpeg");
  final path =
      "${client.auth.currentUser!.id}/"
      "${DateTime.now().microsecondsSinceEpoch}.$extension";
  await client.storage
      .from(photoBucket)
      .upload(path, file, fileOptions: FileOptions(contentType: type));
  return path;
}
