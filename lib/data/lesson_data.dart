import 'quiz_data.dart';

/// The kind of content a single [LessonStep] presents.
enum LessonStepType { infoCard, miniQuestion, reflectionPrompt }

/// One screen within a [Lesson]. Exactly one of [heading]/[body], [question],
/// or [prompt] is populated, depending on [type].
class LessonStep {
  final LessonStepType type;

  // infoCard
  final String? heading;
  final String? body;
  final String? keyPoint;

  // miniQuestion — reuses QuizQuestion's shape so the mini-check renders
  // with the same option/feedback UI as the quiz system.
  final QuizQuestion? question;

  // reflectionPrompt — a short open text prompt, not graded.
  final String? prompt;

  const LessonStep.infoCard({
    required this.heading,
    required this.body,
    this.keyPoint,
  }) : type = LessonStepType.infoCard,
       question = null,
       prompt = null;

  const LessonStep.miniQuestion(QuizQuestion q)
    : type = LessonStepType.miniQuestion,
      question = q,
      heading = null,
      body = null,
      keyPoint = null,
      prompt = null;

  const LessonStep.reflectionPrompt(String text)
    : type = LessonStepType.reflectionPrompt,
      prompt = text,
      heading = null,
      body = null,
      keyPoint = null,
      question = null;
}

/// A short, interactive "mission" made up of [LessonStep]s — infoCards,
/// mini-checks, and reflection prompts mixed together.
class Lesson {
  final String id;
  final String title;
  final String category;
  final List<LessonStep> steps;

  /// Gamification level required to unlock this lesson. Null means
  /// available to everyone regardless of level.
  final int? requiredLevel;

  const Lesson({
    required this.id,
    required this.title,
    required this.category,
    required this.steps,
    this.requiredLevel,
  });
}

