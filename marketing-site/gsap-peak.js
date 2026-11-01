/* ─── Hero stats count-up ────────────────────────────────────────────────
   Matches the Flutter app's _HeroStatsRow/_CountUpStat exactly: real counts
   (no "+" rounding), a single count-up from 0 the first time the row is
   ~30% visible, 1200ms, ease-out, and never replayed. No pinning, no
   "verification stamp" — that was a creative addition for a later phase.
   GSAP is used here only for the tween itself (a simple, non-pinned
   count-up is not the kind of "creative effect" being held back); the
   ScrollTrigger plugin stays loaded and unused, ready for that later phase. */
(function () {
  'use strict';

  var row = document.getElementById('heroStats');
  if (!row) return;

  var reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var nums = Array.prototype.slice.call(row.querySelectorAll('[data-num]'));

  function finalState() {
    nums.forEach(function (el) {
      el.textContent = el.dataset.count;
    });
  }

  function countUp() {
    if (typeof window.gsap === 'undefined') {
      finalState();
      return;
    }
    nums.forEach(function (el) {
      var target = parseInt(el.dataset.count, 10);
      var proxy = { value: 0 };
      gsap.to(proxy, {
        value: target,
        duration: 1.2,
        ease: 'power2.out',
        onUpdate: function () {
          el.textContent = Math.round(proxy.value);
        }
      });
    });
  }

  if (reduceMotion) {
    finalState();
    return;
  }

  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            countUp();
            io.disconnect();
          }
        });
      },
      { threshold: 0.3 }
    );
    io.observe(row);
  } else {
    countUp();
  }
})();

/* ─── Phase 2: GSAP-driven parallax ──────────────────────────────────────
   The hero screenshot and the mission-band photo get a genuinely
   scroll-linked drift via ScrollTrigger's scrub, rather than the hand-
   rolled rAF/scroll-listener parallax the rest of the page's [data-parallax]
   elements (e.g. the For Schools photo) still use — a scrubbed ScrollTrigger
   is smoother and doesn't fight the browser's own scroll timing the way a
   plain scroll-event listener can. Layout is untouched: only `transform`
   is animated, on the image itself, never the frame around it. */
(function gsapParallax() {
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  if (typeof window.gsap === 'undefined' || typeof window.ScrollTrigger === 'undefined') return;
  gsap.registerPlugin(ScrollTrigger);

  document.querySelectorAll('[data-gsap-parallax]').forEach(function (el) {
    var speed = parseFloat(el.dataset.gsapParallax) || 0.08;
    var target = el.tagName === 'IMG' ? el : el.querySelector('img');
    if (!target) return;
    gsap.to(target, {
      yPercent: speed * 100,
      ease: 'none',
      scrollTrigger: {
        trigger: el,
        start: 'top bottom',
        end: 'bottom top',
        scrub: 0.4
      }
    });
  });
})();

/* ─── Phase 2: the "VERIFIED" signature stamp, as a decorative accent ────
   Re-introduces the stamp motif from the original creative direction, but
   scoped this time as a small addition next to already-verified content
   (the trust badge, the social-proof line) rather than a restructuring of
   the hero — the earlier full pinned "peak moment" section was reverted
   because it replaced verified layout/copy, not because the stamp itself
   was wrong. Same mechanics as before: scale-overshoot-then-settle with a
   slight rotation, back.out easing, plus a fading radial ink-bleed puff —
   just smaller, and fired once per element via a plain IntersectionObserver
   rather than tied to any scroll-scrub. */
(function miniStamps() {
  var els = document.querySelectorAll('[data-mini-stamp]');
  if (!els.length) return;
  var reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var rotations = [-8, 6];

  function finalState(el) {
    el.style.opacity = '1';
    el.style.transform = 'scale(1) rotate(-6deg)';
    el.classList.add('is-stamped');
  }

  if (reduceMotion || typeof window.gsap === 'undefined') {
    els.forEach(finalState);
    return;
  }

  if (!('IntersectionObserver' in window)) {
    els.forEach(finalState);
    return;
  }

  var io = new IntersectionObserver(
    function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        var el = entry.target;
        io.unobserve(el);
        var i = Array.prototype.indexOf.call(els, el);
        gsap.to(el, {
          opacity: 1,
          scale: 1,
          rotate: rotations[i % rotations.length],
          duration: 0.5,
          ease: 'back.out(2.6)',
          onStart: function () { el.classList.add('is-stamped'); }
        });
      });
    },
    { threshold: 0.4 }
  );
  els.forEach(function (el) { io.observe(el); });
})();

/* ─── Stage 1: hero scroll-exit → screenshot grow (desktop only) ────────
   Beat 1 of the two-beat scroll moment (the other beat is Personas'
   [data-reveal-blur] entrance in styles.css/script.js — a separate,
   independent trigger, not sharing a pinned element with this one).
   As the visitor scrolls past the hero, hero-copy pans up and out while
   hero-visual grows and shifts toward the space it vacates. Deliberately
   NOT pinned: an earlier pinned version (+=550px) worked for the tween
   itself, but GSAP sizes the pin-spacer once, from .hero's original
   height, and that spacer doesn't shrink even though hero-copy fading to
   opacity:0 leaves its box (and thus the row's height) unchanged — the
   spacer ends up reserving scroll distance for a tall column that's no
   longer there, which reads as a dead blank gap before the Quiz section.
   Scrubbing across .hero's own natural scroll-out range instead (no pin,
   no spacer) ties the tween to real, already-existing scroll distance, so
   there's nothing to desync. Rest state (before any scroll) is untouched —
   the tween's start values match the default CSS exactly, and mobile /
   prefers-reduced-motion skip this entirely. */
(function heroScrollExit() {
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  if (window.matchMedia('(max-width: 800px)').matches) return;
  if (typeof window.gsap === 'undefined' || typeof window.ScrollTrigger === 'undefined') return;
  gsap.registerPlugin(ScrollTrigger);

  var hero = document.querySelector('.hero');
  var copy = document.querySelector('.hero-copy');
  var visual = document.querySelector('.hero-visual');
  if (!hero || !copy || !visual) return;

  // Deferred a tick: script.js's [data-reveal] IntersectionObserver commits
  // the entrance fade-up (opacity 0 -> 1) asynchronously, and this IIFE
  // otherwise runs in the same synchronous pass, before that commit. If
  // GSAP snapshots the tween's start state that early, it captures the
  // still-opacity:0 pre-reveal value and writes it inline, permanently
  // outranking the CSS class that was about to reveal the element.
  setTimeout(function () {
    // GSAP's scrub needs sole ownership of transform/opacity on these two —
    // the shared [data-reveal] CSS transition would otherwise smooth over
    // every scroll-driven style write, making the scrub lag behind the
    // actual scroll position instead of tracking it 1:1.
    copy.style.transition = 'none';
    visual.style.transition = 'none';

    gsap.timeline({
      scrollTrigger: {
        trigger: hero,
        start: 'top top',
        end: 'bottom top',
        scrub: true
      }
    })
      .to(copy, { opacity: 0, y: -60, ease: 'none' }, 0)
      .to(visual, { scale: 1.12, x: '-8%', ease: 'none' }, 0);
  }, 100);
})();
