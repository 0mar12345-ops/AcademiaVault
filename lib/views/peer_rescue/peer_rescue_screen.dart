import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/crisis_detection_service.dart';
import '../../widgets/glass_card.dart';

// ─── Shared helpers (also used by the detail screen) ───────────────────────

String peerRescueRelativeTime(DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${(diff.inDays / 7).floor()}w ago';
}

Color peerRescueCategoryColor(String category) {
  final palette = [
    AppColors.primary,
    AppColors.teal,
    AppColors.emerald,
    AppColors.violet,
    AppColors.amber,
  ];
  return palette[category.hashCode.abs() % palette.length];
}

/// Shows the shared crisis response in a supportive, non-dismissive dialog —
/// used whenever a request or reply submission is blocked by
/// [CrisisDetectionService]. The content is never written to Firestore.
Future<void> showPeerRescueCrisisDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border),
      ),
      title: Row(
        children: [
          Icon(Icons.favorite_rounded, color: AppColors.rose, size: 20),
          const SizedBox(width: 10),
          Text(
            "Let's pause for a moment",
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Text(
          CrisisDetectionService.crisisResponse,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.6,
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('I understand'),
        ),
      ],
    ),
  );
}

/// A single "Report this content" confirmation, shared by requests and
/// replies. Writes to the write-only `peer_rescue_reports` collection.
Future<void> showPeerRescueReportDialog(
  BuildContext context,
  WidgetRef ref, {
  required String contentId,
  required String contentType,
}) async {
  final uid = ref.read(currentUidProvider);
  if (uid == null) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border),
      ),
      title: Text(
        'Report this content?',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Text(
        "We'll flag this for review. It stays visible while that happens.",
        style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            'Report',
            style: TextStyle(color: AppColors.rose, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return;

  try {
    await ref
        .read(firestoreServiceProvider)
        .reportPeerRescueContent(
          reportedContentId: contentId,
          reportedContentType: contentType,
          reportedByUid: uid,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Reported. Thanks for flagging it.'),
          backgroundColor: AppColors.emerald,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not submit report: $e'),
          backgroundColor: AppColors.rose,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class ReportFlagButton extends ConsumerWidget {
  final String contentId;
  final String contentType;

  const ReportFlagButton({
    super.key,
    required this.contentId,
    required this.contentType,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: () => showPeerRescueReportDialog(
          context,
          ref,
          contentId: contentId,
          contentType: contentType,
        ),
        child: Icon(Icons.flag_outlined, size: 16, color: AppColors.textMuted),
      ),
    );
  }
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class PeerRescueScreen extends ConsumerWidget {
  const PeerRescueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(peerRescueOpenRequestsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSubtitle(context),
                const SizedBox(height: 20),
                _buildRequestsList(context, requestsAsync),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAskForHelpSheet(context, ref),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ask for Help'),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      floating: true,
      snap: true,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textSecondary,
          size: 22,
        ),
        onPressed: () => context.canPop() ? context.pop() : context.go('/syndicates'),
      ),
      title: Text(
        'Peer Rescue',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.rose.withAlpha(25),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.volunteer_activism_rounded,
              size: 17,
              color: AppColors.rose,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Ask a quick question and get a hint from another student — '
              'your post stays anonymous to everyone but Vault.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsList(
    BuildContext context,
    AsyncValue<List<PeerRescueRequest>> requestsAsync,
  ) {
    if (requestsAsync.isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (requestsAsync.hasError) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Could not load requests.',
          style: TextStyle(color: AppColors.rose, fontSize: 12),
        ),
      );
    }

    final requests = requestsAsync.value ?? [];
    if (requests.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, size: 26, color: AppColors.textMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No open requests right now',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Be the first to ask for help below.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: requests
          .map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _RequestCard(request: r),
            ),
          )
          .toList(),
    );
  }

  static void _showAskForHelpSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _AskForHelpSheet(),
    );
  }
}

// ─── Request card ──────────────────────────────────────────────────────────

class _RequestCard extends StatelessWidget {
  final PeerRescueRequest request;
  const _RequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final accent = peerRescueCategoryColor(request.category);

    return GlowCard(
      glowColor: accent,
      onTap: () => context.push('/peer-rescue/${request.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryBadge(label: request.category, color: accent),
              const Spacer(),
              Text(
                peerRescueRelativeTime(request.createdAt),
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            request.text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.person_off_outlined, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 5),
              Text(
                'Anonymous Student',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Ask for Help bottom sheet ──────────────────────────────────────────────

class _AskForHelpSheet extends ConsumerStatefulWidget {
  const _AskForHelpSheet();

  @override
  ConsumerState<_AskForHelpSheet> createState() => _AskForHelpSheetState();
}

class _AskForHelpSheetState extends ConsumerState<_AskForHelpSheet> {
  final _formKey = GlobalKey<FormState>();
  final _textCtrl = TextEditingController();
  String _category = kPeerRescueCategories.first;
  bool _saving = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    setState(() => _saving = true);
    try {
      await ref
          .read(firestoreServiceProvider)
          .createPeerRescueRequest(
            uid: uid,
            text: _textCtrl.text.trim(),
            category: _category,
          );
      if (mounted) Navigator.of(context).pop();
    } on CrisisContentBlockedException {
      if (mounted) {
        Navigator.of(context).pop();
        await showPeerRescueCrisisDialog(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not post: $e'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomPad),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text('Ask for Help', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              "Your post is anonymous — other students won't see who asked.",
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kPeerRescueCategories.map((c) {
                final selected = c == _category;
                final accent = peerRescueCategoryColor(c);
                return ClickableCursor(
                  child: GestureDetector(
                    onTap: () => setState(() => _category = c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: selected ? accent.withAlpha(30) : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? accent.withAlpha(90) : AppColors.border,
                        ),
                      ),
                      child: Text(
                        c,
                        style: TextStyle(
                          color: selected ? accent : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _textCtrl,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
              maxLines: 4,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: "What do you need help with?",
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 56),
                  child: Icon(
                    Icons.help_outline_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                ),
                alignLabelWithHint: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Please describe your question.';
                if (v.trim().length < 6) return 'Add a bit more detail.';
                return null;
              },
            ),
            const SizedBox(height: 24),

            FilledButton(
              onPressed: _saving ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.primary.withAlpha(120),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Post anonymously', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
