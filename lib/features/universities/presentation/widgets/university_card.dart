import 'package:flutter/material.dart';

import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/country_flag.dart';
import '../../../../shared/widgets/glass_card.dart';

/// Computes a deterministic student-profile match percentage for a university.
int computeUniversityMatchPercent(University university) {
  switch (university.id) {
    case 'uni-imperial':
      return 94;
    case 'uni-toronto':
      return 91;
    case 'uni-tum':
      return 89;
    case 'uni-melbourne':
      return 86;
    default:
      final rankOffset = (university.rankingNumeric - 1).clamp(0, 60) ~/ 4;
      return (96 - rankOffset).clamp(82, 97);
  }
}

/// Crisp rounded university crest thumbnail with asset lookup and
/// gradient + country emblem fallback.
class UniversityCrestAvatar extends StatelessWidget {
  final University university;
  final double size;
  final double borderRadius;

  const UniversityCrestAvatar({
    super.key,
    required this.university,
    this.size = 52,
    this.borderRadius = 16,
  });

  String? _resolveCrestAsset() {
    final lower = university.name.toLowerCase();
    if (lower.contains('imperial')) {
      return 'assets/images/imperial_crest.jpg';
    }
    if (lower.contains('toronto')) {
      return 'assets/images/toronto_crest.jpg';
    }
    if (lower.contains('munich') || lower.contains('tum')) {
      return 'assets/images/tum_crest.jpg';
    }
    if (lower.contains('melbourne')) {
      return 'assets/images/melbourne_crest.jpg';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final assetPath = _resolveCrestAsset();
    final radius = BorderRadius.circular(borderRadius);

    if (assetPath != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: isDark
                ? AppColors.borderDark
                : Colors.white.withValues(alpha: 0.9),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
              (borderRadius - 1.5).clamp(4.0, borderRadius)),
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildFallbackAvatar(isDark, radius),
          ),
        ),
      );
    }

    return _buildFallbackAvatar(isDark, radius);
  }

  Widget _buildFallbackAvatar(bool isDark, BorderRadius radius) {
    final label = university.shortName.isNotEmpty
        ? university.shortName
        : university.name;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: _getGradient(university.logoGradient),
              borderRadius: radius,
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.16)
                    : Colors.white.withValues(alpha: 0.85),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              _getInitials(label),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.31,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  width: 1,
                ),
              ),
              child: CountryFlag(
                countryCode: university.countryCode,
                size: (size * 0.24).clamp(10.0, 14.0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials(String text) {
    final parts = text.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (text.isNotEmpty) {
      return text.substring(0, text.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'FF';
  }

  LinearGradient _getGradient(String token) {
    if (token.contains('amber') || token.contains('yellow')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
      );
    }
    if (token.contains('teal') || token.contains('emerald')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
      );
    }
    if (token.contains('blue') || token.contains('indigo')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF003D87), Color(0xFF0A58CA)],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
    );
  }
}

/// Liquid Glass University Card matching the Stitch Universities Explorer.
class UniversityCard extends StatefulWidget {
  final University university;
  final bool isShortlisted;
  final bool isComparing;
  final VoidCallback? onTap;
  final VoidCallback? onToggleShortlist;
  final VoidCallback? onToggleCompare;

  const UniversityCard({
    super.key,
    required this.university,
    this.isShortlisted = false,
    this.isComparing = false,
    this.onTap,
    this.onToggleShortlist,
    this.onToggleCompare,
  });

  @override
  State<UniversityCard> createState() => _UniversityCardState();
}

