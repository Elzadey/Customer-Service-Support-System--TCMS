import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:voxtel/core/theme/app_color.dart';

// Shows the AI answer without raw markdown symbols:
//  - **bold** becomes bold text
//  - "- item" and "* item" become bullets
//  - "# Heading" lines become bold
//  - numbered lines ("1. ...") are kept as they are
// Arabic lines are shown right-to-left, English lines left-to-right.
class FormattedText extends StatelessWidget {
  final String text;

  const FormattedText({super.key, required this.text});

  static final RegExp _bold = RegExp(r'\*\*(.+?)\*\*');
  static final RegExp _bullet = RegExp(r'^\s*[-*\u2022]\s+');
  static final RegExp _heading = RegExp(r'^\s*#{1,6}\s+');
  static final RegExp _numbered = RegExp(r'^\s*(\d+)[.)]\s+');
  static final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');

  bool _isArabic(String line) => _arabic.hasMatch(line);

  // Full-width block with the right reading direction for this line.
  Widget _block(String line, Widget child) {
    return SizedBox(
      width: double.infinity,
      child: Directionality(
        textDirection:
            _isArabic(line) ? TextDirection.rtl : TextDirection.ltr,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      color: AppColors.primaryText,
      fontSize: 13.sp,
      height: 1.5,
    );

    final lines = text.replaceAll('\r\n', '\n').split('\n');

    final widgets = <Widget>[];

    for (final rawLine in lines) {
      final line = rawLine.trimRight();

      if (line.trim().isEmpty) {
        widgets.add(SizedBox(height: 6.h));
        continue;
      }

      if (_heading.hasMatch(line)) {
        widgets.add(
          _block(
            line,
            Padding(
              padding: EdgeInsets.only(top: 4.h, bottom: 2.h),
              child: Text(
                line.replaceFirst(_heading, '').replaceAll('**', ''),
                style: baseStyle.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
        continue;
      }

      if (_bullet.hasMatch(line)) {
        final indent = line.length - line.trimLeft().length;

        widgets.add(
          _block(
            line,
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: 4.w + (indent > 1 ? 14.w : 0),
                top: 2.h,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('\u2022  ', style: baseStyle),
                  Expanded(
                    child: Text.rich(
                      _spans(line.replaceFirst(_bullet, ''), baseStyle),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        continue;
      }

      final numbered = _numbered.firstMatch(line);

      if (numbered != null) {
        widgets.add(
          _block(
            line,
            Padding(
              padding: EdgeInsetsDirectional.only(start: 4.w, top: 2.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${numbered.group(1)}.  ', style: baseStyle),
                  Expanded(
                    child: Text.rich(
                      _spans(line.replaceFirst(_numbered, ''), baseStyle),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        continue;
      }

      widgets.add(
        _block(
          line,
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Text.rich(_spans(line, baseStyle)),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  // Splits a line into normal and bold parts.
  TextSpan _spans(String line, TextStyle style) {
    final spans = <TextSpan>[];
    var last = 0;

    for (final match in _bold.allMatches(line)) {
      if (match.start > last) {
        spans.add(TextSpan(text: line.substring(last, match.start)));
      }

      spans.add(
        TextSpan(
          text: match.group(1),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );

      last = match.end;
    }

    if (last < line.length) {
      spans.add(TextSpan(text: line.substring(last)));
    }

    // Remove any stray ** that was not paired.
    final cleaned = spans
        .map((span) => TextSpan(
              text: span.text?.replaceAll('**', ''),
              style: span.style,
            ))
        .toList();

    return TextSpan(style: style, children: cleaned);
  }
}
