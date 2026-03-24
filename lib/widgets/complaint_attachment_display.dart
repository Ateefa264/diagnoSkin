import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows [complaints.attachment_path]: image preview + open link when it is a URL.
class ComplaintAttachmentDisplay extends StatelessWidget {
  final String? attachmentPath;

  const ComplaintAttachmentDisplay({super.key, this.attachmentPath});

  @override
  Widget build(BuildContext context) {
    final path = attachmentPath?.trim() ?? '';
    if (path.isEmpty) return const SizedBox.shrink();

    final uri = Uri.tryParse(path);
    final isHttp =
        uri != null && (uri.scheme == 'http' || uri.scheme == 'https');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attachment',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 8),
        if (isHttp) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              path,
              fit: BoxFit.cover,
              height: 220,
              width: double.infinity,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  height: 120,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                );
              },
              errorBuilder: (_, __, ___) => SelectableText(
                path,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF3B82F6),
                ),
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () async {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: const Text('Open in browser'),
          ),
        ] else
          SelectableText(
            path,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF3B82F6),
            ),
          ),
      ],
    );
  }
}
