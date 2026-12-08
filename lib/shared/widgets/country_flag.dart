import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/theme/text_styles.dart';

/// Renders a country flag from ISO 3166-1 alpha-2 code using Unicode regional indicator symbols
class CountryFlag extends StatelessWidget {
  final String countryCode;
  final double size;
  final bool showName;
  final String? customName;
  final TextStyle? nameStyle;

  const CountryFlag({
    super.key,
    required this.countryCode,
    this.size = 20,
    this.showName = false,
    this.customName,
    this.nameStyle,
  });

  @override
  Widget build(BuildContext context) {
    final flagString = _countryCodeToEmoji(countryCode);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget flagWidget;
    if (flagString.isNotEmpty) {
      flagWidget = Text(
        flagString,
        style: TextStyle(
          fontSize: size,
          height: 1.1,
        ),
      );
    } else {
      flagWidget = Container(
        width: size * 1.2,
        height: size * 0.9,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.surfaceSecondaryDark
              : AppColors.surfaceSecondaryLight,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 0.8,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.flag_outlined,
          size: size * 0.7,
          color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
        ),
      );
    }

    if (!showName) {
      return flagWidget;
    }

    final name = customName ?? _getCountryName(countryCode);
    final defaultStyle = AppTextStyles.bodyMedium.copyWith(
      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      fontWeight: FontWeight.w500,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        flagWidget,
        const SizedBox(width: 8),
        Text(
          name,
          style: nameStyle ?? defaultStyle,
        ),
      ],
    );
  }

  /// Convert 2-letter ISO code to Unicode flag emoji
  static String _countryCodeToEmoji(String code) {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.length != 2) {
      return '';
    }

    final firstChar = cleanCode.codeUnitAt(0);
    final secondChar = cleanCode.codeUnitAt(1);

    // ASCII 'A' is 65, 'Z' is 90
    if (firstChar < 65 ||
        firstChar > 90 ||
        secondChar < 65 ||
        secondChar > 90) {
      return '';
    }

    // Regional indicator symbol letter A is 0x1F1E6
    final firstIndicator = 0x1F1E6 + (firstChar - 65);
    final secondIndicator = 0x1F1E6 + (secondChar - 65);

    return String.fromCharCode(firstIndicator) +
        String.fromCharCode(secondIndicator);
  }

  /// Get country name from standard ISO code
  static String _getCountryName(String code) {
    final cleanCode = code.trim().toUpperCase();
    const countryNames = {
      'US': 'United States',
      'GB': 'United Kingdom',
      'UK': 'United Kingdom',
      'CA': 'Canada',
      'AU': 'Australia',
      'DE': 'Germany',
      'IE': 'Ireland',
      'NZ': 'New Zealand',
      'SG': 'Singapore',
      'FR': 'France',
      'IT': 'Italy',
      'NL': 'Netherlands',
      'SE': 'Sweden',
      'CH': 'Switzerland',
      'JP': 'Japan',
      'KR': 'South Korea',
      'AE': 'UAE',
      'IN': 'India',
    };

    return countryNames[cleanCode] ?? cleanCode;
  }
}
