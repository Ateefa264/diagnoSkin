import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Uploads complaint screenshots to Storage; store the returned URL in [complaints.attachment_path].
///
/// Create the bucket and policies with `docs/SUPABASE_COMPLAINT_ATTACHMENTS_STORAGE.sql`.
class ComplaintAttachmentService {
  ComplaintAttachmentService._();

  static final SupabaseClient _client = Supabase.instance.client;
  static const String bucket = 'complaint-attachments';

  static String? _contentType(String ext) {
    switch (ext.toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.webp':
        return 'image/webp';
      case '.heic':
      case '.heif':
        return 'image/heic';
      default:
        return 'application/octet-stream';
    }
  }

  static String _extensionFromName(String? name) {
    if (name == null || !name.contains('.')) return '.jpg';
    final raw = name.split('.').last.toLowerCase();
    if (raw.length > 8) return '.jpg';
    return '.$raw';
  }

  static String _basenameWithoutExt(String? name) {
    if (name == null || name.isEmpty) return 'attachment';
    var base = name.split(RegExp(r'[/\\]')).last;
    base = base.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final dot = base.lastIndexOf('.');
    if (dot > 0) base = base.substring(0, dot);
    if (base.isEmpty) return 'attachment';
    return base.length > 80 ? base.substring(0, 80) : base;
  }

  /// Returns the **public URL** of the uploaded object (suitable for [attachment_path]).
  static Future<String> upload(
    Uint8List bytes, {
    String? originalFileName,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('Not signed in');
    }
    final ext = _extensionFromName(originalFileName);
    final base = _basenameWithoutExt(originalFileName);
    final path =
        '${user.id}/${DateTime.now().millisecondsSinceEpoch}_$base$ext';
    await _client.storage.from(bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: false,
            contentType: _contentType(ext),
          ),
        );
    return _client.storage.from(bucket).getPublicUrl(path);
  }
}
