import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/router.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import 'glass_card.dart';

/// Published height (in logical pixels) of the currently-rendered
/// [CookieConsentBanner], or 0 when it's hidden. Since the banner is mounted
/// as a Stack sibling above every routed screen (see main.dart), any
/// bottom-anchored interactive content — e.g. onboarding's Continue button —
/// needs this to reserve matching space rather than risk being overlapped.
final cookieBannerHeightProvider = StateProvider<double>((ref) => 0);

/// Bottom banner shown once, before any consent choice has been stored.
/// Mounted globally in main.dart's MaterialApp builder so it appears above
/// every route. Renders nothing once a choice exists in [cookieConsentProvider].
class CookieConsentBanner extends ConsumerStatefulWidget {
  const CookieConsentBanner({super.key});

  @override
  ConsumerState<CookieConsentBanner> createState() =>
      _CookieConsentBannerState();
}

class _CookieConsentBannerState extends ConsumerState<CookieConsentBanner> {
  final _key = GlobalKey();

  void _reportHeight([_]) {
    if (!mounted) return;
    final height = _key.currentContext?.size?.height ?? 0;
    final notifier = ref.read(cookieBannerHeightProvider.notifier);
    if (notifier.state != height) notifier.state = height;
  }

  @override
  Widget build(BuildContext context) {
    final consent = ref.watch(cookieConsentProvider);
    if (consent != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(cookieBannerHeightProvider.notifier).state = 0;
      });
      return const SizedBox.shrink();
    }

    void decide(bool performance, bool marketing) {
      ref
          .read(cookieConsentProvider.notifier)
          .setConsent(
            CookieConsent(
              performance: performance,
              marketing: marketing,
              decidedAt: DateTime.now(),
            ),
            uid: ref.read(currentUidProvider),
          );
    }

    WidgetsBinding.instance.addPostFrameCallback(_reportHeight);

    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          key: _key,
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(140),
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final message = Text(
                    'We use cookies to improve your experience and '
                    'understand how AcademiaVault is used.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  );
                  final buttons = Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _BannerButton(
                        label: 'Customize',
                        filled: false,
                        accentColor: AppColors.amber,
                        onTap: () => showCookiePreferencesSheet(context),
                      ),
                      _BannerButton(
                        label: 'Reject Non-Essential',
                        filled: false,
                        accentColor: AppColors.rose,
                        onTap: () => decide(false, false),
                      ),
                      _BannerButton(
                        label: 'Accept All',
                        filled: true,
                        onTap: () => decide(true, true),
                      ),
                    ],
                  );
                  if (constraints.maxWidth >= 640) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: message),
                        const SizedBox(width: 20),
                        buttons,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [message, const SizedBox(height: 16), buttons],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BannerButton extends StatelessWidget {
  final String label;
  final bool filled;
  final VoidCallback onTap;
  // Border/text color override for the outline (filled: false) style only —
  // filled buttons (Accept All) are untouched by this and keep their
  // existing AppColors.primary/white styling regardless.
  final Color? accentColor;

  const _BannerButton({
    required this.label,
    required this.filled,
    required this.onTap,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClickableCursor(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: filled ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: filled
                ? null
                : Border.all(color: accentColor ?? AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: filled
                  ? Colors.white
                  : (accentColor ?? AppColors.textSecondary),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the Customize panel — also used as the "Cookie Preferences" entry
/// point from the landing page footer and the in-app Settings sheet.
void showCookiePreferencesSheet(BuildContext context) {
  // Prefer the router's own Navigator context over the caller's — callers
  // like CookieConsentBanner are mounted outside the routed tree (as a
  // sibling of the Navigator via MaterialApp.builder), so their context has
  // no Navigator ancestor for showModalBottomSheet to find.
  final sheetContext =
      rootNavigatorKey.currentState?.overlay?.context ?? context;
  showModalBottomSheet(
    context: sheetContext,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _CookiePreferencesSheet(),
  );
}

class _CookiePreferencesSheet extends ConsumerStatefulWidget {
  const _CookiePreferencesSheet();

  @override
  ConsumerState<_CookiePreferencesSheet> createState() =>
      _CookiePreferencesSheetState();
}

class _CookiePreferencesSheetState
    extends ConsumerState<_CookiePreferencesSheet> {
  late bool _performance;
  late bool _marketing;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final current = ref.read(cookieConsentProvider);
    _performance = current?.performance ?? false;
    _marketing = current?.marketing ?? false;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref
        .read(cookieConsentProvider.notifier)
        .setConsent(
          CookieConsent(
            performance: _performance,
            marketing: _marketing,
            decidedAt: DateTime.now(),
          ),
          uid: ref.read(currentUidProvider),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                'Cookie Preferences',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Choose what AcademiaVault can use beyond what's required "
                'to run.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              const _CookieToggleRow(
                title: 'Necessary',
                description:
                    'Required for login, security, and core '
                    'functionality. Cannot be disabled.',
                value: true,
                onChanged: null,
              ),
              const SizedBox(height: 12),
              _CookieToggleRow(
                title: 'Performance',
                description:
                    'Helps us understand how AcademiaVault is used '
                    'so we can improve it. No personal data is shared with '
                    'third parties.',
                value: _performance,
                onChanged: (v) => setState(() => _performance = v),
              ),
              const SizedBox(height: 12),
              _CookieToggleRow(
                title: 'Marketing',
                description:
                    'Used to measure the effectiveness of outreach '
                    'campaigns. Currently limited to basic analytics.',
                value: _marketing,
                onChanged: (v) => setState(() => _marketing = v),
              ),
              const SizedBox(height: 24),
              ClickableCursor(
                child: GestureDetector(
                  onTap: _saving ? null : _save,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 50,
                    decoration: BoxDecoration(
                      color: _saving
                          ? AppColors.primary.withAlpha(120)
                          : AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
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
                            'Save Preferences',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CookieToggleRow extends StatelessWidget {
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _CookieToggleRow({
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onChanged == null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: disabled
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
