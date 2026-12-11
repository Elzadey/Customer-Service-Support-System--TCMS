import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';
import 'package:voxtel/features/complaiment/complaiment_sccreen.dart';
import 'package:voxtel/features/network/api_client.dart';
import 'package:voxtel/features/rag/models/ai_suggestion_response.dart';
import 'package:voxtel/features/rag/services/customer_rag_service.dart';
import 'package:voxtel/features/rag/widgets/suggestion_card.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final CustomerRagService _ragService = CustomerRagService();

  String _selectedCategory = 'Other';
  final List<String> _categories = const [
    'Internet',
    'Network',
    'Billing',
    'TechnicalSupport',
    'Other',
  ];

  bool _isLoading = false;
  String? _errorMessage;
  AiSuggestionResponse? _result;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _askAssistant() async {
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      setState(() {
        _errorMessage = 'Please describe your issue first.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _result = null;
    });

    try {
      final response = await _ragService.getSuggestion(
        description: description,
        category: _selectedCategory,
        complaintId: 0,
      );
      if (!mounted) return;
      setState(() {
        _result = response;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e is ApiException
            ? e.message
            : 'Unable to reach AI Assistant right now. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _openComplaintScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateComplaintScreen(),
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
          'AI Assistant',
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Describe your issue and we\'ll check our knowledge base for a quick solution.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13.5.sp,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 16.h),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories
                    .map(
                      (cat) => DropdownMenuItem<String>(
                        value: cat,
                        child: Text(cat),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedCategory = val);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Category',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.r),
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.r),
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              TextField(
                controller: _descriptionController,
                minLines: 3,
                maxLines: 5,
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 14.5.sp,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g., My internet disconnected after bill payment...',
                  hintStyle: TextStyle(
                    color: AppColors.secondaryText.withValues(alpha: 0.75),
                    fontSize: 13.5.sp,
                  ),
                  filled: true,
                  fillColor: Colors.white,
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
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: 1.6,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _askAssistant,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          width: 22.w,
                          height: 22.h,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.2,
                          ),
                        )
                      : Text(
                          'Get Suggestion',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              if (_errorMessage != null) ...[
                SizedBox(height: 16.h),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 13.sp,
                  ),
                ),
              ],
              if (_result != null) ...[
                SizedBox(height: 20.h),
                SuggestionCard(
                  result: _result!,
                  onSubmitComplaint: _openComplaintScreen,
                  onHelpful: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Glad we could help!'),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
