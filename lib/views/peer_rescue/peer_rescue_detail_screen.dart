import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/crisis_detection_service.dart';
import '../../widgets/glass_card.dart';
import 'peer_rescue_screen.dart';

class PeerRescueDetailScreen extends ConsumerStatefulWidget {
  final String requestId;
  const PeerRescueDetailScreen({super.key, required this.requestId});

  @override
  ConsumerState<PeerRescueDetailScreen> createState() =>
      _PeerRescueDetailScreenState();
}

class _PeerRescueDetailScreenState extends ConsumerState<PeerRescueDetailScreen> {
  final _replyCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final text = _replyCtrl.text.trim();
    if (text.isEmpty) return;
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    setState(() => _sending = true);
    try {
      await ref
          .read(firestoreServiceProvider)
          .createPeerRescueReply(requestId: widget.requestId, uid: uid, text: text);
      _replyCtrl.clear();
    } on CrisisContentBlockedException {
      if (mounted) await showPeerRescueCrisisDialog(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not send reply: $e'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _markResolved() async {
    try {
      await ref
          .read(firestoreServiceProvider)
          .resolvePeerRescueRequest(widget.requestId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not update: $e'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestAsync = ref.watch(peerRescueRequestProvider(widget.requestId));
    final repliesAsync = ref.watch(peerRescueRepliesProvider(widget.requestId));
    final isOwner =
        ref.watch(peerRescueIsMyRequestProvider(widget.requestId)).valueOrNull ??
        false;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary, size: 22),
          onPressed: () => context.canPop() ? context.pop() : context.go('/peer-rescue'),
        ),
        title: Text(
          'Request',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: requestAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Text('Could not load this request.', style: TextStyle(color: AppColors.rose)),
        ),
        data: (request) {
          if (request == null) {
            return Center(
              child: Text(
                'This request no longer exists.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  children: [
                    _RequestHeader(
                      request: request,
                      isOwner: isOwner,
                      onMarkResolved: _markResolved,
                    ),
                    const SizedBox(height: 24),
                    SectionHeader(title: 'Replies'),
                    repliesAsync.when(
                      loading: () => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                        ),
                      ),
                      error: (e, _) => Text(
                        'Could not load replies.',
                        style: TextStyle(color: AppColors.rose, fontSize: 12),
                      ),
                      data: (replies) {
                        if (replies.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              'No replies yet — be the first to help.',
                              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                            ),
                          );
                        }
                        return Column(
                          children: replies
                              .map(
                                (r) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _ReplyCard(requestId: widget.requestId, reply: r),
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (request.status == PeerRescueStatus.open) _ReplyInput(
                controller: _replyCtrl,
                sending: _sending,
                onSend: _sendReply,
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Request header ─────────────────────────────────────────────────────────

class _RequestHeader extends StatelessWidget {
  final PeerRescueRequest request;
  final bool isOwner;
  final VoidCallback onMarkResolved;

  const _RequestHeader({
    required this.request,
    required this.isOwner,
    required this.onMarkResolved,
  });

  @override
  Widget build(BuildContext context) {
    final accent = peerRescueCategoryColor(request.category);
    final resolved = request.status == PeerRescueStatus.resolved;

    return GlassCard(
      borderColor: accent.withAlpha(70),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryBadge(label: request.category, color: accent),
              const SizedBox(width: 8),
              if (resolved)
                CategoryBadge(
                  label: 'Resolved',
                  color: AppColors.emerald,
                  icon: Icons.check_circle_rounded,
                ),
              const Spacer(),
              if (request.id != null)
                ReportFlagButton(contentId: request.id!, contentType: 'request'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            request.text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.person_off_outlined, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 5),
              Text(
                'Anonymous Student',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 10),
              Text(
                peerRescueRelativeTime(request.createdAt),
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
          if (isOwner && !resolved) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onMarkResolved,
                icon: Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.emerald),
                label: Text('Mark as Resolved', style: TextStyle(color: AppColors.emerald)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.emerald.withAlpha(90)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Reply card ──────────────────────────────────────────────────────────────

class _ReplyCard extends ConsumerWidget {
  final String requestId;
  final PeerRescueReply reply;

  const _ReplyCard({required this.requestId, required this.reply});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reply.text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.person_off_outlined, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 5),
              Text(
                'Anonymous Student',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 10),
              Text(
                peerRescueRelativeTime(reply.createdAt),
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
              const Spacer(),
              ClickableCursor(
                child: GestureDetector(
                  onTap: () => ref
                      .read(firestoreServiceProvider)
                      .markPeerRescueReplyHelpful(requestId, reply.id),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.thumb_up_outlined, size: 14, color: AppColors.primaryLight),
                      const SizedBox(width: 4),
                      Text(
                        '${reply.helpfulCount}',
                        style: TextStyle(
                          color: AppColors.primaryLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              ReportFlagButton(contentId: reply.id, contentType: 'reply'),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Reply input bar ─────────────────────────────────────────────────────────

class _ReplyInput extends StatelessWidget {
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  const _ReplyInput({required this.controller, required this.sending, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).viewInsets.bottom),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Offer a hint…',
                  filled: true,
                  fillColor: AppColors.surfaceElevated,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ClickableCursor(
              child: GestureDetector(
                onTap: sending ? null : onSend,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: sending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
