import 'package:flutter/material.dart';
import '../services/complaint_comments_service.dart';
import '../utils/responsive.dart';

/// Loads and posts [complaint_comments] for a single complaint (patient / doctor / admin).
class ComplaintCommentsSection extends StatefulWidget {
  final String complaintId;

  const ComplaintCommentsSection({super.key, required this.complaintId});

  @override
  State<ComplaintCommentsSection> createState() => _ComplaintCommentsSectionState();
}

class _ComplaintCommentsSectionState extends State<ComplaintCommentsSection> {
  final _controller = TextEditingController();
  List<Map<String, dynamic>> _comments = [];
  bool _loading = true;
  bool _posting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load({bool showSpinner = true}) async {
    if (widget.complaintId.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Missing complaint id';
      });
      return;
    }
    if (showSpinner) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final list =
          await ComplaintCommentsService.fetchComments(widget.complaintId);
      if (!mounted) return;
      setState(() {
        _comments = list;
        if (showSpinner) _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (showSpinner) _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _send() async {
    if (_posting || widget.complaintId.isEmpty) return;
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _posting = true);
    try {
      await ComplaintCommentsService.addComment(
        complaintId: widget.complaintId,
        body: text,
      );
      _controller.clear();
      await _load(showSpinner: false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not post: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double v) => responsive.fromWidth(v);
    double rh(double v) => responsive.fromHeight(v);
    double rs(double v) => responsive.fromShortest(v);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: EdgeInsets.all(rw(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Discussion',
                  style: TextStyle(
                    fontSize: rs(16),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2C3E50),
                  ),
                ),
                const Spacer(),
                if (!_loading)
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, size: 22),
                    onPressed: _posting ? null : _load,
                    tooltip: 'Refresh',
                  ),
              ],
            ),
            SizedBox(height: rh(8)),
            if (_loading)
              Padding(
                padding: EdgeInsets.symmetric(vertical: rh(16)),
                child: const Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Text(
                _error!,
                style: TextStyle(fontSize: rs(13), color: const Color(0xFFEF4444)),
              )
            else if (_comments.isEmpty)
              Text(
                'No messages yet. Add a reply below.',
                style: TextStyle(
                  fontSize: rs(13),
                  color: const Color(0xFF718096),
                ),
              )
            else
              ..._comments.map((c) => _bubble(responsive, c)),
            SizedBox(height: rh(14)),
            TextField(
              controller: _controller,
              maxLines: 3,
              minLines: 1,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: 'Write a message…',
                hintStyle: TextStyle(
                  fontSize: rs(13),
                  color: const Color(0xFF94A3B8),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(rs(8)),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: rw(12),
                  vertical: rh(10),
                ),
              ),
              style: TextStyle(fontSize: rs(14)),
            ),
            SizedBox(height: rh(10)),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _posting ? null : _send,
                icon: _posting
                    ? SizedBox(
                        width: rs(18),
                        height: rs(18),
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(Icons.send_rounded, size: rs(18)),
                label: Text(_posting ? 'Sending…' : 'Send'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: rw(16),
                    vertical: rh(10),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(rs(8)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(
    Responsive responsive,
    Map<String, dynamic> c,
  ) {
    double rw(double v) => responsive.fromWidth(v);
    double rh(double v) => responsive.fromHeight(v);
    double rs(double v) => responsive.fromShortest(v);
    final mine = c['isMine'] == true;
    final bg = mine
        ? const Color(0xFFDCFCE7)
        : const Color(0xFFF1F5F9);
    final border = mine
        ? const Color(0xFF86EFAC)
        : const Color(0xFFE2E8F0);

    return Padding(
      padding: EdgeInsets.only(bottom: rh(10)),
      child: Column(
        crossAxisAlignment:
            mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(rw(12)),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(rs(10)),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${c['authorName']} · ${c['roleLabel']}',
                        style: TextStyle(
                          fontSize: rs(12),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ),
                    Text(
                      c['when']?.toString() ?? '',
                      style: TextStyle(
                        fontSize: rs(11),
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: rh(6)),
                Text(
                  c['body']?.toString() ?? '',
                  style: TextStyle(
                    fontSize: rs(14),
                    height: 1.4,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
