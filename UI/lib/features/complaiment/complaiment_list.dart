
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/complaiment/services/complaiment_service.dart';
import 'package:voxtel/features/home/models/complaiment_model.dart';

class ComplaintListScreen extends StatefulWidget {
  const ComplaintListScreen({super.key});

  @override
  State<ComplaintListScreen> createState() =>
      _ComplaintListScreenState();
}

class _ComplaintListScreenState extends State<ComplaintListScreen> {
  final ComplaintService _complaintService = ComplaintService();
  final TextEditingController _searchController =
      TextEditingController();

  late final Stream<List<ComplaintModel>> _complaintsStream;

  String selectedFilter = 'All';
  String searchQuery = '';

  final List<String> filters = [
    'All',
    'Open',
    'In Progress',
    'Complete',
  ];

  @override
  void initState() {
    super.initState();
    _complaintsStream = _complaintService.getMyComplaints();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesFilter(ComplaintModel complaint) {
    switch (selectedFilter) {
      case 'Open':
        return complaint.status == ComplaintStatus.open;
      case 'In Progress':
        return complaint.status == ComplaintStatus.inProgress;
      case 'Complete':
        return complaint.status == ComplaintStatus.complete;
      default:
        return true;
    }
  }

  bool _matchesSearch(ComplaintModel complaint) {
    final query = searchQuery.toLowerCase().trim();

    if (query.isEmpty) return true;

    return complaint.title.toLowerCase().contains(query) ||
        complaint.id.toLowerCase().contains(query) ||
        complaint.category.toLowerCase().contains(query) ||
        complaint.description.toLowerCase().contains(query);
  }

  int _getCount(List<ComplaintModel> complaints, String filter) {
    if (filter == 'All') return complaints.length;

    return complaints.where((complaint) {
      switch (filter) {
        case 'Open':
          return complaint.status == ComplaintStatus.open;
        case 'In Progress':
          return complaint.status == ComplaintStatus.inProgress;
        case 'Complete':
          return complaint.status == ComplaintStatus.complete;
        default:
          return false;
      }
    }).length;
  }

  void _openDetails(ComplaintModel complaint) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ComplaintDetailsScreen(
          complaint: complaint,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ComplaintModel>>(
      stream: _complaintsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red,
                    size: 45.sp,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Unable to load complaints. Please try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final complaints = snapshot.data ?? <ComplaintModel>[];

        final filteredComplaints = complaints
            .where(_matchesFilter)
            .where(_matchesSearch)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(
                22.w,
                23.h,
                22.w,
                20.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Complaints',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 7.h),
                  Text(
                    'Track and manage all submitted requests',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Search
                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 14.sp,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search by title or complaint ID...',
                      hintStyle: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12.sp,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.secondaryText,
                        size: 21.sp,
                      ),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  searchQuery = '';
                                });
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                size: 19.sp,
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 15.w,
                        vertical: 14.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        borderSide: BorderSide(
                          color: AppColors.divider,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        borderSide: BorderSide(
                          color: AppColors.divider,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 1.3,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 17.h),

                  // Status Filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: filters.map((filter) {
                        final isSelected =
                            selectedFilter == filter;
                        final count =
                            _getCount(complaints, filter);

                        return Padding(
                          padding: EdgeInsets.only(right: 9.w),
                          child: ChoiceChip(
                            label: Text('$filter ($count)'),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() {
                                selectedFilter = filter;
                              });
                            },
                            selectedColor:
                                const Color(0xFF49305F),
                            backgroundColor: AppColors.background,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.secondaryText,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? const Color(0xFF49305F)
                                  : AppColors.divider,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(22.r),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 5.h,
                            ),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Complaints List
            Expanded(
              child: filteredComplaints.isEmpty
                  ? _buildEmptyState(
                      hasComplaints: complaints.isNotEmpty,
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        20.w,
                        20.h,
                        20.w,
                        28.h,
                      ),
                      itemCount: filteredComplaints.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: 15.h),
                      itemBuilder: (context, index) {
                        final complaint =
                            filteredComplaints[index];

                        return _ComplaintListCard(
                          complaint: complaint,
                          onTap: () => _openDetails(complaint),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState({
    required bool hasComplaints,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasComplaints
                  ? Icons.search_off_rounded
                  : Icons.inbox_outlined,
              size: 58.sp,
              color: AppColors.secondaryText,
            ),
            SizedBox(height: 16.h),
            Text(
              hasComplaints
                  ? 'No Results Found'
                  : 'No Complaints Yet',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 19.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 9.h),
            Text(
              hasComplaints
                  ? 'No complaints match your search or filter.'
                  : 'Your submitted complaints will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13.sp,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Complaint Card
class _ComplaintListCard extends StatelessWidget {
  final ComplaintModel complaint;
  final VoidCallback onTap;

  const _ComplaintListCard({
    required this.complaint,
    required this.onTap,
  });

  String get statusText {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return 'Open';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.complete:
        return 'Complete';
    }
  }

  Color get statusColor {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return const Color(0xFFC99538);
      case ComplaintStatus.inProgress:
        return const Color(0xFF7951A0);
      case ComplaintStatus.complete:
        return const Color(0xFF319B79);
    }
  }

  Color get statusBackground {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return const Color(0xFFFFF4DE);
      case ComplaintStatus.inProgress:
        return const Color(0xFFF1EAF6);
      case ComplaintStatus.complete:
        return const Color(0xFFE5F5EF);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: AppColors.divider,
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ID and Status
              Row(
                children: [
                  Expanded(
                    child: Text(
                      complaint.id.toUpperCase(),
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 10.sp,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 11.w,
                      vertical: 7.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius: BorderRadius.circular(22.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7.r,
                          height: 7.r,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10.h),

              // Title
              Text(
                complaint.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  height: 1.35,
                ),
              ),

              SizedBox(height: 9.h),

              // Description
              Text(
                complaint.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12.sp,
                  height: 1.5,
                ),
              ),

              SizedBox(height: 14.h),

              Divider(
                height: 1,
                color: AppColors.divider,
              ),

              SizedBox(height: 12.h),

              // Category, Date and Details
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${complaint.category} · ${complaint.date}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 10.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: onTap,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View Details',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 5.w),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 19.sp,
                          color: AppColors.primaryText,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Complaint Details Screen
class ComplaintDetailsScreen extends StatelessWidget {
  final ComplaintModel complaint;

  const ComplaintDetailsScreen({
    super.key,
    required this.complaint,
  });

  String get statusText {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return 'Open';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.complete:
        return 'Complete';
    }
  }

  Color get statusColor {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return const Color(0xFFC99538);
      case ComplaintStatus.inProgress:
        return const Color(0xFF7951A0);
      case ComplaintStatus.complete:
        return const Color(0xFF319B79);
    }
  }

  Color get statusBackground {
    switch (complaint.status) {
      case ComplaintStatus.open:
        return const Color(0xFFFFF4DE);
      case ComplaintStatus.inProgress:
        return const Color(0xFFF1EAF6);
      case ComplaintStatus.complete:
        return const Color(0xFFE5F5EF);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Complaint Details',
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 19.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primaryText,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(22.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(21.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17.r),
                border: Border.all(
                  color: AppColors.divider,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    complaint.id.toUpperCase(),
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 11.sp,
                      letterSpacing: 0.5,
                    ),
                  ),

                  SizedBox(height: 11.h),

                  Text(
                    complaint.title,
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      height: 1.35,
                    ),
                  ),

                  SizedBox(height: 16.h),

                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius: BorderRadius.circular(22.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7.r,
                          height: 7.r,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 7.w),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  Divider(color: AppColors.divider),

                  SizedBox(height: 18.h),

                  _DetailRow(
                    label: 'Complaint ID',
                    value: complaint.id,
                  ),

                  SizedBox(height: 18.h),

                  _DetailRow(
                    label: 'Category',
                    value: complaint.category,
                  ),

                  SizedBox(height: 18.h),

                  _DetailRow(
                    label: 'Submission Date',
                    value: complaint.date,
                  ),
                ],
              ),
            ),

            SizedBox(height: 22.h),

            Text(
              'Description',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 13.h),

            Container(
              width: double.infinity,
              padding: EdgeInsets.all(19.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.divider,
                ),
              ),
              child: Text(
                complaint.description,
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 15.sp,
                  height: 1.7,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Detail Row
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 12.sp,
          ),
        ),
        SizedBox(height: 7.h),
        Text(
          value,
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
