(function () {
  'use strict';

  var reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ─── App-link theme handoff ─────────────────────────────────────────────
     app.academiavault.com is a different origin, so it can't read this
     site's av_theme localStorage key — a visitor who picked light mode
     here would otherwise land in the app in whatever theme it happens to
     default to. Every link/redirect into the app instead carries the
     current theme as a query param; the Flutter app reads it on startup
     and adopts it as the stored preference for that visit (see main.dart).
     Existing query strings (e.g. ?profileType=...) are preserved — this
     only ever sets/overwrites the "theme" key, never wipes the rest. */
  var APP_ORIGIN = 'https://app.academiavault.com';

  function currentTheme() {
    return document.documentElement.getAttribute('data-theme') === 'dark' ? 'dark' : 'light';
  }

  // For hrefs/redirects built dynamically in JS (quiz result CTA, mascot).
  function appUrl(url) {
    var u;
    try { u = new URL(url, window.location.href); } catch (e) { return url; }
    u.searchParams.set('theme', currentTheme());
    return u.toString();
  }

  // For the static <a href="https://app.academiavault.com/..."> links
  // already in the markup (nav, footer, hero, personas, pricing) — re-run
  // on load and on every theme toggle so they always reflect the current
  // choice, without hand-editing each one in index.html.
  function refreshAppLinks() {
    var theme = currentTheme();
    document.querySelectorAll('a[href^="' + APP_ORIGIN + '"]').forEach(function (a) {
      if (!a.dataset.baseHref) a.dataset.baseHref = a.getAttribute('href');
      var u;
      try { u = new URL(a.dataset.baseHref, window.location.href); } catch (e) { return; }
      u.searchParams.set('theme', theme);
      a.setAttribute('href', u.toString());
    });
  }
  refreshAppLinks();

  /* ─── Mobile nav toggle ────────────────────────────────────────────────── */
  (function navToggle() {
    var toggle = document.getElementById('navToggle');
    var nav = document.getElementById('primaryNav');
    if (!toggle || !nav) return;
    toggle.addEventListener('click', function () {
      var isOpen = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
    });
    nav.querySelectorAll('a').forEach(function (link) {
      link.addEventListener('click', function () {
        nav.classList.remove('open');
        toggle.setAttribute('aria-expanded', 'false');
      });
    });
  })();

  /* ─── Theme toggle ─────────────────────────────────────────────────────── */
  (function themeToggle() {
    var btn = document.getElementById('themeToggle');
    if (!btn) return;
    var root = document.documentElement;
    var heroShot = document.getElementById('heroScreenshot');

    function isDark() { return root.getAttribute('data-theme') === 'dark'; }

    function apply(dark) {
      if (dark) root.setAttribute('data-theme', 'dark');
      else root.removeAttribute('data-theme');
      btn.setAttribute('aria-label', dark ? 'Switch to light mode' : 'Switch to dark mode');
      btn.setAttribute('title', dark ? 'Switch to light mode' : 'Switch to dark mode');
      // Flutter swaps to a genuinely different screenshot asset per theme
      // (_InteractiveScreenshot), not just a filter over one image.
      if (heroShot) {
        var wanted = dark ? heroShot.dataset.srcDark : heroShot.dataset.srcLight;
        if (wanted && heroShot.getAttribute('src') !== wanted) heroShot.src = wanted;
      }
      refreshAppLinks();
    }

    apply(isDark()); // sync label + hero screenshot with whatever the head-inline script already set
    btn.addEventListener('click', function () {
      var dark = !isDark();
      apply(dark);
      try { localStorage.setItem('av_theme', dark ? 'dark' : 'light'); } catch (e) {}
    });
  })();

  /* ─── Scroll progress bar ──────────────────────────────────────────────── */
  (function scrollProgress() {
    var fill = document.getElementById('scrollProgressFill');
    if (!fill) return;
    var ticking = false;
    function update() {
      var doc = document.documentElement;
      var max = doc.scrollHeight - doc.clientHeight;
      var pct = max > 0 ? Math.min(1, Math.max(0, doc.scrollTop / max)) : 0;
      fill.style.width = (pct * 100) + '%';
      ticking = false;
    }
    window.addEventListener('scroll', function () {
      if (!ticking) { requestAnimationFrame(update); ticking = true; }
    }, { passive: true });
    update();
  })();

  /* ─── Scroll reveal ────────────────────────────────────────────────────── */
  (function reveals() {
    // [data-reveal-blur] (Personas' heading/lede only, see styles.css) rides
    // the same observer/trigger-once mechanism as [data-reveal] — just a
    // different CSS treatment, not a second reveal system.
    var els = Array.prototype.slice.call(document.querySelectorAll('[data-reveal], [data-reveal-blur]'));
    if (!els.length) return;

    // Cards sharing a grid (persona/problem/feature/mva) cascade in 80ms
    // apart, same as Flutter's _StaggeredReveal, instead of every card in
    // the row fading in at the exact same instant.
    var GROUPS = '.persona-grid, .problem-grid, .feature-grid, .mva-grid';
    els.forEach(function (el) {
      var parent = el.closest(GROUPS);
      if (!parent) return;
      var siblings = Array.prototype.slice.call(parent.children).filter(function (c) {
        return c.hasAttribute('data-reveal');
      });
      var idx = siblings.indexOf(el);
      if (idx > 0) el.style.transitionDelay = (idx * 80) + 'ms';
    });

    if (reduceMotion || !('IntersectionObserver' in window)) {
      els.forEach(function (el) { el.classList.add('is-visible'); });
      return;
    }
    var io = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add('is-visible');
            io.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.15 }
    );
    els.forEach(function (el) { io.observe(el); });
  })();

  /* ─── Hero headline: progressive word assembly ────────────────────────── */
  (function assembleHeadline() {
    var h1 = document.querySelector('[data-assemble]');
    if (!h1) return;
    // Flutter's headline has one hard line break baked into the string
    // itself ('...being\nbuilt right now.'), not just natural wrap — split
    // on the <br> the markup already carries and rebuild each side as
    // word-spans, re-inserting a real <br> between them so the mandatory
    // break survives the rebuild.
    var segments = h1.innerHTML.split(/<br\s*\/?>/i).map(function (s) { return s.trim(); });
    h1.innerHTML = '';
    var spans = [];
    segments.forEach(function (segment, segIdx) {
      var words = segment.split(' ');
      words.forEach(function (w, i) {
        var span = document.createElement('span');
        span.className = 'word';
        span.textContent = w;
        h1.appendChild(span);
        spans.push(span);
        if (i < words.length - 1) h1.appendChild(document.createTextNode(' '));
      });
      if (segIdx < segments.length - 1) h1.appendChild(document.createElement('br'));
    });
    if (reduceMotion) {
      spans.forEach(function (w) { w.classList.add('is-in'); });
      return;
    }
    spans.forEach(function (span, i) {
      setTimeout(function () { span.classList.add('is-in'); }, 120 + i * 55);
    });
  })();

  /* ─── Parallax (rAF-throttled, transform only) ────────────────────────── */
  (function parallax() {
    var els = Array.prototype.slice.call(document.querySelectorAll('[data-parallax]'));
    if (!els.length || reduceMotion) return;
    var ticking = false;

    function update() {
      var vh = window.innerHeight;
      els.forEach(function (el) {
        var speed = parseFloat(el.dataset.parallax) || 0.05;
        var rect = el.getBoundingClientRect();
        var centerOffset = rect.top + rect.height / 2 - vh / 2;
        var img = el.tagName === 'IMG' ? el : el.querySelector('img');
        var target = img || el;
        target.style.transform = 'translateY(' + (-centerOffset * speed) + 'px)';
      });
      ticking = false;
    }
    window.addEventListener('scroll', function () {
      if (!ticking) { window.requestAnimationFrame(update); ticking = true; }
    }, { passive: true });
    update();
  })();

  /* ─── Hero quiz ────────────────────────────────────────────────────────── */
  (function heroQuiz() {
    var card = document.getElementById('quizCard');
    if (!card) return;

    var QUESTIONS = [
      {
        prompt: "A new competition or opportunity comes up. What's your first instinct?",
        options: [
          { label: 'Check the rankings: I want to know who else is competing.', type: 'competitor' },
          { label: 'Look up which universities or professors care about it.', type: 'scholar' },
          { label: 'See how it fits into my long-term plan and portfolio.', type: 'strategist' },
          { label: "Weigh it against everything else I'm already doing.", type: 'allRounder' }
        ]
      },
      {
        prompt: 'What does "success" look like to you right now?',
        options: [
          { label: 'Winning: placing at nationals, topping a leaderboard.', type: 'competitor' },
          { label: 'Mastering a subject deeply enough to do real research.', type: 'scholar' },
          { label: 'Having a portfolio so strong my application builds itself.', type: 'strategist' },
          { label: 'Staying well-rounded across academics, activities, and life.', type: 'allRounder' }
        ]
      },
      {
        prompt: 'How do you actually spend your free study time?',
        options: [
          { label: 'Practicing for whatever competition is coming up next.', type: 'competitor' },
          { label: 'Reading and going deeper on subjects that fascinate me.', type: 'scholar' },
          { label: 'Planning out my next two or three years of moves.', type: 'strategist' },
          { label: 'A little bit of everything, depending on the week.', type: 'allRounder' }
        ]
      }
    ];

    var PROFILES = {
      competitor: {
        name: 'The Competitor',
        slug: 'competitor',
        desc: "You're energized by head-to-head challenges and clear rankings. Nothing motivates you like knowing exactly where you stand. AcademiaVault tracks every competition deadline and shows your live standing against peers, so you always know what to chase next.",
        icon: '<svg viewBox="0 0 24 24" width="30" height="30"><path fill="currentColor" d="M12 2l2.4 5.5L20 8l-4.6 3.8L16.8 18 12 14.8 7.2 18l1.4-6.2L4 8l5.6-.5L12 2z"/></svg>',
        color: 'var(--teal)', glow: 'var(--teal-glow)'
      },
      scholar: {
        name: 'The Scholar',
        slug: 'scholar',
        desc: 'You go deep, not wide. Real understanding and research matter more to you than trophies. AcademiaVault helps you build a body of academic work that speaks for itself, from research projects to a university-ready portfolio.',
        icon: '<svg viewBox="0 0 24 24" width="30" height="30"><path fill="currentColor" d="M4 5c2-1 5-1 7 0v14c-2-1-5-1-7 0V5zm16 0c-2-1-5-1-7 0v14c2-1 5-1 7 0V5z"/></svg>',
        color: 'var(--harbor)', glow: 'var(--harbor-glow)'
      },
      strategist: {
        name: 'The Strategist',
        slug: 'strategist',
        desc: 'You think in years, not weeks. Every activity is a deliberate move toward a bigger picture. AcademiaVault gives you the long-range view: a portfolio, a timeline, and an AI coach that helps you plan the next two years, not just the next deadline.',
        icon: '<svg viewBox="0 0 24 24" width="30" height="30"><path fill="currentColor" d="M4 20V10h3v10H4zm6.5 0V4h3v16h-3zM17 20v-7h3v7h-3z"/></svg>',
        color: 'var(--violet)', glow: 'var(--violet-glow)'
      },
      allRounder: {
        name: 'The All-Rounder',
        slug: 'all-rounder',
        desc: "You don't want to specialize. You want to stay strong across academics, competitions, and everything in between. AcademiaVault keeps your whole profile in view at once, so nothing you're building gets neglected while you focus elsewhere.",
        icon: '<svg viewBox="0 0 24 24" width="30" height="30"><path fill="currentColor" d="M12 2a4 4 0 100 8 4 4 0 000-8zM4 20a8 8 0 0116 0H4z"/></svg>',
        color: 'var(--persimmon)', glow: 'var(--persimmon-glow)'
      }
    };
    var ORDER = ['competitor', 'scholar', 'strategist', 'allRounder'];

    var answers = [];
    var qIndex = 0;

    var stages = {
      intro: card.querySelector('[data-stage="intro"]'),
      question: card.querySelector('[data-stage="question"]'),
      result: card.querySelector('[data-stage="result"]')
    };

    function showStage(name) {
      Object.keys(stages).forEach(function (k) { stages[k].hidden = k !== name; });
    }

    function renderQuestion() {
      var q = QUESTIONS[qIndex];
      card.querySelector('[data-quiz-progress-label]').textContent = 'Question ' + (qIndex + 1) + ' of ' + QUESTIONS.length;
      card.querySelector('[data-quiz-progress-fill]').style.width = ((qIndex + 1) / QUESTIONS.length * 100) + '%';
      card.querySelector('[data-quiz-question]').textContent = q.prompt;
      var optWrap = card.querySelector('[data-quiz-options]');
      optWrap.innerHTML = '';
      q.options.forEach(function (opt) {
        var btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'quiz-option';
        btn.innerHTML = '<span>' + opt.label + '</span><svg width="16" height="16" viewBox="0 0 24 24"><path fill="currentColor" d="M9 6l6 6-6 6"/></svg>';
        btn.addEventListener('click', function () { selectOption(opt.type); });
        optWrap.appendChild(btn);
      });
    }

    function selectOption(type) {
      answers.push(type);
      if (qIndex < QUESTIONS.length - 1) {
        qIndex++;
        renderQuestion();
      } else {
        showResult();
      }
    }

    function computeResult() {
      var tally = {};
      answers.forEach(function (a) { tally[a] = (tally[a] || 0) + 1; });
      var winner = ORDER[0], best = -1;
      ORDER.forEach(function (type) {
        var c = tally[type] || 0;
        if (c > best) { best = c; winner = type; }
      });
      return winner;
    }

    function showResult() {
      var profile = PROFILES[computeResult()];
      var iconEl = card.querySelector('[data-quiz-result-icon]');
      iconEl.innerHTML = profile.icon;
      iconEl.style.background = profile.glow;
      iconEl.style.color = profile.color;
      card.querySelector('[data-quiz-result-name]').textContent = profile.name;
      card.querySelector('[data-quiz-result-desc]').textContent = profile.desc;
      var cta = card.querySelector('[data-quiz-result-cta]');
      cta.textContent = 'Get Started as ' + profile.name;
      cta.href = appUrl('https://app.academiavault.com/auth?profileType=' + profile.slug);
      cta.style.background = profile.color;
      showStage('result');
    }

    card.querySelector('[data-quiz-start]').addEventListener('click', function () {
      qIndex = 0; answers = [];
      renderQuestion();
      showStage('question');
    });
    card.querySelector('[data-quiz-retake]').addEventListener('click', function () {
      qIndex = 0; answers = [];
      showStage('intro');
    });
  })();

  /* ─── Dialogs (Register Interest / Waitlist / Cookie Preferences) ──────── */
  var Dialogs = (function () {
    function open(id) {
      var el = document.getElementById('dialog-' + id);
      if (!el) return;
      el.hidden = false;
      requestAnimationFrame(function () { el.classList.add('is-open'); });
    }
    function close(overlay) {
      overlay.classList.remove('is-open');
      setTimeout(function () { overlay.hidden = true; }, reduceMotion ? 0 : 250);
    }
    document.querySelectorAll('[data-open-dialog]').forEach(function (btn) {
      btn.addEventListener('click', function () { open(btn.dataset.openDialog); });
    });
    document.querySelectorAll('.dialog-overlay').forEach(function (overlay) {
      overlay.addEventListener('click', function (e) { if (e.target === overlay) close(overlay); });
      overlay.querySelectorAll('[data-close-dialog]').forEach(function (btn) {
        btn.addEventListener('click', function () { close(overlay); });
      });
      document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && overlay.classList.contains('is-open')) close(overlay);
      });
    });
    return { open: open, close: close };
  })();

  /* ─── Register Interest dialog: role selector + submit ─────────────────── */
  (function registerInterestForm() {
    var form = document.getElementById('registerInterestForm');
    if (!form) return;
    var dialog = document.getElementById('dialog-registerInterest');
    var roleInput = document.getElementById('riRole');

    dialog.querySelectorAll('[data-role]').forEach(function (chip) {
      chip.addEventListener('click', function () {
        dialog.querySelectorAll('[data-role]').forEach(function (c) { c.classList.remove('is-active'); });
        chip.classList.add('is-active');
        roleInput.value = chip.dataset.role;
      });
    });

    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var name = document.getElementById('riName').value.trim();
      var email = document.getElementById('riEmail').value.trim();
      var errorEl = form.querySelector('[data-form-error]');
      errorEl.hidden = true;
      if (!name) return showError(errorEl, 'Please enter your name.');
      if (!email || !isValidEmail(email)) return showError(errorEl, 'Please enter a valid email address.');

      setLoading(form, true);
      writeToFirestore('interestRegistrations', {
        name: name, email: email, role: roleInput.value
      }).then(function () {
        setLoading(form, false);
        dialog.querySelector('[data-dialog-view="form"]').hidden = true;
        dialog.querySelector('[data-dialog-view="success"]').hidden = false;
      }).catch(function () {
        setLoading(form, false);
        showError(errorEl, 'Something went wrong. Please try again.');
      });
    });
  })();

  /* ─── Waitlist dialog submit ─────────────────────────────────────────────── */
  (function waitlistForm() {
    var form = document.getElementById('waitlistForm');
    if (!form) return;
    var dialog = document.getElementById('dialog-waitlist');

    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var email = document.getElementById('wlEmail').value.trim();
      var errorEl = form.querySelector('[data-form-error]');
      errorEl.hidden = true;
      if (!email || !isValidEmail(email)) return showError(errorEl, 'Please enter a valid email address.');

      setLoading(form, true);
      writeToFirestore('premiumWaitlist', {
        uid: null, email: email, featureName: 'Strategic Plan'
      }).then(function () {
        setLoading(form, false);
        dialog.querySelector('[data-dialog-view="form"]').hidden = true;
        dialog.querySelector('[data-dialog-view="success"]').hidden = false;
      }).catch(function () {
        setLoading(form, false);
        showError(errorEl, 'Could not join, please try again.');
      });
    });
  })();

  /* ─── Contact form submit ────────────────────────────────────────────────── */
  (function contactForm() {
    var form = document.getElementById('contactForm');
    if (!form) return;

    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var name = document.getElementById('contactName').value.trim();
      var email = document.getElementById('contactEmail').value.trim();
      var message = document.getElementById('contactMessage').value.trim();
      var errorEl = form.querySelector('[data-form-error]');
      errorEl.hidden = true;
      if (!name) return showError(errorEl, 'Please enter your name.');
      if (!email || !isValidEmail(email)) return showError(errorEl, 'Please enter a valid email address.');
      if (!message) return showError(errorEl, 'Please enter a message.');

      setLoading(form, true);
      writeToFirestore('contactMessages', {
        name: name, email: email, message: message
      }).then(function () {
        setLoading(form, false);
        form.querySelector('[data-form-view="form"]').hidden = true;
        form.querySelector('[data-form-view="success"]').hidden = false;
      }).catch(function () {
        setLoading(form, false);
        showError(errorEl, 'Something went wrong. Please try again.');
      });
    });

    form.querySelector('[data-form-reset]').addEventListener('click', function () {
      form.reset();
      form.querySelector('[data-form-view="success"]').hidden = true;
      form.querySelector('[data-form-view="form"]').hidden = false;
    });
  })();

  function showError(el, msg) { el.textContent = msg; el.hidden = false; }
  function isValidEmail(v) { return /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(v); }
  function setLoading(form, loading) {
    var btn = form.querySelector('button[type="submit"]');
    if (!btn) return;
    btn.disabled = loading;
    var label = btn.querySelector('[data-btn-label]');
    var spinner = btn.querySelector('[data-btn-spinner]');
    if (label) label.hidden = loading;
    if (spinner) spinner.hidden = !loading;
  }

  /* ─── Firestore writes (lazy-loaded Firebase modular SDK, same project as
         the live app — these three collections already accept unauthenticated
         writes from the Flutter app itself, so no security-rule change should
         be needed; verify with a real submission before relying on this in
         production). Falls back to a clear error if Firebase can't load. ─── */
  var firestorePromise = null;
  function getFirestoreDb() {
    if (firestorePromise) return firestorePromise;
    firestorePromise = Promise.all([
      import('https://www.gstatic.com/firebasejs/10.14.1/firebase-app.js'),
      import('https://www.gstatic.com/firebasejs/10.14.1/firebase-firestore.js')
    ]).then(function (mods) {
      var appMod = mods[0], fsMod = mods[1];
      var app = appMod.initializeApp({
        apiKey: 'AIzaSyDswm3QtGQ9OhYuL1m35LlxO-dZ_jDlbzQ',
        appId: '1:725904656944:web:6e2a3ed5a3d058c557bbf5',
        messagingSenderId: '725904656944',
        projectId: 'competeos',
        authDomain: 'competeos.firebaseapp.com',
        storageBucket: 'competeos.firebasestorage.app'
      });
      return { db: fsMod.getFirestore(app), fs: fsMod };
    });
    return firestorePromise;
  }

  function writeToFirestore(collectionName, data) {
    return getFirestoreDb().then(function (ctx) {
      var payload = Object.assign({}, data, { timestamp: ctx.fs.serverTimestamp() });
      return ctx.fs.addDoc(ctx.fs.collection(ctx.db, collectionName), payload);
    });
  }

  /* ─── Cookie consent banner + preferences sheet ─────────────────────────── */
  (function cookieConsent() {
    var STORAGE_KEY = 'av_cookie_consent';
    var banner = document.getElementById('cookieBanner');
    var prefsDialog = document.getElementById('dialog-cookiePrefs');

    function getConsent() {
      try { return JSON.parse(localStorage.getItem(STORAGE_KEY)); } catch (e) { return null; }
    }
    function setConsent(consent) {
      try { localStorage.setItem(STORAGE_KEY, JSON.stringify(consent)); } catch (e) { /* private mode etc. */ }
      hideBanner();
    }
    function hideBanner() { banner.classList.remove('is-open'); setTimeout(function () { banner.hidden = true; }, 400); }
    function showBanner() { banner.hidden = false; requestAnimationFrame(function () { banner.classList.add('is-open'); }); }

    if (!getConsent()) showBanner();

    banner.querySelectorAll('[data-cookie-action]').forEach(function (btn) {
      btn.addEventListener('click', function () {
        var action = btn.dataset.cookieAction;
        if (action === 'accept') setConsent({ performance: true, marketing: true, decidedAt: Date.now() });
        else if (action === 'reject') setConsent({ performance: false, marketing: false, decidedAt: Date.now() });
        else if (action === 'customize') { hideBanner(); openPrefs(); }
      });
    });

    function openPrefs() {
      var current = getConsent() || {};
      document.getElementById('perfToggle').checked = !!current.performance;
      document.getElementById('marketingToggle').checked = !!current.marketing;
      Dialogs.open('cookiePrefs');
    }
    document.querySelectorAll('[data-open-cookie-prefs]').forEach(function (a) {
      a.addEventListener('click', function (e) { e.preventDefault(); openPrefs(); });
    });
    document.getElementById('savePrefsBtn').addEventListener('click', function () {
      setConsent({
        performance: document.getElementById('perfToggle').checked,
        marketing: document.getElementById('marketingToggle').checked,
        decidedAt: Date.now()
      });
      Dialogs.close(prefsDialog);
    });
  })();

  /* ─── Mascot companion ("Vault") ─────────────────────────────────────────── */
  (function mascot() {
    var root = document.getElementById('mascotRoot');
    var avatar = document.getElementById('mascotAvatar');
    var bubble = document.getElementById('mascotBubble');
    if (!root || !avatar || !bubble) return;

    var GREETING_KEY = 'av_mascot_greeted';
    var audio = new Audio('assets/pop.wav');
    audio.volume = 0.5;
    function chime() { audio.currentTime = 0; audio.play().catch(function () {}); }

    var hideTimer = null;
    function showMessage(text, opts) {
      opts = opts || {};
      clearTimeout(hideTimer);
      bubble.innerHTML =
        '<div class="mascot-bubble-row">' +
          '<p class="mascot-bubble-text">' + text + '</p>' +
          '<button class="mascot-bubble-close" type="button" aria-label="Close">&#10005;</button>' +
        '</div>';
      if (opts.actions && opts.actions.length) {
        var actionsWrap = document.createElement('div');
        actionsWrap.className = 'mascot-actions';
        opts.actions.forEach(function (a) {
          var btn = document.createElement('button');
          btn.type = 'button';
          btn.className = 'mascot-action-btn ' + (a.style || 'outline');
          btn.textContent = a.label;
          btn.addEventListener('click', a.onClick);
          actionsWrap.appendChild(btn);
        });
        bubble.appendChild(actionsWrap);
      }
      bubble.hidden = false;
      bubble.querySelector('.mascot-bubble-close').addEventListener('click', hideMessage);
      chime();
      if (opts.autoHide) hideTimer = setTimeout(hideMessage, opts.autoHide);
    }
    function hideMessage() { clearTimeout(hideTimer); bubble.hidden = true; }

    function showHelpMenu() {
      var options = [
        {
          icon: '<svg viewBox="0 0 24 24" width="15" height="15"><path fill="currentColor" d="M12 2a10 10 0 100 20 10 10 0 000-20zm1 15h-2v-2h2v2zm2.07-7.75l-.9.92C13.45 11.9 13 12.5 13 14h-2v-.5c0-1.1.45-2.1 1.17-2.83l1.24-1.26c.37-.36.59-.86.59-1.41 0-1.1-.9-2-2-2s-2 .9-2 2H8c0-2.21 1.79-4 4-4s4 1.79 4 4c0 .88-.36 1.68-.93 2.25z"/></svg>',
          label: 'What can AcademiaVault do?',
          onClick: function () {
            hideMenu();
            showMessage('AcademiaVault helps you track competitions, achievements, and leadership in one Vault, then matches you with opportunities and scholarships that fit your goals. Scroll down to see it in action!', { autoHide: 6000 });
          }
        },
        {
          icon: '<svg viewBox="0 0 24 24" width="15" height="15"><path fill="currentColor" d="M12 2C6.5 2 2 6.5 2 12s4.5 10 10 10 10-4.5 10-10S17.5 2 12 2zm1 15h-2v-2h2v2zm2.07-7.75l-.9.92C13.45 11.9 13 12.5 13 14h-2v-.5c0-1.1.45-2.1 1.17-2.83l1.24-1.26c.37-.36.59-.86.59-1.41 0-1.1-.9-2-2-2s-2 .9-2 2H8c0-2.21 1.79-4 4-4s4 1.79 4 4c0 .88-.36 1.68-.93 2.25z"/></svg>',
          label: 'Is it free?',
          onClick: function () {
            hideMenu();
            showMessage("Yep! Core features are free forever. A paid tier for deeper AI coaching is planned and currently waitlist only.", { autoHide: 5000 });
          }
        },
        {
          icon: '<svg viewBox="0 0 24 24" width="15" height="15"><path fill="currentColor" d="M12 2c3 2 5 6 5 10 0 1.5-.3 2.8-.8 4l2.6 2.6-1.4 1.4-2.4-2.4c-.8.8-1.8 1.4-3 1.8V22h-2v-2.6c-1.2-.4-2.2-1-3-1.8L4.6 20 3.2 18.6 5.8 16c-.5-1.2-.8-2.5-.8-4 0-4 2-8 5-10a5 5 0 014 0z"/></svg>',
          label: 'How do I get started?',
          onClick: function () { hideMenu(); window.location.href = appUrl('https://app.academiavault.com/auth'); }
        },
        {
          icon: '<svg viewBox="0 0 24 24" width="15" height="15"><path fill="currentColor" d="M6.7 14.5c1.6 2 4 3.3 6.9 3.5v3l4.5-3.8-4.5-3.7v3c-2.1-.2-4-1.1-5.3-2.5l-1.6.5zM12 3a9 9 0 00-9 9c0 1.6.4 3 1.2 4.4l1.5-.9A7 7 0 015 12a7 7 0 017-7c1.9 0 3.6.8 4.9 2l1.4-1.4A9 9 0 0012 3z"/></svg>',
          label: 'Just say hi',
          onClick: function () {
            hideMenu();
            showMessage('Hi! Good to see you. Let me know if you need anything.', { autoHide: 4000 });
          }
        }
      ];
      bubble.innerHTML =
        '<div class="mascot-bubble-row">' +
          '<p class="mascot-bubble-text">How can I help?</p>' +
          '<button class="mascot-bubble-close" type="button" aria-label="Close">&#10005;</button>' +
        '</div>';
      var list = document.createElement('div');
      list.className = 'mascot-help-list';
      options.forEach(function (opt) {
        var row = document.createElement('button');
        row.type = 'button';
        row.className = 'mascot-help-row';
        row.innerHTML = opt.icon + '<span>' + opt.label + '</span><svg class="chev" width="13" height="13" viewBox="0 0 24 24"><path fill="currentColor" d="M9 6l6 6-6 6"/></svg>';
        row.addEventListener('click', opt.onClick);
        list.appendChild(row);
      });
      bubble.appendChild(list);
      bubble.hidden = false;
      bubble.querySelector('.mascot-bubble-close').addEventListener('click', hideMenu);
    }
    function hideMenu() { bubble.hidden = true; }

    avatar.addEventListener('click', function () {
      if (!bubble.hidden) { hideMessage(); return; }
      showHelpMenu();
    });

    /* One-time greeting, 1.5s after load */
    if (!sessionStorage.getItem(GREETING_KEY)) {
      setTimeout(function () {
        sessionStorage.setItem(GREETING_KEY, '1');
        showMessage("Hi! I'm Vault, here to help you explore. Curious what AcademiaVault can do?", {
          actions: [
            { label: 'Show me', style: 'primary', onClick: function () { hideMessage(); startTour(); } },
            { label: 'Maybe later', style: 'text', onClick: hideMessage }
          ]
        });
      }, 1500);
    }

    /* Guided tour */
    var TOUR = [
      { selector: '#what-it-does', message: "Here's what AcademiaVault actually does for you." },
      { selector: '#personas', message: "Whether you're a student, parent, or school, there's something here for you." },
      { selector: '#pricing', message: 'Everything core is free forever. No credit card needed.' },
      { selector: '#pricing .pricing-card:first-child', message: 'Ready to start? Create your free account here.', isLast: true }
    ];
    function startTour() { runTourStep(0); }
    function runTourStep(i) {
      var stop = TOUR[i];
      var target = document.querySelector(stop.selector);
      if (target) target.scrollIntoView({ behavior: reduceMotion ? 'auto' : 'smooth', block: 'center' });
      setTimeout(function () {
        var isLast = !!stop.isLast;
        showMessage(stop.message, {
          actions: isLast
            ? [{ label: 'Got it', style: 'primary', onClick: function () { hideMessage(); window.location.href = appUrl('https://app.academiavault.com/auth'); } }]
            : [
                { label: 'Next', style: 'primary', onClick: function () { runTourStep(i + 1); } },
                { label: 'Skip', style: 'text', onClick: hideMessage }
              ]
        });
      }, 350);
    }
  })();

})();
