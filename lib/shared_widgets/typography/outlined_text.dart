import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

/// Plain bold display text.
///
/// The old version drew a thick outline and a drop shadow. The flat design has
/// no text strokes: the style you pass is the style you get.
class OutlinedText extends StatelessWidget {
  const OutlinedText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
    this.maxLines,
    this.overflow = TextOverflow.ellipsis,
    this.softWrap = true,
  });

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow overflow;
  final bool softWrap;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      style: style.copyWith(color: style.color ?? AppColors.textDark),
    );
  }
}
