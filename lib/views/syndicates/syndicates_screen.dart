import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/glass_card.dart';

// ─── Colour + icon deterministically derived from syndicate name ──────────────

Color _accentFor(Syndicate s) {
  final palette = [
    AppColors.primary,
    AppColors.teal,
    AppColors.emerald,
    AppColors.violet,
    AppColors.amber,
  ];
  return palette[s.name.hashCode.abs() % palette.length];
}

IconData _iconFor(Syndicate s) {
  const icons = [
    Icons.group_rounded,
    Icons.auto_awesome_rounded,
    Icons.bolt_rounded,
    Icons.science_rounded,
    Icons.code_rounded,
    Icons.edit_document,
  ];
  return icons[s.name.hashCode.abs() % icons.length];
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class SyndicatesScreen extends ConsumerWidget {
  const SyndicatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);
    final syndicatesAsync = ref.watch(syndicatesProvider);

    final all = syndicatesAsync.valueOrNull ?? [];
    final mine = all
        .where((s) => uid != null && s.memberUids.contains(uid))
        .toList();
    final discover = all
        .where((s) => uid == null || !s.memberUids.contains(uid))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _AppBar(myCount: mine.length),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Peer Rescue entry point ────────────────────────────────────
                _PeerRescueBanner(onTap: () => context.push('/peer-rescue')),
                const SizedBox(height: 24),

                // ── My Syndicates ─────────────────────────────────────────────
                const SectionHeader(title: 'My Syndicates'),
                _MySection(
                  asyncValue: syndicatesAsync,
                  mine: mine,
                  uid: uid,
                  ref: ref,
                ),
                const SizedBox(height: 28),

                // ── Discover ──────────────────────────────────────────────────
                if (syndicatesAsync.hasValue && discover.isNotEmpty) ...[
                  const SectionHeader(title: 'Discover'),
                  ...discover.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _SyndicateCard(
                        syndicate: s,
                        isMember: false,
                        onAction: () => _join(context, ref, uid, s),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],

                // ── Create button ─────────────────────────────────────────────
                _CreateButton(onTap: () => _showCreateSheet(context, ref)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Actions ───────────────────────────────────────────────────────────────

  static Future<void> _join(
    BuildContext context,
    WidgetRef ref,
    String? uid,
    Syndicate s,
  ) async {
    if (uid == null || s.id == null) return;
    try {
      await ref.read(firestoreServiceProvider).joinSyndicate(uid, s.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Joined ${s.name}'),
            backgroundColor: AppColors.emerald,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not join: $e'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  static Future<void> _leave(
    BuildContext context,
    WidgetRef ref,
    String? uid,
    Syndicate s,
  ) async {
    if (uid == null || s.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.border),
        ),
        title: Text(
          'Leave syndicate?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'You will be removed from "${s.name}". You can rejoin later from Discover.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Leave',
              style: TextStyle(
                color: AppColors.rose,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(firestoreServiceProvider).leaveSyndicate(uid, s.id!);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not leave: $e'),
            backgroundColor: AppColors.rose,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  static void _showCreateSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _CreateSyndicateSheet(),
    );
  }
}

// ─── Peer Rescue banner ────────────────────────────────────────────────────
// Distinct feature, distinct route — this is just a thematic entry point
// alongside Syndicates, not a merge of the two.

class _PeerRescueBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _PeerRescueBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      glowColor: AppColors.rose,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.rose.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.rose.withAlpha(60)),
            ),
            child: Icon(
              Icons.volunteer_activism_rounded,
              size: 22,
              color: AppColors.rose,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ask for Help', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  'Post an anonymous question and get a hint from a peer.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

// ─── App bar ─────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  final int myCount;
  const _AppBar({required this.myCount});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      floating: true,
      snap: true,
      toolbarHeight: 64,
      flexibleSpace: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Peer Syndicates',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.group_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    myCount == 1 ? '1 joined' : '$myCount joined',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── My Syndicates section ────────────────────────────────────────────────────

class _MySection extends StatelessWidget {
  final AsyncValue<List<Syndicate>> asyncValue;
  final List<Syndicate> mine;
  final String? uid;
  final WidgetRef ref;

  const _MySection({
    required this.asyncValue,
    required this.mine,
    required this.uid,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    if (asyncValue.isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (asyncValue.hasError) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Could not load syndicates.',
          style: TextStyle(color: AppColors.rose, fontSize: 12),
        ),
      );
    }

    if (mine.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.group_add_rounded, size: 26, color: AppColors.textMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "You haven't joined any syndicates yet",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Create one below or join one from the Discover section.',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: mine
          .map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SyndicateCard(
                syndicate: s,
                isMember: true,
                onAction: () => SyndicatesScreen._leave(context, ref, uid, s),
              ),
            ),
          )
          .toList(),
    );
  }
}

