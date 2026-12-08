import 'package:flutter/material.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/glass_card.dart';
import 'embedded_chat_widgets.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final Future<void> Function({required String name, required String phone})?
      onRequestCallback;

  const ChatMessageBubble({
    super.key,
    required this.message,
    this.onRequestCallback,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isStudent = message.isFromStudent;
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.80;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: Row(
        mainAxisAlignment:
            isStudent ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isStudent) ...[
            _buildAvatar(message, isDark),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: isStudent
                  ? _buildStudentBubble(isDark)
                  : _buildIncomingGlassBubble(isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentBubble(bool isDark) {
    final bubbleColor =
        isDark ? AppColors.sapphireBright : AppColors.sapphireBlue;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.sapphireBright, AppColors.sapphireBlue]
              : [AppColors.sapphireBlue, const Color(0xFF0A58CA)],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
          bottomLeft: Radius.circular(22),
          bottomRight: Radius.circular(6),
        ),
        boxShadow: [
          BoxShadow(
            color: bubbleColor.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _buildBubbleContent(isStudent: true, isDark: isDark),
    );
  }

  Widget _buildIncomingGlassBubble(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
          bottomLeft: Radius.circular(6),
          bottomRight: Radius.circular(22),
        ),
        boxShadow: isDark
            ? DesignTokens.glassShadowDark()
            : DesignTokens.glassShadowLight(),
      ),
      child: GlassCard(
        enableBlur: false,
        borderRadius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        customShadow: const [],
        child: _buildBubbleContent(isStudent: false, isDark: isDark),
      ),
    );
  }

  Widget _buildBubbleContent({
    required bool isStudent,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment:
          isStudent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isStudent) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  message.senderName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.trustTealBright
                        : AppColors.sapphireBlue,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
        Text(
          message.content,
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: 14,
            height: 1.45,
            color: isStudent
                ? Colors.white
                : (isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight),
          ),
        ),
        if (message.embeddedWidgetType != null) ...[
          EmbeddedChatWidget(
            widgetType: message.embeddedWidgetType!,
            payload: message.widgetPayload,
            onRequestCallback: onRequestCallback,
          ),
        ],
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatTime(message.timestamp),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isStudent
                    ? const Color(0xFFE0F2FE)
                    : (isDark
                        ? AppColors.textMutedDark
                        : AppColors.textSecondaryLight),
              ),
            ),
            if (isStudent) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.done_all_rounded,
                size: 14,
                color: message.isRead
                    ? AppColors.trustTealBright
                    : Colors.white70,
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildAvatar(ChatMessage msg, bool isDark) {
    if (msg.senderRole == 'ai') {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: isDark ? AppColors.sapphireBright : AppColors.sapphireBlue,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? AppColors.borderDark : Colors.white,
            width: 1.5,
          ),
        ),
        child: const Icon(
          Icons.auto_awesome_rounded,
          color: Colors.white,
          size: 15,
        ),
      );
    }

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark ? AppColors.borderDark : Colors.white,
          width: 1.5,
        ),
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/priya_avatar.jpg',
          width: 30,
          height: 30,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.primarySubtle,
            alignment: Alignment.center,
            child: const Text(
              'PS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.sapphireBlue,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour =
        time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final ampm = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }
}
