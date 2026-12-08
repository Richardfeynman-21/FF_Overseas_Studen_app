import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../shared/widgets/app_chrome_controller.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../../../../shared/widgets/system_states.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/dual_mode_switcher.dart';
import '../widgets/quick_prompt_chips.dart';
import '../widgets/typing_indicator.dart';

class DualChatScreen extends ConsumerStatefulWidget {
  final String initialThread;

  const DualChatScreen({
    super.key,
    this.initialThread = 'ai',
  });

  @override
  ConsumerState<DualChatScreen> createState() => _DualChatScreenState();
}

class _DualChatScreenState extends ConsumerState<DualChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialThread != 'ai') {
        ref.read(chatProvider.notifier).switchThread(widget.initialThread);
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chatState = ref.watch(chatProvider);

    ref.listen(chatProvider, (prev, next) {
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        GlassToast.show(context,
            message: next.errorMessage!, type: GlassToastType.error);
      }
      if (next.successMessage != null &&
          next.successMessage != prev?.successMessage) {
        GlassToast.show(context,
            message: next.successMessage!, type: GlassToastType.success);
      }
      if (next.currentMessages.length != prev?.currentMessages.length ||
          next.isTyping != prev?.isTyping) {
        _scrollToBottom();
      }
    });

    final currentMessages = chatState.currentMessages;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isTestBinding =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');

    return AutoHideGlassScaffold(
      appBar: GlassAppBar(
        title: 'Messages & Support',
        subtitle: chatState.isAIMode ? 'AI Assistant' : 'Ms. Priya Sharma',
        showBrandLogo: false,
        trailingActions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 20),
            tooltip: 'Refresh Conversation',
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            onPressed: () {
              ref.read(chatProvider.notifier).loadMessages();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Compact Dual Mode Switcher
          DualModeSwitcher(
            activeThread: chatState.activeThread,
            aiUnreadCount: chatState.aiUnreadCount,
            counselorUnreadCount: chatState.counselorUnreadCount,
            onSwitchThread: (thread) {
              ref.read(chatProvider.notifier).switchThread(thread);
            },
          ),

          // 2. Chat Transcript Messages Stream
          Expanded(
            child: chatState.isLoading && currentMessages.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(12),
                    children: const [
                      GlassSkeletonCard(height: 84),
                      SizedBox(height: 12),
                      GlassSkeletonCard(height: 84),
                    ],
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    itemCount: currentMessages.length,
                    itemBuilder: (context, index) {
                      final msg = currentMessages[index];
                      return ChatMessageBubble(
                        key: ValueKey(msg.id),
                        message: msg,
                        onRequestCallback: ({required name, required phone}) =>
                            ref.read(chatProvider.notifier).requestCallback(
                                  counselorName: name,
                                  phone: phone,
                                ),
                      );
                    },
                  ),
          ),

          // 3. Typing Indicator
          if (chatState.isTyping)
            TypingIndicator(
              senderName:
                  chatState.isAIMode ? 'FF AI Assistant' : 'Ms. Priya Sharma',
            ),

          // 4. Quick Prompt Suggestion Chips
          QuickPromptChips(
            onSelectPrompt: (prompt) {
              _textController.clear();
              ref.read(chatProvider.notifier).sendMessage(prompt);
            },
          ),

          // 5. Floating Liquid Glass Composer Bar (auto-hides excess bottom margin when dock is hidden)
          ValueListenableBuilder<bool>(
            valueListenable: AppChromeController.instance.chromeVisible,
            builder: (context, chromeVisible, child) {
              final dockShowing = chromeVisible && !keyboardOpen;
              final bottomPad = keyboardOpen
                  ? 8.0
                  : (dockShowing ? bottomInset + 78.0 : bottomInset + 10.0);
              return AnimatedPadding(
                duration: (disableAnimations || isTestBinding)
                    ? Duration.zero
                    : DesignTokens.standardMotion,
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.fromLTRB(12, 4, 12, bottomPad),
                child: child,
              );
            },
            child: GlassCard(
              borderRadius: DesignTokens.radiusPill,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file_rounded, size: 20),
                    tooltip: 'Attach Document',
                    constraints:
                        const BoxConstraints(minWidth: 40, minHeight: 40),
                    onPressed: () => _handleAttachment(context),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      textCapitalization: TextCapitalization.sentences,
                      onTap: AppChromeController.instance.hideChrome,
                      decoration: InputDecoration(
                        hintText: chatState.isAIMode
                            ? 'Ask AI Advisor anything...'
                            : 'Message Ms. Priya Sharma...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 10),
                      ),
                      onSubmitted: (_) => _handleSend(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Semantics(
                    button: true,
                    label: 'Send message',
                    child: IconButton.filled(
                      onPressed: _handleSend,
                      icon: const Icon(Icons.send_rounded, size: 18),
                      constraints:
                          const BoxConstraints(minWidth: 40, minHeight: 40),
                      style: IconButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.sapphireBright
                            : AppColors.sapphireBlue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSend() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    ref.read(chatProvider.notifier).sendMessage(text);
  }

  void _handleAttachment(BuildContext context) {
    showGlassBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.description_outlined,
                color: AppColors.sapphireBlue),
            title: const Text('Share Document from Vault'),
            subtitle: const Text('Passport, SOP, LOR, Transcripts'),
            onTap: () {
              Navigator.of(ctx).pop();
              ref.read(chatProvider.notifier).sendMessage(
                  '[Attached Vault Document: Statement_of_Purpose_v2.pdf]');
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined,
                color: AppColors.secondaryDark),
            title: const Text('Share Image / Scorecard'),
            subtitle: const Text('IELTS / GRE test results screenshot'),
            onTap: () {
              Navigator.of(ctx).pop();
              ref.read(chatProvider.notifier).sendMessage(
                  '[Attached Image: IELTS_TRF_Official_Score.png]');
            },
          ),
        ],
      ),
    );
  }
}
