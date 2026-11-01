import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/models.dart';
import '../services/flex_card_export.dart';
import 'flex_card.dart';

/// Bottom sheet hosting a [FlexCard] preview plus Download/Share actions.
class FlexCardSheet extends StatefulWidget {
  final String displayName;
  final String initials;
  final int currentStreak;
  final int totalXp;
  final List<String> earnedBadges;

  const FlexCardSheet({
    super.key,
    required this.displayName,
    required this.initials,
    required this.currentStreak,
    required this.totalXp,
    required this.earnedBadges,
  });

  /// Opens the sheet, pulling streak/XP/badges from [profile].
  static Future<void> show(
    BuildContext context, {
    required UserProfile? profile,
    required String displayName,
    required String initials,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FlexCardSheet(
        displayName: displayName,
        initials: initials,
        currentStreak: profile?.currentStreak ?? 0,
        totalXp: profile?.totalXp ?? 0,
        earnedBadges: profile?.earnedBadges ?? const [],
      ),
    );
  }

  @override
  State<FlexCardSheet> createState() => _FlexCardSheetState();
}

class _FlexCardSheetState extends State<FlexCardSheet> {
  final _boundaryKey = GlobalKey();
  bool _busy = false;

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<FlexCardActionResult> Function() action) async {
    setState(() => _busy = true);
    try {
      final result = await action();
      switch (result) {
        case FlexCardActionResult.downloaded:
          _snack('Image downloaded.');
        case FlexCardActionResult.shared:
          _snack('Shared!');
        case FlexCardActionResult.sharedUnsupportedFallbackDownloaded:
          _snack(
            "Sharing isn't supported in this browser — image downloaded instead, you can upload it manually.",
          );
        case FlexCardActionResult.error:
          _snack('Could not create the image. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleDownload() => _run(() async {
    final bytes = await captureFlexCardImage(_boundaryKey);
    if (bytes == null) return FlexCardActionResult.error;
    return downloadFlexCard(bytes);
  });

  Future<void> _handleShare() => _run(() async {
    final bytes = await captureFlexCardImage(_boundaryKey);
    if (bytes == null) return FlexCardActionResult.error;
    return shareFlexCard(
      bytes,
      text: 'Check out my progress on AcademiaVault!',
    );
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.dark;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Share your progress',
                style: TextStyle(
                  color: c.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 460),
                child: FittedBox(
                  child: SizedBox(
                    width: kFlexCardWidth,
                    height: kFlexCardHeight,
                    child: RepaintBoundary(
                      key: _boundaryKey,
                      child: FlexCard(
                        displayName: widget.displayName,
                        initials: widget.initials,
                        currentStreak: widget.currentStreak,
                        totalXp: widget.totalXp,
                        earnedBadges: widget.earnedBadges,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _handleDownload,
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Download'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _busy ? null : _handleShare,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      icon: _busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.ios_share_rounded),
                      label: const Text('Share'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
