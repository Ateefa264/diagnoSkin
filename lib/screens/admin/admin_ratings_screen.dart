import 'package:flutter/material.dart';
import '../../services/admin_ratings_service.dart';
import '../../utils/responsive.dart';

class AdminRatingsScreen extends StatefulWidget {
  const AdminRatingsScreen({super.key});

  @override
  State<AdminRatingsScreen> createState() => _AdminRatingsScreenState();
}

class _AdminRatingsScreenState extends State<AdminRatingsScreen> {
  List<Map<String, dynamic>> _cards = [];
  List<Map<String, dynamic>> _doctorSummaries = [];
  double? _overallAverage;
  int _totalRated = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await AdminRatingsService.fetchRatedAppointments();
      if (!mounted) return;

      final stats = AdminRatingsService.doctorStatsFromAppointmentRows(rows);
      final cards =
          rows.map(AdminRatingsService.mapRowForListCard).toList();
      final summaries = AdminRatingsService.doctorSummariesFromStats(stats);

      double? overall;
      if (rows.isNotEmpty) {
        var sum = 0.0;
        for (final r in rows) {
          final x = r['rating'];
          if (x is num) sum += x.toDouble();
        }
        overall = sum / rows.length;
      }

      setState(() {
        _cards = cards;
        _doctorSummaries = summaries;
        _overallAverage = overall;
        _totalRated = rows.length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Ratings & doctors',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(rw(24)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: rs(48),
                      color: const Color(0xFFEF4444),
                    ),
                    SizedBox(height: rh(12)),
                    Text(
                      'Could not load ratings',
                      style: TextStyle(
                        fontSize: rs(16),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: rh(8)),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: rs(12),
                        color: const Color(0xFF718096),
                      ),
                    ),
                    SizedBox(height: rh(8)),
                    Text(
                      'Run docs/SUPABASE_ADMIN_RLS.sql (appointments_select_admin) '
                      'and sign in as an admin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: rs(11),
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    SizedBox(height: rh(16)),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(rw(16), rh(16), rw(16), 0),
                      child: _buildSummaryHeader(
                        responsive,
                        rw,
                        rh,
                        rs,
                      ),
                    ),
                  ),
                  if (_doctorSummaries.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          rw(16),
                          rh(20),
                          rw(16),
                          rh(8),
                        ),
                        child: Text(
                          'Average by doctor',
                          style: TextStyle(
                            fontSize: rs(16),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2C3E50),
                          ),
                        ),
                      ),
                    ),
                  if (_doctorSummaries.isNotEmpty)
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: rh(118),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(horizontal: rw(16)),
                          itemCount: _doctorSummaries.length,
                          separatorBuilder: (_, __) => SizedBox(width: rw(10)),
                          itemBuilder: (context, index) {
                            return _buildDoctorSummaryChip(
                              responsive,
                              rw,
                              rh,
                              rs,
                              _doctorSummaries[index],
                            );
                          },
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        rw(16),
                        rh(16),
                        rw(16),
                        rh(8),
                      ),
                      child: Text(
                        'Individual ratings',
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                    ),
                  ),
                  if (_cards.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.star_outline_rounded,
                              size: rs(64),
                              color: const Color(0xFF718096),
                            ),
                            SizedBox(height: rh(16)),
                            Text(
                              'No ratings yet',
                              style: TextStyle(
                                fontSize: rs(18),
                                color: const Color(0xFF718096),
                              ),
                            ),
                            SizedBox(height: rh(8)),
                            Text(
                              'Ratings appear when patients rate completed visits.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: rs(13),
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        rw(16),
                        0,
                        rw(16),
                        rh(24),
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return _buildRatingCard(
                              context,
                              responsive,
                              rating: _cards[index],
                            );
                          },
                          childCount: _cards.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryHeader(
    Responsive responsive,
    double Function(double) rw,
    double Function(double) rh,
    double Function(double) rs,
  ) {
    final avgText = _overallAverage == null
        ? '—'
        : _overallAverage!.toStringAsFixed(1);
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(rw(16)),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(rw(12)),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(rs(10)),
              ),
              child: Icon(
                Icons.star_rounded,
                size: rs(28),
                color: const Color(0xFF7C3AED),
              ),
            ),
            SizedBox(width: rw(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Platform average',
                    style: TextStyle(
                      fontSize: rs(13),
                      color: const Color(0xFF718096),
                    ),
                  ),
                  SizedBox(height: rh(4)),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        avgText,
                        style: TextStyle(
                          fontSize: rs(28),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: rw(6), bottom: rh(4)),
                        child: Text(
                          '/ 5',
                          style: TextStyle(
                            fontSize: rs(14),
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: rh(4)),
                  Text(
                    _totalRated == 0
                        ? 'No rated consultations yet'
                        : '$_totalRated rated consultation${_totalRated == 1 ? '' : 's'}',
                    style: TextStyle(
                      fontSize: rs(12),
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorSummaryChip(
    Responsive responsive,
    double Function(double) rw,
    double Function(double) rh,
    double Function(double) rs,
    Map<String, dynamic> doc,
  ) {
    final name = doc['doctorName'] as String;
    final avg = (doc['average'] as num).toDouble();
    final count = doc['count'] as int;
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: SizedBox(
        width: rw(200),
        child: Padding(
          padding: EdgeInsets.all(rw(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(8)),
              Row(
                children: [
                  Text(
                    avg.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: rs(18),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFD97706),
                    ),
                  ),
                  SizedBox(width: rw(6)),
                  Icon(Icons.star_rounded, size: rs(18), color: const Color(0xFFD97706)),
                  const Spacer(),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: rs(12),
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
              Text(
                'rating${count == 1 ? '' : 's'}',
                style: TextStyle(
                  fontSize: rs(11),
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRatingCard(
    BuildContext context,
    Responsive responsive, {
    required Map<String, dynamic> rating,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    final stars = (rating['rating'] as num?)?.round() ?? 0;
    final commentText = rating['comment']?.toString().trim() ?? '';

    return Card(
      margin: EdgeInsets.only(bottom: rh(12)),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(rw(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(rw(8)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(rs(8)),
                  ),
                  child: Icon(
                    Icons.star_rounded,
                    size: rs(20),
                    color: const Color(0xFFD97706),
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rating['doctorName']?.toString() ?? 'Doctor',
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      SizedBox(height: rh(4)),
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < stars
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: rs(16),
                            color: const Color(0xFFD97706),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(12)),
            Divider(height: 1, color: const Color(0xFFE2E8F0)),
            SizedBox(height: rh(12)),
            Text(
              rating['subtitle']?.toString() ?? 'Completed consultation',
              style: TextStyle(
                fontSize: rs(14),
                color: const Color(0xFF4A5568),
                height: 1.5,
              ),
            ),
            if (commentText.isNotEmpty) ...[
              SizedBox(height: rh(10)),
              Text(
                commentText,
                style: TextStyle(
                  fontSize: rs(13),
                  fontStyle: FontStyle.italic,
                  color: const Color(0xFF475569),
                  height: 1.45,
                ),
              ),
            ],
            SizedBox(height: rh(12)),
            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: rs(14),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(6)),
                Expanded(
                  child: Text(
                    rating['patientLabel']?.toString() ?? 'Patient',
                    style: TextStyle(
                      fontSize: rs(12),
                      color: const Color(0xFF718096),
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_today_rounded,
                  size: rs(14),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(6)),
                Text(
                  rating['dateLabel']?.toString() ?? '—',
                  style: TextStyle(
                    fontSize: rs(12),
                    color: const Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
