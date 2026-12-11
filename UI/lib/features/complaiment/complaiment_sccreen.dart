
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/complaiment/services/complaiment_service.dart';
import 'package:voxtel/features/home/models/complaiment_model.dart';
import 'package:voxtel/features/network/api_client.dart';

class CreateComplaintScreen extends StatefulWidget {
  const CreateComplaintScreen({super.key});

  @override
  State<CreateComplaintScreen> createState() =>
      _CreateComplaintScreenState();
}

class _CreateComplaintScreenState extends State<CreateComplaintScreen> {
  final ComplaintService _complaintService = ComplaintService();

  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController =
      TextEditingController();

  bool isLoading = false;
  String? selectedCategory;

  final List<String> categories = [
    'Internet Connection',
    'Network Coverage',
    'Billing',
    'Call Issues',
    'SIM Card',
    'Other',
  ];

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final now = DateTime.now();

      final complaint = ComplaintModel(
        id: 'VT-${now.millisecondsSinceEpoch}',
        title: titleController.text.trim(),
        category: selectedCategory!,
        description: descriptionController.text.trim(),
        date: '${now.day}/${now.month}/${now.year}',
        status: ComplaintStatus.open,
      );

      await _complaintService.addComplaint(complaint);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is ApiException
                ? e.message
                : 'Failed to submit complaint. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  InputDecoration fieldDecoration({
    required String hint,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AppColors.secondaryText.withValues(alpha: 0.8),
        fontSize: 14.sp,
      ),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 18.w,
        vertical: 21.h,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.7,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15.r),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }

  Widget sectionLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 11.h),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.primaryText,
          fontSize: 15.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget buildFormContent() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Complaint Title
          sectionLabel('Complaint Title *'),

          TextFormField(
            controller: titleController,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(
              fontSize: 15.sp,
              color: AppColors.primaryText,
            ),
            decoration: fieldDecoration(
              hint: 'e.g., Fiber Internet Outage in Downtown',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter complaint title';
              }
              return null;
            },
          ),

          SizedBox(height: 28.h),

          // Category
          sectionLabel('Complaint Category *'),

          DropdownButtonFormField<String>(
            initialValue: selectedCategory,
            isExpanded: true,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.secondaryText,
              size: 26.sp,
            ),
            style: TextStyle(
              fontSize: 15.sp,
              color: AppColors.primaryText,
            ),
            decoration: fieldDecoration(
              hint: 'Select complaint category',
            ),
            items: categories.map((category) {
              return DropdownMenuItem<String>(
                value: category,
                child: Text(
                  category,
                  style: TextStyle(fontSize: 14.sp),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedCategory = value;
              });
            },
            validator: (value) {
              if (value == null) {
                return 'Please select a category';
              }
              return null;
            },
          ),

          SizedBox(height: 28.h),

          // Description
          sectionLabel('Complaint Description *'),

          TextFormField(
            controller: descriptionController,
            minLines: 6,
            maxLines: 7,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(
              fontSize: 15.sp,
              color: AppColors.primaryText,
              height: 1.6,
            ),
            decoration: fieldDecoration(
              hint:
                  'Share what happened, when it started, and any error lights or messages...',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please describe your issue';
              }

              if (value.trim().length < 10) {
                return 'Description must be at least 10 characters';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // App Bar
      appBar: AppBar(
        toolbarHeight: 80.h,
        backgroundColor: AppColors.background,
        elevation: 0,
        leadingWidth: 65.w,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: EdgeInsets.all(11.r),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: AppColors.primary,
              size: 21.sp,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create Complaint',
              style: TextStyle(
                color: AppColors.primaryText,
                fontSize: 21.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              'Describe your issue for quick resolution',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12.sp,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),

      // Form Body
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            20.w,
            20.h,
            20.w,
            30.h,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 23.w,
              vertical: 28.h,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19.r),
              border: Border.all(
                color: AppColors.divider,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.045),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: buildFormContent(),
          ),
        ),
      ),

      // Submit Button
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            20.w,
            15.h,
            20.w,
            18.h,
          ),
          color: AppColors.background,
          child: SizedBox(
            width: double.infinity,
            height: 60.h,
            child: ElevatedButton(
              onPressed: isLoading ? null : submitComplaint,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 2,
                disabledBackgroundColor:
                    AppColors.primary.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.r),
                ),
              ),
              child: isLoading
                  ? SizedBox(
                      width: 25.w,
                      height: 25.h,
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Text(
                      'Submit Complaint',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
