import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileAvatarService {
  ProfileAvatarService._();

  static final SupabaseClient _client = Supabase.instance.client;
  static const String bucket = 'avatars';

  static String? _contentType(String ext) {
    switch (ext.toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  static String _normalizeExt(String? name) {
    if (name == null || !name.contains('.')) return '.jpg';
    final raw = name.split('.').last.toLowerCase();
    final e = '.$raw';
    if (raw == 'jpeg') return '.jpg';
    if (const ['jpg', 'png', 'webp'].contains(raw)) return e;
    return '.jpg';
  }

  /// Uploads bytes to `avatars/{uid}/profile.{ext}` and returns the public URL.
  static Future<String> uploadProfilePhoto(
    Uint8List bytes, {
    String? originalFileName,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('Not signed in');
    }
    final ext = _normalizeExt(originalFileName);
    final path = '${user.id}/profile$ext';
    await _client.storage.from(bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: _contentType(ext),
          ),
        );
    return _client.storage.from(bucket).getPublicUrl(path);
  }
}
