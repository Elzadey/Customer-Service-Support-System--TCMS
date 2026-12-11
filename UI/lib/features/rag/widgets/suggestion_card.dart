import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/rag/models/ai_suggestion_response.dart';

class SuggestionCard extends StatelessWidget {
  final AiSuggestionResponse result;
  final VoidCallback onSubmitComplaint;
  final VoidCallback? onHelpful;

  const SuggestionCard({
    super.key,
    required this.result,
    required this.onSubmitComplaint,
    this.onHelpful,
  });

  static final RegExp _arabicRegex =
      RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]');
  static final RegExp _letterRegex = RegExp(r'[^\W\d_]', unicode: true);

  static bool _isArabicText(String text) {
    final letters = _letterRegex.allMatches(text).length;
    if (letters == 0) return false;
    final arabic = _arabicRegex.allMatches(text).length;
    return (arabic / letters) >= 0.3;
  }

  static String _normalizeLines(String text, bool isArabic) {
    final lines = text.split('\n');
    final processed = <String>[];

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        processed.add('');
        continue;
      }

      if (isArabic) {
        // Put RLE at the start of each Arabic line so numbers like "1." and "2."
        // stay anchored at the right edge of the line rather than jumping to the end.
        processed.add('\u202B$trimmed\u202C');
      } else {
        processed.add(trimmed);
      }
    }

    return processed.join('\n').trim();
  }

  @override
  Widget build(BuildContext context) {
    if (!result.hasSolution) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: AppColors.lavender,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.support_agent_rounded,
                    color: AppColors.primary,
                    size: 22.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'No Matching Solution Found',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              'We couldn\'t find a solution for your issue in our knowledge base. Please submit a complaint so our support team can assist you.',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13.5.sp,
                height: 1.5,
              ),
            ),
            SizedBox(height: 18.h),
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton.icon(
                onPressed: onSubmitComplaint,
                icon: const Icon(Icons.assignment_add),
                label: Text(
                  'Submit a Complaint',
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isArabic = _isArabicText(result.suggestion);
    final textDir = isArabic ? TextDirection.rtl : TextDirection.ltr;
    final displayText = _normalizeLines(result.suggestion, isArabic);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: textDir,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.primary,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        isArabic ? 'الحل المقترح' : 'Suggested Solution',
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  displayText,
                  textDirection: textDir,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14.sp,
                    height: 1.65,
                  ),
                ),
              ],
            ),
          ),
          if (result.sources.isNotEmpty) ...[
            SizedBox(height: 14.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 6.h,
              children: result.sources
                  .map(
                    (source) => Chip(
                      label: Text(
                        source,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.primary,
                        ),
                      ),
                      backgroundColor: AppColors.lavender,
                      side: BorderSide.none,
                    ),
                  )
                  .toList(),
            ),
          ],
          SizedBox(height: 18.h),
          Text(
            'Did this solve your issue?',
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              if (onHelpful != null)
                Expanded(
                  child: SizedBox(
                    height: 46.h,
                    child: OutlinedButton(
                      onPressed: onHelpful,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(color: AppColors.primary),
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Yes, Helped',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              if (onHelpful != null) SizedBox(width: 10.w),
              Expanded(
                child: SizedBox(
                  height: 46.h,
                  child: ElevatedButton(
                    onPressed: onSubmitComplaint,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      'Submit Complaint',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
