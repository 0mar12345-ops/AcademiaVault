import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';

// ─── Provider ─────────────────────────────────────────────────────────────────

final _lorTokenProvider = StreamProvider.autoDispose.family<LorToken?, String>((
  ref,
  token,
) {
  return FirestoreService.instance.lorTokenStream(token);
});

// ─── Screen ──────────────────────────────────────────────────────────────────

class TeacherPortalScreen extends ConsumerWidget {
  final String token;
  const TeacherPortalScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lorAsync = ref.watch(_lorTokenProvider(token));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: lorAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              'Could not load this request: $e',
              style: TextStyle(color: AppColors.rose, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (lor) {
          if (lor == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'This link is invalid or has expired.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (lor.isGenerating) {
            return _GeneratingState(lor: lor);
          }
          return _PortalBody(lor: lor, token: token);
        },
      ),
    );
  }
}

// ─── Still generating ────────────────────────────────────────────────────────

class _GeneratingState extends StatelessWidget {
  final LorToken lor;
  const _GeneratingState({required this.lor});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
              const SizedBox(height: 20),
              Text(
                'Preparing your request from ${lor.studentName}…',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Generating the briefing pack and LOR draft. Refresh in a moment.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Portal body ─────────────────────────────────────────────────────────────

class _PortalBody extends ConsumerStatefulWidget {
  final LorToken lor;
  final String token;
  const _PortalBody({required this.lor, required this.token});

  @override
  ConsumerState<_PortalBody> createState() => _PortalBodyState();
}

class _PortalBodyState extends ConsumerState<_PortalBody> {
  late TextEditingController _draftCtrl;
  bool _signing = false;

  @override
  void initState() {
    super.initState();
    _draftCtrl = TextEditingController(text: widget.lor.lorDraft ?? '');
  }

  @override
  void didUpdateWidget(_PortalBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lor.lorDraft != widget.lor.lorDraft &&
        _draftCtrl.text.isEmpty) {
      _draftCtrl.text = widget.lor.lorDraft ?? '';
    }
  }

  @override
  void dispose() {
    _draftCtrl.dispose();
    super.dispose();
  }

  Future<void> _signLor() async {
    final confirmed = await _showSignDialog();
    if (confirmed == null || confirmed.isEmpty) return;
    if (!mounted) return;

    setState(() => _signing = true);
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      await FirestoreService.instance.updateLorToken(widget.token, {
        'teacherSignedName': confirmed,
        'signedAt': now,
        'status': 'approved',
        'lorDraft': _draftCtrl.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Letter digitally signed and approved.'),
            backgroundColor: AppColors.emerald,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not sign: $e'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() => _signing = false);
      }
    }
  }

  Future<String?> _showSignDialog() {
    final ctrl = TextEditingController(text: widget.lor.teacherName);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.border),
        ),
        title: Text(
          'Confirm Digital Signature',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Type your full name exactly as it should appear on the letter.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
              decoration: const InputDecoration(hintText: 'Full name'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.emerald,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Approve & Sign',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lor = widget.lor;
    final fmt = DateFormat('d MMMM yyyy');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App bar
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: lor.isApproved
                                ? AppColors.emerald.withAlpha(20)
                                : AppColors.primaryGlow,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: lor.isApproved
                                  ? AppColors.emerald.withAlpha(60)
                                  : AppColors.primary.withAlpha(60),
                            ),
                          ),
                          child: Text(
                            lor.isApproved ? '✓ APPROVED' : 'PENDING SIGNATURE',
                            style: TextStyle(
                              color: lor.isApproved
                                  ? AppColors.emerald
                                  : AppColors.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Letter of Recommendation',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Student: ${lor.studentName} · Context: ${lor.context}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    if (lor.isApproved && lor.teacherSignedName != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            color: AppColors.emerald,
                            size: 14,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Signed by ${lor.teacherSignedName} · '
                            '${lor.signedAt != null ? fmt.format(lor.signedAt!) : ""}',
                            style: TextStyle(
                              color: AppColors.emerald,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Briefing Pack
                  if (lor.briefingPack?.isNotEmpty == true) ...[
                    _PortalLabel(
                      'Context Briefing Pack',
                      icon: Icons.info_outline_rounded,
                      color: AppColors.teal,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.teal.withAlpha(60)),
                      ),
                      child: Text(
                        lor.briefingPack!,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // LOR Draft
                  _PortalLabel(
                    'Letter Draft',
                    icon: Icons.edit_document,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Review and edit the draft below before signing.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _draftCtrl,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        height: 1.65,
                      ),
                      maxLines: null,
                      enabled: !lor.isApproved,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.all(14),
                        border: InputBorder.none,
                        hintText: 'LOR draft will appear here…',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sign button (only if pending)
                  if (!lor.isApproved)
                    FilledButton.icon(
                      onPressed: _signing ? null : _signLor,
                      icon: _signing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.verified_rounded, size: 18),
                      label: Text(
                        _signing ? 'Signing…' : 'Approve & Digitally Sign',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        disabledBackgroundColor: AppColors.emerald.withAlpha(
                          120,
                        ),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                  if (lor.isApproved) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withAlpha(15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.emerald.withAlpha(60),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.emerald,
                            size: 20,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'This letter has been approved and digitally signed. Thank you.',
                              style: TextStyle(
                                color: AppColors.emerald,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortalLabel extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  const _PortalLabel(this.text, {required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Text(
          text.toUpperCase(),
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}