class _UniversityCardState extends State<UniversityCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final university = widget.university;
    final matchPercent = computeUniversityMatchPercent(university);

    return AnimatedScale(
      scale: _isPressed && !disableAnimations ? 0.985 : 1.0,
      duration: DesignTokens.fastMotion,
      curve: DesignTokens.springCurve,
      child: Listener(
        onPointerDown: (_) {
          if (!disableAnimations && mounted) {
            setState(() => _isPressed = true);
          }
        },
        onPointerUp: (_) {
          if (_isPressed && mounted) {
            setState(() => _isPressed = false);
          }
        },
        onPointerCancel: (_) {
          if (_isPressed && mounted) {
            setState(() => _isPressed = false);
          }
        },
        child: GlassCard(
          onTap: widget.onTap,
          enableBlur: false,
          borderRadius: DesignTokens.radiusCard,
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 14),
          borderColor: widget.isShortlisted
              ? AppColors.secondary.withValues(alpha: isDark ? 0.55 : 0.65)
              : null,
          borderWidth: widget.isShortlisted ? 1.4 : 1.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Logo crest/avatar, Name, Location, Badges & Shortlist button
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UniversityCrestAvatar(
                    university: university,
                    size: 52,
                    borderRadius: 16,
                  ),
                  const SizedBox(width: 12),

                  // Title, Location, QS Rank & Match %
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          university.name,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            CountryFlag(
                              countryCode: university.countryCode,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${university.city}, ${university.country}',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _buildRankBadge(university.ranking, isDark),
                            _buildMatchPill(matchPercent, isDark),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 4),

                  // Shortlist Bookmark Button (48px accessible tap target)
                  Semantics(
                    button: true,
                    toggled: widget.isShortlisted,
                    label: widget.isShortlisted
                        ? 'Remove ${university.name} from shortlist'
                        : 'Shortlist ${university.name}',
                    child: InkWell(
                      onTap: widget.onToggleShortlist,
                      borderRadius:
                          BorderRadius.circular(DesignTokens.radiusPill),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        child: Center(
                          child: AnimatedContainer(
                            duration: DesignTokens.fastMotion,
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: widget.isShortlisted
                                  ? AppColors.secondary.withValues(
                                      alpha: isDark ? 0.22 : 0.14)
                                  : (isDark
                                      ? AppColors.surfaceElevatedDark
                                          .withValues(alpha: 0.7)
                                      : Colors.white.withValues(alpha: 0.72)),
                              border: Border.all(
                                color: widget.isShortlisted
                                    ? AppColors.secondary
                                        .withValues(alpha: 0.55)
                                    : (isDark
                                        ? AppColors.borderDark
                                        : Colors.white.withValues(alpha: 0.9)),
                              ),
                            ),
                            child: Icon(
                              widget.isShortlisted
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: widget.isShortlisted
                                  ? (isDark
                                      ? AppColors.secondaryLight
                                      : AppColors.secondaryDark)
                                  : (isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight),
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),
              Divider(
                height: 1,
                color: isDark
                    ? AppColors.borderDark.withValues(alpha: 0.8)
                    : AppColors.borderLight.withValues(alpha: 0.75),
              ),
              const SizedBox(height: 12),

              // Stats Strip: Annual Tuition, Acceptance Rate & Programs/Intakes
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildMetric(
                      label: 'Annual Tuition',
                      value: university.tuitionRange,
                      isDark: isDark,
                      tabular: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: _buildMetric(
                      label: 'Acceptance',
                      value: university.acceptanceRate,
                      isDark: isDark,
                      tabular: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: _buildMetric(
                      label: 'Programs',
                      value: '${university.programsCount}+',
                      isDark: isDark,
                      tabular: true,
                    ),
                  ),
                ],
              ),

              // Courses Preview Tags
              if (university.courses.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final course in university.courses.take(2))
                      Container(
                        constraints: const BoxConstraints(maxWidth: 240),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surfaceElevatedDark
                                  .withValues(alpha: 0.65)
                              : Colors.white.withValues(alpha: 0.68),
                          borderRadius:
                              BorderRadius.circular(DesignTokens.radiusPill),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight.withValues(alpha: 0.9),
                          ),
                        ),
                        child: Text(
                          course.courseName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    if (university.courses.length > 2)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.trustTeal
                              .withValues(alpha: isDark ? 0.18 : 0.10),
                          borderRadius:
                              BorderRadius.circular(DesignTokens.radiusPill),
                        ),
                        child: Text(
                          '+${university.courses.length - 2} more',
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.trustTealBright
                                : AppColors.trustTealDark,
                          ),
                        ),
                      ),
                  ],
                ),
              ],

              const SizedBox(height: 12),

              // Action Row: Compare Toggle (Compare / Added) & Explore Programs CTA
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // Compare Toggle Button ('Compare' / 'Added')
                    Semantics(
                      button: true,
                      toggled: widget.isComparing,
                      label: widget.isComparing
                          ? 'Remove ${university.name} from comparison'
                          : 'Add ${university.name} to comparison',
                      child: InkWell(
                        onTap: widget.onToggleCompare,
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusPill),
                        child: AnimatedContainer(
                          duration: DesignTokens.fastMotion,
                          constraints: const BoxConstraints(minHeight: 38),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: widget.isComparing
                                ? (isDark
                                    ? AppColors.sapphireBright
                                    : AppColors.primary)
                                : (isDark
                                    ? AppColors.surfaceElevatedDark
                                        .withValues(alpha: 0.65)
                                    : Colors.white.withValues(alpha: 0.72)),
                            borderRadius:
                                BorderRadius.circular(DesignTokens.radiusPill),
                            border: Border.all(
                              color: widget.isComparing
                                  ? (isDark
                                      ? AppColors.sapphireBright
                                      : AppColors.primary)
                                  : (isDark
                                      ? AppColors.borderDark
                                      : AppColors.borderLight),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.isComparing
                                    ? Icons.check_rounded
                                    : Icons.compare_arrows_rounded,
                                size: 15,
                                color: widget.isComparing
                                    ? Colors.white
                                    : (isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                widget.isComparing ? 'Added' : 'Compare',
                                style: AppTextStyles.labelSmall.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: widget.isComparing
                                      ? Colors.white
                                      : (isDark
                                          ? AppColors.textPrimaryDark
                                          : AppColors.textPrimaryLight),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Explore Programs CTA
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Explore Programs',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: isDark
                                ? AppColors.trustTealBright
                                : AppColors.sapphireBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: isDark
                              ? AppColors.trustTealBright
                              : AppColors.sapphireBlue,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRankBadge(String ranking, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: isDark ? 0.18 : 0.14),
        borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: isDark ? 0.45 : 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.military_tech_rounded,
            color: isDark ? AppColors.secondaryLight : AppColors.secondaryDark,
            size: 13,
          ),
          const SizedBox(width: 3),
          Text(
            ranking,
            style: AppTextStyles.labelSmall.copyWith(
              fontSize: 11,
              color:
                  isDark ? AppColors.secondaryLight : AppColors.secondaryDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchPill(int matchPercent, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        gradient: isDark
            ? LinearGradient(
                colors: [
                  AppColors.trustTeal.withValues(alpha: 0.32),
                  AppColors.trustTealDark.withValues(alpha: 0.24),
                ],
              )
            : AppColors.trustGradient,
        borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
        border: isDark
            ? Border.all(
                color: AppColors.trustTealBright.withValues(alpha: 0.4))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isDark ? AppColors.trustTealBright : Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            '$matchPercent% Match',
            style: AppTextStyles.labelSmall.copyWith(
              fontSize: 11,
              color: isDark ? AppColors.trustTealBright : Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetric({
    required String label,
    required String value,
    required bool isDark,
    bool tabular = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
            fontSize: 11,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.labelSmall.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            fontFeatures:
                tabular ? const [FontFeature.tabularFigures()] : null,
            color:
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
