import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:diagnoskin/services/skin_classifier.dart';

/// Persists AI skin scan results on-device (per Supabase user id).
class LocalSkinScanStorage {
  LocalSkinScanStorage._();

  static const _prefsKeyPrefix = 'local_skin_scans_v1_';

  static String? get _userId => Supabase.instance.client.auth.currentUser?.id;

  static String _prefsKey(String uid) => '$_prefsKeyPrefix$uid';

  /// Copies the image into app documents and appends a JSON record.
  static Future<StoredSkinScan?> saveScan({
    required String tempImagePath,
    required SkinResult result,
  }) async {
    final uid = _userId;
    if (uid == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final scansDir = Directory('${dir.path}/skin_scans');
    if (!await scansDir.exists()) {
      await scansDir.create(recursive: true);
    }

    final id = Uuid().v4();
    final ext = _extension(tempImagePath);
    final destPath = '${scansDir.path}/$id$ext';
    await File(tempImagePath).copy(destPath);

    final record = StoredSkinScan(
      id: id,
      createdAt: DateTime.now().toUtc(),
      imagePath: destPath,
      result: result,
    );

    final prefs = await SharedPreferences.getInstance();
    final key = _prefsKey(uid);
    final existing = prefs.getString(key);
    final list = <Map<String, dynamic>>[];
    if (existing != null && existing.isNotEmpty) {
      try {
        final decoded = jsonDecode(existing);
        if (decoded is List) {
          for (final e in decoded) {
            if (e is Map<String, dynamic>) list.add(e);
            if (e is Map) list.add(Map<String, dynamic>.from(e));
          }
        }
      } catch (_) {}
    }
    list.insert(0, record.toJson());

    await prefs.setString(key, jsonEncode(list));
    return record;
  }

  static String _extension(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return '.png';
    if (lower.endsWith('.jpeg')) return '.jpeg';
    return '.jpg';
  }

  static Future<List<StoredSkinScan>> listScansForCurrentUser() async {
    final uid = _userId;
    if (uid == null) return [];

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey(uid));
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final byId = <String, StoredSkinScan>{};
      for (final e in decoded) {
        final map = e is Map<String, dynamic>
            ? e
            : e is Map
                ? Map<String, dynamic>.from(e)
                : null;
        if (map == null) continue;
        final scan = StoredSkinScan.fromJson(map);
        final id = scan.id;
        if (id.isEmpty) continue;
        // Keep latest entry if legacy data had duplicate ids.
        byId[id] = scan;
      }
      final out = byId.values.toList();
      out.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return out;
    } catch (_) {
      return [];
    }
  }

  static Future<int> scanCountForCurrentUser() async {
    final uid = _userId;
    if (uid == null) return 0;
    return scanCountFor(uid);
  }

  static Future<int> scanCountFor(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey(uid));
    if (raw == null || raw.isEmpty) return 0;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.length;
    } catch (_) {}
    return 0;
  }

  /// Removes one scan by [id], deletes its image file, and rewrites prefs.
  static Future<bool> deleteScanById(String scanId) async {
    final uid = _userId;
    if (uid == null || scanId.trim().isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    final key = _prefsKey(uid);
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return false;

    List<Map<String, dynamic>> list;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return false;
      list = <Map<String, dynamic>>[];
      for (final e in decoded) {
        if (e is Map<String, dynamic>) {
          list.add(e);
        } else if (e is Map) {
          list.add(Map<String, dynamic>.from(e));
        }
      }
    } catch (_) {
      return false;
    }

    final pathsToDelete = <String>[];
    final countBefore = list.length;
    list.removeWhere((row) {
      final id = row['id']?.toString() ?? '';
      if (id != scanId) return false;
      final p = row['image_path']?.toString();
      if (p != null && p.trim().isNotEmpty) pathsToDelete.add(p.trim());
      return true;
    });
    if (list.length == countBefore) return false;

    await prefs.setString(key, jsonEncode(list));

    for (final p in pathsToDelete) {
      try {
        final f = File(p);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }

    return true;
  }

  /// Average of L1 and L2 confidence from the most recent stored scan (0–100).
  static Future<double?> latestCombinedConfidenceForCurrentUser() async {
    final uid = _userId;
    if (uid == null) return null;
    final scans = await listScansForCurrentUser();
    if (scans.isEmpty) return null;
    final r = scans.first.result;
    return (r.l1Confidence + r.l2Confidence) / 2;
  }
}

class StoredSkinScan {
  final String id;
  final DateTime createdAt;
  final String imagePath;
  final SkinResult result;

  StoredSkinScan({
    required this.id,
    required this.createdAt,
    required this.imagePath,
    required this.result,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'created_at': createdAt.toIso8601String(),
        'image_path': imagePath,
        'result': result.toJson(),
      };

  factory StoredSkinScan.fromJson(Map<String, dynamic> json) {
    final rawResult = json['result'];
    SkinResult result;
    if (rawResult is Map<String, dynamic>) {
      result = SkinResult.fromJson(rawResult);
    } else if (rawResult is Map) {
      result = SkinResult.fromJson(Map<String, dynamic>.from(rawResult));
    } else {
      result = SkinResult(
        l1Label: '',
        l1Confidence: 0,
        l2Bucket: '',
        l2Label: 'Unknown',
        l2Confidence: 0,
        remedies: const [],
      );
    }
    return StoredSkinScan(
      id: json['id']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      imagePath: json['image_path']?.toString() ?? '',
      result: result,
    );
  }
}
