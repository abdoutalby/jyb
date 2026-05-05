import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:jyb_app/core/theme/app_theme.dart';

// ============================================
// TEXT WIDGETS
// ============================================

class JybText extends StatelessWidget {
  final String text;
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextDecoration? decoration;

  const JybText(
    this.text, {
    Key? key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.decoration,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        color: color ?? AppTheme.textPrimary,
        fontSize: fontSize ?? 14,
        fontWeight: fontWeight ?? FontWeight.normal,
        decoration: decoration,
      ),
    );
  }
}

// ============================================
// BUTTON WIDGETS
// ============================================

class JybPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isEnabled;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? textColor;
  final double? borderRadius;
  final IconData? prefixIcon;
  final IconData? suffixIcon;

  const JybPrimaryButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.width,
    this.height = 50,
    this.backgroundColor,
    this.textColor,
    this.borderRadius = 12,
    this.prefixIcon,
    this.suffixIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: (isEnabled && !isLoading) ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppTheme.primaryColor,
          foregroundColor: textColor ?? Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius!),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (prefixIcon != null) ...[
                    Icon(prefixIcon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  JybText(
                    text,
                    color: textColor ?? Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  if (suffixIcon != null) ...[
                    const SizedBox(width: 8),
                    Icon(suffixIcon, size: 20),
                  ],
                ],
              ),
      ),
    );
  }
}

class JybSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isEnabled;
  final double? width;
  final double? height;
  final Color? borderColor;
  final Color? textColor;
  final double? borderRadius;

  const JybSecondaryButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isEnabled = true,
    this.width,
    this.height = 50,
    this.borderColor,
    this.textColor,
    this.borderRadius = 12,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: isEnabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: borderColor ?? AppTheme.primaryColor,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius!),
          ),
        ),
        child: JybText(
          text,
          color: textColor ?? AppTheme.primaryColor,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
    );
  }
}

// ============================================
// SPACING WIDGETS
// ============================================

class JybVerticalSpace extends StatelessWidget {
  final double height;
  const JybVerticalSpace(this.height, {Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}

class JybHorizontalSpace extends StatelessWidget {
  final double width;
  const JybHorizontalSpace(this.width, {Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) => SizedBox(width: width);
}

// ============================================
// FORM WIDGETS
// ============================================
class JybTextField extends StatelessWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final VoidCallback? onSuffixTap;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final int? maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final String? initialValue;
  final String? errorText;

  const JybTextField({
    Key? key,
    this.label,
    this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.validator,
    this.onSuffixTap,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.enabled = true,
    this.onChanged,
    this.initialValue,
    this.errorText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          JybText(
            label!,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
          ),
          const JybVerticalSpace(8),
        ],
        TextFormField(
          controller: controller,
          initialValue: initialValue,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          maxLines: maxLines,
          enabled: enabled,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: AppTheme.textHint)
                : null,
            suffixIcon: suffixIcon != null
                ? GestureDetector(
                    onTap: onSuffixTap,
                    child: Icon(suffixIcon, color: AppTheme.textHint),
                  )
                : null,
            errorText: errorText,
          ),
        ),
      ],
    );
  }
}
// ============================================
// LOADING WIDGETS
// ============================================

class JybLoadingIndicator extends StatelessWidget {
  final Color? color;
  final double size;

  const JybLoadingIndicator({Key? key, this.color, this.size = 24})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: color ?? AppTheme.primaryColor,
        ),
      ),
    );
  }
}

// ============================================
// DIALOG WIDGETS
// ============================================

class JybDialog {
  static void showSuccess({
    required String title,
    required String message,
    VoidCallback? onConfirm,
  }) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Iconsax.tick_circle,
                color: AppTheme.successColor,
                size: 60,
              ),
              const JybVerticalSpace(16),
              JybText(
                title,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.center,
              ),
              const JybVerticalSpace(8),
              JybText(
                message,
                textAlign: TextAlign.center,
                color: AppTheme.textSecondary,
              ),
              const JybVerticalSpace(24),
              JybPrimaryButton(
                text: 'OK',
                onPressed: () {
                  Get.back();
                  onConfirm?.call();
                },
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  static void showError({
    required String message,
    String? title,
    VoidCallback? onRetry,
  }) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Iconsax.warning_2,
                color: AppTheme.errorColor,
                size: 60,
              ),
              const JybVerticalSpace(16),
              JybText(
                title ?? 'Error',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.center,
              ),
              const JybVerticalSpace(8),
              JybText(
                message,
                textAlign: TextAlign.center,
                color: AppTheme.textSecondary,
              ),
              const JybVerticalSpace(24),
              Row(
                children: [
                  Expanded(
                    child: JybSecondaryButton(
                      text: 'Cancel',
                      onPressed: () => Get.back(),
                    ),
                  ),
                  if (onRetry != null) ...[
                    const JybHorizontalSpace(12),
                    Expanded(
                      child: JybPrimaryButton(
                        text: 'Retry',
                        onPressed: () {
                          Get.back();
                          onRetry();
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showLoading({String? message}) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const JybLoadingIndicator(),
                if (message != null) ...[
                  const JybVerticalSpace(16),
                  JybText(message),
                ],
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  static void hideLoading() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }
}
