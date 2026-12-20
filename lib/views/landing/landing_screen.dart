import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../core/theme.dart';
import '../../data/competitions_data.dart';
import '../../data/hero_quiz_data.dart';
import '../../data/scholarships_data.dart';
import '../../data/universities_data.dart';
import '../../providers/providers.dart';
import '../../services/firestore_service.dart';
import '../../widgets/cookie_consent.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/mascot_companion.dart';
import '../../widgets/noise_overlay.dart';
import '../../widgets/waitlist_dialog.dart';

// ─── Page primitives ──────────────────────────────────────────────────────────
// Shared rhythm/elevation/type decisions for the landing page. These exist so
// that "how much air does a section get", "how does an elevated surface catch
// light", and "how big is a section headline" are each ONE decision applied
// consistently, rather than a value picked per call site.

/// Vertical breathing room as a deliberate three-step scale, replacing the ten
/// hand-picked values this page used to carry (48/64/72/78/80/88/92/96 — close
/// enough together to read as accidental rather than composed). Tier follows a
/// section's role in the scroll:
///   [tight] supporting beats — founder note, social proof, quiz
///   [base]  standard content sections
///   [major] the two moments that carry the pitch — solution, pricing
abstract final class _SectionPad {
  static const double tight = 72;
  static const double base = 88;
  static const double major = 104;
}

/// Corner radius for every interactive control on the page. Buttons previously
/// split between 8 and 10 across four separate implementations; 10 is the one
/// that sits correctly inside the card radius family (10 controls → 14 cards →
/// 18 large cards).
const double _kControlRadius = 10;

abstract final class _Elevation {
  /// Shadows are tinted toward the palette's ink charcoal rather than pure
  /// black. Pure #000 over a coloured ground reads as grime, most obviously
  /// on the light theme's warm #FAF8F5.
  static Color get tint =>
      AppColors.isLight ? const Color(0xFF1E2229) : Colors.black;

  /// Two-layer resting shadow: a tight contact shadow that grounds the card
  /// against the page, plus a wide ambient one that lifts it. Real light does
  /// both at once — a single blur radius is the giveaway of untouched
  /// framework elevation.
  static List<BoxShadow> card({bool hovering = false}) {
    final light = AppColors.isLight;
    return [
      BoxShadow(
        color: tint.withAlpha(
          light ? (hovering ? 20 : 13) : (hovering ? 46 : 30),
        ),
        blurRadius: hovering ? 6 : 3,
        offset: Offset(0, hovering ? 2 : 1),
      ),
      BoxShadow(
        color: tint.withAlpha(
          light ? (hovering ? 32 : 18) : (hovering ? 64 : 40),
        ),
        blurRadius: hovering ? 40 : 24,
        offset: Offset(0, hovering ? 18 : 10),
      ),
    ];
  }
}

abstract final class _Motion {
  /// Scroll reveals: a long, decisive deceleration — most of the distance is
  /// covered immediately, then it settles. Deliberately *not* an overshoot
  /// curve; nothing on this page should bounce past its resting position.
  static const Curve reveal = Cubic(0.16, 1, 0.3, 1);
  static const Duration revealDuration = Duration(milliseconds: 620);

  /// Hovers and state swaps, where the eye is already on the element and a
  /// long curve just reads as lag.
  static const Curve control = Curves.easeOutCubic;
}

/// True when the platform has requested reduced motion (the browser's
/// prefers-reduced-motion, surfaced to Flutter web via
/// MediaQuery.disableAnimations). Checked at the moment each animation would
/// start rather than cached, and never used to remove a state change —
/// only to make its transition instant instead of animated, per
/// AnimationController.animateTo's own duration-override mechanism below.
bool _prefersReducedMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;

abstract final class _Type {
  /// One treatment for every section headline on the page. These previously
  /// ran 22/25/26/26/26/26/26/28/30 with tracking of none/−0.3/−0.4 and
  /// line-height set on two of nine.
  static TextStyle sectionHeading({double size = 28}) => AppFonts.serif(
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.15,
    letterSpacing: -0.5,
  );

  /// The line directly under a section headline. Was 14 / 14.5 / 15 with
  /// line-height 1.5 or absent.
  static TextStyle sectionSubhead() =>
      AppFonts.sans(fontSize: 15, height: 1.6, color: AppColors.textSecondary);

  /// Display tracking tightens as size grows. Fraunces at 48px with −0.5 reads
  /// loose and slightly amateur; large display type wants noticeably negative
  /// tracking to hold together as a shape.
  static double displayTracking(double size) =>
      size >= 46 ? -1.4 : (size >= 38 ? -1.0 : -0.6);
}

/// Wraps a landing section in its background band.
///
/// Two things happen here that a flat `Container(color:)` did not do. First, a
/// hairline seam along the top edge, so adjacent bands of the *same* colour
/// still read as separate sections — before this, solution→schools and
/// mission→proof→pricing each collapsed into one undifferentiated slab.
/// Second, a barely-there vertical gradient (a couple of percent of luminance)
/// so a band has some internal life instead of reading as a flat fill.
class _SectionBand extends StatelessWidget {
  final Color color;
  final double verticalPadding;
  final bool seam;
  final Widget child;

  /// Overrides the top inset when a section should hug the one above it
  /// (the quiz reads as a continuation of the hero, not a new section).
  final double? topPadding;

  const _SectionBand({
    required this.color,
    required this.verticalPadding,
    required this.child,
    this.seam = true,
    this.topPadding,
  });

  @override
  Widget build(BuildContext context) {
    final lift = AppColors.isLight
        ? Colors.white.withAlpha(70)
        : Colors.white.withAlpha(5);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: topPadding ?? verticalPadding,
        bottom: verticalPadding,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.alphaBlend(lift, color), color],
          stops: const [0, 0.45],
        ),
        border: seam
            ? Border(top: BorderSide(color: AppColors.border.withAlpha(120)))
            : null,
      ),
      child: child,
    );
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

/// A single stop in the landing page's guided mascot tour: a target
/// section to scroll to and the bubble text to show once there.
class _TourStop {
  final GlobalKey key;
  final String message;

  const _TourStop({required this.key, required this.message});
}

class _LandingScreenState extends ConsumerState<LandingScreen> {
  final _scrollController = ScrollController();
  final _howItWorksKey = GlobalKey();
  final _forStudentsKey = GlobalKey();
  final _forSchoolsKey = GlobalKey();
  final _pricingKey = GlobalKey();
  final _personasKey = GlobalKey();
  final _signUpKey = GlobalKey();
  final _contactKey = GlobalKey();
  bool _mobileMenuOpen = false;

  // Below-the-fold sections (everything past the hero + quiz) are deferred
  // past the first frame — see _deferred() below.
  bool _belowFoldReady = false;

  static const _greeting =
      "Hi! I'm Vault, here to help you explore. Curious what "
      'AcademiaVault can do?';