// ─── Syndicate card ───────────────────────────────────────────────────────────

class _SyndicateCard extends StatelessWidget {
  final Syndicate syndicate;
  final bool isMember;
  final VoidCallback onAction;

  const _SyndicateCard({
    required this.syndicate,
    required this.isMember,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final accent = _accentFor(syndicate);
    final icon = _iconFor(syndicate);
    final fmt = DateFormat('d MMM yyyy');

    return GlowCard(
      glowColor: accent,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withAlpha(60)),
                ),
                child: Icon(icon, size: 22, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      syndicate.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.group_rounded,
                          size: 11,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          syndicate.memberCount == 1
                              ? '1 member'
                              : '${syndicate.memberCount} members',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Join / Leave button
              ClickableCursor(
                child: GestureDetector(
                  onTap: onAction,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isMember
                          ? AppColors.rose.withAlpha(18)
                          : accent.withAlpha(28),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isMember
                            ? AppColors.rose.withAlpha(70)
                            : accent.withAlpha(80),
                      ),
                    ),
                    child: Text(
                      isMember ? 'Leave' : 'Join',
                      style: TextStyle(
                        color: isMember ? AppColors.rose : accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Description
          const SizedBox(height: 12),
          Text(
            syndicate.description,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(height: 1.45),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),

          // Competition chip + created date
          const SizedBox(height: 12),
          Row(
            children: [
              if (syndicate.competitionName != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: accent.withAlpha(60)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.emoji_events_rounded, size: 11, color: accent),
                      const SizedBox(width: 4),
                      Text(
                        syndicate.competitionName!,
                        style: TextStyle(
                          color: accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ] else
                const Spacer(),
              Text(
                'Created ${fmt.format(syndicate.createdAt)}',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Create button ────────────────────────────────────────────────────────────

class _CreateButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CreateButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Create a new Syndicate',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Create Syndicate bottom sheet ────────────────────────────────────────────

class _CreateSyndicateSheet extends ConsumerStatefulWidget {
  const _CreateSyndicateSheet();

  @override
  ConsumerState<_CreateSyndicateSheet> createState() =>
      _CreateSyndicateSheetState();
}

class _CreateSyndicateSheetState extends ConsumerState<_CreateSyndicateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _compCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _compCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    setState(() => _saving = true);
    try {
      final syndicate = Syndicate(
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        memberUids: [uid],
        createdBy: uid,
        createdAt: DateTime.now(),
        competitionName: _compCtrl.text.trim().isNotEmpty
            ? _compCtrl.text.trim()
            : null,
      );
      await ref.read(firestoreServiceProvider).createSyndicate(syndicate);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not create syndicate: $e'),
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
            // Drag handle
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

            Text(
              'New Syndicate',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Create a study group or competition team.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),

            // Name
            TextFormField(
              controller: _nameCtrl,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
              textCapitalization: TextCapitalization.words,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Syndicate name',
                prefixIcon: Icon(
                  Icons.group_rounded,
                  color: AppColors.textMuted,
                  size: 18,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Name is required.';
                if (v.trim().length < 2) {
                  return 'Name must be at least 2 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Description
            TextFormField(
              controller: _descCtrl,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'What is this syndicate about?',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 40),
                  child: Icon(
                    Icons.notes_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                ),
                alignLabelWithHint: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Description is required.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Competition (optional)
            TextFormField(
              controller: _compCtrl,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: 'Competition (optional)',
                prefixIcon: Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.textMuted,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Submit
            FilledButton(
              onPressed: _saving ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.primary.withAlpha(120),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Create Syndicate',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
