import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/network/api_client.dart';
import 'package:voxtel/features/staff/models/staff_complaint.dart';
import 'package:voxtel/features/staff/services/staff_service.dart';
import 'package:voxtel/features/staff/widgets/formatted_text.dart';
import 'package:voxtel/features/staff/widgets/status_chip.dart';

class StaffComplaintDetailsScreen extends StatefulWidget {
  final StaffComplaint complaint;

  const StaffComplaintDetailsScreen({
    super.key,
    required this.complaint,
  });

  @override
  State<StaffComplaintDetailsScreen> createState() =>
      _StaffComplaintDetailsScreenState();
}

class _StaffComplaintDetailsScreenState
    extends State<StaffComplaintDetailsScreen> {
  final StaffService _service = StaffService();

  late StaffComplaint _complaint;

  List<HistoryItem> _history = [];

  bool _loadingHistory = true;
  bool _updating = false;
  bool _loadingSuggestion = false;

  RagSuggestion? _suggestion;

  @override
  void initState() {
    super.initState();
    _complaint = widget.complaint;
    _loadHistory();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _loadHistory() async {
    try {
      final items = await _service.getHistory(_complaint.id);

      if (!mounted) return;

      setState(() {
        _history = items;
        _loadingHistory = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() => _loadingHistory = false);
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;

      setState(() => _loadingHistory = false);
    }
  }

  Future<void> _changeStatus(
    String status, {
    String? resolution,
  }) async {
    setState(() => _updating = true);

    try {
      await _service.updateStatus(
        _complaint.id,
        status,
        resolution: resolution,
      );

      final fresh = await _service.getComplaint(_complaint.id);

      if (!mounted) return;

      setState(() => _complaint = fresh);

      _showMessage('Status updated successfully.');

      await _loadHistory();
    } on ApiException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _updating = false);
      }
    }
  }

  Future<void> _resolve() async {
    final controller = TextEditingController();

    final resolution = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Resolve complaint'),
          content: TextField(
            controller: controller,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Describe how the issue was resolved',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Resolve'),
            ),
          ],
        );
      },
    );

    if (resolution == null) return;

    if (resolution.isEmpty) {
      _showMessage('Resolution is required.');
      return;
    }

    await _changeStatus('Resolved', resolution: resolution);
  }

  Future<void> _getSuggestion() async {
    setState(() => _loadingSuggestion = true);

    try {
      final result = await _service.getSuggestion(_complaint.id);

      if (!mounted) return;

      setState(() => _suggestion = result);
    } on ApiException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Unable to get a suggestion.');
    } finally {
      if (mounted) {
        setState(() => _loadingSuggestion = false);
      }
    }
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17.r),
      border: Border.all(color: AppColors.divider),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors.secondaryText,
        fontSize: 11.sp,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Complaint #${_complaint.id}',
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 30.h),
        children: [
          // Summary
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: _cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Customer ${_complaint.customerId}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                    StatusChip(status: _complaint.status),
                  ],
                ),
                SizedBox(height: 10.h),
                Text(
                  _complaint.title,
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  '${_complaint.category} · '
                  '${formatDate(_complaint.createdAt)}',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                _label('Description'),
                SizedBox(height: 6.h),
                Text(
                  _complaint.description,
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 13.sp,
                    height: 1.5,
                  ),
                ),
                if (_complaint.resolution != null &&
                    _complaint.resolution!.isNotEmpty) ...[
                  SizedBox(height: 16.h),
                  _label('Resolution'),
                  SizedBox(height: 6.h),
                  Text(
                    _complaint.resolution!,
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 13.sp,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),

          SizedBox(height: 14.h),

          // Actions
          if (_complaint.status == 'Pending')
            SizedBox(
              height: 50.h,
              child: ElevatedButton.icon(
                onPressed:
                    _updating ? null : () => _changeStatus('InProgress'),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start working'),
              ),
            ),

          if (_complaint.status == 'InProgress')
            SizedBox(
              height: 50.h,
              child: ElevatedButton.icon(
                onPressed: _updating ? null : _resolve,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('Mark as resolved'),
              ),
            ),

          if (_updating)
            Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: const LinearProgressIndicator(),
            ),

          SizedBox(height: 10.h),

          SizedBox(
            height: 50.h,
            child: OutlinedButton.icon(
              onPressed: _loadingSuggestion ? null : _getSuggestion,
              icon: _loadingSuggestion
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(
                _loadingSuggestion
                    ? 'Asking the assistant...'
                    : 'Get AI suggestion',
              ),
            ),
          ),

          // AI suggestion
          if (_suggestion != null) ...[
            SizedBox(height: 14.h),
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(17.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.primary,
                        size: 18.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Suggested resolution',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_suggestion!.isMock) ...[
                        SizedBox(width: 8.w),
                        Text(
                          '(mock)',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 10.h),
                  FormattedText(text: _suggestion!.suggestion),
                  if (_suggestion!.sources.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    _label('Based on'),
                    SizedBox(height: 4.h),
                    ..._suggestion!.sources.map(
                      (source) => Padding(
                        padding: EdgeInsets.only(top: 3.h),
                        child: Text(
                          '• $source',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          SizedBox(height: 18.h),

          // History
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: _cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'History',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10.h),
                if (_loadingHistory)
                  const Center(child: CircularProgressIndicator())
                else if (_history.isEmpty)
                  Text(
                    'No history yet.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12.sp,
                    ),
                  )
                else
                  ..._history.map(
                    (item) => Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StatusChip(status: item.status),
                              const Spacer(),
                              Text(
                                formatDate(
                                  item.updatedAt,
                                  withTime: true,
                                ),
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 10.sp,
                                ),
                              ),
                            ],
                          ),
                          if (item.notes != null &&
                              item.notes!.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 5.h),
                              child: Text(
                                item.notes!,
                                style: TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                        ],
                      ),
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