  @override
  void initState() {
    super.initState();
    _maybeShowGreeting();
    // Column lays out every child unconditionally, so on an eager first
    // build the ~10 below-the-fold sections (text layout, images, nested
    // Rows/Columns) pay their full build+layout+paint cost before the very
    // first frame can be painted, even though none of them are visible yet.
    // Building zero-height placeholders for them on that first build instead,
    // then swapping in the real content the instant the first frame lands,
    // keeps first paint down to just the hero + quiz.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _belowFoldReady = true);
    });
  }

  /// Below-the-fold section wrapper — see the comment in [initState]. The
  /// GlobalKey for scroll-to-section navigation is always placed on the
  /// stable KeyedSubtree wrapping this call, not on the swapped content
  /// itself, so `key.currentContext` resolves correctly (and ensureVisible
  /// keeps working) whether it's queried before or after the swap.
  Widget _deferred(Widget Function() builder) {
    return _belowFoldReady ? builder() : const SizedBox.shrink();
  }

  Future<void> _maybeShowGreeting() async {
    final storage = ref.read(storageServiceProvider);
    if (!storage.shouldShowMascotGreeting()) return;
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    final mascot = ref.read(mascotControllerProvider.notifier);
    mascot.showMessage(
      _greeting,
      autoHide: const Duration(seconds: 6),
      actions: [
        MascotAction(
          label: 'Show me',
          style: MascotActionStyle.primary,
          onTap: _startTour,
        ),
        MascotAction(label: 'Maybe later', onTap: mascot.hide),
      ],
    );
    await storage.markMascotGreetingShown();
  }

  // ─── Guided landing tour ────────────────────────────────────────────────
  // A short sequential walkthrough triggered by the greeting's "Show me"
  // button. Each stop scrolls to a section and shows a bubble with a
  // "Next" (or, on the final stop, "Got it") action — implemented as plain
  // recursive callbacks rather than tracked state, since nothing in the
  // widget tree needs to react to tour position.
  List<_TourStop> get _tourStops => [
    _TourStop(
      key: _forStudentsKey,
      message: "Here's what AcademiaVault actually does for you.",
    ),
    _TourStop(
      key: _personasKey,
      message:
          "Whether you're a student, parent, or school, there's "
          'something here for you.',
    ),
    _TourStop(
      key: _pricingKey,
      message: 'Everything core is free forever. No credit card needed.',
    ),
    _TourStop(
      key: _signUpKey,
      message: 'Ready to start? Create your free account here.',
    ),
  ];

  void _startTour() {
    ref.read(mascotControllerProvider.notifier).hide();
    _showTourStop(0);
  }

  void _showTourStop(int index) {
    final stops = _tourStops;
    final stop = stops[index];
    final isLast = index == stops.length - 1;
    _scrollTo(stop.key);
    final mascot = ref.read(mascotControllerProvider.notifier);
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      mascot.showMessage(
        stop.message,
        actions: isLast
            ? [
                MascotAction(
                  label: 'Got it',
                  style: MascotActionStyle.primary,
                  onTap: () {
                    mascot.hide();
                    context.go('/auth');
                  },
                ),
              ]
            : [
                MascotAction(
                  label: 'Next',
                  style: MascotActionStyle.primary,
                  onTap: () => _showTourStop(index + 1),
                ),
                MascotAction(
                  label: 'Skip',
                  style: MascotActionStyle.text,
                  onTap: mascot.hide,
                ),
              ],
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
    if (_mobileMenuOpen) setState(() => _mobileMenuOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // Listener (not GestureDetector) so a tap anywhere on the page can
      // dismiss the greeting bubble without stealing taps from buttons —
      // Listener doesn't join the gesture arena the way onTap does.
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) =>
            ref.read(mascotControllerProvider.notifier).hide(),
        child: SafeArea(
          child: Column(
            children: [
              _ScrollProgressBar(controller: _scrollController),
              _LandingNav(
                mobileMenuOpen: _mobileMenuOpen,
                onToggleMobileMenu: () =>
                    setState(() => _mobileMenuOpen = !_mobileMenuOpen),
                onHowItWorksTap: () => _scrollTo(_howItWorksKey),
                onForStudentsTap: () => _scrollTo(_forStudentsKey),
                onForSchoolsTap: () => _scrollTo(_forSchoolsKey),
                onPricingTap: () => _scrollTo(_pricingKey),
              ),
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _heroSection(context),
                          _heroQuizSection(),
                          KeyedSubtree(
                            key: _personasKey,
                            child: _deferred(_personasSection),
                          ),
                          _deferred(_founderSection),
                          KeyedSubtree(
                            key: _howItWorksKey,
                            child: _deferred(_problemSection),
                          ),
                          KeyedSubtree(
                            key: _forStudentsKey,
                            child: _deferred(_solutionSection),
                          ),
                          KeyedSubtree(
                            key: _forSchoolsKey,
                            child: _deferred(() => _forSchoolsSection(context)),
                          ),
                          _deferred(_missionVisionSection),
                          _deferred(_socialProofSection),
                          KeyedSubtree(
                            key: _pricingKey,
                            child: _deferred(() => _pricingSection(context)),
                          ),
                          KeyedSubtree(
                            key: _contactKey,
                            child: _deferred(() => _contactSection(context)),
                          ),
                          _deferred(() => _footerSection(context)),
                        ],
                      ),
                    ),
                    const Positioned.fill(
                      child: IgnorePointer(child: NoiseOverlay()),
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

  // ─── Hero ────────────────────────────────────────────────────────────────────
  // Deliberately off-center: headline + CTAs sit left, a stat panel sits
  // right (or below, on narrow screens) rather than everything stacking
  // dead-centre. This is the only "eyebrow" label used on the whole page.

  Widget _heroSection(BuildContext context) {
    final light = AppColors.isLight;
    return Container(
      width: double.infinity,
      // A four-stop wash rather than a flat fill: the primary is carried at
      // 4–5% so it never reads as a "gradient hero", it just keeps the top of
      // the page from being the same dead value as every band below it.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              AppColors.primary.withAlpha(light ? 12 : 20),
              AppColors.background,
            ),
            Color.alphaBlend(
              AppColors.primary.withAlpha(light ? 6 : 10),
              AppColors.background,
            ),
            AppColors.background,
            AppColors.background,
          ],
          stops: const [0, 0.35, 0.72, 1],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 640;
              final isWide = constraints.maxWidth >= 900;
              final displaySize = isMobile ? 32.0 : (isWide ? 46.0 : 38.0);
              final headline = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Was a radius-4 rectangle — the one stray corner value on a
                  // page that otherwise runs 10/14/18. An eyebrow is a label,
                  // not a container, so it takes a stadium rather than joining
                  // the card scale.
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'STRATEGIC UNIVERSITY PREPARATION',
                      style: AppFonts.sans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryLight,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Semantics(
                    header: true,
                    child: Text(
                      'Your university profile is being\nbuilt right now.',
                      style: AppFonts.serif(
                        fontSize: displaySize,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        height: 1.06,
                        letterSpacing: _Type.displayTracking(displaySize),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'The question is whether you\'re building it deliberately.',
                    style: AppFonts.serif(
                      fontSize: isMobile ? 20 : (isWide ? 26 : 23),
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                      height: 1.3,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Text(
                      'AcademiaVault is the strategic workspace for ambitious '
                      'students who take university admissions seriously.',
                      style: AppFonts.sans(
                        fontSize: 15.5,
                        height: 1.7,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 34),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _primaryBtn(
                        'Start Building Your Profile',
                        () => context.go('/auth'),
                      ),
                      _outlineBtn(
                        'See How It Works',
                        () => _scrollTo(_howItWorksKey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const _TrustBadge(),
                  const SizedBox(height: 28),
                  _HeroStatsRow(
                    isMobile: isMobile,
                    stats: [
                      _StatData(kUniversities.length, 'Universities Listed'),
                      _StatData(kCompetitions.length, 'Tracked Competitions'),
                      _StatData(kScholarships.length, 'Scholarships'),
                    ],
                  ),
                ],
              );

              const screenshot = _HeroScreenshotFrame();

              if (isMobile) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 64),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      headline,
                      const SizedBox(height: 40),
                      screenshot,
                    ],
                  ),
                );
              }
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  32,
                  isWide ? 100 : 80,
                  32,
                  isWide ? 100 : 80,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Was 4:7, then over-corrected to 5:6 while fixing the
                    // headline's measure, then 9:13 — still read as too small
                    // for the page's primary proof-of-product visual. 7:13
                    // hands the screenshot most of the row (~65% vs 59%)
                    // without hurting the headline: the display line already
                    // wraps across several lines at every width this hero
                    // renders at (it's a full sentence at 46px), so a
                    // narrower column means one more wrapped line, not
                    // broken/overflowing text. The hero itself is capped at
                    // maxWidth 1120, so 1280/1440/1920 screens all render
                    // this row at the identical ~1008px width — the ratio
                    // only gets meaningfully tighter below ~1184px viewport
                    // width, where 7:13 still leaves the headline column
                    // comfortably above 270px.
                    Expanded(flex: 7, child: headline),
                    const SizedBox(width: 48),
                    Expanded(flex: 13, child: screenshot),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // ─── Hero quiz ───────────────────────────────────────────────────────────────
  // Sits on the same background as the hero above it (rather than a new
  // AppColors.surface band) so it reads as an extension of the hero moment,
  // not a separate page section.

  Widget _heroQuizSection() {
    // No seam and a hugging top inset: this is deliberately the one boundary
    // on the page that should NOT read as a new section.
    return _SectionBand(
      color: AppColors.background,
      verticalPadding: _SectionPad.tight,
      topPadding: 8,
      seam: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: _HeroQuizCard(),
          ),
        ),
      ),
    );
  }

  // ─── Personas ────────────────────────────────────────────────────────────────

  Widget _personasSection() {
    final personas = [
      _PersonaData(
        icon: Icons.rocket_launch_rounded,
        color: AppColors.primary,
        glow: AppColors.primaryGlow,
        label: 'For Students',
        headline: 'Track everything, coach yourself smarter.',
        body:
            'Competition deadlines, AI essay feedback, and a live '
            'ranking that shows exactly where you stand.',
        linkLabel: 'Get started free',
        linkType: _PersonaLinkType.auth,
        animatedIcon: true,
      ),
      _PersonaData(
        icon: Icons.shield_outlined,
        color: AppColors.teal,
        glow: AppColors.tealGlow,
        label: 'For Parents',
        headline: 'See real progress, not just promises.',
        body:
            'A clear view of your child\'s achievement score, saved '
            'competitions, and university readiness, updated in '
            'real time.',
        linkLabel: 'Get started free',
        linkType: _PersonaLinkType.auth,
      ),
      _PersonaData(
        icon: Icons.school_rounded,
        // Not the pop accent: this is plain card-identity differentiation,
        // not an XP/streak/CTA/milestone moment, so it stays out of the
        // persimmon's ~10% budget (see 60-30-10 note on _FeatureData below).
        color: AppColors.violet,
        glow: AppColors.violetGlow,
        label: 'For Schools',
        headline: 'A future pilot, not a sales pitch.',
        body:
            'In early pilot discussions with AIS Sharjah. Free for schools '
            'exploring whether this fits their students.',
        linkLabel: 'Request a pilot',
        linkType: _PersonaLinkType.mailto,
      ),
    ];

    return _SectionBand(
      color: AppColors.surface,
      verticalPadding: _SectionPad.base,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Built for everyone in the process.',
                    style: _Type.sectionHeading(),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'One workspace, three very different views of the same '
                  'progress.',
                  style: _Type.sectionSubhead(),
                ),
                const SizedBox(height: 44),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 760) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: personas
                            .map(
                              (p) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: _PersonaCard(data: p),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    }
                    return Column(
                      children: personas
                          .map(
                            (p) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _PersonaCard(data: p),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Founder ─────────────────────────────────────────────────────────────────

  Widget _founderSection() {
    return _SectionBand(
      color: AppColors.background,
      verticalPadding: _SectionPad.tight,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 620;

                // A bare ClipOval leaves the photo floating with a hard cut
                // edge. A hairline ring plus the shared card elevation seats
                // it on the page the way every other surface is seated.
                final photo = Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: _Elevation.card(),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.borderLight,
                        width: 3,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/founder_photo.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );

                final text = Column(
                  crossAxisAlignment: narrow
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Built by a student, for students.',
                        textAlign: narrow ? TextAlign.center : TextAlign.start,
                        style: _Type.sectionHeading(size: 26),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "I'm Omar, 18, based in Sharjah. I founded my school's "
                      'Entrepreneurship Club and taught myself to build software. '
                      "AcademiaVault exists because I needed exactly this and it "
                      "didn't exist. Every feature comes from a real problem I ran "
                      'into applying to university myself.',
                      textAlign: narrow ? TextAlign.center : TextAlign.start,
                      style: AppFonts.sans(
                        fontSize: 15,
                        height: 1.75,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                );

                if (narrow) {
                  return Column(
                    children: [photo, const SizedBox(height: 28), text],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    photo,
                    const SizedBox(width: 44),
                    Expanded(child: text),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // ─── Problem ─────────────────────────────────────────────────────────────────

  Widget _problemSection() {
    const problems = [
      _ProblemData(
        number: '01',
        title: 'Opportunities missed',
        body:
            'Competitions like the ICSC or the Breakthrough Junior '
            'Challenge get announced across 40+ different websites. By '
            'the time you find them, the entry window has closed.',
      ),
      _ProblemData(
        number: '02',
        title: 'No strategic picture',
        body:
            'There is no way to see how your profile compares to what '
            'top universities actually want, until you\'re already '
            'deep in the application process.',
      ),
      _ProblemData(
        number: '03',
        title: 'Expensive advice',
        body:
            'Private university consultants charge \$2,000–\$10,000 '
            'for guidance that should be accessible to every serious '
            'student, not just those who can afford it.',
      ),
    ];

    return _SectionBand(
      color: AppColors.surface,
      verticalPadding: _SectionPad.base,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Semantics(
                    header: true,
                    child: Text(
                      'The problem every ambitious student faces.',
                      style: _Type.sectionHeading(),
                    ),
                  ),
                ),
                const SizedBox(height: 44),
                _StaggeredReveal(
                  detectorKey: const Key('problem-cards-reveal'),
                  itemCount: problems.length,
                  itemBuilder: (i) => _ProblemCard(data: problems[i]),
                  layout: (cards) => LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 620) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: cards
                              .map(
                                (c) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    child: c,
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      }
                      return Column(
                        children: cards
                            .map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(bottom: 32),
                                child: c,
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Solution ────────────────────────────────────────────────────────────────

  Widget _solutionSection() {
    final features = [
      _FeatureData(
        icon: Icons.chat_bubble_outline_rounded,
        color: AppColors.violet,
        glow: AppColors.violetGlow,
        title: 'Your Academic Coach',
        description:
            'Structured feedback on your essays and step-by-step '
            'guidance on complex problems, tailored to your '
            'specific subject areas and the competitions you\'re '
            'entering.',
      ),
      _FeatureData(
        icon: Icons.emoji_events_rounded,
        // 60-30-10: this trophy icon is card-identity differentiation, not
        // an XP/streak/CTA/milestone moment, so it uses the muted-ochre
        // `amber` slot rather than the persimmon `gold`/pop accent — keeps
        // persimmon reserved for genuine reward moments elsewhere on the
        // page (XP bar, primary CTAs, the quiz's tactile click feedback).
        color: AppColors.amber,
        glow: AppColors.amberGlow,
        title: 'Competition Command Centre',
        description:
            'Discover and track international competitions matched '
            'to your strengths. Deadlines, entry '
            'requirements, and past results, with a link to the '
            'official page for every entry.',
      ),
      _FeatureData(
        icon: Icons.analytics_outlined,
        color: AppColors.teal,
        glow: AppColors.tealGlow,
        title: 'University Readiness Report',
        description:
            'A thorough audit of your full profile against what '
            'selective universities actually look for, with a '
            'clear, prioritised action plan to close the gaps.',
      ),
      _FeatureData(
        icon: Icons.public_rounded,
        color: AppColors.emerald,
        glow: AppColors.emeraldGlow,
        title: 'Global Student Index',
        description:
            'See where you rank among ambitious students worldwide '
            'and understand exactly which parts of your profile '
            'are holding your competitiveness score back.',
        animatedIcon: true,
      ),
    ];

    return _SectionBand(
      color: AppColors.background,
      verticalPadding: _SectionPad.major,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'AcademiaVault changes all of this.',
                    style: _Type.sectionHeading(),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Four tools. One platform. Zero guesswork.',
                  style: _Type.sectionSubhead(),
                ),
                const SizedBox(height: 46),
                _StaggeredReveal(
                  detectorKey: const Key('feature-cards-reveal'),
                  itemCount: features.length,
                  itemBuilder: (i) => _FeatureCard(data: features[i]),
                  layout: (cards) => LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 580) {
                        return Column(
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: cards
                                    .sublist(0, 2)
                                    .map(
                                      (c) => Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: c,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: cards
                                    .sublist(2, 4)
                                    .map(
                                      (c) => Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: c,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: cards
                            .map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: c,
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Social proof ────────────────────────────────────────────────────────────

  Widget _socialProofSection() {
    return _SectionBand(
      color: AppColors.surface,
      verticalPadding: _SectionPad.tight,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Built for students who mean it.',
                    textAlign: TextAlign.center,
                    style: _Type.sectionHeading(size: 26),
                  ),
                ),
                const SizedBox(height: 36),
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                    boxShadow: _Elevation.card(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '“',
                        style: AppFonts.serif(
                          fontSize: 52,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          height: 0.75,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Education is not the filling of a pail, but the '
                        'lighting of a fire.',
                        style: AppFonts.serif(
                          fontSize: 17,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.italic,
                          color: AppColors.textPrimary,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.surfaceBright,
                            child: Text(
                              'W',
                              style: AppFonts.sans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'William Butler Yeats',
                                style: AppFonts.sans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Poet, Nobel Laureate in Literature',
                                style: AppFonts.sans(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Tracking deadlines for ${kCompetitions.length} '
                  'international competitions, with admissions info for '
                  '${kUniversities.length} universities.',
                  textAlign: TextAlign.center,
                  style: AppFonts.sans(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── For Schools ─────────────────────────────────────────────────────────────

  Widget _forSchoolsSection(BuildContext context) {
    return _SectionBand(
      color: AppColors.background,
      verticalPadding: _SectionPad.base,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 620;
                // Same seating treatment as the founder portrait, so the two
                // photographic elements on the page share one language.
                final icon = Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: _Elevation.card(),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/images/for_schools_photo.jpg',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                );
                final copy = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'AcademiaVault for Schools',
                        style: _Type.sectionHeading(size: 26),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Give your students a structured advantage. Cohort '
                      'dashboards, competition goal-setting and performance '
                      'reports, built for teachers and counsellors who want '
                      'every student to reach their potential, not just those '
                      'who can afford a private consultant.',
                      style: AppFonts.sans(fontSize: 15, height: 1.75),
                    ),
                    const SizedBox(height: 26),
                    _outlineBtn(
                      'Register Your School\'s Interest',
                      () => showDialog<void>(
                        context: context,
                        builder: (_) => const _RegisterInterestDialog(),
                      ),
                      accent: AppColors.teal,
                    ),
                  ],
                );

                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [icon, const SizedBox(height: 20), copy],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    icon,
                    const SizedBox(width: 28),
                    Expanded(child: copy),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // ─── Mission / Vision / Approach ─────────────────────────────────────────────

  Widget _missionVisionSection() {
    final items = [
      _MvaData(
        icon: Icons.flag_outlined,
        color: AppColors.primary,
        glow: AppColors.primaryGlow,
        title: 'Mission',
        body:
            'Give ambitious students a single, structured workspace to '
            'track competitions, build a defensible profile, and '
            'get real feedback, without paying for a private consultant. '
            "We're focused on making that workspace genuinely useful for "
            "the students and schools we're building it with.",
        motion: _MvaIconMotion.wave,
      ),
      _MvaData(
        icon: Icons.explore_outlined,
        color: AppColors.teal,
        glow: AppColors.tealGlow,
        title: 'Vision',
        body:
            "A world where the quality of a student's university guidance "
            "has nothing to do with their family's income. Long-term, that "
            'means data coverage for every major competition and '
            'university worldwide, and a serious AI coach available to '
            'any student who wants one.',
        motion: _MvaIconMotion.spin,
      ),
      _MvaData(
        icon: Icons.fingerprint_rounded,
        color: AppColors.violet,
        glow: AppColors.violetGlow,
        title: 'Approach',
        body:
            "Not a generic EdTech platform bolted onto a course catalog. "
            'AcademiaVault is built by a student who lived the problem, '
            'built by hand from official pages rather than scraped '
            'guesses, and free-first by design.',
        motion: _MvaIconMotion.reveal,
      ),
    ];

    return _SectionBand(
      color: AppColors.surface,
      verticalPadding: _SectionPad.base,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'What we\'re here to do.',
                    textAlign: TextAlign.center,
                    style: _Type.sectionHeading(size: 26),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'The short version, in three parts.',
                  textAlign: TextAlign.center,
                  style: _Type.sectionSubhead(),
                ),
                const SizedBox(height: 40),
                _FadeReveal(
                  detectorKey: const Key('mission-band-reveal'),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _Elevation.card(),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 320,
                            color: AppColors.surfaceElevated,
                            child: Image.asset(
                              'assets/images/mission_band.jpg',
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, -0.6),
                            ),
                          ),
                          // A raw photograph butted against the band colour
                          // reads as pasted in. Grading the bottom edge toward
                          // the section background lets it resolve into the
                          // page instead of stopping at a hard rectangle.
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    AppColors.surface.withAlpha(
                                      AppColors.isLight ? 60 : 110,
                                    ),
                                  ],
                                  stops: const [0.55, 1],
                                ),
                              ),
                            ),
                          ),
                          // Hairline inner edge, so the image has a defined
                          // boundary rather than bleeding at the corners.
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withAlpha(
                                    AppColors.isLight ? 40 : 26,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 44),
                // A short flat delay on top of the stagger so the cards
                // visibly follow the banner rather than racing it — in the
                // common case they're already sequenced naturally by scroll
                // order, but this keeps the "banner, then cards" beat
                // consistent even on short/tall viewports where both cross
                // the visibility threshold together.
                _StaggeredReveal(
                  detectorKey: const Key('mva-cards-reveal'),
                  itemCount: items.length,
                  baseDelay: const Duration(milliseconds: 200),
                  itemBuilder: (i) => _MvaCard(data: items[i]),
                  layout: (cards) => LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 760) {
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: cards
                                .map(
                                  (c) => Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: c,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        );
                      }
                      return Column(
                        children: cards
                            .map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: c,
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Contact ──────────────────────────────────────────────────────────────────

  Widget _contactSection(BuildContext context) {
    return _SectionBand(
      color: AppColors.background,
      verticalPadding: _SectionPad.base,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Get in touch.',
                    textAlign: TextAlign.center,
                    style: _Type.sectionHeading(size: 26),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Feedback, a bug report, or a partnership inquiry — we '
                  'read every message.',
                  textAlign: TextAlign.center,
                  style: _Type.sectionSubhead(),
                ),
                const SizedBox(height: 32),
                const _ContactForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Pricing ─────────────────────────────────────────────────────────────────

  Widget _pricingSection(BuildContext context) {
    return _SectionBand(
      color: AppColors.surface,
      verticalPadding: _SectionPad.major,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Simple, transparent pricing.',
                    textAlign: TextAlign.center,
                    style: _Type.sectionHeading(),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Free to use. Paid plans are waitlist only and no payments are taken yet.',
                  textAlign: TextAlign.center,
                  style: _Type.sectionSubhead(),
                ),
                const SizedBox(height: 44),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 520) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: KeyedSubtree(
                              key: _signUpKey,
                              child: _FreePricingCard(
                                onGetStarted: () => context.go('/auth'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(child: _ProPricingCard()),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        KeyedSubtree(
                          key: _signUpKey,
                          child: _FreePricingCard(
                            onGetStarted: () => context.go('/auth'),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const _ProPricingCard(),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Footer ──────────────────────────────────────────────────────────────────

  Widget _footerSection(BuildContext context) {
    final brand = SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const _NavLogo(),
          const SizedBox(height: 14),
          Text(
            'The portfolio, competition and university platform '
            'for ambitious students.',
            style: AppFonts.sans(
              fontSize: 13,
              height: 1.65,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );

    return _SectionBand(
      color: AppColors.background,
      verticalPadding: 56,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1060),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A Wrap rather than a breakpoint switch: the brand block and
                // the three columns reflow one at a time instead of snapping
                // between two hand-tuned layouts.
                Wrap(
                  spacing: 56,
                  runSpacing: 40,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    brand,
                    _FooterColumn(
                      title: 'Product',
                      links: [
                        _FooterLink('Guides', () => context.push('/blog')),
                        _FooterLink(
                          'University Directory',
                          () => context.push('/universities'),
                        ),
                        _FooterLink('FAQ', () => context.push('/faq')),
                      ],
                    ),
                    _FooterColumn(
                      title: 'Company',
                      links: [
                        _FooterLink('About', () => context.push('/about')),
                        _FooterLink(
                          'Contact Us',
                          () => _scrollTo(_contactKey),
                        ),
                        _FooterLink('Status', () => context.push('/status')),
                      ],
                    ),
                    _FooterColumn(
                      title: 'Legal',
                      links: [
                        _FooterLink('Terms', () => context.push('/terms')),
                        _FooterLink('Privacy', () => context.push('/privacy')),
                        _FooterLink(
                          'Trust Center',
                          () => context.push('/trust'),
                        ),
                        _FooterLink(
                          'Cookie Preferences',
                          () => showCookiePreferencesSheet(context),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 44),
                Divider(color: AppColors.border, height: 1),
                const SizedBox(height: 22),
                Text(
                  'hello@academiavault.com  ·  © 2026 AcademiaVault. All rights reserved.',
                  style: AppFonts.sans(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Shared button helpers ───────────────────────────────────────────────────

  /// Filled CTA. [accent] lets a section carry its own focal colour (the gold
  /// pricing CTA, a quiz result) without re-implementing the button.
  static Widget _primaryBtn(
    String label,
    VoidCallback onTap, {
    Color? accent,
    bool fullWidth = false,
    IconData? icon,
    bool dense = false,
  }) {
    // Every call site of this shared button is a genuine top-level
    // conversion action (hero CTA, quiz start, "Get Started Free" ×3,
    // waitlist) — 7 instances spread across a long scroll, each a rare,
    // high-stakes moment. That's exactly the sparse "10%" the pop color is
    // reserved for, so it's the default here rather than the interactive
    // accent. `accent` still lets a caller override (e.g. the quiz result
    // CTA matches its persona's identity color instead).
    final color = accent ?? AppColors.gold;
    final labelStyle = AppFonts.sans(
      color: Colors.white,
      fontSize: dense ? 13 : 14,
      fontWeight: FontWeight.w600,
    );
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        // A CTA that only swaps colour on hover feels flat. Overlay + a real
        // shadow in the button's own hue make it read as a physical control.
        shadowColor: color.withAlpha(AppColors.isLight ? 90 : 120),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kControlRadius),
        ),
        padding: dense
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
            : EdgeInsets.symmetric(
                horizontal: fullWidth ? 20 : 26,
                vertical: 15,
              ),
        minimumSize: fullWidth ? const Size(double.infinity, 48) : null,
      ).copyWith(
        elevation: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ? (dense ? 6 : 10) : 0,
        ),
        overlayColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.hovered)
              ? Colors.white.withAlpha(30)
              : null,
        ),
      ),
      child: icon == null
          ? Text(label, style: labelStyle)
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(label, style: labelStyle),
              ],
            ),
    );
  }

  static Widget _outlineBtn(
    String label,
    VoidCallback onTap, {
    Color? accent,
  }) {
    final fg = accent ?? AppColors.textSecondary;
    return OutlinedButton(
      onPressed: onTap,
      style:
          OutlinedButton.styleFrom(
            foregroundColor: fg,
            side: BorderSide(color: accent ?? AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_kControlRadius),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
          ).copyWith(
            // Outline buttons previously had no hover state at all beyond
            // Material's default ripple — the border now warms toward the
            // foreground colour so it answers the cursor like the filled one.
            side: WidgetStateProperty.resolveWith(
              (states) => BorderSide(
                color: states.contains(WidgetState.hovered)
                    ? fg
                    : (accent?.withAlpha(150) ?? AppColors.border),
              ),
            ),
          ),
      child: Text(
        label,
        style: AppFonts.sans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

// ─── Trust badge ──────────────────────────────────────────────────────────────

class _TrustBadge extends StatelessWidget {
  const _TrustBadge();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.emerald,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'In early pilot discussions with Australian International '
                'School Sharjah',
                softWrap: true,
                style: AppFonts.sans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hero stat row ────────────────────────────────────────────────────────────

class _StatData {
  final int value;
  final String label;
  const _StatData(this.value, this.label);
}

class _HeroStatsRow extends StatefulWidget {
  final bool isMobile;
  final List<_StatData> stats;

  const _HeroStatsRow({required this.isMobile, required this.stats});

  @override
  State<_HeroStatsRow> createState() => _HeroStatsRowState();
}

class _HeroStatsRowState extends State<_HeroStatsRow> {
  // Set once the stats row has scrolled into view meaningfully; never reset,
  // so scrolling it in and out of view again doesn't replay the count-up.
  bool _hasAnimated = false;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!_hasAnimated && info.visibleFraction > 0.3) {
      setState(() => _hasAnimated = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (widget.isMobile) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < widget.stats.length; i++) ...[
            if (i > 0) const SizedBox(height: 18),
            _statBlock(widget.stats[i]),
          ],
        ],
      );
    } else {
      content = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < widget.stats.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(width: 28),
                VerticalDivider(width: 1, color: AppColors.border),
                const SizedBox(width: 28),
              ],
              Expanded(child: _statBlock(widget.stats[i])),
            ],
          ],
        ),
      );
    }

    return VisibilityDetector(
      key: const Key('hero-stats-row-visibility'),
      onVisibilityChanged: _onVisibilityChanged,
      child: content,
    );
  }

  Widget _statBlock(_StatData stat) {
    return _CountUpStat(
      target: stat.value,
      label: stat.label,
      animate: _hasAnimated,
    );
  }
}

// ─── Count-up stat ────────────────────────────────────────────────────────────
// Animates a stat number from 0 up to its real value once, starting only when
// [animate] flips to true — driven by the parent _HeroStatsRow's
// VisibilityDetector, so the count-up actually plays when the user scrolls to
// it instead of finishing off-screen before it's ever seen.

class _CountUpStat extends StatefulWidget {
  final int target;
  final String label;
  final bool animate;

  const _CountUpStat({
    required this.target,
    required this.label,
    required this.animate,
  });

  @override
  State<_CountUpStat> createState() => _CountUpStatState();
}

class _CountUpStatState extends State<_CountUpStat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<int> _count;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      // 1900ms left the number still visibly crawling through its last few
      // values long after the eye had moved on; easeOutCubic stretches that
      // tail further. 1200ms lands the count while it's still being watched.
      duration: const Duration(milliseconds: 1200),
    );
    _count = IntTween(
      begin: 0,
      end: widget.target,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    if (widget.animate) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _CountUpStat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !oldWidget.animate) {
      // The number itself is the content, not decoration — reduced motion
      // still needs to land on the real value, just without the count-up.
      _controller.animateTo(
        1,
        duration: _prefersReducedMotion(context) ? Duration.zero : null,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _count,
          builder: (context, _) {
            return Text(
              '${_count.value}',
              // Tabular figures: without them each digit has its own advance
              // width, so a counting number changes width mid-animation and
              // shoves its own label — and the sibling stats — sideways.
              style: AppFonts.serif(
                fontSize: 38,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1,
                letterSpacing: _Type.displayTracking(38),
              ).copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          widget.label,
          style: AppFonts.sans(fontSize: 13, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

// ─── Reveal primitive ─────────────────────────────────────────────────────────
// Fade/slide entrances used to run on flutter_animate's `.animate()`, which
// drives its own Ticker and mutates its RenderObject outside the normal
// parent-driven build → layout pipeline — the same hazard class as Flutter's
// built-in implicit Animated* widgets. Several call sites place that output
// directly inside IntrinsicHeight (the Solution and Mission/Vision/Approach
// card grids, via _StaggeredReveal below) or AnimatedSize (the hero quiz's
// stage switch), both of which perform their own internal multi-pass layout
// probe of their child — racing an independently-ticking descendant against
// that probe is what produced the recurring "RenderBox was not laid out"
// errors. _RevealFade reimplements the same fade+slide via an explicit
// AnimationController + AnimatedBuilder instead, so every frame update flows
// through the normal rebuild path (like _CountUpStat's count-up) rather than
// an independent ticker poking the render tree mid-layout.
class _RevealFade extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final double moveDistance;

  const _RevealFade({
    required this.child,
    this.delay = Duration.zero,
    required this.duration,
    required this.curve,
    this.moveDistance = 0,
  });

  @override
  State<_RevealFade> createState() => _RevealFadeState();
}

class _RevealFadeState extends State<_RevealFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );
  Timer? _delayTimer;
  bool _started = false;

  // MediaQuery isn't safely readable in initState (dependOnInheritedWidget-
  // OfExactType, which .maybeOf uses, requires an attached element), so the
  // reduced-motion check and the animation start both happen here instead —
  // guarded by _started so a later MediaQuery change can't replay the reveal.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduceMotion = _prefersReducedMotion(context);
    if (widget.delay == Duration.zero) {
      _controller.animateTo(1, duration: reduceMotion ? Duration.zero : null);
    } else if (reduceMotion) {
      // Still respects the stagger delay (it's part of the sequencing, not
      // the motion), just snaps to fully-revealed instead of animating.
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.animateTo(1, duration: Duration.zero);
      });
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FadeTransition instead of Opacity: both curves this widget is ever
    // driven by (_Motion.reveal, a cubic-bezier whose control points are
    // bounded to y∈[0,1] by the convex-hull property, and Curves.easeOutCubic,
    // whose 1-(1-t)³ form is monotonic in [0,1]) mathematically never leave
    // [0,1], so the safety clamp Opacity needed isn't needed here either.
    // Opacity forces a saveLayer on this subtree every animated frame; this
    // reveal drives every scroll-triggered section/card on the page, so it's
    // not a one-off cost. FadeTransition avoids that offscreen composite.
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => FadeTransition(
        opacity: _t,
        child: Transform.translate(
          offset: Offset(0, widget.moveDistance * (1 - _t.value)),
          child: child,
        ),
      ),
    );
  }
}

// ─── Scroll reveal ────────────────────────────────────────────────────────────
// Same trigger-once approach as _HeroStatsRow above (VisibilityDetector sets
// a flag once and never resets it, so scrolling a section in and out of view
// doesn't replay the entrance), generalized for staggered card grids and
// reused across the Problem, Solution, and Mission/Vision/Approach sections.

/// Fades + slides each of [itemCount] items (built by [itemBuilder]) up into
/// place the first time the group scrolls into view, [staggerDelay] apart so
/// they cascade in reading order rather than appearing all at once. [layout]
/// receives the already wrapped, in-order child widgets and is responsible
/// for arranging them (Row/Column/grid) — this widget only owns the
/// visibility trigger and the per-item animation, not the responsive layout.
class _StaggeredReveal extends StatefulWidget {
  final Key detectorKey;
  final int itemCount;
  final Widget Function(int index) itemBuilder;
  final Widget Function(List<Widget> children) layout;
  final Duration staggerDelay;
  final Duration baseDelay;
  final Duration duration;
  final double moveDistance;

  const _StaggeredReveal({
    required this.detectorKey,
    required this.itemCount,
    required this.itemBuilder,
    required this.layout,
    // 120ms × 4 cards left the last one arriving nearly half a second after
    // the first, which reads as a queue rather than one gesture. 80ms keeps
    // the sequence legible while the group still lands as a unit.
    this.staggerDelay = const Duration(milliseconds: 80),
    this.baseDelay = Duration.zero,
    this.duration = _Motion.revealDuration,
    this.moveDistance = 20,
  });

  @override
  State<_StaggeredReveal> createState() => _StaggeredRevealState();
}

class _StaggeredRevealState extends State<_StaggeredReveal> {
  bool _visible = false;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!_visible && info.visibleFraction > 0.15) {
      setState(() => _visible = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final children = List<Widget>.generate(widget.itemCount, (i) {
      final item = widget.itemBuilder(i);
      if (!_visible) return Opacity(opacity: 0, child: item);
      return _RevealFade(
        delay: widget.baseDelay + widget.staggerDelay * i,
        duration: widget.duration,
        curve: _Motion.reveal,
        moveDistance: widget.moveDistance,
        child: item,
      );
    });
    return VisibilityDetector(
      key: widget.detectorKey,
      onVisibilityChanged: _onVisibilityChanged,
      child: widget.layout(children),
    );
  }
}

/// Single-child version of [_StaggeredReveal] — fades [child] in the first
/// time it scrolls into view. Used for the Mission/Vision/Approach banner
/// image, which reveals before its cards rather than alongside them.
class _FadeReveal extends StatefulWidget {
  final Key detectorKey;
  final Widget child;
  final Duration duration;

  const _FadeReveal({
    required this.detectorKey,
    required this.child,
    this.duration = _Motion.revealDuration,
  });

  @override
  State<_FadeReveal> createState() => _FadeRevealState();
}

class _FadeRevealState extends State<_FadeReveal> {
  bool _visible = false;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!_visible && info.visibleFraction > 0.15) {
      setState(() => _visible = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: widget.detectorKey,
      onVisibilityChanged: _onVisibilityChanged,
      child: _visible
          ? _RevealFade(
              duration: widget.duration,
              curve: _Motion.reveal,
              child: widget.child,
            )
          : Opacity(opacity: 0, child: widget.child),
    );
  }
}

// ─── Hero screenshot frame ─────────────────────────────────────────────────────
// A browser-window mockup around a real product screenshot: a thin chrome
// bar with three decorative dots, then the screenshot filling the rest.

class _HeroScreenshotFrame extends ConsumerWidget {
  const _HeroScreenshotFrame();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLight = ref.watch(themeModeProvider) == ThemeMode.light;
    return Container(
      width: double.infinity,
      // Three layers, because this is the one object on the page that should
      // read as physically sitting above the surface: a tight contact shadow,
      // a broad ambient cast, and a faint primary-hued bounce that ties the
      // frame to the palette instead of leaving it a neutral grey drop.
      // Alphas are theme-split — the previous flat black@110 was tuned for the
      // near-black background and read as a smudge on the light theme.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isLight ? const Color(0xFF1E2229) : Colors.black).withAlpha(
              isLight ? 22 : 90,
            ),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: (isLight ? const Color(0xFF1E2229) : Colors.black).withAlpha(
              isLight ? 30 : 120,
            ),
            blurRadius: 56,
            offset: const Offset(0, 28),
          ),
          BoxShadow(
            color: AppColors.primary.withAlpha(isLight ? 22 : 34),
            blurRadius: 40,
            spreadRadius: -6,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    _ChromeDot(color: AppColors.rose),
                    SizedBox(width: 7),
                    _ChromeDot(color: AppColors.amber),
                    SizedBox(width: 7),
                    _ChromeDot(color: AppColors.emerald),
                  ],
                ),
              ),
              AspectRatio(
                aspectRatio: 16 / 10,
                child: _InteractiveScreenshot(isLight: isLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChromeDot extends StatelessWidget {
  final Color color;
  const _ChromeDot({required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: 9,
    height: 9,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

// ─── Hero screenshot ────────────────────────────────────────────────────────
// Previously carried hover hotspots with permanently-visible marker dots.
// Removed: the dots doubled as the only hit-target for the callouts, and
// were rendered unconditionally even though MouseRegion never fires on
// touch — so on mobile they were dead clutter, and on desktop a proximity-
// only reveal (no visible marker at rest) would have made the interaction
// undiscoverable. A plain screenshot is the more honest result either way.
class _InteractiveScreenshot extends StatelessWidget {
  final bool isLight;
  const _InteractiveScreenshot({required this.isLight});

  @override
  Widget build(BuildContext context) {
    final asset = isLight
        ? 'assets/images/hero_screenshot_light.png'
        : 'assets/images/hero_screenshot.png';
    return Image.asset(asset, fit: BoxFit.contain);
  }
}

// ─── Hero quiz ──────────────────────────────────────────────────────────────
// "Discover Your Student Profile" — a 3-question, no-signup quiz sitting
// right under the hero. Each option maps to one of 4 profile types (see
// hero_quiz_data.dart); whichever type collects the most answers wins the
// reveal, and its slug rides along on the /auth redirect as a query param
// for a future onboarding step to read.

Color _heroQuizColor(HeroQuizProfileType type) => switch (type) {
  HeroQuizProfileType.competitor => AppColors.primary,
  HeroQuizProfileType.scholar => AppColors.teal,
  HeroQuizProfileType.strategist => AppColors.violet,
  HeroQuizProfileType.allRounder => AppColors.gold,
};

Color _heroQuizGlow(HeroQuizProfileType type) => switch (type) {
  HeroQuizProfileType.competitor => AppColors.primaryGlow,
  HeroQuizProfileType.scholar => AppColors.tealGlow,
  HeroQuizProfileType.strategist => AppColors.violetGlow,
  HeroQuizProfileType.allRounder => AppColors.goldGlow,
};

enum _HeroQuizStage { intro, question, result }

class _HeroQuizCard extends StatefulWidget {
  const _HeroQuizCard();

  @override
  State<_HeroQuizCard> createState() => _HeroQuizCardState();
}

class _HeroQuizCardState extends State<_HeroQuizCard> {
  _HeroQuizStage _stage = _HeroQuizStage.intro;
  int _questionIndex = 0;
  final List<HeroQuizProfileType> _answers = [];
  HeroQuizProfileType? _result;

  static const _entranceDuration = Duration(milliseconds: 320);

  void _start() => setState(() => _stage = _HeroQuizStage.question);

  void _selectOption(HeroQuizProfileType type) {
    setState(() {
      _answers.add(type);
      if (_questionIndex < kHeroQuizQuestions.length - 1) {
        _questionIndex++;
      } else {
        _result = computeHeroQuizResult(_answers);
        _stage = _HeroQuizStage.result;
      }
    });
  }

  void _restart() {
    setState(() {
      _stage = _HeroQuizStage.intro;
      _questionIndex = 0;
      _answers.clear();
      _result = null;
    });
  }

  Widget _reveal(Widget child) => _RevealFade(
    duration: _entranceDuration,
    curve: _Motion.control,
    moveDistance: 14,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(isNarrow ? 22 : 32),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            // Was a flat `Colors.black` shadow, which turns to grey mud on the
            // light theme's near-white ground. _Elevation tints toward the
            // palette's ink instead, so the card sits in both themes.
            boxShadow: _Elevation.card(hovering: true),
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: _Motion.control,
            alignment: Alignment.topCenter,
            child: switch (_stage) {
              _HeroQuizStage.intro => KeyedSubtree(
                key: const ValueKey('quiz-intro'),
                child: _reveal(_buildIntro()),
              ),
              _HeroQuizStage.question => KeyedSubtree(
                key: ValueKey('quiz-question-$_questionIndex'),
                child: _reveal(_buildQuestion()),
              ),
              _HeroQuizStage.result => KeyedSubtree(
                key: const ValueKey('quiz-result'),
                child: _reveal(_buildResult(context)),
              ),
            },
          ),
        );
      },
    );
  }

  Widget _buildIntro() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primaryGlow,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.primary,
            size: 26,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Not sure where to start?',
          textAlign: TextAlign.center,
          style: AppFonts.serif(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Find out your student profile in 30 seconds — 3 quick '
          'questions, no sign-up required.',
          textAlign: TextAlign.center,
          style: AppFonts.sans(
            fontSize: 14,
            height: 1.55,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        _LandingScreenState._primaryBtn(
          'Start the 30-Second Quiz',
          _start,
        ),
      ],
    );
  }

  Widget _buildQuestion() {
    final question = kHeroQuizQuestions[_questionIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Question ${_questionIndex + 1} of ${kHeroQuizQuestions.length}',
          style: AppFonts.sans(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: (_questionIndex + 1) / kHeroQuizQuestions.length,
            minHeight: 4,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          question.prompt,
          style: AppFonts.serif(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 18),
        ...question.options.map(
          (option) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _HeroQuizOptionTile(
              label: option.label,
              onTap: () => _selectOption(option.type),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult(BuildContext context) {
    final profile = heroQuizProfileFor(_result!);
    final color = _heroQuizColor(profile.type);
    final glow = _heroQuizGlow(profile.type);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'YOUR STUDENT PROFILE',
          style: AppFonts.sans(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: glow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(profile.icon, color: color, size: 32),
        ),
        const SizedBox(height: 16),
        Text(
          profile.name,
          textAlign: TextAlign.center,
          style: AppFonts.serif(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.15,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        // The reveal is the payoff of the whole quiz, so the description gets
        // a measure limit rather than running the card's full width.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(
            profile.description,
            textAlign: TextAlign.center,
            style: AppFonts.sans(
              fontSize: 14,
              height: 1.7,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 28),
        _LandingScreenState._primaryBtn(
          'Get Started as ${profile.name}',
          () => context.go('/auth?profileType=${profile.slug}'),
          accent: color,
        ),
        const SizedBox(height: 14),
        _A11yTappable(
          onTap: _restart,
          semanticLabel: 'Retake the quiz',
          child: Text(
            'Retake the quiz',
            style: AppFonts.sans(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

// Doesn't use the shared _HoverLift (AnimatedScale + the consumer's own
// AnimatedContainer) like _PersonaCard/pricing cards below, because those
// implicit-animation widgets are safe there but NOT here: this tile is built
// inside _buildQuestion(), which _HeroQuizCardState._reveal() places inside
// an AnimatedSize (see build() above). AnimatedSize performs its own
// intermediate layout probe of its child, same as IntrinsicHeight, and an
// implicit Animated* widget in that probed subtree can race it — clicking an
// option re-hit-tests the newly-mounted next-question tile under an
// unmoved cursor, which reliably re-fires MouseRegion.onEnter on almost
// every advance, so this one is a real, frequent trigger, not a
// theoretical one. Same explicit-controller fix as _MvaCardState.
class _HeroQuizOptionTile extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _HeroQuizOptionTile({required this.label, required this.onTap});

  @override
  State<_HeroQuizOptionTile> createState() => _HeroQuizOptionTileState();
}

class _HeroQuizOptionTileState extends State<_HeroQuizOptionTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _kCardHoverDuration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _controller,
    curve: _Motion.control,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Reduced motion: still shows the hover state (border/icon tint) that
    // signals "this option is under the cursor" — just instantly instead of
    // animated, so the feedback isn't lost, only its motion is.
    final reduceMotion = _prefersReducedMotion(context);
    return MouseRegion(
      onEnter: (_) =>
          _controller.animateTo(1, duration: reduceMotion ? Duration.zero : null),
      onExit: (_) =>
          _controller.animateTo(0, duration: reduceMotion ? Duration.zero : null),
      child: _A11yTappable(
        onTap: widget.onTap,
        semanticLabel: widget.label,
        child: AnimatedBuilder(
          animation: _t,
          builder: (context, child) => Transform.scale(
            scale: 1.0 + 0.015 * _t.value,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                // Tactile answer-tap feedback uses the "addictive pop"
                // accent (not the interactive-accent primary) — this is a
                // momentary click/hover flash, the exact case the pop
                // color is reserved for, not a persistent interactive
                // element that would eat into its ~10% budget.
                border: Border.all(
                  color:
                      Color.lerp(
                        AppColors.border,
                        AppColors.gold.withAlpha(140),
                        _t.value,
                      )!,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.label,
                      style: AppFonts.sans(
                        fontSize: 13.5,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: Color.lerp(
                      AppColors.textMuted,
                      AppColors.gold,
                      _t.value,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Theme toggle ───────────────────────────────────────────────────────────

/// Sun/moon toggle visible to signed-out visitors too. Reads/writes the same
/// [themeModeProvider] the signed-in app uses; with no uid yet, setMode()
/// only persists to shared_preferences (no Firestore write).
class _ThemeToggleButton extends ConsumerWidget {
  final bool labeled;
  const _ThemeToggleButton({this.labeled = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLight = ref.watch(themeModeProvider) == ThemeMode.light;

    void toggle() {
      final uid = ref.read(currentUidProvider);
      ref
          .read(themeModeProvider.notifier)
          .setMode(isLight ? ThemeMode.dark : ThemeMode.light, uid: uid);
    }

    final icon = Icon(
      isLight ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
      color: AppColors.textSecondary,
      size: 20,
    );

    if (!labeled) {
      return IconButton(
        tooltip: isLight ? 'Switch to dark mode' : 'Switch to light mode',
        onPressed: toggle,
        icon: icon,
      );
    }

    return InkWell(
      onTap: toggle,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            icon,
            const SizedBox(width: 12),
            Text(
              isLight ? 'Switch to Dark Mode' : 'Switch to Light Mode',
              style: AppFonts.sans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Scroll progress ────────────────────────────────────────────────────────

/// Thin persimmon fill across the very top of the page, tracking scroll
/// position 0%→100%. Sits as its own sibling above [_LandingNav] in the
/// page Column (see build() above) rather than overlaying it, so it never
/// touches the nav bar's own border/shadow/hit-testing.
class _ScrollProgressBar extends StatelessWidget {
  final ScrollController controller;
  const _ScrollProgressBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 3,
      width: double.infinity,
      child: ColoredBox(
        color: AppColors.border,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            var progress = 0.0;
            if (controller.hasClients &&
                controller.position.maxScrollExtent > 0) {
              progress =
                  (controller.offset / controller.position.maxScrollExtent)
                      .clamp(0.0, 1.0);
            }
            return Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress,
                heightFactor: 1,
                child: ColoredBox(color: AppColors.gold),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── Navigation bar ───────────────────────────────────────────────────────────

class _LandingNav extends StatelessWidget {
  final bool mobileMenuOpen;
  final VoidCallback onToggleMobileMenu;
  final VoidCallback onHowItWorksTap;
  final VoidCallback onForStudentsTap;
  final VoidCallback onForSchoolsTap;
  final VoidCallback onPricingTap;

  const _LandingNav({
    required this.mobileMenuOpen,
    required this.onToggleMobileMenu,
    required this.onHowItWorksTap,
    required this.onForStudentsTap,
    required this.onForSchoolsTap,
    required this.onPricingTap,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
            // A hairline alone reads as a seam between two flat planes. A
            // short, tight shadow makes the page pass underneath the bar.
            boxShadow: [
              BoxShadow(
                color: _Elevation.tint.withAlpha(AppColors.isLight ? 14 : 46),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: wide ? _wideBar(context) : _narrowBar(context),
        ),
        if (!wide && mobileMenuOpen) _mobileMenu(context),
      ],
    );
  }

  Widget _wideBar(BuildContext context) => Row(
    children: [
      const _NavLogo(),
      const Spacer(),
      _NavLink('How It Works', onHowItWorksTap),
      _NavLink('For Students', onForStudentsTap),
      _NavLink('For Schools', onForSchoolsTap),
      _NavLink('Pricing', onPricingTap),
      _NavLink('Guides', () => context.push('/blog')),
      _NavLink('University Directory', () => context.push('/universities')),
      _NavLink('FAQ', () => context.push('/faq')),
      const SizedBox(width: 4),
      const _ThemeToggleButton(),
      const Spacer(),
      TextButton(
        onPressed: () => context.go('/auth'),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        ),
        child: Text(
          'Sign In',
          style: AppFonts.sans(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
      const SizedBox(width: 8),
      _LandingScreenState._primaryBtn(
        'Get Started Free',
        () => context.go('/auth'),
        dense: true,
      ),
    ],
  );

  Widget _narrowBar(BuildContext context) => Row(
    children: [
      const _NavLogo(),
      const Spacer(),
      IconButton(
        onPressed: onToggleMobileMenu,
        icon: Icon(
          mobileMenuOpen ? Icons.close_rounded : Icons.menu_rounded,
          color: AppColors.textSecondary,
          size: 22,
        ),
      ),
    ],
  );

  Widget _mobileMenu(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NavLink('How It Works', onHowItWorksTap, fullWidth: true),
        _NavLink('For Students', onForStudentsTap, fullWidth: true),
        _NavLink('For Schools', onForSchoolsTap, fullWidth: true),
        _NavLink('Pricing', onPricingTap, fullWidth: true),
        _NavLink('Guides', () => context.push('/blog'), fullWidth: true),
        _NavLink(
          'University Directory',
          () => context.push('/universities'),
          fullWidth: true,
        ),
        _NavLink('FAQ', () => context.push('/faq'), fullWidth: true),
        const SizedBox(height: 4),
        const _ThemeToggleButton(labeled: true),
        const SizedBox(height: 8),
        Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => context.go('/auth'),
          style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          child: Text(
            'Sign In',
            style: AppFonts.sans(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(height: 8),
        _LandingScreenState._primaryBtn(
          'Get Started Free',
          () => context.go('/auth'),
          fullWidth: true,
        ),
      ],
    ),
  );
}

// ─── Logo ─────────────────────────────────────────────────────────────────────

class _NavLogo extends StatelessWidget {
  const _NavLogo();

  @override
  Widget build(BuildContext context) => _A11yTappable(
    onTap: () => context.go('/'),
    semanticLabel: 'AcademiaVault home',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/app_logo.png',
          width: 30,
          height: 30,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) =>
              Icon(Icons.shield_rounded, color: AppColors.primary, size: 17),
        ),
        const SizedBox(width: 9),
        Text(
          'AcademiaVault',
          style: AppFonts.serif(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
      ],
    ),
  );
}

// ─── Nav link ─────────────────────────────────────────────────────────────────

class _NavLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool fullWidth;

  const _NavLink(this.label, this.onTap, {this.fullWidth = false});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: AppColors.textMuted,
      padding: fullWidth
          ? const EdgeInsets.symmetric(horizontal: 4, vertical: 12)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      alignment: fullWidth ? Alignment.centerLeft : Alignment.center,
    ),
    child: Text(
      label,
      style: AppFonts.sans(fontSize: 13, fontWeight: FontWeight.w500),
    ),
  );
}

// ─── Footer link ─────────────────────────────────────────────────────────────

class _FooterLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _FooterLink(this.label, this.onTap);

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovering = true),
    onExit: (_) => setState(() => _hovering = false),
    // The footer links previously had no hover response at all — the
    // cursor changed and nothing else did. Brightening muted→secondary
    // is the least intrusive way to confirm the target.
    child: _A11yTappable(
      onTap: widget.onTap,
      semanticLabel: widget.label,
      // Was a bare Text with zero padding — a ~15px-tall hit area, well
      // under any touch-target minimum. This padding replaces (not adds to)
      // _FooterColumn's old inter-link SizedBox, so the visual gap between
      // links stays about the same while the tap target grows to ~35px.
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 140),
          curve: _Motion.control,
          style: AppFonts.sans(
            color: _hovering ? AppColors.textPrimary : AppColors.textMuted,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
          child: Text(widget.label),
        ),
      ),
    ),
  );
}

/// One titled group of footer links. Replaces a single 10-item `Row` that
/// squeezed every link to 12px with no grouping — the layout that reads most
/// immediately as "unfinished" on an otherwise composed page.
class _FooterColumn extends StatelessWidget {
  final String title;
  final List<Widget> links;
  const _FooterColumn({required this.title, required this.links});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title.toUpperCase(),
        style: AppFonts.sans(
          color: AppColors.textSecondary,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
      const SizedBox(height: 4),
      // No inter-link gap here anymore — _FooterLink now carries its own
      // vertical padding (touch-target fix), which already provides the
      // visual separation this SizedBox used to.
      for (final link in links) link,
    ],
  );
}

// ─── Problem card ─────────────────────────────────────────────────────────────

class _ProblemData {
  final String number;
  final String title;
  final String body;
  const _ProblemData({
    required this.number,
    required this.title,
    required this.body,
  });
}

class _ProblemCard extends StatelessWidget {
  final _ProblemData data;
  const _ProblemCard({required this.data});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        data.number,
        style: AppFonts.sans(
          color: AppColors.primary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
      const SizedBox(height: 12),
      Text(
        data.title,
        style: AppFonts.serif(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
      ),
      const SizedBox(height: 12),
      Container(height: 2, width: 28, color: AppColors.primary),
      const SizedBox(height: 14),
      Text(
        data.body,
        style: AppFonts.sans(
          color: AppColors.textSecondary,
          fontSize: 13.5,
          height: 1.75,
        ),
      ),
    ],
  );
}

// ─── Feature card ─────────────────────────────────────────────────────────────

class _FeatureData {
  final IconData icon;
  final Color color;
  final Color glow;
  final String title;
  final String description;
  // Only the Global Student Index globe spins on hover — the other three
  // feature icons stay static.
  final bool animatedIcon;

  const _FeatureData({
    required this.icon,
    required this.color,
    required this.glow,
    required this.title,
    required this.description,
    this.animatedIcon = false,
  });
}

class _FeatureCard extends StatefulWidget {
  final _FeatureData data;
  const _FeatureCard({required this.data});

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

// Same explicit-AnimationController + AnimatedBuilder pattern as
// _MvaCardState / _PersonaIconBoxState above — this card sits inside the
// same IntrinsicHeight + _StaggeredReveal combination as those (see the
// feature grid in _solutionSection), so an implicit Animated* widget here
// would risk the same "RenderBox was not laid out" race documented there.
class _FeatureCardState extends State<_FeatureCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _iconController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    final iconBox = Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: data.glow,
        borderRadius: BorderRadius.circular(11),
      ),
      child: !data.animatedIcon
          ? Icon(data.icon, color: data.color, size: 22)
          : AnimatedBuilder(
              animation: _iconController,
              child: Icon(data.icon, color: data.color, size: 22),
              builder: (context, child) {
                // Smooth continuous full rotation — easeInOutCubic
                // accelerates then decelerates through the whole turn,
                // rather than the Vision compass's quick decelerate-and-stop
                // (easeOutCubic). Reads as the world turning, not a needle
                // settling into place.
                final eased = Curves.easeInOutCubic.transform(
                  _iconController.value,
                );
                return Transform.rotate(
                  angle: eased * 2 * math.pi,
                  child: child,
                );
              },
            ),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        iconBox,
        const SizedBox(height: 16),
        Text(
          data.title,
          style: AppFonts.serif(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          data.description,
          style: AppFonts.sans(
            color: AppColors.textSecondary,
            fontSize: 13,
            height: 1.65,
          ),
        ),
      ],
    );

    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: _Elevation.card(),
      ),
      child: content,
    );

    if (!data.animatedIcon) return card;

    // Purely decorative — unlike the hover-lift/quiz-tile controllers above,
    // there's no state to preserve here, so reduced motion simply skips
    // playing it rather than jumping to an end state that looks identical
    // to the start state anyway.
    return MouseRegion(
      onEnter: (_) {
        if (!_prefersReducedMotion(context)) _iconController.forward(from: 0);
      },
      child: card,
    );
  }
}

// ─── Mission / Vision / Approach card ──────────────────────────────────────────

/// Which hover flourish [_MvaAnimatedIcon] plays for a given card's icon.
enum _MvaIconMotion { wave, spin, reveal }

class _MvaData {
  final IconData icon;
  final Color color;
  final Color glow;
  final String title;
  final String body;
  final _MvaIconMotion motion;

  const _MvaData({
    required this.icon,
    required this.color,
    required this.glow,
    required this.title,
    required this.body,
    required this.motion,
  });
}

class _MvaCard extends StatefulWidget {
  final _MvaData data;
  const _MvaCard({required this.data});

  @override
  State<_MvaCard> createState() => _MvaCardState();
}

// Uses an explicit AnimationController + AnimatedBuilder rather than
// AnimatedScale/AnimatedContainer (as it did before). This card sits inside
// an IntrinsicHeight ancestor (equal-height cards in a Row), and implicit
// Animated* widgets drive their RenderObject's layout/paint independently
// via their own ticker, outside Flutter's normal top-down build pass — that
// can race IntrinsicHeight's separate dry-layout probe of its children and
// throw "RenderBox was not laid out". An AnimatedBuilder's rebuilds instead
// flow through the ordinary widget rebuild → layout pipeline, so it can't
// race the probe. Same pattern already used safely by _CountUpStat below,
// which sits inside its own IntrinsicHeight (_HeroStatsRow) without issue.
class _MvaCardState extends State<_MvaCard> with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _controller,
    curve: _Motion.control,
  );

  // Separate controller for the icon flourish: it plays once per hover-in
  // (never reverses/loops, unlike _controller above), so it can't share a
  // ticker with the card's own reversible hover-lift animation. Starts at 1
  // for `reveal` so the fingerprint is fully visible before any hover ever
  // happens, and at 0 for `wave`/`spin` whose rest angle is 0 anyway.
  late final AnimationController _iconController = AnimationController(
    vsync: this,
    duration: _iconMotionDuration(widget.data.motion),
    value: widget.data.motion == _MvaIconMotion.reveal ? 1 : 0,
  );

  static Duration _iconMotionDuration(_MvaIconMotion motion) {
    switch (motion) {
      case _MvaIconMotion.wave:
        return const Duration(milliseconds: 550);
      case _MvaIconMotion.spin:
        return const Duration(milliseconds: 450);
      case _MvaIconMotion.reveal:
        return const Duration(milliseconds: 500);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    // Darkening toward the palette's ink rather than pure black keeps the hue
    // in the family — a black lerp drains saturation toward grey. Three stops
    // weighted past the midpoint hold the accent longer, so the falloff reads
    // as light across a surface instead of a two-colour blend.
    const ink = Color(0xFF1E2229);
    final midShade = Color.lerp(data.color, ink, 0.14)!;
    final deepShade = Color.lerp(data.color, ink, 0.40)!;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(38),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withAlpha(70),
                blurRadius: 22,
                spreadRadius: -4,
              ),
            ],
          ),
          child: _MvaAnimatedIcon(
            animation: _iconController,
            motion: data.motion,
            icon: data.icon,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          data.title,
          style: AppFonts.serif(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          data.body,
          style: AppFonts.sans(
            color: Colors.white.withAlpha(217),
            fontSize: 13,
            height: 1.7,
          ),
        ),
      ],
    );

    final reduceMotion = _prefersReducedMotion(context);
    return MouseRegion(
      onEnter: (_) {
        // Card-level lift is a state signal (border/shadow intensify) —
        // preserve it, just instantly instead of animated. The icon
        // flourish is purely decorative with no state to preserve, so it's
        // skipped outright rather than jumped to an end state.
        _controller.animateTo(1, duration: reduceMotion ? Duration.zero : null);
        if (!reduceMotion) _iconController.forward(from: 0);
      },
      onExit: (_) =>
          _controller.animateTo(0, duration: reduceMotion ? Duration.zero : null),
      child: AnimatedBuilder(
        animation: _t,
        child: content,
        builder: (context, child) {
          final t = _t.value;
          // Matches _HoverLift's 1.015 — two different hover scales on one
          // page is the kind of inconsistency that reads as unfinished.
          return Transform.scale(
            scale: 1.0 + 0.015 * t,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [data.color, midShade, deepShade],
                  stops: const [0, 0.48, 1],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withAlpha((28 + 23 * t).round()),
                ),
                boxShadow: [
                  BoxShadow(
                    color: data.color.withAlpha((55 + 40 * t).round()),
                    blurRadius: 22 + 14 * t,
                    offset: Offset(0, 10 + 6 * t),
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

// ─── Mission / Vision / Approach icon flourish ─────────────────────────────────
// Purely a paint-time effect (Transform/Opacity/ClipRect never change layout
// size), so the 60x60 icon box above stays exactly 60x60 and the 30px icon
// stays exactly 30px regardless of how far it rotates or scales — driven by
// the AnimatedBuilder in _MvaCardState.build, so it flows through the normal
// rebuild pipeline and can't race the IntrinsicHeight/_StaggeredReveal
// ancestors' layout probes the way an implicit Animated* widget could.
class _MvaAnimatedIcon extends StatelessWidget {
  final Animation<double> animation;
  final _MvaIconMotion motion;
  final IconData icon;

  const _MvaAnimatedIcon({
    required this.animation,
    required this.motion,
    required this.icon,
  });

  static const double _iconSize = 30;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: Icon(icon, color: Colors.white, size: _iconSize),
      builder: (context, child) {
        final t = animation.value;
        switch (motion) {
          case _MvaIconMotion.wave:
            return _buildWave(t);
          case _MvaIconMotion.spin:
            // One full rotation eased out (matches _Motion.control, the same
            // deceleration curve the card's own hover-lift uses) so it lands
            // back at its starting orientation instead of ending on an angle.
            final eased = _Motion.control.transform(t);
            return Transform.rotate(angle: eased * 2 * math.pi, child: child);
          case _MvaIconMotion.reveal:
            return _buildReveal(t, child);
        }
      },
    );
  }

  // A single Icon glyph has no addressable ridge/thread geometry to bend
  // individually, so this fakes multi-point cloth motion by slicing the
  // icon into horizontal bands: each band is the full icon re-painted,
  // windowed to just that band's vertical strip via OverflowBox (offsetting
  // which slice is visible) + ClipRect (trimming to the strip), then nudged
  // horizontally by a sine wave whose phase is shifted by vertical position.
  // Top and bottom bands end up out of phase with each other, so the
  // silhouette ripples top-to-bottom like cloth instead of swinging as one
  // rigid pendulum. Every piece here is paint-time (Positioned/Transform/
  // Clip/OverflowBox never resize the outer SizedBox), so the 30px icon
  // footprint the container was sized around is unchanged.
  Widget _buildWave(double t) {
    const bandCount = 4;
    const amplitude = 2.6;
    const cycles = 2.5;
    const phaseSpread = math.pi;
    const bandHeight = _iconSize / bandCount;
    final envelope = 1 - t;

    return SizedBox(
      width: _iconSize,
      height: _iconSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: List.generate(bandCount, (i) {
          final vAlign = -1.0 + 2.0 * i / (bandCount - 1);
          final phase = phaseSpread * i / (bandCount - 1);
          final dx =
              math.sin(t * 2 * math.pi * cycles - phase) *
              amplitude *
              envelope;
          return Positioned(
            top: i * bandHeight,
            left: -4,
            width: _iconSize + 8,
            height: bandHeight,
            child: ClipRect(
              child: Transform.translate(
                offset: Offset(dx, 0),
                child: OverflowBox(
                  minWidth: _iconSize,
                  maxWidth: _iconSize,
                  minHeight: _iconSize,
                  maxHeight: _iconSize,
                  alignment: Alignment(0, vAlign),
                  child: Icon(icon, color: Colors.white, size: _iconSize),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // A single glyph can't reveal ridge-by-ridge literally, so this fakes it
  // with a ShaderMask sweep that jumps in discrete stages rather than
  // fading continuously — `boundary` only advances at 5 fixed points across
  // the animation (via floorToDouble) instead of tracking t smoothly, so
  // the fingerprint visibly fills in top-to-bottom in passes, like ink
  // appearing in stages, rather than one smooth wipe.
  Widget _buildReveal(double t, Widget? child) {
    const stages = 5;
    const feather = 0.05;
    final progress = _Motion.control.transform(t);
    final boundary = (progress * stages).floorToDouble() / stages;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [
          0.0,
          (boundary - feather).clamp(0.0, 1.0),
          (boundary + feather).clamp(0.0, 1.0),
          1.0,
        ],
        colors: const [
          Colors.white,
          Colors.white,
          Colors.transparent,
          Colors.transparent,
        ],
      ).createShader(bounds),
      child: Transform.scale(scale: 0.92 + 0.08 * progress, child: child),
    );
  }
}

// ─── Shared hover-lift wrapper ─────────────────────────────────────────────────
// Same MouseRegion + AnimatedScale mechanics as _MvaCardState above, factored out
// so every other interactive-feeling card (persona, pricing) shares one hover
// language instead of re-implementing the state bool each time.

const _kCardHoverDuration = Duration(milliseconds: 180);

class _HoverLift extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovering) builder;
  const _HoverLift({required this.builder});

  @override
  State<_HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<_HoverLift> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedScale(
        scale: _hovering ? 1.015 : 1.0,
        // The hover state itself (border/shadow, via widget.builder's own
        // `hovering` param) is unaffected either way — only the scale
        // transition's motion is removed under reduced motion.
        duration: _prefersReducedMotion(context)
            ? Duration.zero
            : _kCardHoverDuration,
        curve: _Motion.control,
        child: widget.builder(context, _hovering),
      ),
    );
  }
}

// ─── Accessible tap wrapper ─────────────────────────────────────────────────
// ClickableCursor (glass_card.dart) only swaps the mouse cursor — it adds no
// semantics or keyboard path, unlike the framework's own Button widgets
// (already used correctly elsewhere on this page for the primary CTAs and
// nav links). Every other custom tappable element on the page — links styled
// as plain text, quiz option tiles, the nav logo, role-toggle chips — needs
// the same three things those buttons get for free: announced as a button
// (or a toggle, via [selected]), reachable by Tab, and activatable with
// Enter/Space. FocusableActionDetector adds the focus node + hover tracking;
// only the ActivateIntent action needs registering, since Flutter's default
// WidgetsApp shortcuts already bind Enter/Space to it. Purely additive — the
// existing pointer/hit-test/visual behavior of the wrapped child is
// unchanged.
class _A11yTappable extends StatelessWidget {
  final VoidCallback onTap;
  final String semanticLabel;
  final bool? selected;
  final Widget child;

  const _A11yTappable({
    required this.onTap,
    required this.semanticLabel,
    this.selected,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      selected: selected,
      onTap: onTap,
      child: FocusableActionDetector(
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onTap();
              return null;
            },
          ),
        },
        child: ClickableCursor(
          child: GestureDetector(onTap: onTap, child: child),
        ),
      ),
    );
  }
}

// ─── Persona card ─────────────────────────────────────────────────────────────

enum _PersonaLinkType { auth, mailto }

class _PersonaData {
  final IconData icon;
  final Color color;
  final Color glow;
  final String label;
  final String headline;
  final String body;
  final String linkLabel;
  final _PersonaLinkType linkType;
  // Only the "For Students" rocket gets the launch flourish — the other two
  // personas' icons (shield, school) stay static.
  final bool animatedIcon;

  const _PersonaData({
    required this.icon,
    required this.color,
    required this.glow,
    required this.label,
    required this.headline,
    required this.body,
    required this.linkLabel,
    required this.linkType,
    this.animatedIcon = false,
  });
}

class _PersonaCard extends StatelessWidget {
  final _PersonaData data;
  const _PersonaCard({required this.data});

  Future<void> _handleTap(BuildContext context) async {
    if (data.linkType == _PersonaLinkType.mailto) {
      final uri = Uri(
        scheme: 'mailto',
        path: 'hello@academiavault.com',
        queryParameters: {'subject': 'School Pilot Inquiry'},
      );
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
      return;
    }
    context.go('/auth');
  }

  @override
  Widget build(BuildContext context) => _HoverLift(
    builder: (context, hovering) => AnimatedContainer(
      duration: _kCardHoverDuration,
      curve: _Motion.control,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hovering ? data.color.withAlpha(130) : AppColors.border,
        ),
        // Rest keeps the neutral depth every card on the page now shares;
        // hover deepens it and adds the persona's own hue underneath, so the
        // colour reads as the card's light source rather than a coloured ring.
        boxShadow: hovering
            ? [
                BoxShadow(
                  color: data.color.withAlpha(38),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
                ..._Elevation.card(hovering: true),
              ]
            : _Elevation.card(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PersonaIconBox(
            icon: data.icon,
            color: data.color,
            glow: data.glow,
            hovering: hovering,
            animated: data.animatedIcon,
          ),
          const SizedBox(height: 18),
          Text(
            data.label,
            style: AppFonts.sans(
              color: data.color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data.headline,
            style: AppFonts.serif(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data.body,
            style: AppFonts.sans(
              color: AppColors.textSecondary,
              fontSize: 13.5,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 10),
          _A11yTappable(
            onTap: () => _handleTap(context),
            semanticLabel: data.linkLabel,
            // Was a bare Text with zero padding. This padding replaces
            // (shrunk from 18 to 10) most of the SizedBox above, so the
            // visual gap before the link is close to unchanged while the
            // tap target grows from ~16px to ~32px tall.
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
              child: Text(
                data.linkLabel,
                style: AppFonts.sans(
                  color: data.color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ─── Persona icon (with the "For Students" launch flourish) ───────────────────
// Reacts to the `hovering` bool _HoverLift already passes down (same
// hover-detection this page uses everywhere) rather than owning a second
// MouseRegion, so hovering anywhere on the card triggers it, consistent with
// every other hover effect on these cards. The AnimationController only
// plays forward, once, on the false→true edge — never on exit, never
// looping — and Transform/Opacity/Positioned are all paint-time, so the 44x44
// box and 22px icon stay exactly the size they were.
class _PersonaIconBox extends StatefulWidget {
  final IconData icon;
  final Color color;
  final Color glow;
  final bool hovering;
  final bool animated;

  const _PersonaIconBox({
    required this.icon,
    required this.color,
    required this.glow,
    required this.hovering,
    required this.animated,
  });

  @override
  State<_PersonaIconBox> createState() => _PersonaIconBoxState();
}

class _PersonaIconBoxState extends State<_PersonaIconBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  // 7 stars, each with its own angle/speed/distance/size, so they don't
  // move in lockstep the way the old 3 fixed offsets did — reads as a small
  // starfield streaking past at varied rates rather than a few dots fading
  // in place.
  static const _starCount = 7;

  @override
  void didUpdateWidget(covariant _PersonaIconBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Purely decorative (no state to preserve), so reduced motion skips
    // playing it outright rather than jumping to an end state.
    if (widget.animated &&
        widget.hovering &&
        !oldWidget.hovering &&
        !_prefersReducedMotion(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: widget.glow,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(widget.icon, color: widget.color, size: 22),
    );

    if (!widget.animated) return box;

    return AnimatedBuilder(
      animation: _controller,
      child: box,
      builder: (context, child) {
        final t = _controller.value;
        // 0 -> 1 -> 0 hop envelope: rises and tilts like liftoff, then
        // settles back to rest by the time the animation ends.
        final hop = math.sin(math.pi * t);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Transform.translate(
              offset: Offset(0, -5 * hop),
              child: Transform.rotate(angle: -0.16 * hop, child: child),
            ),
            for (var i = 0; i < _starCount; i++) _star(index: i, t: t),
          ],
        );
      },
    );
  }

  Widget _star({required int index, required double t}) {
    // Deterministic per-index spread rather than true randomness, so the
    // pattern is stable across rebuilds: angle sweeps the full circle with
    // a bit of jitter, and speed/travel distance/size all vary by index so
    // stars pass at different rates and directions, like parallax.
    final angle =
        (index / _starCount) * 2 * math.pi +
        ((index * 37) % 50 - 25) * math.pi / 180;
    final speed = 0.7 + (index % 4) * 0.18; // 0.70 - 1.24
    final maxDist = 9.0 + (index % 3) * 5.0; // 9 / 14 / 19 px
    final size = index.isEven ? 1.4 : 2.0; // 1-2px
    final local = (t * speed - index * 0.05).clamp(0.0, 1.0);
    final dist = maxDist * local;
    final dx = math.cos(angle) * dist;
    final dy = math.sin(angle) * dist;
    final opacity = math.sin(math.pi * local).clamp(0.0, 1.0);
    return Positioned(
      left: 22 + dx - size / 2,
      top: 22 + dy - size / 2,
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

// ─── Pricing cards ────────────────────────────────────────────────────────────

class _FreePricingCard extends StatelessWidget {
  final VoidCallback onGetStarted;
  const _FreePricingCard({required this.onGetStarted});

  @override
  Widget build(BuildContext context) => _HoverLift(
    builder: (context, hovering) => AnimatedContainer(
      duration: _kCardHoverDuration,
      curve: _Motion.control,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hovering
              ? AppColors.primary.withAlpha(130)
              : AppColors.border,
        ),
        boxShadow: hovering
            ? [
                BoxShadow(
                  color: AppColors.primary.withAlpha(34),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
                ..._Elevation.card(hovering: true),
              ]
            : _Elevation.card(),
      ),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explorer',
          style: AppFonts.serif(
            color: AppColors.textPrimary,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$0',
              style: AppFonts.serif(
                color: AppColors.textPrimary,
                fontSize: 38,
                fontWeight: FontWeight.w700,
                height: 1,
                letterSpacing: _Type.displayTracking(38),
              ),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                'forever',
                style: AppFonts.sans(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Everything you need to get started.',
          style: AppFonts.sans(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 22),
        Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 20),
        ...[
          'Student profile',
          'Competition tracker',
          'Scholarship finder (basic)',
          'Portfolio page',
          'AI coach (5 sessions / month)',
          'Step explanations (10 per month)',
          'App Shield analysis (1 per month)',
          'Intelligence Report (1 per month)',
          'Recommendation letter drafts (2 per month)',
          'Curriculum guide',
          'Peer network access',
          'Global Competitive Index',
        ].map((f) => _PricingRow(label: f, included: true)),
        ...[
          'GCI Peer Deficit Analysis',
          'App Shield Deep Scan',
          'University Match Score',
          'Profile Simulator',
        ].map((f) => _PricingRow(label: f, included: false)),
        const SizedBox(height: 26),
        _LandingScreenState._primaryBtn(
          'Get Started Free',
          onGetStarted,
          fullWidth: true,
        ),
      ],
      ),
    ),
  );
}

class _ProPricingCard extends StatelessWidget {
  const _ProPricingCard();

  @override
  Widget build(BuildContext context) => _HoverLift(
    builder: (context, hovering) => AnimatedContainer(
      duration: _kCardHoverDuration,
      curve: _Motion.control,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.gold.withAlpha(hovering ? 200 : 120),
          width: 1.5,
        ),
        // The recommended plan sits a step higher than Explorer even at rest,
        // so the pricing hierarchy is legible without hovering anything.
        boxShadow: hovering
            ? [
                BoxShadow(
                  color: AppColors.gold.withAlpha(44),
                  blurRadius: 34,
                  offset: const Offset(0, 16),
                ),
                ..._Elevation.card(hovering: true),
              ]
            : _Elevation.card(hovering: true),
      ),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Strategic',
              style: AppFonts.serif(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.gold.withAlpha(22),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.gold.withAlpha(80)),
              ),
              child: Text(
                'PLANNED FOUNDING PRICE',
                style: AppFonts.sans(
                  // Light mode's gold (#FF6B00) on its own ~9%-tinted
                  // background computed to 2.6:1, failing WCAG AA even at
                  // this small size — a darker persimmon (#BC4F00) reaches
                  // 4.52:1 while staying in-hue. Dark mode's gold (#FF9100)
                  // already passes (6.48:1) on its darker tinted background,
                  // so only the light-theme value needed correcting.
                  color: AppColors.isLight
                      ? const Color(0xFFBC4F00)
                      : AppColors.gold,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$39',
              style: AppFonts.serif(
                color: AppColors.textPrimary,
                fontSize: 38,
                fontWeight: FontWeight.w700,
                height: 1,
                letterSpacing: _Type.displayTracking(38),
              ),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                '/ month',
                style: AppFonts.sans(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'The full intelligence layer for serious students.',
          style: AppFonts.sans(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 22),
        Divider(color: AppColors.border, height: 1),
        const SizedBox(height: 20),
        ...[
          'Everything in Explorer',
          'Unlimited AI coaching sessions',
          'Unlimited step explanations',
          'Unlimited App Shield analysis',
          'Unlimited Intelligence Reports',
          'Unlimited recommendation letter drafts',
          'GCI Peer Deficit Analysis',
          'App Shield Deep Scan',
          'University Match Score',
          'Profile Simulator',
          'Priority support',
          'Waitlist members keep this price for as long as they stay subscribed',
        ].map((f) => _PricingRow(label: f, included: true)),
        const SizedBox(height: 26),
        _LandingScreenState._primaryBtn(
          'Join Priority Waitlist',
          () => showWaitlistDialog(context, featureName: 'Strategic Plan'),
          accent: AppColors.gold,
          fullWidth: true,
          icon: Icons.star_rounded,
        ),
      ],
      ),
    ),
  );
}

class _PricingRow extends StatelessWidget {
  final String label;
  final bool included;
  const _PricingRow({required this.label, required this.included});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(
      children: [
        Icon(
          included ? Icons.check_rounded : Icons.remove_rounded,
          color: included ? AppColors.emerald : AppColors.textMuted,
          size: 16,
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: AppFonts.sans(
            color: included ? AppColors.textSecondary : AppColors.textMuted,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}

// ─── Register Interest dialog ─────────────────────────────────────────────────

class _RegisterInterestDialog extends StatefulWidget {
  const _RegisterInterestDialog();

  @override
  State<_RegisterInterestDialog> createState() =>
      _RegisterInterestDialogState();
}

class _RegisterInterestDialogState extends State<_RegisterInterestDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _role = 'Student';
  bool _loading = false;
  bool _submitted = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await FirestoreService.instance.registerInterest(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        role: _role,
      );
      if (mounted) {
        setState(() {
          _submitted = true;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Something went wrong. Please try again.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: AppColors.surfaceElevated,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: AppColors.border),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: _submitted ? _successView(context) : _formView(context),
      ),
    ),
  );

  Widget _successView(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.emerald.withAlpha(25),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.emerald.withAlpha(80)),
        ),
        child: Icon(Icons.check_rounded, color: AppColors.emerald, size: 28),
      ),
      const SizedBox(height: 20),
      Text(
        "We'll be in touch!",
        style: AppFonts.serif(
          color: AppColors.textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        "Thanks for registering your interest. We'll notify you when school accounts launch.",
        textAlign: TextAlign.center,
        style: AppFonts.sans(
          color: AppColors.textSecondary,
          fontSize: 13,
          height: 1.6,
        ),
      ),
      const SizedBox(height: 24),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          'Done',
          style: AppFonts.sans(
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );

  Widget _formView(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.shield_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Register Interest',
                    style: AppFonts.serif(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'For Schools - coming soon',
                    style: AppFonts.sans(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.close_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _fieldLabel('Full name'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _nameCtrl,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
          textCapitalization: TextCapitalization.words,
          decoration: _fieldDeco('e.g. Alex Johnson'),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Please enter your name.'
              : null,
        ),
        const SizedBox(height: 16),
        _fieldLabel('Email address'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: _fieldDeco('you@school.edu'),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Please enter your email.';
            }
            if (!v.contains('@') || !v.contains('.')) {
              return 'Enter a valid email address.';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _fieldLabel('I am a…'),
        const SizedBox(height: 10),
        _RoleSelector(
          selected: _role,
          onChanged: (r) => setState(() => _role = r),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.rose.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.rose.withAlpha(80)),
            ),
            child: Text(
              _error!,
              style: TextStyle(color: AppColors.rose, fontSize: 12),
            ),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _loading ? null : _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.primary.withAlpha(120),
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: _loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  'Register Interest',
                  style: AppFonts.sans(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ],
    ),
  );

  static Widget _fieldLabel(String text) => Text(
    text,
    style: AppFonts.sans(
      color: AppColors.textSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
  );

  static InputDecoration _fieldDeco(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.rose),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.rose, width: 1.5),
    ),
  );
}

// ─── Contact form ─────────────────────────────────────────────────────────────

class _ContactForm extends StatefulWidget {
  const _ContactForm();

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _loading = false;
  bool _submitted = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await FirestoreService.instance.submitContactMessage(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        message: _messageCtrl.text.trim(),
      );
      if (mounted) {
        setState(() {
          _submitted = true;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Something went wrong. Please try again.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: _submitted ? _successView() : _formView(),
  );

  Widget _successView() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.emerald.withAlpha(25),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.emerald.withAlpha(80)),
        ),
        child: Icon(Icons.check_rounded, color: AppColors.emerald, size: 28),
      ),
      const SizedBox(height: 20),
      Text(
        'Message sent — thank you.',
        style: AppFonts.serif(
          color: AppColors.textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'A real person reads every message that comes through here, and we respond promptly.',
        textAlign: TextAlign.center,
        style: AppFonts.sans(
          color: AppColors.textSecondary,
          fontSize: 13,
          height: 1.6,
        ),
      ),
      const SizedBox(height: 20),
      TextButton(
        onPressed: () {
          _nameCtrl.clear();
          _emailCtrl.clear();
          _messageCtrl.clear();
          setState(() {
            _submitted = false;
            _error = null;
          });
        },
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        child: Text(
          'Send another message',
          style: AppFonts.sans(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );

  Widget _formView() => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Name'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _nameCtrl,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
          textCapitalization: TextCapitalization.words,
          decoration: _fieldDeco('e.g. Alex Johnson'),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Please enter your name.'
              : null,
        ),
        const SizedBox(height: 16),
        _fieldLabel('Email address'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: _fieldDeco('you@email.com'),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Please enter your email.';
            }
            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
              return 'Enter a valid email address.';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _fieldLabel('Message'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _messageCtrl,
          minLines: 4,
          maxLines: 8,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: _fieldDeco('How can we help?'),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'Please enter a message.'
              : null,
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.rose.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.rose.withAlpha(80)),
            ),
            child: Text(
              _error!,
              style: TextStyle(color: AppColors.rose, fontSize: 12),
            ),
          ),
        ],
        const SizedBox(height: 22),
        FilledButton(
          onPressed: _loading ? null : _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.primary.withAlpha(120),
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: _loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  'Send Message',
                  style: AppFonts.sans(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: Text(
            'We read every message and respond promptly — no auto-replies.',
            textAlign: TextAlign.center,
            style: AppFonts.sans(
              color: AppColors.textMuted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );

  static Widget _fieldLabel(String text) => Text(
    text,
    style: AppFonts.sans(
      color: AppColors.textSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
  );

  static InputDecoration _fieldDeco(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.rose),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.rose, width: 1.5),
    ),
  );
}

class _RoleSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _RoleSelector({required this.selected, required this.onChanged});

  static const _roles = ['Student', 'Teacher', 'School Administrator'];

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: _roles.map((role) {
      final active = role == selected;
      return _A11yTappable(
        onTap: () => onChanged(role),
        semanticLabel: role,
        selected: active,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          // Vertical padding raised from 8 to 12 — the chip's tap target was
          // ~32px tall, under the touch-target minimum; this brings it to
          // ~37-40px without visibly bloating a compact segmented control.
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: active ? AppColors.primaryGlow : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active ? AppColors.primary : AppColors.border,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Text(
            role,
            style: AppFonts.sans(
              color: active ? AppColors.primary : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      );
    }).toList(),
  );
}
