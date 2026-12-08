import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_button.dart';

class ReferralCodeCard extends StatelessWidget {
  final String referralCode;
  final String referralUrl;
  final bool isCopied;
  final ValueChanged<bool> onCopy;

  const ReferralCodeCard({
    super.key,
    required this.referralCode,
    required this.referralUrl,
    required this.isCopied,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF0A58CA), const Color(0xFF0F172A)]
              : [AppColors.sapphireBlue, const Color(0xFF0A58CA)],
        ),
        borderRadius: BorderRadius.circular(DesignTokens.radiusHeroCard),
        border: Border.all(
          color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.35),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.sapphireBlue.withValues(alpha: 0.26),
            blurRadius: 24,
            offset: const Offset(0, 10),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: AppColors.secondaryLight,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Referral Code',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Share with friends applying through FF Overseas.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFE0F2FE),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Frosted Code Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.30),
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EXCLUSIVE CODE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white70,
                          fontSize: 9.5,
                          letterSpacing: 1.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        referralCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _handleCopy(context),
                    borderRadius:
                        BorderRadius.circular(DesignTokens.radiusPill),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 40),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isCopied
                            ? AppColors.trustTeal
                            : AppColors.secondary,
                        borderRadius:
                            BorderRadius.circular(DesignTokens.radiusPill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCopied
                                ? Icons.check_rounded
                                : Icons.content_copy_rounded,
                            size: 15,
                            color:
                                isCopied ? Colors.white : AppColors.primaryDark,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isCopied ? 'Copied' : 'Copy',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: isCopied
                                  ? Colors.white
                                  : AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Share Trigger Button
          GlassButton(
            label: 'Share Referral Link',
            icon: Icons.share_rounded,
            variant: GlassButtonVariant.secondary,
            onPressed: () => _handleShare(context),
          ),
        ],
      ),
    );
  }

  void _handleCopy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: referralCode));
    onCopy(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Referral code "$referralCode" copied to clipboard!'),
        backgroundColor: AppColors.trustTeal,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      onCopy(false);
    });
  }

  Future<void> _handleShare(BuildContext context) async {
    final shareText =
        'Hey! I am using Fly & Flourish Overseas for my master\'s applications abroad. Use my referral code *$referralCode* to get a free visa mock interview and fee waiver on enrollment: $referralUrl';
    try {
      await Share.share(
        shareText,
        subject: 'Join me on Fly & Flourish Overseas!',
      );
    } catch (_) {
      Clipboard.setData(ClipboardData(text: shareText));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Referral invitation message copied to clipboard!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
