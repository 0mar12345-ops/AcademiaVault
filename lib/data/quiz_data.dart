/// A single multiple-choice question within a [Quiz].
class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

/// A short, self-contained quiz made up of [QuizQuestion]s.
class Quiz {
  final String id;
  final String title;
  final String category;
  final List<QuizQuestion> questions;

  const Quiz({
    required this.id,
    required this.title,
    required this.category,
    required this.questions,
  });
}

/// Starter quizzes grounded in content already published elsewhere in the
/// app (university guidance blog posts, competition listings) so the
/// answers stay consistent with what students read on those pages.
const List<Quiz> kQuizzes = [
  Quiz(
    id: 'university-type-fit',
    title: 'Which University Type Fits You?',
    category: 'University Guidance',
    questions: [
      QuizQuestion(
        question:
            "What does Oxford's admissions process care about first and "
            'overwhelmingly?',
        options: [
          'A long list of clubs and volunteering',
          'Academic ability and rigor in your specific chosen subject',
          'A broad, holistic personal story',
          'Demonstrated global or cross-cultural experience',
        ],
        correctIndex: 1,
        explanation:
            "Oxford's tutors care first and overwhelmingly about "
            'subject-specific academic ability. Extracurriculars matter far '
            'less here than at US universities — a long activity list won\'t '
            'meaningfully move an Oxford application.',
      ),
      QuizQuestion(
        question:
            "MIT's holistic admissions process leans heavily toward what?",
        options: [
          'Grades alone, above everything else',
          'Exceptional STEM achievement and genuine, sustained engagement '
              'with a problem',
          'A wide, generic list of many shallow activities',
          'Regional diversity above all other factors',
        ],
        correctIndex: 1,
        explanation:
            'MIT is holistic but STEM-obsessed: it looks for extraordinary '
            'independent STEM projects or competition results alongside '
            'strong grades. A single deep project beats five shallow ones.',
      ),
      QuizQuestion(
        question:
            "What makes NYU Abu Dhabi's holistic review distinct from MIT's?",
        options: [
          "NYUAD is need-blind but doesn't actually read applications holistically",
          'NYUAD has no single dominant subject bias and explicitly looks '
              'for genuine global perspective',
          "NYUAD relies primarily on the applicant's transcript",
          'NYUAD does not consider competitions or research at all',
        ],
        correctIndex: 1,
        explanation:
            'NYUAD is holistic like MIT, but without the STEM bias — it '
            'looks for students who combine strong achievement with a '
            'genuine global perspective, in any subject.',
      ),
      QuizQuestion(
        question:
            'Which universities are described as primarily "grades-based," '
            'where the transcript is the dominant filter?',
        options: [
          'Oxford and MIT',
          'NYU Abu Dhabi and Oxford',
          'University of Toronto, Khalifa University, and AUS',
          'MIT and NYU Abu Dhabi',
        ],
        correctIndex: 2,
        explanation:
            "Grades-based universities weight the high school transcript as "
            "the dominant filter, without the same weight Oxford, MIT, or "
            "NYUAD place on essays and interviews.",
      ),
      QuizQuestion(
        question:
            "What's the practical takeaway for building a university list "
            'across these different admissions philosophies?',
        options: [
          'One strong extracurricular list works equally well everywhere',
          'Know which admissions category each university falls into '
              'before you prepare — a strategy built for one philosophy can '
              'underwhelm at another',
          'Grades matter equally everywhere, so nothing else matters',
          'Essays carry identical weight at every university',
        ],
        correctIndex: 1,
        explanation:
            "An application built for Oxford's subject-depth model can "
            'underwhelm at MIT, and vice versa — know which game each '
            'university is playing before you start preparing.',
      ),
      QuizQuestion(
        question:
            "What's the key structural difference between how UK and US "
            'universities evaluate applicants?',
        options: [
          'UK universities read holistically, just like the US system',
          'UK universities generally admit into a specific subject and '
              'weigh subject-relevant evidence heavily; US universities '
              'admit to the institution broadly and weigh a wider mix of '
              'academic and extracurricular factors',
          'US universities require a single subject-specific personal '
              'statement; UK universities do not use essays at all',
          'There is no meaningful difference between the two systems',
        ],
        correctIndex: 1,
        explanation:
            'UK admissions (UCAS) admit you into a named course/subject '
            'from day one, so your application is judged almost entirely '
            'on evidence relevant to that subject. US admissions review '
            "the whole applicant against the institution's broader mix of "
            "academic and extracurricular priorities, and most students "
            "don't declare a major until later.",
      ),
      QuizQuestion(
        question:
            "What does it mean when a US university offer is 'Early "
            "Decision' (ED) rather than 'Early Action' (EA)?",
        options: [
          'ED and EA are the same thing, just different names',
          'ED is binding — if admitted, the student must withdraw all '
              'other applications and attend; EA is non-binding and simply '
              'gives an earlier decision',
          'EA is binding and ED is non-binding',
          'ED only applies to scholarship applicants, not regular '
              'admission',
        ],
        correctIndex: 1,
        explanation:
            'Early Decision is a binding commitment: applying ED signals a '
            'university as a genuine first choice, and an ED admit is '
            'expected to enroll and withdraw other applications. Early '
            'Action gives an earlier answer without that binding '
            'commitment, so a student stays free to compare offers.',
      ),
      QuizQuestion(
        question: "What's the main purpose of an Oxbridge-style subject interview?",
        options: [
          "To check how polished and rehearsed the candidate's answers are",
          'To watch how a candidate reasons through an unfamiliar problem '
              'in real time, not just to test memorized knowledge',
          'To assess extracurricular involvement in more depth',
          'To verify the personal statement was self-written',
        ],
        correctIndex: 1,
        explanation:
            "Oxbridge interviewers typically push candidates into "
            "territory just beyond what they've studied, watching how "
            'they think under pressure — reasoning, adapting, and '
            'responding to hints — rather than rewarding rehearsed, '
            'polished answers.',
      ),
      QuizQuestion(
        question:
            "Why might a liberal arts college in the US suit a student "
            "who's genuinely undecided between two very different "
            'subjects?',
        options: [
          'Liberal arts colleges require declaring a major before '
              'enrolling',
          'They typically let students take courses across departments '
              'before declaring a major, unlike systems that commit you '
              'to one subject from application',
          'Liberal arts colleges only offer humanities subjects',
          'They have no core curriculum requirements',
        ],
        correctIndex: 1,
        explanation:
            'US liberal arts colleges are built around broad exploration '
            "— students typically don't have to declare a major until "
            'sophomore year — which suits someone genuinely torn between '
            'subjects far more than a UK-style system where the subject '
            'is fixed at the point of application.',
      ),
      QuizQuestion(
        question:
            "In building a university list, what does labeling a school "
            "a 'reach' typically mean?",
        options: [
          "It's a school with automatic admission for any qualified "
              'applicant',
          "Your profile is below or at the edge of what's typically "
              'admitted there, making acceptance a genuine stretch rather '
              'than a likely outcome',
          "It's a school located far from home",
          "It's a school that only accepts early applications",
        ],
        correctIndex: 1,
        explanation:
            "A 'reach' school is one where an applicant's grades, scores, "
            'and profile sit below or right at the edge of that school\'s '
            'typical admitted range — worth applying to, but not one to '
            'count on, which is why a balanced list also needs "target" '
            'and "safety" schools.',
      ),
      QuizQuestion(
        question:
            "What does a 'test-optional' admissions policy actually mean "
            'for an applicant?',
        options: [
          'Standardized test scores are banned from being submitted at '
              'all',
          "Submitting standardized test scores is the applicant's choice "
              "— scores are considered if sent, but their absence isn't "
              'held against the application',
          'Only students with perfect scores should submit them',
          'Test-optional schools no longer require any academic evidence',
        ],
        correctIndex: 1,
        explanation:
            'Test-optional means exactly that — optional. A strong score '
            'can still help an application if submitted, but choosing not '
            "to submit one isn't supposed to count against the applicant; "
            'other parts of the application simply carry more relative '
            'weight.',
      ),
      QuizQuestion(
        question:
            'A student choosing between a subject-depth school like '
            'Oxford and a holistic-review school like NYU Abu Dhabi '
            'should prepare differently in what way?',
        options: [
          'No difference — the same activity list and essays work '
              'identically at both',
          'For Oxford, evidence should overwhelmingly demonstrate depth '
              'and ability in the specific subject; for NYUAD, the story '
              'can draw on a wider range of interests and global '
              'perspective',
          'NYUAD only accepts students with perfect grades, so '
              "activities don't matter there",
          'Oxford does not consider grades at all, only interviews',
        ],
        correctIndex: 1,
        explanation:
            'Preparing for Oxford means narrowing in — reading, projects, '
            'and essays that go deep on one subject. Preparing for NYUAD '
            'allows (and rewards) a wider-angle story, since its holistic '
            "review isn't anchored to one dominant subject bias the way "
            "Oxford's is.",
      ),
    ],
  ),
  Quiz(
    id: 'personal-statement-basics',
    title: 'Personal Statement Basics',
    category: 'University Guidance',
    questions: [
      QuizQuestion(
        question:
            "What's the single most common personal statement mistake, "
            'according to AcademiaVault\'s guidance?',
        options: [
          'Weak grammar or writing quality',
          "A structure that reads like a CV — a list of achievements with "
              'no argument holding it together',
          'Essays that are too short',
          'Focusing too much on a single activity',
        ],
        correctIndex: 1,
        explanation:
            "The most common mistake isn't bad writing — it's structure. "
            'Most drafts read like a CV translated into paragraphs, with no '
            'argument tying the achievements together.',
      ),
      QuizQuestion(
        question:
            'Why can a list of genuinely impressive achievements still fail '
            'as a personal statement?',
        options: [
          "Admissions readers don't value achievements",
          "It blurs into every other list they've read and doesn't reveal "
              'how the applicant thinks',
          'Lists are considered dishonest by admissions offices',
          'Universities cap how many achievements you can mention',
        ],
        correctIndex: 1,
        explanation:
            'Holistic review treats academic excellence as the floor, not '
            "the differentiator. A list can't show how you think — only an "
            'argument can.',
      ),
      QuizQuestion(
        question:
            "In this context, what does a personal statement's \"thesis\" "
            'actually mean?',
        options: [
          'A formal research paper attached to the application',
          'A specific, organizing idea that the rest of the essay serves, '
              'turning activities into evidence instead of a list',
          'A quote from a well-known figure used as an epigraph',
          'A closing paragraph that restates every achievement',
        ],
        correctIndex: 1,
        explanation:
            'A thesis is a specific, organizing idea — something like "I\'m '
            'drawn to problems without a clean textbook answer yet" — that '
            'the rest of the essay serves as evidence for.',
      ),
      QuizQuestion(
        question:
            'Which of these is called out as a "dead giveaway" of a weak thesis?',
        options: [
          'Opening with a specific, concrete moment',
          'Telling the reader what to conclude ("this taught me the value '
              'of perseverance") instead of showing it',
          'Closing by connecting back to why you want to study the subject',
          'Using two or three strong, concrete anecdotes',
        ],
        correctIndex: 1,
        explanation:
            'Telling the reader the lesson instead of showing the moment and '
            'trusting them to get there is one of the named weak-thesis '
            'patterns — the other options are recommended techniques.',
      ),
      QuizQuestion(
        question:
            "What's the suggested test to run on a draft before submitting it?",
        options: [
          "Check whether it hits the exact word count",
          'Ask whether a different applicant with a similar activity list '
              'could have written this same paragraph',
          'Have five strangers review it',
          "Compare it line-by-line against a published admitted-student essay",
        ],
        correctIndex: 1,
        explanation:
            'If a different applicant with a similar activity list could '
            'have written the same paragraph, the essay is still working as '
            'a highlight reel, not a thesis.',
      ),
      QuizQuestion(
        question:
            'What does it mean to show a quality rather than simply '
            'state it in a personal statement?',
        options: [
          'Never mention your achievements directly',
          'Convey a quality like curiosity or resilience through a '
              'specific, concrete moment instead of just asserting it as '
              'an adjective',
          'Include photos or visual aids with the application',
          'Only describe things you can prove with a certificate',
        ],
        correctIndex: 1,
        explanation:
            "Telling is writing \"I am a curious person\"; showing is "
            'describing the specific moment spent rebuilding a broken '
            'circuit until 2am. The concrete scene lets the reader arrive '
            'at the quality themselves, which lands far harder than the '
            'label alone.',
      ),
      QuizQuestion(
        question:
            "Why is a generic opening line like \"Ever since I was young, "
            "I have been fascinated by science\" considered weak?",
        options: [
          "It's grammatically incorrect",
          "It's too short for admissions readers to take seriously",
          "It's vague and interchangeable — thousands of other applicants "
              'could open with the exact same sentence',
          'Openings about childhood are against most application rules',
        ],
        correctIndex: 2,
        explanation:
            'That opening line could be dropped into almost any science '
            "applicant's essay with zero change. A strong opening drops "
            'the reader into one specific, unrepeatable moment — '
            'something no other applicant could have written.',
      ),
      QuizQuestion(
        question:
            "If a student has five solid activities but limited essay "
            "space, what's the better strategy?",
        options: [
          'Mention all five briefly so nothing is left out',
          'Go deep on two or three that best serve the essay\'s central '
              'thesis, rather than skimming the full list',
          'List only the single most impressive one and nothing else',
          'Devote equal word count to every activity regardless of '
              'relevance',
        ],
        correctIndex: 1,
        explanation:
            "A personal statement isn't a resume — cramming in every "
            'activity just recreates the CV-in-paragraphs problem. '
            'Choosing two or three that genuinely serve the thesis, and '
            'going deep on them, makes a far stronger case than a '
            'shallow pass over everything.',
      ),
      QuizQuestion(
        question:
            'Why can describing a genuine failure or setback strengthen '
            'a personal statement, if handled well?',
        options: [
          'Admissions readers specifically look for a tragic backstory',
          'It demonstrates self-awareness and growth in a way a list of '
              "unbroken successes can't, as long as the reflection is "
              'genuine',
          'Failures are required content in every application system',
          "It lowers the reader's expectations for the rest of the essay",
        ],
        correctIndex: 1,
        explanation:
            'An essay built only from wins can read as flat or curated. '
            'A genuine setback, honestly examined — what went wrong, '
            'what changed afterward — shows the kind of self-awareness '
            "and growth that a highlight reel alone can't demonstrate.",
      ),
      QuizQuestion(
        question:
            "What's a key format difference between the UK's UCAS "
            'personal statement and the US Common App essay?',
        options: [
          'They are functionally identical in length and purpose',
          'UCAS is one statement (around 4,000 characters) sent to '
              'every university on the application and must justify a '
              'specific subject choice; the Common App essay is broader '
              'and is often paired with separate school-specific '
              'supplements',
          'The Common App essay must be exactly 4,000 characters',
          'UCAS statements are only used for scholarship applications, '
              'not general admission',
        ],
        correctIndex: 1,
        explanation:
            'UCAS applicants submit a single subject-focused statement '
            'to all their chosen universities at once, so it has to '
            'justify that specific subject. Common App applicants write '
            'one broader personal essay and then usually add separate, '
            'shorter supplemental essays tailored to each individual '
            'school.',
      ),
      QuizQuestion(
        question:
            'Why do admissions readers generally advise against having '
            'a parent or consultant heavily rewrite a personal '
            'statement?',
        options: [
          "It's technically against the rules everywhere and always "
              'detected by software',
          'Experienced readers can often tell when the voice doesn\'t '
              'match a teenage applicant\'s, and an inauthentic voice '
              "undermines the essay's credibility",
          'Parents are not allowed to read the essay at all before '
              'submission',
          'It has no real effect on outcomes either way',
        ],
        correctIndex: 1,
        explanation:
            'Admissions readers review thousands of essays a year and '
            'often develop a sharp sense for authorial voice — an essay '
            'that reads like it was written by an adult, not a '
            '17-year-old, can undercut the very story it\'s trying to '
            'tell, regardless of how polished the prose is.',
      ),
      QuizQuestion(
        question:
            "What does it mean to give an anecdote a clear \"so what\"?",
        options: [
          'Adding a summary paragraph that repeats every activity '
              'mentioned',
          'Explicitly connecting the specific moment described back to '
              'why it drives the applicant toward this subject or field '
              'of study',
          'Ending the essay with an unanswered question',
          'Making the anecdote as long and detailed as possible',
        ],
        correctIndex: 1,
        explanation:
            'A vivid anecdote on its own can still leave a reader asking '
            '"and so what?" The strongest essays close that gap '
            'explicitly — connecting the specific moment back to why '
            "it's shaping the applicant's interest in this particular "
            'subject, rather than leaving the connection implied.',
      ),
    ],
  ),
  Quiz(
    id: 'competition-readiness-check',
    title: 'Competition Readiness Check',
    category: 'Competitions',
    questions: [
      QuizQuestion(
        question:
            'What three traits do competitions that genuinely matter for a '
            'university application share?',
        options: [
          'Free to enter, online-only, and open to all ages',
          'Real judges, real prizes or recognition, and a clear signal '
              'about a specific skill',
          'High prestige, high cost, and invite-only status',
          'Team-based, international, and STEM-focused',
        ],
        correctIndex: 1,
        explanation:
            'The competitions worth the time share real judges, real prizes '
            'or recognition, and a clear signal about a specific skill — not '
            'a particular price, format, or age range.',
      ),
      QuizQuestion(
        question:
            "What's the core advice on how many competitions a student "
            'should enter?',
        options: [
          'Enter as many as possible to maximize the odds of a result',
          "Don't enter all of them — pick one or two aligned with your "
              'intended subject and go deep rather than wide',
          'Only enter competitions that are completely free',
          'Only enter competitions that award cash prizes',
        ],
        correctIndex: 1,
        explanation:
            'A genuine, sustained result in one competition reads far better '
            'on an application than a scattered list of first-round entries '
            'across five.',
      ),
      QuizQuestion(
        question:
            'Why do admissions readers reportedly favor one sustained '
            'competition result over shallow entries across many?',
        options: [
          "They can't verify results from multiple competitions",
          'They can tell the difference between a student chasing a '
              'checklist and one pursuing something they actually care about',
          'Universities only accept one competition result per application',
          'Entering multiple competitions breaks most competitions\' rules',
        ],
        correctIndex: 1,
        explanation:
            'Admissions readers can tell the difference between a student '
            'chasing a checklist and a student pursuing something they '
            'actually care about.',
      ),
      QuizQuestion(
        question:
            'A student aiming at Business, Management, or Economics degrees '
            'who wants to show entrepreneurial initiative is best matched '
            'to which competition?',
        options: [
          'Regeneron Science Talent Search',
          'Diamond Challenge',
          'World Robot Olympiad',
          'Breakthrough Junior Challenge',
        ],
        correctIndex: 1,
        explanation:
            'Diamond Challenge is a global entrepreneurship competition — '
            'good for students aiming at Business, Management, or Economics '
            'who want to show initiative beyond the classroom.',
      ),
      QuizQuestion(
        question:
            'Regeneron Science Talent Search is described as best suited for '
            'which kind of student?',
        options: [
          'Someone looking for a low-risk, casual first competition',
          'A student already doing genuine, sustained independent research '
              'over months, ideally with mentorship',
          'A student who prefers team-based engineering challenges',
          'A student who wants to submit a short explainer video',
        ],
        correctIndex: 1,
        explanation:
            "This isn't a competition to enter casually — it requires a "
            'genuine, sustained research project, ideally with mentorship, '
            'built over months rather than weeks.',
      ),
      QuizQuestion(
        question:
            'The World Robot Olympiad (WRO) is best suited to which '
            'kind of student?',
        options: [
          'A student focused purely on creative writing',
          'A student interested in hands-on engineering and robotics, '
              'often working as part of a team to design and build',
          'A student pursuing solo research in pure mathematics',
          'A student looking for a purely online, no-build competition',
        ],
        correctIndex: 1,
        explanation:
            'WRO centers on designing, building, and programming robots '
            'to complete set challenges, usually in teams — a strong fit '
            "for students whose interest is hands-on engineering rather "
            'than independent research or individual academic work.',
      ),
      QuizQuestion(
        question:
            'What does the Breakthrough Junior Challenge primarily test?',
        options: [
          'Speed in solving competition mathematics problems',
          'The ability to explain a complex STEM concept clearly and '
              'engagingly in a short video',
          'Physical endurance in a team-based science event',
          'Memorization of a fixed STEM syllabus',
        ],
        correctIndex: 1,
        explanation:
            'Breakthrough Junior Challenge asks students to produce a '
            'short video explaining a challenging scientific or '
            'mathematical concept in an accessible, engaging way — it '
            'rewards communication and teaching skill as much as raw '
            'subject knowledge.',
      ),
      QuizQuestion(
        question:
            'Why is the International Mathematical Olympiad (IMO) '
            'described as an extremely selective competition?',
        options: [
          'It has no entry requirements and accepts every applicant',
          'Reaching it typically requires years of dedicated '
              'olympiad-style training and success through multiple '
              'national qualifying rounds before international selection',
          'It is only open to university students',
          'It only tests material covered in a standard school '
              'curriculum',
        ],
        correctIndex: 1,
        explanation:
            'Very few students reach IMO — getting there usually means '
            'years of deliberate olympiad training and clearing several '
            'increasingly difficult national qualifying rounds first, '
            'since IMO problems go well beyond standard school-level '
            'mathematics.',
      ),
      QuizQuestion(
        question:
            "What's a red flag that a competition might be more about "
            'prestige-washing than genuine achievement?',
        options: [
          'It has a well-known judging panel with clear evaluation '
              'criteria',
          'It requires a fee to enter and issues a certificate of '
              'participation to nearly everyone who submits an entry, '
              'regardless of quality',
          'It publishes a shortlist of finalists before announcing '
              'winners',
          'It has been running for many years with the same reputable '
              'organizer',
        ],
        correctIndex: 1,
        explanation:
            "A competition that charges to enter and hands out "
            "participation certificates almost regardless of the entry's "
            "quality isn't functioning as a genuine merit filter — "
            'admissions readers can generally tell the difference '
            'between a certificate mill and a competition with real '
            'judging and real selectivity.',
      ),
      QuizQuestion(
        question:
            'For a research-based competition like Regeneron STS, why '
            'does finding a mentor early in the process matter so much?',
        options: [
          'Mentors are only needed to fill out the final application '
              'paperwork',
          'Genuine independent research at that level typically needs '
              'guidance to design a sound methodology and access '
              'resources, and that kind of relationship takes months to '
              'build well before any deadline',
          'Mentors are required to co-author the submission',
          'It doesn\'t matter — mentorship has no real bearing on '
              'research quality',
        ],
        correctIndex: 1,
        explanation:
            'Serious independent research needs someone experienced to '
            'help shape a workable methodology and open doors to '
            "resources or lab access — and a mentor relationship strong "
            "enough to support that isn't built in a few weeks, which is "
            'why starting early matters more than almost anything else '
            'for this kind of competition.',
      ),
      QuizQuestion(
        question:
            'Roughly how much lead time should a student budget for a '
            'serious, research-based competition entry?',
        options: [
          'A single weekend is generally enough',
          'Several months to a year, given the time needed for '
              'methodology design, the research itself, and mentorship',
          'Exactly two weeks before the submission deadline',
          "Lead time doesn't matter as long as the final write-up is "
              'polished',
        ],
        correctIndex: 1,
        explanation:
            'Genuine research — from framing a question, to designing a '
            'methodology, to running it and writing it up with a '
            "mentor's guidance — realistically takes months, not days. "
            'Starting a research-based competition entry a few weeks '
            'before the deadline almost never produces work strong '
            'enough to be competitive.',
      ),
      QuizQuestion(
        question:
            "What's the main difference in what team-based versus "
            'individual competitions typically signal to admissions '
            'readers?',
        options: [
          'There is no meaningful difference — both signal exactly the '
              'same thing',
          'Team competitions can signal collaboration and role-specific '
              'contribution, while individual competitions more directly '
              'signal personal initiative and independent capability',
          'Individual competitions are always considered less '
              'prestigious than team ones',
          'Only team competitions are ever taken seriously by '
              'admissions offices',
        ],
        correctIndex: 1,
        explanation:
            "Neither format is inherently \"better\" — they just "
            'demonstrate different things. A team competition like WRO '
            'can show how a student contributes within a group and '
            'takes on a specific role, while an individual pursuit like '
            'Regeneron STS more directly demonstrates independent '
            'initiative and capability.',
      ),
    ],
  ),
  Quiz(
    id: 'scholarship-strategy-basics',
    title: 'Scholarship Strategy Basics',
    category: 'Scholarships',
    questions: [
      QuizQuestion(
        question:
            'What does a "need-blind" scholarship like NYU Abu '
            "Dhabi's actually mean for an applicant?",
        options: [
          'Only applicants who can demonstrate financial need are '
              'considered',
          'Admission decisions are made without regard to financial need, '
              'and demonstrated need is then fully met for admitted '
              'students',
          "The scholarship is only available to students who don't need "
              'financial aid',
          'Financial need is the single deciding factor in admission',
        ],
        correctIndex: 1,
        explanation:
            'Need-blind means financial need plays no role in the '
            'admission decision itself — NYUAD then separately meets 100% '
            'of demonstrated need for whoever is admitted.',
      ),
      QuizQuestion(
        question:
            'A merit scholarship like the AUS Chancellor\'s Scholars Award, '
            'which requires a 95%+ high school average, is awarded based '
            'primarily on what?',
        options: [
          'Demonstrated financial need',
          'Academic achievement and merit',
          'A random lottery among eligible applicants',
          'Extracurricular activity count alone',
        ],
        correctIndex: 1,
        explanation:
            'Merit scholarships are awarded based on achievement — the AUS '
            'award specifically requires a high school average of 95% or '
            'higher, independent of financial need.',
      ),
      QuizQuestion(
        question:
            'The UWC Scholarship is unusual among merit-based awards '
            'because it is assessed based on what?',
        options: [
          'Academic results alone, above a strict cutoff',
          'Potential, rather than academic results alone',
          'A standardized test score only',
          'A first-come, first-served application queue',
        ],
        correctIndex: 1,
        explanation:
            "UWC is fully funded and merit-based, but explicitly assesses "
            'candidates based on potential rather than academic results '
            'alone — distinct from a pure grades-cutoff scholarship.',
      ),
      QuizQuestion(
        question:
            'Why does application timing matter so much for scholarships, '
            'even ones with deadlines many months away?',
        options: [
          'Scholarships never actually enforce their published deadlines',
          'Early applicants automatically receive larger awards',
          'Requirements like recommendation letters, essays, and '
              'documentation take real time to prepare well, and '
              'deadlines vary widely by provider',
          'Deadlines are only a formality and can be safely ignored',
        ],
        correctIndex: 2,
        explanation:
            'Deadlines range from a few months out to nearly a year away '
            'depending on the scholarship, and strong applications — '
            'essays, recommendations, documentation — take real, unrushed '
            'time to prepare well.',
      ),
      QuizQuestion(
        question:
            "A student with strong grades but no financial need and no "
            'single standout achievement is generally the weakest fit for '
            'which category of scholarship?',
        options: [
          'A need-based, need-blind scholarship',
          'A merit scholarship based purely on grades',
          'A regional scholarship with broad eligibility',
          'An exchange program based on cross-cultural interest',
        ],
        correctIndex: 0,
        explanation:
            'Need-based awards are targeted at applicants who can '
            'demonstrate financial need — a student without financial '
            'need is a poor fit there regardless of how strong their '
            'grades are, and is better matched to merit-based options.',
      ),
      QuizQuestion(
        question:
            "How does a 'need-aware' admissions policy differ from a "
            "'need-blind' one?",
        options: [
          'They are two names for the same policy',
          'Under need-aware admissions, a demonstrated need for '
              'financial aid can factor into the admission decision '
              'itself, unlike need-blind admission',
          'Need-aware schools never offer any financial aid',
          'Need-blind schools require proof of ability to pay before '
              'reviewing an application',
        ],
        correctIndex: 1,
        explanation:
            'Need-blind means financial need plays no role in the '
            'admission decision itself. Need-aware is the opposite in at '
            "least some cases — a student's ability to pay, or lack of "
            'it, can factor into whether they\'re admitted, which '
            'matters for how an applicant should plan their list.',
      ),
      QuizQuestion(
        question:
            'What is the FAFSA (or a school\'s CSS Profile) used for?',
        options: [
          'It\'s the standardized entrance exam required by most US '
              'universities',
          'It\'s a financial aid application that collects family '
              'financial information to determine eligibility for '
              'need-based aid',
          'It\'s a scholarship essay writing service',
          'It\'s an optional survey with no bearing on financial aid '
              'decisions',
        ],
        correctIndex: 1,
        explanation:
            'The FAFSA (and, at many private schools, the CSS Profile) '
            'collects detailed family financial information that '
            'universities use to calculate need-based aid eligibility — '
            'submitting it accurately and on time is a prerequisite for '
            'most need-based awards, separate from the admissions '
            'application itself.',
      ),
      QuizQuestion(
        question:
            "What's the difference between a 'full-ride' and a "
            "'full-tuition' scholarship?",
        options: [
          'They are identical in what they cover',
          'Full-tuition covers only tuition costs; full-ride typically '
              'also covers additional costs like room, board, and '
              'sometimes travel or books',
          'Full-ride only covers travel expenses, not tuition',
          'Full-tuition scholarships are always larger than full-ride '
              'scholarships',
        ],
        correctIndex: 1,
        explanation:
            'Full-tuition scholarships cover just the cost of tuition, '
            'leaving housing, meals, and other expenses to the student. '
            'Full-ride scholarships go further, typically also covering '
            'room and board and sometimes additional costs — a '
            'meaningfully bigger award even though both sound similarly '
            'generous.',
      ),
      QuizQuestion(
        question:
            'Why does an athletic scholarship generally follow a '
            'different process than an academic merit scholarship?',
        options: [
          "It doesn't — the process is identical",
          'It typically involves a separate recruitment relationship '
              'with coaches and athletic departments, alongside (not '
              'instead of) the standard admissions process',
          'Athletic scholarships are awarded entirely at random',
          'Athletic scholarships never require any academic '
              'qualification',
        ],
        correctIndex: 1,
        explanation:
            'Athletic scholarships usually run through a parallel track '
            '— building a relationship with coaches and the athletic '
            'department, often starting well before the regular '
            'application — that runs alongside, not in place of, the '
            'standard academic admissions process.',
      ),
      QuizQuestion(
        question:
            "What's a key difference between an external (private) "
            'scholarship and an institutional scholarship?',
        options: [
          "External scholarships are awarded directly by the university's "
              'financial aid office',
          'External scholarships come from independent organizations '
              'outside the university and may affect an existing '
              "institutional aid package depending on the school's "
              'stacking policy',
          'Institutional scholarships can never be combined with any '
              'other form of aid',
          'There is no practical difference between the two',
        ],
        correctIndex: 1,
        explanation:
            'Institutional scholarships come from the university itself '
            'as part of its own aid package. External scholarships come '
            'from outside organizations, and depending on the '
            "university's policy, winning one can sometimes reduce an "
            'existing need-based award rather than simply adding on top '
            "of it — worth checking before assuming a private "
            'scholarship is "extra" money.',
      ),
      QuizQuestion(
        question:
            "Why does it matter whether a scholarship is 'renewable' "
            'versus a one-time award?',
        options: [
          'Renewable scholarships never have any conditions attached',
          'A renewable scholarship usually requires meeting an ongoing '
              'condition, like a minimum GPA, to keep receiving it in '
              'later years',
          'One-time awards are always larger in total value than '
              'renewable ones',
          'The renewable/one-time distinction has no effect on '
              'financial planning',
        ],
        correctIndex: 1,
        explanation:
            "A renewable scholarship isn't guaranteed for all four years "
            'automatically — it usually comes with a condition, most '
            'often a minimum GPA, that has to be maintained each year to '
            'keep the award. That\'s an important detail to plan around, '
            'not just at the point of winning it.',
      ),
      QuizQuestion(
        question:
            'Why can reusing the exact same core essay across multiple '
            'scholarship applications backfire?',
        options: [
          'It never backfires — one strong essay always works '
              'everywhere',
          'Different scholarships often ask distinct prompts tied to '
              'their specific mission, and an essay that ignores the '
              'actual prompt can read as generic or poorly targeted',
          'Scholarship committees are legally required to reject '
              'recycled essays',
          'Reusing essays is always detected by plagiarism software '
              'regardless of content',
        ],
        correctIndex: 1,
        explanation:
            'Many scholarships exist to fund a specific kind of student '
            'or mission, and their prompts reflect that. An essay '
            'written for a different prompt, dropped in with minimal '
            'changes, often reads as generic and can visibly miss what '
            'that particular scholarship is actually looking for — '
            'tailoring matters even when reusing a strong core story.',
      ),
    ],
  ),
  Quiz(
    id: 'study-skills-check',
    title: 'Study Skills Check',
    category: 'Study Skills',
    questions: [
      QuizQuestion(
        question:
            'Why does re-reading notes feel productive even though it\'s a '
            'weak study method?',
        options: [
          'It genuinely is the most effective method for most students',
          'It builds familiarity with the material, which is easy to '
              "mistake for the ability to recall it from memory",
          'It takes the least amount of time of any study method',
          "It's the only method that works for factual subjects",
        ],
        correctIndex: 1,
        explanation:
            "Re-reading builds familiarity — the material starts to look "
            "recognizable — but recognizing something isn't the same "
            'skill as recalling it cold, which is what exams actually '
            'test.',
      ),
      QuizQuestion(
        question: 'What is active recall?',
        options: [
          'Reading a chapter multiple times in a row',
          'Closing your notes and retrieving information from memory, '
              'without looking',
          'Listening to a recorded lecture a second time',
          'Copying your notes out neatly by hand',
        ],
        correctIndex: 1,
        explanation:
            'Active recall means retrieving information from memory — '
            'through practice questions or blank-page recall — rather '
            'than passively reviewing material you\'re already looking '
            'at.',
      ),
      QuizQuestion(
        question:
            'Why does the effort involved in active recall actually help, '
            'rather than just being unpleasant?',
        options: [
          'The effortful act of retrieval is what strengthens the '
              'memory itself',
          'Difficulty has no real effect on memory either way',
          "It's not the effort that helps — only repetition matters",
          'Harder study methods are always better regardless of what '
              'they involve',
        ],
        correctIndex: 0,
        explanation:
            'Every successful retrieval measurably strengthens a memory. '
            'Re-reading, which requires far less effort, barely changes '
            'it at all — the difficulty is the mechanism, not a side '
            'effect.',
      ),
      QuizQuestion(
        question: 'What problem does spaced repetition solve?',
        options: [
          'It makes a single cramming session more comfortable',
          'It reviews material at increasing intervals timed to just '
              'before you\'d forget it, moving it into long-term memory',
          "It replaces the need for active recall entirely",
          'It only works for language learning, not other subjects',
        ],
        correctIndex: 1,
        explanation:
            'Spaced repetition times reviews to just before each memory '
            'would otherwise fade, which is what moves material from '
            'short-term into genuinely long-term memory — cramming skips '
            'this and mostly decays within days.',
      ),
      QuizQuestion(
        question:
            'In the Pomodoro technique, what typically follows four '
            'consecutive focused work sprints?',
        options: [
          'An immediate switch to a completely different subject',
          'A longer break than the short breaks taken between individual '
              'sprints',
          'Stopping study entirely for the day',
          'A test to check what was retained',
        ],
        correctIndex: 1,
        explanation:
            'The Pomodoro technique pairs short sprints (commonly 25 '
            'minutes) with short breaks, and adds a longer break after '
            'every four sprints to sustain focus over a longer session.',
      ),
      QuizQuestion(
        question: "What is 'interleaving' as a study technique?",
        options: [
          'Studying one topic exclusively until it\'s fully mastered '
              'before moving to the next',
          'Mixing different topics or problem types within a single '
              'study session rather than practicing one in isolation',
          'Reading two textbooks on the same topic side by side',
          'Alternating between studying and sleeping in short cycles',
        ],
        correctIndex: 1,
        explanation:
            'Interleaving means mixing related but distinct topics or '
            'problem types in one sitting instead of grinding through '
            'one type at a time (blocked practice). It feels harder in '
            'the moment because you have to identify which method '
            'applies before solving, but that extra discrimination step '
            'is what builds more durable, flexible understanding.',
      ),
      QuizQuestion(
        question:
            "What does the 'testing effect' (or retrieval practice "
            'research) show about self-testing?',
        options: [
          'Testing yourself is only useful right before an exam, never '
              'during study',
          'The act of retrieving information from memory — even without '
              'feedback — strengthens long-term retention more than an '
              'equivalent amount of restudying the material',
          'Self-testing has been shown to have no measurable effect on '
              'retention',
          'Testing only works for factual recall, never for conceptual '
              'understanding',
        ],
        correctIndex: 1,
        explanation:
            'A substantial body of memory research (often associated '
            "with Roediger and Karpicke's studies) shows that "
            'retrieving information from memory — quizzing yourself — '
            'produces stronger, more durable retention than spending the '
            'same time rereading the material, even when the retrieval '
            'itself feels harder or less fluent.',
      ),
      QuizQuestion(
        question: "What is 'elaborative interrogation' as a study strategy?",
        options: [
          'Repeatedly copying notes word-for-word',
          'Asking yourself "why" and "how" questions about a fact to '
              'connect it to what you already know',
          'Interrogating a study partner about unrelated topics',
          'Only studying facts that will definitely appear on the exam',
        ],
        correctIndex: 1,
        explanation:
            'Elaborative interrogation means actively asking yourself '
            'why something is true or how it connects to something you '
            'already understand, rather than accepting it as an '
            'isolated fact. That extra connective step tends to make '
            'the information easier to retrieve later because it\'s '
            'linked to existing knowledge, not floating on its own.',
      ),
      QuizQuestion(
        question: "What is 'dual coding' in the context of studying?",
        options: [
          'Writing the same notes twice in a row',
          'Combining verbal information (words) with visual information '
              '(diagrams, charts, timelines) to represent the same '
              'material two ways',
          'Coding two different subjects in the same study session',
          'A technique used only in computer science courses',
        ],
        correctIndex: 1,
        explanation:
            'Dual coding pairs a verbal explanation with a visual '
            'representation of the same idea — a timeline, diagram, or '
            'chart alongside the written explanation — which tends to '
            'create a stronger, more retrievable memory than words '
            'alone.',
      ),
      QuizQuestion(
        question: "What does the 'forgetting curve' describe?",
        options: [
          'The idea that studied material is never actually forgotten, '
              'only misfiled',
          'The tendency for newly learned information to fade rapidly '
              'without reinforcement, with the steepest drop-off '
              'happening soon after first learning it',
          'A curve showing that older students forget material faster '
              'than younger students',
          'The claim that forgetting only happens during sleep',
        ],
        correctIndex: 1,
        explanation:
            'The forgetting curve (originally studied by Hermann '
            'Ebbinghaus) describes how quickly freshly learned '
            'information fades without reinforcement — the steepest '
            'loss happens soon after learning, which is exactly why '
            'spaced repetition times reviews to intercept that early '
            'drop-off rather than reviewing at random intervals.',
      ),
      QuizQuestion(
        question:
            'Why is highlighting or underlining text generally '
            'considered a low-value study technique on its own?',
        options: [
          "It's actually one of the most effective techniques according "
              'to research',
          "It's a passive activity that doesn't require retrieving "
              'information from memory, so it builds familiarity without '
              'building genuine recall',
          'Highlighting is banned in most academic integrity policies',
          'It takes far longer than any other study method',
        ],
        correctIndex: 1,
        explanation:
            'Highlighting feels productive because it keeps your hands '
            'and eyes busy on the material, but it\'s passive — like '
            're-reading, it builds familiarity with the text rather '
            'than requiring you to retrieve anything from memory, so on '
            'its own it does little to strengthen actual recall.',
      ),
      QuizQuestion(
        question: 'What role does sleep play in learning and memory?',
        options: [
          'Sleep has no meaningful effect on memory formation',
          'Sleep helps consolidate newly learned information, moving it '
              'from short-term into more durable long-term memory',
          'Only naps longer than 8 hours provide any benefit',
          'Sleeping immediately after studying actively erases what was '
              'just learned',
        ],
        correctIndex: 1,
        explanation:
            "Sleep isn't just downtime — it plays an active role in "
            'memory consolidation, helping move information learned '
            'during the day from short-term into more stable long-term '
            'storage. Pulling an all-nighter to cram trades away this '
            'consolidation process for a few extra hours of review '
            'time, which is a poor trade for retention.',
      ),
    ],
  ),
];