/// Starter lessons, grounded in content already published elsewhere in the
/// app (blog articles) so the guidance stays consistent across surfaces.
const List<Lesson> kLessons = [
  Lesson(
    id: 'personal-statement-thesis',
    title: 'How to Write a Personal Statement',
    category: 'University Guidance',
    requiredLevel: null,
    steps: [
      LessonStep.infoCard(
        heading: 'The #1 Mistake',
        body:
            "The single most common personal statement mistake isn't bad "
            'writing — it\'s structure. Most drafts read like a CV '
            'translated into paragraphs: "In Year 10 I did X. In Year 11 '
            'I joined Y." Every sentence might be true and even '
            "impressive, and the essay can still fail, because it has no "
            'argument holding it together.\n\n'
            'A list of achievements — however genuinely strong — blurs '
            "into every other list an admissions reader has already seen "
            "that week, because a list doesn't tell them how you think. "
            'An argument can.',
        keyPoint: "A list can't show how you think. Only an argument can.",
      ),
      LessonStep.infoCard(
        heading: 'What a Thesis Actually Is',
        body:
            "Your thesis doesn't need to be some grand unified theory of "
            'your life. It just needs to be a specific, organizing idea '
            'that the rest of the essay serves — something like "I\'m '
            "drawn to problems that don't have a clean textbook answer "
            'yet." Once you have that idea, your activities stop being a '
            'list and become evidence: the research project, the '
            'competition, the leadership role each illustrate the same '
            'underlying claim about how you think, instead of sitting '
            'side by side as unrelated bullet points.',
        keyPoint:
            'A thesis is one specific idea the rest of the essay serves '
            'as evidence for.',
      ),
      LessonStep.miniQuestion(
        QuizQuestion(
          question:
              "What's the suggested test to run on a draft before "
              'submitting it?',
          options: [
            'Check whether it hits the exact word count',
            'Ask whether a different applicant with a similar activity '
                'list could have written this same paragraph',
            'Have five strangers review it',
            "Compare it line-by-line against a published admitted-student "
                'essay',
          ],
          correctIndex: 1,
          explanation:
              'If a different applicant with a similar activity list '
              'could have written the same paragraph, the essay is still '
              'working as a highlight reel, not a thesis.',
        ),
      ),
      LessonStep.infoCard(
        heading: 'Structure That Works',
        body:
            'Open with something specific and concrete — a real moment, '
            'not a general statement like "Ever since I was young, I '
            'have been passionate about...", which admissions readers '
            'have read approximately a million times. Use that moment to '
            'introduce your thesis. Spend the middle on two, at most '
            "three, concrete anecdotes that genuinely support it — not "
            "everything you've ever done, just the strongest evidence. "
            'Close by connecting that idea forward to why you want to '
            'study this specific subject at this specific university.',
        keyPoint:
            'Open concrete → 2-3 anecdotes as evidence → close forward '
            'to the subject you want to study.',
      ),
      LessonStep.reflectionPrompt(
        "What's one specific moment from your life that shows how you "
        'think? Jot it down.',
      ),
    ],
  ),
  Lesson(
    id: 'university-fit',
    title: 'How to Know What University Is Right For You',
    category: 'University Guidance',
    requiredLevel: null,
    steps: [
      LessonStep.infoCard(
        heading: 'One Strategy Does Not Fit All',
        body:
            "The most common mistake in building a university list isn't "
            'aiming too high or too low — it\'s applying to genuinely '
            'different admissions systems with a single, identical '
            'strategy. Oxford, MIT, and NYU Abu Dhabi are all elite, '
            'globally competitive universities, but they evaluate '
            "applicants in fundamentally different ways. Knowing which "
            "category each university on your list falls into changes "
            'what you should actually spend your time on.',
        keyPoint:
            'A strategy built for one admissions philosophy can '
            'underwhelm at a university running a different one.',
      ),
      LessonStep.infoCard(
        heading: 'Subject Mastery — the Oxford Model',
        body:
            'Universities in this group — Oxford is the clearest example '
            '— care first and overwhelmingly about academic ability in '
            "your specific chosen subject. Extracurriculars matter far "
            'less here than at US universities: a long list of clubs '
            "won't meaningfully move the application. Most courses "
            'require a subject admissions test, and every shortlisted '
            'applicant is interviewed — tutors are testing whether you '
            'can think on your feet within your subject, live. '
            'Competition wins only help here when they demonstrate real '
            'intellectual depth in that specific subject.',
        keyPoint:
            'Subject-mastery schools reward deep, subject-specific '
            'thinking over a broad activity list.',
      ),
      LessonStep.infoCard(
        heading: 'Holistic Excellence — the MIT / NYUAD Model',
        body:
            "MIT and NYU Abu Dhabi read your whole profile together, but "
            "still want to see genuine, sustained engagement with "
            "something — a single deep project or research effort beats "
            'five shallow activities every time. MIT leans specifically '
            'toward exceptional STEM achievement; NYUAD has no single '
            'dominant subject bias and instead looks for students who '
            'combine strong achievement with genuine global perspective, '
            'in any subject. Both formally evaluate character and '
            'personal qualities as part of admission, not as an '
            'afterthought.',
        keyPoint:
            'Holistic schools want depth and authenticity in your '
            "activities, not a checklist assembled for the application.",
      ),
      LessonStep.miniQuestion(
        QuizQuestion(
          question:
              'A student with an excellent, consistent transcript but no '
              'dramatic personal story or standout independent project is '
              'best matched to which kind of university?',
          options: [
            'A subject-mastery school like Oxford',
            'A holistic-excellence school like MIT or NYUAD',
            'A grades-based school, where the transcript is the '
                'dominant filter',
            'None of these — that profile cannot be matched',
          ],
          correctIndex: 2,
          explanation:
              'Grades-based universities weight the high school '
              'transcript as the dominant filter, without the same '
              'weight placed on essays, interviews, or a standout '
              'project — the ideal fit for a strong-transcript profile.',
        ),
      ),
      LessonStep.infoCard(
        heading: 'Grades Profile — the Predictable Model',
        body:
            'A third group of universities is primarily grades-based: '
            'your high school average or predicted grade is the '
            'dominant filter, sometimes alongside a supplementary '
            'application for specific competitive programs, but without '
            'the same weight placed on essays or interviews as at Oxford '
            'or MIT. If your strongest asset is a genuinely excellent, '
            'consistent transcript rather than a dramatic personal story '
            'or standout project, this is where that asset is valued '
            'most directly and predictably.',
        keyPoint:
            'Grades-based schools reward consistency — a strong '
            'transcript is evaluated on its own, without needing a '
            'dramatic narrative around it.',
      ),
      LessonStep.reflectionPrompt(
        'Thinking honestly about how you work — deep subject focus, a '
        'broad personal story, or a strong and consistent transcript — '
        'which of these three admissions styles suits you best, and does '
        'your current university list actually reflect that?',
      ),
    ],
  ),
  Lesson(
    id: 'study-methods',
    title: 'Study Methods That Actually Work',
    category: 'Study Skills',
    requiredLevel: 2,
    steps: [
      LessonStep.infoCard(
        heading: 'Re-Reading Feels Productive. It Isn\'t.',
        body:
            "Re-reading your notes or highlighting a textbook is the "
            "most common way students study, and one of the least "
            "effective. It feels productive because the material starts "
            "to look familiar — but familiarity isn't the same thing as "
            "being able to recall it cold, under exam conditions, with "
            "no notes in front of you. That gap between 'this looks "
            "familiar' and 'I can produce this from memory' is exactly "
            'where re-reading fails and where exam marks are actually '
            'lost.',
        keyPoint:
            "Recognizing information isn't the same skill as recalling "
            'it — and exams test recall.',
      ),
      LessonStep.infoCard(
        heading: 'Active Recall',
        body:
            'Active recall means closing the book and forcing yourself '
            'to retrieve information from memory — through practice '
            'questions, blank-page recall, or explaining a concept out '
            'loud without looking. It feels harder than re-reading, and '
            "that difficulty is the entire point: the effortful act of "
            'retrieval is what strengthens the memory. Every time you '
            'successfully pull a fact or a method out of memory, that '
            "memory gets measurably stronger. Every time you just "
            "re-read it, it barely changes at all.",
        keyPoint:
            'The effort of retrieving information is what builds a '
            'lasting memory — not the act of re-reading it.',
      ),
      LessonStep.miniQuestion(
        QuizQuestion(
          question:
              'Which of these is an example of active recall, rather '
              'than passive review?',
          options: [
            'Reading through your notes one more time before bed',
            'Highlighting the important sentences in a textbook chapter',
            'Closing your notes and writing down everything you '
                'remember about a topic from memory',
            'Watching a video explanation of the topic a second time',
          ],
          correctIndex: 2,
          explanation:
              'Closing your notes and retrieving the material from '
              'memory is active recall. Re-reading, highlighting, and '
              're-watching are all passive review — they build '
              "familiarity, not the ability to recall information cold.",
        ),
      ),
      LessonStep.infoCard(
        heading: 'Spaced Repetition',
        body:
            'Cramming the night before packs information into short-term '
            'memory, where most of it decays within days. Spaced '
            'repetition instead reviews material at increasing '
            'intervals — a day later, then a few days later, then a '
            'couple of weeks later — timed to hit each memory right '
            "before it would otherwise fade. Each successful recall at "
            "the right interval pushes the next forgetting point "
            'further out, which is how material moves from short-term '
            'to genuinely long-term memory.',
        keyPoint:
            'Reviewing material right before you would forget it is '
            'far more efficient than cramming it all at once.',
      ),
      LessonStep.infoCard(
        heading: 'The Pomodoro Technique',
        body:
            'Focus is a limited resource, and long unstructured study '
            'sessions quietly bleed concentration well before you '
            'notice it happening. The Pomodoro technique breaks work '
            'into short, focused sprints — typically 25 minutes of '
            'undistracted work followed by a 5-minute break — with a '
            'longer break after every four sprints. The fixed end point '
            "makes starting easier, and the built-in breaks keep focus "
            'higher for longer than an open-ended session would.',
        keyPoint:
            'Short, timed sprints with real breaks sustain focus far '
            'longer than one long, unstructured session.',
      ),
      LessonStep.reflectionPrompt(
        'Think about your last study session for a subject you find '
        'difficult. Was it mostly active recall, or mostly re-reading '
        'and highlighting? What would you change next time?',
      ),
    ],
  ),
  Lesson(
    id: 'managing-application-stress',
    title: 'Managing Stress During Application Season',
    category: 'Wellbeing',
    requiredLevel: 3,
    steps: [
      LessonStep.infoCard(
        heading: 'It\'s Supposed to Feel Like a Lot',
        body:
            "If application season feels heavier than anything you've "
            "handled before, that's not a sign you're behind or doing "
            "it wrong — it's genuinely one of the more demanding "
            'stretches of secondary school, layered on top of exams, '
            'coursework, and everything else already on your plate. The '
            "goal here isn't to make it feel effortless. It's to get "
            "through it without burning out, and without losing the "
            'things that make the rest of your life feel normal.',
        keyPoint:
            "Feeling stretched this season is normal — the goal is "
            "getting through it well, not feeling nothing at all.",
      ),
      LessonStep.infoCard(
        heading: 'Build a Realistic Timeline',
        body:
            "Most application stress comes from vague deadlines sitting "
            "somewhere in the back of your mind rather than from the "
            "actual workload. Write down every real deadline — "
            "application forms, tests, essays, recommendation requests "
            "— and work backward with buffer time before each one. A "
            "concrete timeline turns a shapeless sense of dread into a "
            "short list of specific next steps, which is a much easier "
            "thing for your brain to actually act on.",
        keyPoint:
            'A vague worry is exhausting. A concrete next step on a '
            'calendar is manageable.',
      ),
      LessonStep.infoCard(
        heading: 'Comparison Is the Thief of This Season',
        body:
            "It's almost impossible to get through application season "
            "without seeing someone else's offer, test score, or "
            "activity list and feeling behind. Try to notice when this "
            "is happening, because it rarely reflects the full picture "
            '— you\'re comparing your own messy, in-progress reality to '
            "someone else's edited highlight reel. Every strong "
            "application is different, built around a different "
            "student's actual strengths. Someone else's path being "
            "visible doesn't change what's true about yours.",
        keyPoint:
            "You're seeing everyone else's highlight reel next to your "
            'own behind-the-scenes — that comparison was never fair.',
      ),
      LessonStep.miniQuestion(
        QuizQuestion(
          question:
              'Which of these is described as a genuine early sign of '
              'burnout worth paying attention to?',
          options: [
            'Feeling excited to start a new application',
            'Losing sleep, motivation, or interest in things you '
                'normally enjoy, over a sustained period',
            'Feeling nervous the night before a deadline',
            'Wanting a break after finishing a big application',
          ],
          correctIndex: 1,
          explanation:
              'A short bout of nerves before a deadline is normal. '
              'Sustained loss of sleep, motivation, or interest in '
              'things you usually enjoy is a genuine burnout signal '
              'worth acting on, not pushing through.',
        ),
      ),
      LessonStep.infoCard(
        heading: 'Protect Sleep and Real Breaks',
        body:
            'Cutting sleep to fit in more work is one of the most '
            'common application-season mistakes, and one of the most '
            'counterproductive — memory consolidation, focus, and '
            'emotional regulation all depend on it, so a sleep-deprived '
            "hour of work genuinely produces less than a well-rested "
            "one. The same applies to breaks: stepping away from work "
            "entirely, even briefly, isn't time lost. It's what makes "
            'the next hour of focus possible at all.',
        keyPoint:
            'Sleep and real breaks are not the opposite of '
            'productivity during this season — they\'re what makes it '
            'sustainable.',
      ),
      LessonStep.reflectionPrompt(
        "What's one thing you genuinely do — not what you think you "
        "should do — that actually helps you reset when this season "
        'feels like a lot? Name it, so it\'s easier to reach for next '
        'time.',
      ),
    ],
  ),
];
