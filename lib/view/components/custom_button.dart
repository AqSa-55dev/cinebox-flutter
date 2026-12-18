import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../utils/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String buttonText;
  final Color? buttonColor;
  final Color? textColor;
  final bool useGradient;
  final BorderRadiusGeometry? borderRadius;
  final double? fontSize;
  final bool isLoading;
  final void Function()? onButtonTap;

  const CustomButton({
    super.key,
    required this.buttonText,
    this.buttonColor,
    this.textColor,
    this.useGradient = true,
    this.onButtonTap,
    this.borderRadius,
    this.fontSize,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTextColor = textColor ?? AppColors.darkInk;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(14.r);

    return InkWell(
      borderRadius: effectiveRadius as BorderRadius?,
      onTap: isLoading ? null : onButtonTap,
      child: Container(
        height: 52.h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: effectiveRadius,
          color: useGradient ? null : (buttonColor ?? AppColors.primary),
          gradient: useGradient
              ? const LinearGradient(
                  colors: [AppColors.primaryStart, AppColors.primaryEnd],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          boxShadow: [
            if (useGradient)
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.30),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  height: 22.h,
                  width: 22.w,
                  child: CircularProgressIndicator(
                    color: effectiveTextColor,
                    strokeWidth: 2.5,
                  ),
                )
              : Text(
                  buttonText,
                  maxLines: 1,
                  style: TextStyle(
                    color: effectiveTextColor,
                    fontSize: fontSize ?? 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}
