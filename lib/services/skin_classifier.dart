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

  factory SkinResult.fromJson(Map<String, dynamic> json) {
    return SkinResult(
      l1Label: json['l1_label'],
      l1Confidence: json['l1_confidence'].toDouble(),
      l2Bucket: json['l2_bucket'],
      l2Label: json['l2_label'],
      l2Confidence: json['l2_confidence'].toDouble(),
    );
  }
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

    final data = json.decode(response.body);
    if (data['error'] != null) throw Exception(data['error']);

    return SkinResult.fromJson(data);
  }
}