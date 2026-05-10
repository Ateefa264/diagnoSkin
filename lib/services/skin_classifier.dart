import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SkinResult {
  final String l1Label;
  final double l1Confidence;
  final String l2Bucket;
  final String l2Label;
  final double l2Confidence;

  SkinResult({
    required this.l1Label,
    required this.l1Confidence,
    required this.l2Bucket,
    required this.l2Label,
    required this.l2Confidence,
  });

  /// Parses either the HuggingFace / FastAPI shape (nested `l1_prediction` /
  /// `l2_prediction`) or the legacy flat keys used by older backends.
  factory SkinResult.fromJson(Map<String, dynamic> json) {
    final l1Pred = json['l1_prediction'];
    final l2Pred = json['l2_prediction'];
    if (l1Pred is Map<String, dynamic> && l2Pred is Map<String, dynamic>) {
      return SkinResult(
        l1Label: _stringField(l1Pred['label']),
        l1Confidence: _numField(l1Pred['confidence']),
        l2Bucket: _stringField(l2Pred['bucket']),
        l2Label: _stringField(l2Pred['label']),
        l2Confidence: _numField(l2Pred['confidence']),
      );
    }
    return SkinResult(
      l1Label: _stringField(json['l1_label']),
      l1Confidence: _numField(json['l1_confidence']),
      l2Bucket: _stringField(json['l2_bucket']),
      l2Label: _stringField(json['l2_label']),
      l2Confidence: _numField(json['l2_confidence']),
    );
  }

  Map<String, dynamic> toJson() => {
        'l1_label': l1Label,
        'l1_confidence': l1Confidence,
        'l2_bucket': l2Bucket,
        'l2_label': l2Label,
        'l2_confidence': l2Confidence,
      };
}

String _stringField(dynamic value) {
  if (value == null) return '';
  return value is String ? value : value.toString();
}

double _numField(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

class SkinClassifierService {
  static const String _functionUrl =
      'https://mgomitoalgydmqctostx.supabase.co/functions/v1/classify-skin';
  static const String _anonKey = 'sb_publishable_C5s3ZVm01FlMDJBiMSHe0g_CGywP9Kj';

  Future<SkinResult> classify(File imageFile) async {
    final request = http.MultipartRequest('POST', Uri.parse(_functionUrl));
    request.headers['Authorization'] = 'Bearer $_anonKey';
    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200) {
      throw Exception('Failed: ${response.body}');
    }

    final decoded = json.decode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected response shape');
    }
    final data = decoded;
    if (data['error'] != null) throw Exception(data['error']);
    if (data['success'] == false) {
      throw Exception(data['error'] ?? 'Classification failed');
    }

    return SkinResult.fromJson(data);
  }
}