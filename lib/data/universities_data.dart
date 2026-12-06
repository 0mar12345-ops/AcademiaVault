class UniversityEntry {
  final String name;
  final String country;
  final String region; // UAE / UK / USA / Canada / Australia / Singapore
  final String tier; // elite / strong / solid
  final String
  profileGroup; // subjectMastery / holisticExcellence / gradesProfile / regionalExcellence
  final List<String> tags;
  final String aLevelReq;
  final String ibReq;
  final String qceNote;
  final String satNote;
  final List<String> keyFacts;
  final String? admissionsTest;
  final String applicationDeadline;
  final String url;

  const UniversityEntry({
    required this.name,
    required this.country,
    required this.region,
    required this.tier,
    required this.profileGroup,
    required this.tags,
    required this.aLevelReq,
    required this.ibReq,
    required this.qceNote,
    required this.satNote,
    required this.keyFacts,
    this.admissionsTest,
    required this.applicationDeadline,
    required this.url,
  });
}

const kUniversities = <UniversityEntry>[
  // ── UK ─────────────────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'University of Oxford',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: ['Subject depth', 'Admissions test', 'Interview', 'Academic rigour'],
    aLevelReq: 'A*A*A to A*AA depending on course',
    ibReq: '39-42 points with 766 at Higher Level',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote: 'Not required or considered',
    keyFacts: [
      'Admissions tutors care almost exclusively about academic ability in your chosen subject. Extracurriculars matter far less than at US universities',
      'Most courses require an admissions test (TSA, PAT, MAT, etc.). Register by mid-October',
      'All shortlisted applicants are invited to an online interview in December. This is where most offers are won or lost',
      'Competition wins and research projects are valued only when they demonstrate subject-specific intellectual depth',
    ],
    admissionsTest:
        'Course-specific (TSA, PAT, MAT, HAT - check your course page)',
    applicationDeadline:
        'Closed for 2027 entry (15 October 2026, via UCAS). The 2028 entry date has not been published yet, so check ucas.com.',
    url: 'https://www.ox.ac.uk/admissions/undergraduate',
  ),

  UniversityEntry(
    name: 'University of Cambridge',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: ['Subject depth', 'Admissions test', 'Interview', 'Written work'],
    aLevelReq: 'A*A*A for most courses',
    ibReq: '40-42 points with 776 at Higher Level',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote: 'Not required or considered',
    keyFacts: [
      'Cambridge is one step above Oxford in grade requirements. 40-42 IB with 776 HL is the competitive floor',
      'Some courses require written work submitted by 10 November in addition to the admissions test',
      'The supervisions system means Cambridge tutors specifically look for students who can think independently under pressure',
      'For Mathematics, a 7 in IB HL Mathematics Analysis and Approaches is essentially a hard minimum',
    ],
    admissionsTest:
        'Course-specific (ENGAA, NSAA, TMUA, STEP for Maths - check your course)',
    applicationDeadline:
        'Closed for 2027 entry (15 October 2026, via UCAS). The 2028 entry date has not been published yet, so check ucas.com.',
    url: 'https://www.undergraduate.study.cam.ac.uk/apply',
  ),

  UniversityEntry(
    name: 'Imperial College London',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      'STEM only',
      'Technical aptitude',
      'Admissions test',
      'Research valued',
    ],
    aLevelReq:
        'AAA to A*A*A - Maths required for most courses, Further Maths for some',
    ibReq: '38-42 points with 6 or 7 in relevant HL subjects including Maths',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote: 'Not required',
    keyFacts: [
      'Imperial is STEM-only - Engineering, Computing, Science, Medicine, and Business. No humanities',
      'Extracurriculars only matter if they directly demonstrate STEM competence. A robotics project counts, music does not',
      'The ESAT test (Engineering and Science Admissions Test) is required for most Engineering and Science courses from 2024',
      'Competition wins in Math, Physics, or Computing olympiads are viewed very positively by admissions tutors',
    ],
    admissionsTest:
        'ESAT (Engineering/Science), MAT (Maths/Computing), UCAT (Medicine)',
    applicationDeadline:
        '15 October 2026 (Medicine) / 29 January 2027 (other courses) via UCAS',
    url: 'https://www.imperial.ac.uk/study/ug/apply/',
  ),

  UniversityEntry(
    name: 'London School of Economics',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      'Economics',
      'Social sciences',
      'Quantitative skills',
      'Essays valued',
    ],
    aLevelReq: 'A*AA to AAA - Maths strongly preferred for most programmes',
    ibReq:
        '37-38 points with 766 at Higher Level - Maths HL expected for Economics and Finance',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote: 'Not required',
    keyFacts: [
      'Maths at Higher Level (IB) or A-Level is effectively required for Economics, Finance, and Statistics at LSE even when not formally mandated',
      'Law applicants must sit the LNAT. Practice with official past papers for at least 8 weeks',
      'LSE values a compelling personal statement that demonstrates genuine intellectual interest in your chosen social science field',
      'International competition wins in Economics, Mathematics, or Essay writing add meaningful differentiation',
    ],
    admissionsTest:
        'LNAT required for Law; TMUA recommended for Maths and Economics',
    applicationDeadline: '29 January 2027 via UCAS',
    url: 'https://www.lse.ac.uk/study-at-lse/undergraduate/apply',
  ),

  UniversityEntry(
    name: 'University College London (UCL)',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Wide subject range',
      'Strong grades',
      'Personal statement',
      'London location',
    ],
    aLevelReq: 'AAA to A*A*A depending on programme',
    ibReq:
        '34-40 points depending on programme - most competitive courses require 38-39',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      'UCL covers almost every subject and requirements vary considerably by programme. Always check your specific course page',
      'A*A*A at A-level equates to 40 IB points including 20 across three HL subjects',
      'The personal statement carries more weight at UCL than at Oxbridge. Subject passion and relevant experience matter',
      'UCL receives a very high volume of applications. Strong predicted grades are the first filter',
    ],
    admissionsTest:
        'Some courses require additional tests - check individual programme pages',
    applicationDeadline: '29 January 2027 via UCAS',
    url: 'https://www.ucl.ac.uk/prospective-students/undergraduate/how-apply',
  ),

  UniversityEntry(
    name: 'University of Edinburgh',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Research university',
      'Strong grades',
      'Personal statement',
      'Popular with international students',
    ],
    aLevelReq: 'AAA to A*AA for competitive programmes',
    ibReq: '34-38 points - varies significantly by programme',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      'Edinburgh is consistently ranked in the world top 30 and is particularly strong in Medicine, Law, Computing, and Social Sciences',
      'The personal statement should demonstrate genuine subject passion and relevant independent learning',
      'Edinburgh is popular with international students and actively recruits globally. Strong applications from UAE students are welcomed',
      'Medicine at Edinburgh is extremely competitive. UCAT is required and work experience is strongly recommended',
    ],
    admissionsTest: 'UCAT required for Medicine; LNAT for Law',
    applicationDeadline:
        '15 October 2026 (Medicine/Law) / 29 January 2027 (other courses) via UCAS',
    url: 'https://www.ed.ac.uk/studying/undergraduate/applying',
  ),

  UniversityEntry(
    name: 'University of Warwick',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Strong maths and economics',
      'Research university',
      'Admissions test for maths',
      'Rising selectivity',
    ],
    aLevelReq:
        'A*AA to A*A*A for competitive programmes — Mathematics requires A* in Maths, A* in Further Maths, plus an A in a third subject',
    ibReq:
        '36-39 points typical, with Mathematics requiring 39 points including 6,6,6 at Higher Level, one being Maths Analysis & Approaches',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      'Warwick has significantly raised its entry requirements in recent years and is now genuinely as competitive as some Russell Group leaders for maths, economics, and business',
      'Mathematics applicants must sit an admissions test — either TMUA or STEP — with the exact grade offer depending on which test is taken',
      'Warwick is a leading choice for Economics and Business, with Accounting & Finance typically requiring A*AA including Maths at A-Level',
      'Despite rising selectivity, Warwick remains genuinely welcoming to international applicants, with a large international student body from over 140 countries',
    ],
    admissionsTest:
        'TMUA or STEP required for Mathematics; check individual course pages for other subjects',
    applicationDeadline: '29 January 2027 via UCAS',
    url: 'https://warwick.ac.uk/study/undergraduate/apply',
  ),

  UniversityEntry(
    name: 'University of Manchester',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Wide subject range',
      'Large research university',
      'Strong grades',
      'Popular with international students',
    ],
    aLevelReq:
        'AAA to ABB depending on programme — competitive courses with required subjects sit higher',
    ibReq: '34-37 points typical for most courses',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      'Manchester is one of the largest universities in the UK by student population, with course requirements varying significantly by department — always check the specific course page',
      'Most degrees ask for AAA to ABB at A-Level, but competitive courses with required subjects (medicine, engineering) sit meaningfully higher',
      'Manchester has a genuinely strong global reputation and large international student community, making it a popular choice for students seeking a big-city UK experience',
      'The university is particularly strong in sciences, engineering, and business, with well-established industry connections in the North of England',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline: '29 January 2027 via UCAS',
    url: 'https://www.manchester.ac.uk/study/undergraduate/applications/',
  ),

  UniversityEntry(
    name: 'University of Bristol',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Wide requirement range by course',
      'Contextual offers available',
      'Research-intensive',
      'Strong sciences',
    ],
    aLevelReq: 'ABB to A*A*A depending on programme',
    ibReq: '32-39 points depending on programme — a genuinely wide spread',
    qceNote:
        'ATAR typically in the high-80s to low-90s for competitive consideration, varying significantly by course.',
    satNote: 'Not required',
    keyFacts: [
      "Bristol's entry requirements vary more by course than almost any other Russell Group university — some programmes ask for 32 IB points, others ask for 39, so always check the specific course",
      'Bristol offers contextual offers that consider the educational context in which a student achieved their grades, as part of its widening participation commitment',
      'European Baccalaureate applicants typically need an overall percentage of 7.7 or higher, with the most competitive programmes requiring 8.8+',
      'Bristol is genuinely strong in engineering, sciences, and social sciences, with a well-regarded research profile across most departments',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline: '29 January 2027 via UCAS',
    url:
        'https://www.bristol.ac.uk/study/undergraduate/entry-requirements-qualifications/',
  ),

  UniversityEntry(
    name: "King's College London",
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Strong medicine, law, social sciences',
      'Central London location',
      'Historic institution',
      'LNAT for Law',
    ],
    aLevelReq:
        'ABB to A*AA depending on programme — Business Management typically requires A*AA including a Humanities or Social Science subject',
    ibReq: '34-37 points typical for most courses',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      'KCL, founded in 1829, is one of the oldest and most prestigious universities in the UK, with particular strength in medicine, law, and the social sciences',
      'Applicants must take a minimum of three A-Level subjects within a single examination cycle — resits and mixed-cycle combinations can complicate an application',
      'Law applicants must sit the LNAT, the same test required at Oxford and UCL',
      "The central London location is a genuine part of KCL's appeal, with strong links to the city's legal, medical, and government institutions",
    ],
    admissionsTest:
        'LNAT required for Law; check other course pages for subject-specific requirements',
    applicationDeadline: '29 January 2027 via UCAS',
    url: 'https://www.kcl.ac.uk/study/undergraduate/how-to-apply',
  ),

  UniversityEntry(
    name: 'Durham University',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Highly selective',
      'Collegiate system',
      'Strong across most subjects',
      'Consistently high offers',
    ],
    aLevelReq: 'AAB to A*AA — many courses cluster around AAA to A*AA',
    ibReq: '36-38 points typical, with Medicine requiring 38 points',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      "Durham is consistently ranked among the UK's most selective universities, with many courses clustering around AAA to A*AA regardless of subject",
      'Offers can differ meaningfully by degree route even within the same department — Geography, for example, commonly asks for A*AA for the BA route but AAA/A*AB for the BSc route',
      "Durham operates a collegiate system similar to Oxford and Cambridge, where students belong to one of Durham's colleges alongside their academic department",
      'The university maintains strong across-the-board selectivity rather than being known for one or two standout subjects — most departments are genuinely competitive',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline: '29 January 2027 via UCAS',
    url: 'https://www.durham.ac.uk/study/undergraduate/apply/',
  ),

  UniversityEntry(
    name: 'University of Bath',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Strong management and engineering',
      'High graduate employability',
      'Placement year focus',
      'Selective',
    ],
    aLevelReq:
        'AAA to A*AB depending on programme — Management typically requires AAA or A*AB',
    ibReq:
        '36-38 points typical — Management specifically requires 36 points with strong Higher Level performance',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      'Bath is particularly known for high graduate employability outcomes and strong industry placement programmes built into many degrees',
      "Management, Engineering, and Sciences are Bath's standout strengths, with genuinely selective entry requirements across the board",
      'Most Bath degrees include an optional or compulsory placement year, and admissions readers value applicants who show genuine interest in the practical, employability-focused nature of a Bath degree',
      'Despite being a smaller university than Manchester or Bristol, Bath punches above its size in selectivity and reputation for specific subjects',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline: '29 January 2027 via UCAS',
    url: 'https://www.bath.ac.uk/topics/undergraduate-admissions/',
  ),

  UniversityEntry(
    name: 'University of Leeds',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Large research university',
      'Wide subject range',
      'Russell Group',
      'Strong business school',
    ],
    aLevelReq: 'AAB to AAA depending on programme',
    ibReq:
        '31-35 points overall depending on programme, with 15-18 points from Higher Level subjects — Business School degrees requiring AAA at A-Level need 35 points overall with 17 from HL',
    qceNote:
        'ATAR typically in the mid-80s to low-90s for competitive consideration, varying by course.',
    satNote: 'Not required',
    keyFacts: [
      'Leeds accepts a maximum of one resit per qualification, and IB students combining HL courses with A-Levels must present three genuinely unique subjects across both qualifications',
      'For Mathematics requirements, Leeds accepts both IB Maths Analysis & Approaches and Maths Applications & Interpretation at either Standard or Higher Level, depending on the specific course',
      'Leeds Business School has more granular IB requirements than general campus admissions — a 35-point overall requirement with 17 from Higher Level for AAA-equivalent programmes',
      "Leeds is one of the UK's largest universities, receiving around 40,000 applications with roughly 9,000 international students choosing to enrol — a genuinely large, well-established international community",
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        '29 January 2027 via UCAS, with UCAS Extra available until late February for unfilled places',
    url:
        'https://www.leeds.ac.uk/international-applying/doc/entry-requirements',
  ),

  UniversityEntry(
    name: 'University of Southampton',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Founding Russell Group member',
      'Strong engineering and sciences',
      'High graduate employability',
      'IB-friendly',
    ],
    aLevelReq: 'ABB to AAA depending on programme',
    ibReq:
        'Around 28-34 points as a general baseline depending on programme — competitive science and engineering courses require higher',
    qceNote:
        'ATAR typically in the high-80s to low-90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      'Southampton is a founding member of the Russell Group and is ranked 12th in the UK and 78th globally, with genuine strength across engineering, sciences, and health disciplines',
      'The university operates across seven campuses, with the main campus in Southampton itself — applicants should verify which campus their specific course is based at',
      '96% of Southampton graduates are in employment or further study after graduation, reflecting a genuinely strong track record on career outcomes',
      'IB Diploma is accepted across all undergraduate programmes, and Southampton explicitly welcomes applicants combining an IB Higher Level subject with A-Levels or other Level 3 qualifications',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline: '29 January 2027 via UCAS',
    url: 'https://www.southampton.ac.uk/study/undergraduate/apply',
  ),

  UniversityEntry(
    name: 'University of Nottingham',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Only UK university with 3-continent campuses',
      'Strong sustainability focus',
      'Russell Group',
      'UCAT for Medicine',
    ],
    aLevelReq:
        'AAA to A*A*A depending on subject, with Medicine specifically requiring AAA including Biology (or Human Biology) and Chemistry',
    ibReq:
        '38-45 points for competitive courses generally; Medicine specifically requires 34 points overall including HL 6 in both Biology and Chemistry (32 points for the contextual offer pathway)',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      "Nottingham is genuinely unique among UK universities for operating campuses across three continents — the UK, China, and Malaysia — giving students real opportunities for a global educational experience within one degree",
      "For Medicine specifically, Nottingham's 2026 policy change means predicted A-Level grades no longer influence initial interview shortlisting — only achieved GCSEs and UCAT scores are used to decide who gets interviewed, provided the AAA minimum threshold is met",
      'STEM subjects require genuinely strong Mathematics and science grades, while humanities programmes place more emphasis on analytical writing ability in the application itself',
      'Nottingham consistently ranks among the top universities globally for environmental impact and sustainability-focused research and teaching',
    ],
    admissionsTest:
        'UCAT required for Medicine and healthcare-related programmes; not required for most other undergraduate degrees',
    applicationDeadline:
        '15 October 2026 for Medicine / 29 January 2027 for other courses, via UCAS',
    url: 'https://www.nottingham.ac.uk/international/apply',
  ),

  UniversityEntry(
    name: 'University of St Andrews',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'elite',
    profileGroup: 'gradesProfile',
    tags: [
      'Third-oldest English-speaking university',
      'Small-town intimate campus',
      'Low student-to-staff ratio',
      'Strong International Relations',
    ],
    aLevelReq:
        'AAA is the general baseline for most courses, with subject-specific requirements varying by programme',
    ibReq:
        '36-38 points overall, typically 36 (HL 6,5,5) to 38 (HL 6,6,6 plus SL 6,6,6) depending on programme',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Not required — St Andrews places its emphasis on A-Levels, IB, or equivalent international qualifications instead',
    keyFacts: [
      "St Andrews is the third-oldest university in the English-speaking world after Oxford and Cambridge, and the oldest of Scotland's four ancient universities, with a genuinely small, close-knit academic community",
      'The university maintains one of the lowest student-to-staff ratios among UK research universities, meaning small-group tutorials and genuine, direct faculty contact rather than large lecture-hall anonymity',
      'St Andrews is particularly well-regarded for International Relations, Philosophy, and the Sciences, and consistently ranks second or third overall in UK domestic league tables, ahead of many larger research universities',
      'Being located in a small Scottish town rather than a major city is a genuine trade-off applicants should weigh — the academic and social experience is intimate and tradition-rich, but part-time job availability and big-city amenities are more limited than at Edinburgh or Glasgow',
    ],
    admissionsTest:
        'UCAT required for Medicine; not required for most other undergraduate programmes',
    applicationDeadline:
        '16 October 2026 for Medicine / 31 January 2027 for most other courses, via UCAS',
    url: 'https://www.st-andrews.ac.uk/subjects/entry/',
  ),

  UniversityEntry(
    name: 'University of Glasgow',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'elite',
    profileGroup: 'gradesProfile',
    tags: [
      'Ancient Scottish university',
      'Russell Group',
      'UCAT for Medicine',
      'Research-intensive',
    ],
    aLevelReq:
        'Course-dependent; Medicine requires AAA including Chemistry plus one of Maths/Physics/Biology; many arts and social science courses AAB-ABB',
    ibReq:
        'Medicine requires 38 points with three HL at 6,6,6 including Chemistry and Biology; other courses typically 34-38 points',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Not used for admission; US applicants are assessed via APs/SAT within an international-equivalency framework rather than a direct SAT threshold.',
    keyFacts: [
      'For Medicine specifically, once minimum academic requirements are met, interview shortlisting is based purely on UCAT score, with separate thresholds for Scottish versus Rest-of-UK applicants',
      'One of four ancient Scottish universities, founded in 1451, with a genuinely long research tradition',
      'International IELTS requirement is generally 7.0 overall with no individual component below 6.5',
      'Glasgow offers a genuinely broad range of Scottish degree structures, often allowing more flexibility across subjects than the equivalent English degree',
    ],
    admissionsTest:
        'UCAT required for Medicine/Dentistry; none for most other courses',
    applicationDeadline:
        '15 October 2026 for Medicine/Dentistry / 14 January 2027 equal-consideration for most courses, via UCAS',
    url: 'https://www.gla.ac.uk/undergraduate/',
  ),

  UniversityEntry(
    name: 'University of Exeter',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Russell Group',
      'UNESCO City of Literature',
      'Strong humanities and environmental science',
      'Campus-based',
    ],
    aLevelReq: 'Course-dependent; typical offers roughly AAB to A*AA',
    ibReq:
        'Typically 34-38 points, e.g. 34 or 665 in three HL subjects for some courses, rising to 36-38 for competitive programmes',
    qceNote:
        'ATAR typically in the high-80s to low-90s for competitive consideration.',
    satNote:
        'Not used for admission; US applicants can meet entry requirements via a High School Diploma plus AP combination.',
    keyFacts: [
      "Exeter is a Russell Group member and sits within Exeter's UNESCO City of Literature status, reflecting genuine strength in English and humanities",
      'Particularly strong in environmental science and business alongside humanities',
      'Some courses require a specific humanities or social-science subject at grade B, so check course-specific requirements carefully',
      'Medical courses require an admissions test (UCAT or equivalent) in addition to standard grade requirements',
    ],
    admissionsTest:
        'UCAT or relevant test for Medicine; none for most other courses',
    applicationDeadline:
        '14 January 2027 equal-consideration; some courses accept late applications until 24 September 2027, via UCAS',
    url: 'https://www.exeter.ac.uk/study/undergraduate/entryrequirements/',
  ),

  UniversityEntry(
    name: 'University of Sheffield',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Russell Group',
      'Strong engineering and medicine',
      'High graduate employability',
      'Six Nobel laureates',
    ],
    aLevelReq: 'Course-dependent; typical offers AAB to AAA',
    ibReq:
        'Typically 34-36 points, course-dependent, with HL subject requirements varying by programme',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Not used for admission; international qualifications are assessed by a dedicated admissions team.',
    keyFacts: [
      'Sheffield is a Russell Group university with six Nobel laureates among its former staff and students, and pioneered the first clinical use of penicillin in 1930',
      'Consistently reported as one of the UK universities most targeted by top graduate employers',
      'All undergraduate programmes start in September only — no alternative intake dates',
      'Minimum IELTS requirement is 6.0, though many individual courses require a higher score',
    ],
    admissionsTest: 'UCAT for Medicine/Dentistry; none for most other courses',
    applicationDeadline:
        '14 January 2027 equal-consideration for September 2027 entry (Medicine/Dentistry: 15 October 2026), via UCAS',
    url: 'https://www.sheffield.ac.uk/undergraduate/apply',
  ),

  UniversityEntry(
    name: 'Cardiff University',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Russell Group',
      'Welsh capital location',
      'Strong Medicine and Journalism',
      'UCAT for Medicine',
    ],
    aLevelReq: 'ABB to AAA for most undergraduate courses',
    ibReq:
        '30-36 points for most courses; Medicine specifically requires 36 points with 766 at Higher Level including grade 6 in HL Biology or Chemistry plus grade 6 in another HL science',
    qceNote:
        'ATAR typically in the high-80s to low-90s for competitive consideration.',
    satNote:
        "Not used for admission; international qualifications assessed via Cardiff's own equivalency framework.",
    keyFacts: [
      'Cardiff explicitly does not accept IB repeats for Medicine, and requires the 36-point minimum to be achieved at first sitting — a genuinely strict policy worth knowing before applying',
      'Cardiff is a Russell Group university with particular strength in Medicine, Journalism, and Architecture, alongside a genuinely vibrant Welsh capital-city location',
      'Medicine applicants are assessed not just on grades but also against educational performance data and socio-economic background, factored into interview-call decisions',
      'Most undergraduate courses accept a genuinely wide IB range of 30-36 points, making Cardiff more accessible than some higher-tier Russell Group peers for non-Medicine courses',
    ],
    admissionsTest: 'UCAT for Medicine; none for most other courses',
    applicationDeadline:
        '15 October 2026 for Medicine / 29 January 2027 equal-consideration for most courses, via UCAS',
    url:
        'https://www.cardiff.ac.uk/study/international/your-country/united-kingdom/entry-requirements',
  ),

  UniversityEntry(
    name: 'University of Birmingham',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Russell Group',
      'Founding member',
      'Strong across most subjects',
      'Large diverse student body',
    ],
    aLevelReq: 'ABB to A*AA depending on programme',
    ibReq:
        '36 points typical for competitive programmes, with Medicine requiring HL grades achieved at first sitting regardless of unrelated subject combinations',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        "Not used for admission; international qualifications assessed via Birmingham's own equivalency framework.",
    keyFacts: [
      'Birmingham is one of the original "red brick" universities and a founding member of the Russell Group, with a genuinely broad and strong subject offering rather than one or two standout departments',
      'Medicine at Birmingham requires HL grades to be met at first sitting, even for HL subjects unrelated to the medical prerequisites — a stricter policy than some peer institutions',
      'Birmingham has one of the largest and most diverse international student communities among UK Russell Group universities',
      'The university sits at the 36-point IB tier alongside Exeter, Leeds, Liverpool, Nottingham, and Southampton — a genuinely accessible entry point to Russell Group prestige compared to the 38-42 tier at Oxbridge/Imperial/UCL',
    ],
    admissionsTest: 'UCAT for Medicine; none for most other courses',
    applicationDeadline:
        '15 October 2026 for Medicine / 29 January 2027 equal-consideration for most courses, via UCAS',
    url: 'https://www.birmingham.ac.uk/international/index.aspx',
  ),

  UniversityEntry(
    name: 'Newcastle University',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Russell Group',
      'Strong Medicine and Marine Sciences',
      'North East England location',
      'Consistently high offers',
    ],
    aLevelReq: 'ABB to A*AA depending on programme',
    ibReq:
        '38-39 points for competitive programmes, sitting in the same tier as Durham, St Andrews, Cardiff, and Glasgow; Medicine specifically requires 36 points achieved at first sitting',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        "Not used for admission; international qualifications assessed via Newcastle's own equivalency framework.",
    keyFacts: [
      "Newcastle sits in the higher 38-39 point IB tier for competitive courses, genuinely more selective than its \"mid-Russell Group\" reputation sometimes suggests",
      'The university is particularly strong in Medicine, Marine Sciences, and Agriculture, with genuine research depth in each',
      "Newcastle's North East England location offers a lower cost of living than London or the South of England, a real practical consideration for international students budgeting for university",
      'Medicine requires the 36-point IB minimum to be achieved at first sitting, consistent with the stricter first-sitting policies increasingly common across UK medical schools',
    ],
    admissionsTest: 'UCAT for Medicine; none for most other courses',
    applicationDeadline:
        '15 October 2026 for Medicine / 29 January 2027 equal-consideration for most courses, via UCAS',
    url: 'https://www.ncl.ac.uk/undergraduate/applications/international/',
  ),

  UniversityEntry(
    name: 'Queen Mary University of London',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Russell Group',
      'East London location',
      'Rare dedicated Dentistry degree',
      'Strong Medicine and Law',
    ],
    aLevelReq:
        'BBB to A*AA depending on programme (120-168 UCAS tariff points)',
    ibReq:
        '26-38 points depending on programme, with around 34 points as a typical benchmark for flagship courses',
    qceNote:
        'ATAR typically in the mid-80s to low-90s for competitive consideration.',
    satNote:
        'SAT/ACT accepted as an optional supporting document for undergraduate applicants, not a primary requirement.',
    keyFacts: [
      'Queen Mary is one of only a small handful of UK universities offering a dedicated Dentistry degree alongside Medicine, a genuinely distinctive offering worth knowing about for health-sciences-focused applicants',
      'The university is based across several East London sites, including the historic Whitechapel medical campus shared with the Royal London Hospital — a genuinely different London experience from the more central-London Russell Group universities',
      "Acceptance rate sits around 18-43% depending on the specific data source and programme, reflecting genuine variation in selectivity across Queen Mary's different departments",
      'Strong industry partnerships with major firms including Pfizer, IBM, and Huawei provide genuine placement and research opportunities for relevant STEM and business programmes',
    ],
    admissionsTest: 'UCAT for Medicine/Dentistry; none for most other courses',
    applicationDeadline:
        '15 October 2026 for Medicine/Dentistry / 29 January 2027 equal-consideration for most courses, via UCAS',
    url: 'https://www.qmul.ac.uk/international-students/',
  ),

  UniversityEntry(
    name: 'Royal Holloway, University of London',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'University of London federation member',
      'Historic Victorian campus',
      'Strong humanities and drama',
      'Genuinely flexible IB math acceptance',
    ],
    aLevelReq: 'ABB to AAA depending on programme',
    ibReq:
        'Course-dependent, based on the six main IB subjects only — Theory of Knowledge and Extended Essay do not count toward the minimum score requirement',
    qceNote:
        'ATAR typically in the high-80s to low-90s for competitive consideration.',
    satNote:
        'Not the primary admission criterion; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      'Royal Holloway is a member of the federal University of London, giving students access to shared London-wide resources and a genuinely distinctive campus set in a stunning Victorian-era building outside central London in Egham, Surrey',
      'Both IB Mathematics Analysis & Approaches and Mathematics Applications & Interpretation are accepted for relevant programmes — a genuinely more flexible policy than some UK universities that only accept one Maths pathway',
      'Particularly known for strength in Drama, Music, and the Humanities, alongside genuinely solid Sciences and Social Sciences departments',
      "Royal Holloway explicitly notes it does not offer scholarships specifically reserved for IB students, though IB students remain eligible for the university's general scholarship programmes",
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        '29 January 2027 equal-consideration for most courses, via UCAS',
    url:
        'https://www.royalholloway.ac.uk/studying-here/undergraduate/international-students/',
  ),

  UniversityEntry(
    name: 'Lancaster University',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Consistently top-10 UK ranking',
      'Collegiate system',
      'Strong management and law',
      'High student satisfaction',
    ],
    aLevelReq: 'ABB to A*AA depending on programme',
    ibReq: '34-38 points typical for competitive programmes',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Not the primary admission criterion; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      "Lancaster consistently ranks in or near the UK's top 10 in domestic league tables, a genuinely strong position that surprises some applicants unfamiliar with the university compared to bigger-name Russell Group institutions",
      'Lancaster operates a genuine collegiate system, similar in spirit to Durham and Oxbridge, where students belong to one of nine colleges alongside their academic department',
      'The Lancaster University Management School is particularly well-regarded, alongside strong Law and Computer Science departments',
      'Lancaster frequently reports genuinely high student satisfaction scores in UK national surveys, reflecting a smaller, more personal campus culture despite strong research output',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        '29 January 2027 equal-consideration for most courses, via UCAS',
    url: 'https://www.lancaster.ac.uk/study/international/how-to-apply/',
  ),

  UniversityEntry(
    name: 'Loughborough University',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Elite sports science reputation',
      'Strong engineering and design',
      'High graduate employability',
      'Genuinely accessible IB Maths flexibility',
    ],
    aLevelReq:
        'ABB to A*AA depending on programme, with specific subjects required for many courses',
    ibReq:
        '36+ points typical, with specific HL subjects and levels required depending on the course',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Not the primary admission criterion; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      'Loughborough is genuinely world-renowned for Sports Science and has produced more Olympic medalists through its sporting programmes than almost any other UK university — a real, distinctive strength beyond academics alone',
      'The university accepts both IB Mathematics Analysis & Approaches and Mathematics Applications & Interpretation as meeting its Maths requirements, a genuinely more flexible policy than some UK universities that only accept one pathway',
      'Particularly strong in Engineering, Design, and Sports-related degrees, with consistently high graduate employability rankings among UK universities',
      'Loughborough requires the full IB Diploma (not certificate-only) with at least three subjects at Higher Level, and reviews MYP-equivalent coursework alongside the diploma when assessing UCAS applications',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        '29 January 2027 equal-consideration for most courses, via UCAS',
    url:
        'https://www.lboro.ac.uk/study/undergraduate/apply/entry-requirements/',
  ),

  UniversityEntry(
    name: 'University of Leicester',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Genuine sustainability leadership',
      'Strong sciences and law',
      'DNA fingerprinting origin',
      'Multicultural city location',
    ],
    aLevelReq: 'ABB to AAB depending on programme',
    ibReq:
        '34 points typical for competitive programmes, with specific subject and level requirements varying by course',
    qceNote:
        'ATAR typically in the mid-to-high 80s for competitive consideration.',
    satNote:
        'Not the primary admission criterion; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      "Leicester is genuinely ranked 4th in the UK and 23rd globally out of 766 universities on the Times Higher Education Impact Ranking, and was specifically judged the world's top institution for Sustainable Development Goal 15 (life on land) — a genuinely distinctive research strength",
      'DNA fingerprinting, a technique now used globally in forensic science and genealogy, was invented at the University of Leicester — a real, historically significant scientific contribution',
      'The university also famously led the team that discovered the lost grave of King Richard III beneath a Leicester car park in 2012, a genuinely notable piece of academic and public history',
      "Leicester is based in one of the UK's most multicultural cities, offering international students a genuinely diverse and welcoming campus and city environment",
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        '29 January 2027 equal-consideration for most courses, via UCAS',
    url: 'https://le.ac.uk/study/undergraduate/international',
  ),

  UniversityEntry(
    name: 'University of Sussex',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Strong international relations and development studies',
      'Genuinely diverse international student body',
      'Founding New University Movement member',
      'Brighton coastal location',
    ],
    aLevelReq: 'AAB typical for flagship undergraduate programmes',
    ibReq:
        '34 points typical as a benchmark for competitive international entry, with more selective courses (e.g. Medicine) requiring higher',
    qceNote:
        'ATAR typically in the mid-80s to low-90s for competitive consideration.',
    satNote:
        'Not the primary admission criterion; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      "Sussex is particularly renowned for International Relations and Development Studies, home to the Institute of Development Studies, one of the world's leading centres for development research",
      'Founded in 1961 as part of the "New University Movement," Sussex has a genuinely long-established reputation for interdisciplinary teaching and a less traditionally hierarchical academic structure than older universities',
      "The Brighton coastal location offers a genuinely distinctive, culturally vibrant university-town experience, different from London's scale or the more traditional feel of Oxbridge-style cities",
      'English proficiency requirements are typically waived for students who have completed 2+ years of English-medium schooling (IGCSE, A-Level, or IB), a genuinely convenient policy for many international applicants',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        '29 January 2027 equal-consideration for most courses, via UCAS',
    url: 'https://www.sussex.ac.uk/study/international',
  ),

  UniversityEntry(
    name: 'Aston University',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Triple-accredited business school',
      'Mandatory placement years',
      'Strong graduate employability',
      'Birmingham location',
    ],
    aLevelReq:
        'Course-dependent, assessed alongside secondary school qualification',
    ibReq:
        "37 points typical, notably higher than the average UK university IB threshold, reflecting Aston's genuinely strong graduate outcomes focus",
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Not the primary admission criterion; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      'Aston Business School holds triple accreditation (AACSB, EQUIS, and AMBA), placing it among the elite 1% of business schools worldwide to hold all three — a genuinely rare and meaningful credential',
      'Aston places strong emphasis on mandatory placement opportunities across many programmes, with real industry partnerships including PwC, IBM, Deloitte, Jaguar Land Rover, HSBC, and Microsoft',
      'The university was named "University of the Year for Student Success 2025" by the Daily Mail University Guide, reflecting genuinely strong graduate employability outcomes',
      "Aston's 37-point typical IB benchmark is genuinely higher than many comparably-ranked UK universities, reflecting the university's selective, outcomes-focused admissions philosophy",
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        "Check Aston University's official international admissions page for current-cycle deadlines",
    url: 'https://www.aston.ac.uk/international',
  ),

  UniversityEntry(
    name: 'University of East Anglia',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Top 10 for student experience',
      'Strong environmental sciences and creative writing',
      'Norwich location',
      'Genuinely welcoming international community',
    ],
    aLevelReq:
        'Course-dependent, typical offers in the ABB range for most programmes',
    ibReq:
        '33 points typical, with more competitive programmes requiring higher',
    qceNote:
        'ATAR typically in the mid-80s to low-90s for competitive consideration.',
    satNote:
        'Not the primary admission criterion; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      'UEA has been ranked in the top 10 UK universities for student experience five times in a row, a genuinely consistent track record reflecting real day-to-day quality of campus life',
      'Particularly strong in Environmental Sciences (home to the Climatic Research Unit, a globally significant climate science institution) and Creative Writing, with a genuinely internationally recognized MA programme that launched authors including Ian McEwan and Kazuo Ishiguro',
      "Norwich, UEA's home city, is consistently rated among the UK's safest and happiest cities, a genuinely practical consideration for international students prioritizing a calmer environment than London",
      'The university runs both a September main intake and a January/February intake for select postgraduate programmes, offering some flexibility depending on when an applicant is ready to start',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        '29 January 2027 equal-consideration for most courses, via UCAS',
    url: 'https://www.uea.ac.uk/international',
  ),

  UniversityEntry(
    name: 'Heriot-Watt University',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'subjectMastery',
    tags: [
      '8th-oldest UK higher education institution',
      'Genuinely global multi-campus network',
      'Strong engineering and actuarial science',
      'Extremely internationally diverse',
    ],
    aLevelReq:
        'Course-dependent, assessed alongside secondary school qualification',
    ibReq:
        "Course-dependent, assessed via Heriot-Watt's international qualification equivalency framework",
    qceNote:
        'ATAR typically in the mid-80s to low-90s for competitive consideration.',
    satNote:
        'Not the primary admission criterion; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      'Heriot-Watt is the eighth-oldest higher education institution in the UK, representing over 200 years of history since 1821, with a genuinely long-standing reputation in science, technology, engineering, business, and design',
      'The university operates a genuinely global multi-campus network — Edinburgh, Scottish Borders, Orkney, Dubai, and Malaysia — offering students the unusual option to potentially study across multiple countries within one degree',
      'Roughly one-third of on-campus students in Scotland are from outside the UK, making Heriot-Watt genuinely one of the most internationally diverse universities in the UK by student composition',
      'Particularly strong in Actuarial Science, Engineering, and Design, with programmes like Actuarial Science and Law requiring higher English proficiency scores than the general baseline',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        '13 January 2027 equal-consideration for September 2027 entry, via UCAS',
    url: 'https://www.hw.ac.uk/uk/study/international.htm',
  ),

  UniversityEntry(
    name: 'University of Dundee',
    country: 'United Kingdom',
    region: 'UK',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Genuinely accessible entry threshold',
      'Strong life sciences and medicine',
      'Scottish four-year degree structure',
      'Real research strength relative to size',
    ],
    aLevelReq:
        'ABB typical for most programmes, with Medicine and competitive subjects sitting higher',
    ibReq:
        '32 points typical as a benchmark for competitive international entry, with Medicine and Law sitting above this baseline',
    qceNote:
        'ATAR typically in the mid-to-high 80s for competitive consideration.',
    satNote:
        'Not the primary admission criterion; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      'Dundee is genuinely well-regarded for Life Sciences and Medicine, home to significant biomedical research including work connected to Nobel Prize-winning discoveries in the field of cell biology',
      "As a Scottish university, Dundee's undergraduate degrees typically run four years rather than three, following the standard Scottish degree structure, which genuinely allows more breadth in first and second year before specializing",
      'The 32-point IB benchmark makes Dundee genuinely more accessible than several higher-tier Scottish and English Russell Group universities, while still offering real research depth in its strongest subjects',
      'International tuition typically falls in the £20,000-£28,000 range, positioning Dundee in the mid-tier of UK university costs rather than the premium end',
    ],
    admissionsTest:
        'Course-dependent — check individual programme pages, UCAT for Medicine',
    applicationDeadline:
        '29 January 2027 equal-consideration for most courses, via UCAS',
    url: 'https://www.dundee.ac.uk/international',
  ),

  // ── USA ─────────────────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'MIT',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'STEM excellence',
      'Research',
      'Competitions',
      'Innovation',
      'SAT required',
    ],
    aLevelReq:
        'A*A*A* effectively - MIT expects top performance across all subjects',
    ibReq:
        '43-45 points for competitive applicants - 7s in HL Maths and Sciences expected',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'SAT 1550+ (median 1570) or ACT 35-36 required - one of few elite US schools to require testing',
    keyFacts: [
      'MIT is famous for admitting students with extraordinary STEM projects. A published research paper, national competition win, or significant independent project can carry enormous weight',
      'SAT/ACT is required at MIT (reinstated from 2022). Submit scores if they are 1550+, otherwise focus your energy on strengthening your research portfolio',
      'MIT evaluates character and personal qualities as "Very Important". Genuine, sustained engagement beats a long list of activities every time',
      'National or international competition results (USAMO, IPhO, IOI, etc.) are among the strongest signals of STEM ability MIT looks for',
    ],
    admissionsTest: 'SAT or ACT required',
    applicationDeadline:
        'Early Action: 1 November 2026 / Regular Decision: 1 January 2027',
    url: 'https://mitadmissions.org/apply/',
  ),

  UniversityEntry(
    name: 'Harvard University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Holistic admissions',
      'Leadership',
      'Academic excellence',
      'Personal narrative',
      'Extracurriculars',
    ],
    aLevelReq:
        'A*A*A* effectively - Harvard expects top marks across all subjects',
    ibReq: '42-45 points for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'SAT/ACT required (reinstated for 2025-26 cycle onward). Competitive scores are typically 1500+.',
    keyFacts: [
      'Harvard acceptance rate is approximately 3.4%. The application must tell a coherent, compelling story about who you are and what you will contribute',
      'Holistic review means academic excellence is the floor, not the ceiling. Significant leadership, research, or creative achievement is what differentiates admitted students',
      'Essays carry enormous weight at Harvard. The personal statement and supplemental essays are often what win or lose applications with otherwise similar profiles',
      'International competition wins, published research, or founding a meaningful initiative are the types of achievements that generate genuine excitement from Harvard admissions readers',
    ],
    admissionsTest: 'SAT or ACT required',
    applicationDeadline:
        'Restrictive Early Action: 1 November 2026 / Regular Decision: 1 January 2027',
    url: 'https://college.harvard.edu/admissions/apply',
  ),

  UniversityEntry(
    name: 'Yale University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Holistic admissions',
      'Residential colleges',
      'Strong humanities',
      'Test required',
    ],
    aLevelReq:
        'A*A*A* effectively — Yale expects top marks across all subjects',
    ibReq: '40-42 points for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'SAT or ACT required as of May 2026 (the test-flexible AP/IB substitution policy ended). Competitive scores are typically 1500+.',
    keyFacts: [
      'Yale ended its test-flexible policy in May 2026 and now requires SAT or ACT scores outright, closing the AP/IB substitution workaround that ran from 2024-2026',
      'Yale is need-blind and meets full demonstrated financial need for admitted international students',
      "The residential college system is central to Yale's identity — admissions readers look for students who will contribute to a close-knit community, not just a classroom",
      "Strong humanities and interdisciplinary thinking are valued alongside STEM achievement, unlike MIT's STEM-only bias",
    ],
    admissionsTest:
        'SAT or ACT required (test-flexible AP/IB substitution ended May 2026)',
    applicationDeadline:
        'Single Choice Early Action: 1 November 2026 / Regular Decision: 2 January 2027',
    url: 'https://admissions.yale.edu/apply',
  ),

  UniversityEntry(
    name: 'Princeton University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Holistic admissions',
      'Undergraduate research focus',
      'Strong sciences',
      'Final test-optional cycle',
    ],
    aLevelReq:
        'A*A*A* effectively — Princeton expects top marks across all subjects',
    ibReq: '40-45 points for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        "Test-optional for the 2026-27 cycle only — Princeton will require SAT/ACT starting with the 2027-28 cycle. Competitive submitted scores are typically 1500+.",
    keyFacts: [
      "The 2026-27 cycle is Princeton's final test-optional year — testing becomes mandatory again from 2027-28 entry onward",
      'Princeton is need-blind and meets full demonstrated financial need for international students',
      'Every Princeton undergraduate completes a senior thesis, so admissions readers look for genuine intellectual independence and research capability, not just grades',
      "Princeton's acceptance rate sits among the lowest of the Ivies — a coherent, specific academic interest matters more than a broad activity list",
    ],
    admissionsTest:
        'Test-optional for 2026-27 cycle only; required from 2027-28 onward',
    applicationDeadline:
        'Single Choice Early Action: 1 November 2026 / Regular Decision: 1 January 2027',
    url: 'https://admission.princeton.edu/how-apply',
  ),

  UniversityEntry(
    name: 'Columbia University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Holistic admissions',
      'Core Curriculum',
      'New York City location',
      'Final test-optional cycle',
    ],
    aLevelReq:
        'A*A*A* effectively — Columbia expects top marks across all subjects',
    ibReq: '40-42 points for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Test-optional for the 2026-27 cycle — Columbia announced in June 2026 it will require testing from the 2027-28 cycle onward, ending its previously permanent test-optional policy.',
    keyFacts: [
      'Columbia was the first Ivy to make test-optional admissions permanent in 2023, then reversed that decision in June 2026 — 2026-27 is the last cycle without required testing',
      "Every student completes Columbia's Core Curriculum, a set of required humanities and science courses — admissions readers look for genuine intellectual curiosity across disciplines",
      'Columbia is need-aware for international applicants but still offers generous aid to admitted students',
      "The New York City location is a real part of Columbia's appeal — students who show interest in urban engagement or the city's resources stand out",
    ],
    admissionsTest:
        'Test-optional for 2026-27 cycle only; required from 2027-28 onward',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 1 January 2027',
    url: 'https://undergrad.admissions.columbia.edu/apply',
  ),

  UniversityEntry(
    name: 'Cornell University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Holistic admissions',
      'Broadest Ivy program range',
      'Land-grant mission',
      'Test required',
    ],
    aLevelReq: 'A*AA to A*A*A depending on college within Cornell',
    ibReq: '38-40 points — the most accessible IB range among the Ivies',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration, somewhat more accessible than other Ivies.',
    satNote:
        'SAT or ACT required for Fall 2026 entry onward. Competitive scores are typically 1480+.',
    keyFacts: [
      'Cornell is typically considered the most accessible Ivy for IB applicants, with a competitive range of 38-40 points versus 40-42+ at most other Ivies',
      "Cornell is unique among the Ivies for having multiple undergraduate colleges (Arts & Sciences, Engineering, Agriculture & Life Sciences, and others), each with its own admissions focus — apply to the specific college that matches your interest",
      'As a land-grant university, Cornell has a genuinely broader range of majors than other Ivies, including strong agriculture, hotel administration, and applied science programs',
      'Cornell reinstated required testing for Fall 2026 entry, following Dartmouth and Harvard',
    ],
    admissionsTest: 'SAT or ACT required (reinstated for Fall 2026 entry)',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 2 January 2027',
    url: 'https://admissions.cornell.edu/apply',
  ),

  UniversityEntry(
    name: 'Brown University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Open Curriculum',
      'No core requirements',
      'Holistic admissions',
      'Test required',
    ],
    aLevelReq: 'A*AA to A*A*A effectively',
    ibReq: '38-42 points for competitive applicants',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'SAT or ACT required, reinstated for Fall 2025 entry onward following a comprehensive internal data review. Competitive scores are typically 1500+.',
    keyFacts: [
      "Brown's Open Curriculum has no core requirements or distribution requirements at all — students design their own course of study, so admissions readers look for genuine self-directed intellectual interest",
      'Brown reinstated testing in March 2024 after a comprehensive data review found test scores were a strong predictor of academic success, and the policy applies equally to domestic and international applicants',
      'Because there are no required courses, Brown especially values applicants who can articulate a specific, coherent academic direction rather than a generic "well-rounded" profile',
      'Brown is need-blind and meets full demonstrated financial need for admitted international students',
    ],
    admissionsTest: 'SAT or ACT required (reinstated for Fall 2025 entry)',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 1 January 2027',
    url: 'https://admission.brown.edu/apply',
  ),

  UniversityEntry(
    name: 'Dartmouth College',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Small liberal arts feel',
      'Outdoor/active community',
      'Test required first mover',
      'Undergraduate focus',
    ],
    aLevelReq: 'A*AA to A*A*A effectively',
    ibReq:
        '38-42 points — a slightly more flexible range than Harvard, Yale, or Princeton',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'SAT or ACT required, reinstated for Fall 2025 entry — Dartmouth was the first Ivy to reverse its test-optional policy, in February 2024. Competitive scores are typically 1500+.',
    keyFacts: [
      'Dartmouth was the first Ivy League school to reinstate required testing (February 2024), paired with published research showing test scores predicted academic success better than GPA alone, particularly for first-generation and low-income applicants',
      'Dartmouth is the smallest Ivy by undergraduate enrollment and emphasizes a close-knit, undergraduate-focused community more than the other Ivies',
      "The outdoor and active lifestyle culture is a genuine part of Dartmouth's identity — involvement in sports, wilderness activities, or outdoor programs can meaningfully strengthen an application",
      'Dartmouth is need-blind and meets full demonstrated financial need for admitted international students',
    ],
    admissionsTest:
        'SAT or ACT required (first Ivy to reinstate, February 2024)',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 2 January 2027',
    url: 'https://admissions.dartmouth.edu/apply',
  ),

  UniversityEntry(
    name: 'University of Pennsylvania',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Business and pre-professional strength',
      'Holistic admissions',
      'Test required',
      'Wharton School',
    ],
    aLevelReq: 'A*AA to A*A*A effectively',
    ibReq:
        '38-42 points — a slightly more flexible range than Harvard, Yale, or Princeton',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'SAT or ACT required, reinstated in early 2025. Competitive scores are typically 1500+.',
    keyFacts: [
      "Penn is particularly strong in business (the Wharton School), pre-med, engineering, and applied science — students should show a clear connection to their intended school within Penn, not just Penn generally",
      "Applicants apply directly to one of Penn's four undergraduate schools (College of Arts & Sciences, Wharton, Engineering, or Nursing), each with distinct admissions expectations",
      'Penn is need-aware for international applicants but still commits to meeting full demonstrated need for those admitted',
      'Wharton is the most competitive undergraduate business program in the US — applicants should demonstrate genuine business or entrepreneurial engagement, not just strong grades',
    ],
    admissionsTest: 'SAT or ACT required (reinstated early 2025)',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 5 January 2027',
    url: 'https://admissions.upenn.edu/how-to-apply',
  ),

  UniversityEntry(
    name: 'Stanford University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Holistic admissions',
      'Innovation',
      'Entrepreneurship',
      'Intellectual curiosity',
      'Impact',
    ],
    aLevelReq: 'A*A*A effectively - Stanford expects maximum academic rigour',
    ibReq: '40-45 for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'SAT/ACT required (reinstated for Fall 2026 entry onward). Middle 50% SAT range for recent admits is approximately 1520-1570.',
    keyFacts: [
      'Stanford is located in Silicon Valley and has a particular affinity for students who build, create, and start things. Entrepreneurial initiative is genuinely valued',
      'Stanford reads essays extremely carefully. The prompts ask what matters to you and how you think, and generic answers are easy to spot',
      'Stanford meets 100% of demonstrated financial need with no separate merit scholarship application. Cost should not be a barrier',
      'Acceptance rate is approximately 3.68%. Stanford looks for students who will genuinely shape the world, not just perform academically',
    ],
    admissionsTest: 'SAT or ACT required',
    applicationDeadline:
        'Restrictive Early Action: 1 November 2026 / Regular Decision: 2 January 2027',
    url: 'https://admission.stanford.edu/apply/',
  ),

  UniversityEntry(
    name: 'New York University (NYU)',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'Global campuses',
      'Arts and Sciences',
      'Business',
      'Need-blind for some',
    ],
    aLevelReq: 'AAA to A*AA for competitive programmes',
    ibReq: '36-40 points for competitive programmes',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'SAT 1400+ competitive - NYU is test-optional',
    keyFacts: [
      'NYU has campuses in New York, Abu Dhabi, and Shanghai. NYUAD is need-blind and one of the most selective and generous in the world',
      'NYU Abu Dhabi specifically seeks students with exceptional academic records, significant achievements outside the classroom, and genuine global perspective',
      'For main NYU campus, the personal statement and activity list are the primary differentiators among academically strong applicants',
      'NYU Stern (Business) and Tisch (Arts) are among the most competitive programmes. They look for demonstrated passion and relevant achievement',
    ],
    admissionsTest: 'SAT/ACT optional',
    applicationDeadline:
        'Early Decision I: 1 November 2026 / Regular Decision: 1 January 2027',
    url: 'https://www.nyu.edu/admissions/undergraduate-admissions.html',
  ),

  UniversityEntry(
    name: 'Duke University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Holistic admissions',
      'Strong pre-med and business',
      'Test-optional',
      'Athletics culture',
    ],
    aLevelReq:
        'A*A*A* effectively — Duke expects top marks across all subjects',
    ibReq: '40-45 points for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Test-optional for the 2026-27 cycle — one of the few remaining elite universities offering this flexibility, as most peer institutions (Harvard, Yale, MIT, Stanford, Brown, Dartmouth, Cornell, Georgetown) have reinstated required testing.',
    keyFacts: [
      "Duke remains genuinely test-optional for 2026-27, unlike most of its peer institutions — Duke states that applicants who don't submit scores won't be disadvantaged in the review process",
      "Duke is particularly strong in pre-med, public policy, and business (through the Fuqua School), with a genuinely holistic review that weighs essays and extracurriculars heavily",
      "Duke's campus culture places real emphasis on athletics and school spirit — genuine, sustained extracurricular involvement (not just academics) meaningfully strengthens an application",
      'Duke is need-blind for domestic applicants and offers strong financial aid, though international applicants should verify current need-aware policies directly',
    ],
    admissionsTest: 'Test-optional for 2026-27 cycle',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 2 January 2027',
    url: 'https://admissions.duke.edu/apply/',
  ),

  UniversityEntry(
    name: 'University of Chicago',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Intellectual rigor',
      'Unique essay prompts',
      'Test-optional',
      'Core Curriculum',
    ],
    aLevelReq:
        'A*A*A* effectively — UChicago expects top marks across all subjects',
    ibReq: '40-45 points for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote: 'Test-optional for the 2026-27 cycle.',
    keyFacts: [
      'UChicago is famous for its unconventional, open-ended "Uncommon Essay" prompts — genuine intellectual creativity and willingness to think unusually matters more here than a polished, conventional essay',
      "The university's Core Curriculum requires all students to take a broad range of humanities, science, and social science courses, so admissions readers value genuine intellectual curiosity across disciplines, not narrow specialization",
      'UChicago has one of the most academically intense reputations among elite US universities — "where fun goes to die" is a genuinely self-aware campus joke, and admissions readers look for students who find that appealing, not intimidating',
      'The university remains test-optional for 2026-27, alongside Northwestern and Duke among elite peer institutions',
    ],
    admissionsTest: 'Test-optional for 2026-27 cycle',
    applicationDeadline:
        'Early Action: 1 November 2026 / Regular Decision: 2 January 2027',
    url: 'https://collegeadmissions.uchicago.edu/apply',
  ),

  UniversityEntry(
    name: 'Northwestern University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Strong journalism and theatre',
      'Test-optional',
      'Holistic admissions',
      'Quarter system',
    ],
    aLevelReq:
        'A*A*A* effectively — Northwestern expects top marks across all subjects',
    ibReq: '40-44 points for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Test-optional for the 2026-27 cycle — Northwestern maintains this policy for both domestic and international applicants.',
    keyFacts: [
      "Northwestern's Medill School of Journalism and its theatre program are among the strongest in the US — students applying to these specific programmes should show genuine, demonstrated experience in the field, not just general interest",
      'Northwestern operates on a quarter system rather than semesters, meaning academic pacing is faster — admissions readers value applicants who show they can handle an intense workload',
      'The university remains genuinely test-optional and has stated this applies equally to domestic and international first-year applicants',
      'Northwestern is holistic like Duke and UChicago, but with a slightly stronger emphasis on pre-professional programmes (journalism, theatre, engineering) alongside traditional liberal arts',
    ],
    admissionsTest: 'Test-optional for 2026-27 cycle',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 2 January 2027',
    url: 'https://admissions.northwestern.edu/apply/',
  ),

  UniversityEntry(
    name: 'Johns Hopkins University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Pre-med and research powerhouse',
      'Test required',
      'Undergraduate research',
      'STEM strength',
    ],
    aLevelReq:
        'A*A*A* effectively — Johns Hopkins expects top marks across all subjects',
    ibReq: '42-45 points for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'SAT or ACT required, reinstated for Fall 2026 entry onward. Competitive scores typically sit in the 1530-1560 range for SAT, or 34-35 for ACT.',
    keyFacts: [
      'Johns Hopkins reinstated required testing for Fall 2026 entry, joining MIT, Harvard, Yale, Stanford, and most other elite research universities in reversing test-optional policies',
      'JHU is a genuine research powerhouse, particularly in pre-med, public health, and biomedical engineering — applicants with real independent research experience or strong STEM competition results stand out significantly',
      'Johns Hopkins superscores the SAT, meaning it takes the best section scores across multiple test dates rather than requiring one single sitting to be strong',
      'The acceptance rate sits around 7%, among the most competitive in the US — strong grades and scores are the floor, not the differentiator',
    ],
    admissionsTest: 'SAT or ACT required (reinstated for Fall 2026 entry)',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 2 January 2027',
    url: 'https://apply.jhu.edu/apply/',
  ),

  UniversityEntry(
    name: 'Georgetown University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Strong international relations and government',
      'Test required',
      'Jesuit values',
      'DC location',
    ],
    aLevelReq:
        'A*A*A* effectively — Georgetown expects top marks across all subjects',
    ibReq: '40-42 points for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote: 'SAT or ACT required. Competitive scores are typically 1500+.',
    keyFacts: [
      "Georgetown's School of Foreign Service is one of the strongest international relations and government programmes in the world, and its Washington DC location gives students genuine access to government, policy, and international affairs internships",
      'Georgetown joined the Common Application for the first time for the 2026-27 cycle, after decades of using only its own separate application system',
      "The university's Jesuit values emphasize service and ethical reasoning — genuine community service or demonstrated commitment to public good can meaningfully strengthen an application beyond pure academic achievement",
      'Georgetown maintains required testing alongside most elite peer institutions, having never adopted a permanent test-optional policy',
    ],
    admissionsTest: 'SAT or ACT required',
    applicationDeadline:
        'Early Action: 1 November 2026 / Regular Decision: 10 January 2027',
    url: 'https://uadmissions.georgetown.edu/apply/',
  ),

  UniversityEntry(
    name: 'UC Berkeley',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Top public university',
      'Test scores not considered',
      'Strong STEM and business',
      'A-G coursework required',
    ],
    aLevelReq:
        'Two-year A-Level programme with a minimum of three academic exams — IGCSE/O-Levels alone are not sufficient for admission',
    ibReq:
        'Full IB Diploma expected — no minimum points threshold is officially published, but admitted students typically present strong results across all Higher Level subjects',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Berkeley does not consider SAT or ACT scores at all in admissions decisions, even if submitted — this is a genuinely stricter policy than "test-optional," where scores can still help. Students may submit AP, IB, or SAT Subject Test scores instead to strengthen an application.',
    keyFacts: [
      'Berkeley genuinely does not consider SAT/ACT scores under any circumstances — submitted scores are not factored into the admissions decision at all, unlike typical test-optional policies elsewhere',
      "The average unweighted GPA of admitted students sits around 3.9, with UC calculating GPA specifically from 10th and 11th grade A-G coursework, awarding extra weight for AP/IB/honors courses",
      "International applicants completing only IGCSE or O-Levels have not met Berkeley's minimum requirements — a full two-year A-Level programme, IB Diploma, or equivalent is required",
      'Berkeley is consistently ranked the top public university in the US, with genuine strength across STEM, business (Haas), and social sciences',
    ],
    admissionsTest:
        'SAT/ACT scores not considered; AP, IB, or SAT Subject Test scores may be submitted to strengthen an application',
    applicationDeadline:
        'Check UC application system for current-cycle deadlines, typically late November for the following fall intake',
    url:
        'https://admissions.berkeley.edu/requirements-for-international-students/',
  ),

  UniversityEntry(
    name: 'UCLA',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Most-applied-to US university',
      'Test-optional',
      'Strong film and business',
      'Extremely high volume',
    ],
    aLevelReq:
        'Strong A-Level results expected within the UC A-G coursework framework',
    ibReq:
        'Full IB Diploma expected — no official minimum GPA or points threshold, evaluated holistically',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'UCLA remains test-optional for the 2026 cycle — submitting a strong score can meaningfully help, since UCLA states test scores are used as helpful context, not as gatekeepers.',
    keyFacts: [
      'UCLA receives more freshman applications than any other university in the United States — over 170,000 for a recent cycle — making it genuinely one of the hardest schools to gain admission to purely by volume',
      'UCLA uses a fully holistic review with no official minimum GPA, though most admitted students present a 3.9+ unweighted GPA',
      'The Personal Insight Questions (4 essays, 350 words each, selected from 8 possible prompts) carry meaningfully more weight in recent cycles as the applicant pool has grown even larger',
      'UCLA is genuinely strong across a huge range of fields, with particular standout strength in film/theatre (through the School of Theater, Film and Television), business economics, and life sciences',
    ],
    admissionsTest: 'Test-optional for the 2026 cycle',
    applicationDeadline:
        'Check UC application system for current-cycle deadlines, typically late November for the following fall intake',
    url: 'https://admission.ucla.edu/apply',
  ),

  UniversityEntry(
    name: 'University of Michigan',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'Public Ivy',
      'Test required',
      'Strong engineering and business',
      'Large research university',
    ],
    aLevelReq:
        'Strong A-Level results expected — genuinely competitive applicants typically present near-top grades',
    ibReq:
        'Full IB Diploma expected, evaluated holistically alongside grades and test scores',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        "SAT or ACT required for the 2025-26 admissions cycle (Fall 2026 entry) onward, reversing Michigan's previous test-optional policy, with hardship exceptions available. Competitive scores are typically 1440+ SAT or 32+ ACT.",
    keyFacts: [
      "Michigan reinstated required SAT/ACT testing for Fall 2026 entry, joining Cornell, Dartmouth, Harvard, Yale, Brown, and Georgetown among schools that reversed test-optional policies — Berkeley and UCLA remain notable exceptions that stayed test-optional or test-blind",
      "Michigan's Early Action plan is non-binding and admits a significant portion of each incoming class — applying EA both signals genuine interest and can meaningfully boost admission chances",
      'Widely considered a "Public Ivy," Michigan is genuinely strong across engineering (Ross School), business, and a broad range of liberal arts and sciences, with a large and well-resourced research infrastructure',
      'With an acceptance rate around 18-20% from roughly 80,000+ applications, Michigan is competitive but noticeably more accessible than the true Ivies or Stanford/MIT-tier schools',
    ],
    admissionsTest:
        'SAT or ACT required (reinstated for Fall 2026 entry, hardship exceptions available)',
    applicationDeadline:
        'Early Action: 1 November 2026 (non-binding) / Regular Decision: 1 February 2027',
    url: 'https://admissions.umich.edu/apply',
  ),

  UniversityEntry(
    name: 'Vanderbilt University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test-optional through 2028',
      'Merit scholarships',
      'Strong arts and sciences',
      'Binding ED advantage',
    ],
    aLevelReq:
        'A*AA to AAA for competitive applicants (holistic, no fixed cutoff)',
    ibReq:
        '36-38+ points with strong HL grades for competitive applicants (holistic)',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Test-optional for fall 2026 and 2027 entry. Vanderbilt announced in July 2026 it will return to REQUIRED testing for the class entering fall 2029. Superscores both SAT and ACT, no preference between tests.',
    keyFacts: [
      'Middle-50% SAT of admitted students is 1510-1560, narrowed from a pre-pandemic 1470-1570 range, reflecting how competitive the applicant pool has become even without required testing',
      'Vanderbilt has already announced it will reinstate required testing for students entering fall 2029, so the current test-optional window has a known expiration',
      'Early Decision (ED I Nov 1, ED II Jan 1) carries a genuinely pronounced admission advantage over Regular Decision',
      'Strong test scores, even though optional for admission, also feed into merit-scholarship review including the Cornelius Vanderbilt and Ingram awards',
    ],
    admissionsTest:
        'None required (test-optional through fall 2028 entry; required from fall 2029)',
    applicationDeadline:
        'ED I: 1 November 2026 / ED II & Regular Decision: 1 January 2027',
    url: 'https://admissions.vanderbilt.edu/apply/testing-policies/',
  ),

  UniversityEntry(
    name: 'Rice University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test-optional but recommended',
      'Strong STEM/engineering',
      'Residential college system',
      'Extremely low acceptance rate',
    ],
    aLevelReq: 'A*AA to AAA for competitive applicants (holistic)',
    ibReq: '38+ points for competitive applicants (holistic)',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Test-optional for 2026-27, but Rice genuinely recommends submitting scores and is transparent that non-submitters may be at a slight disadvantage. Superscores both SAT and ACT.',
    keyFacts: [
      'Acceptance rate was 8.01% for the Class of 2029, one of the most selective universities in the US by raw numbers (2,948 admitted from 36,791 applicants)',
      'Middle-50% of admitted students scored 1510-1560 SAT or 34-35 ACT, genuinely elite-tier scores even under a test-optional policy',
      'STEM, Computer Science, and natural-sciences applicant pools skew noticeably higher in competitiveness than the university average',
      'Applicants submit a short two-minute "Glimpse" video introduction alongside the standard application, a genuinely distinctive requirement',
    ],
    admissionsTest: 'None required (recommended)',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 1 January 2027',
    url: 'https://admission.rice.edu/apply/first-year-domestic-applicants',
  ),

  UniversityEntry(
    name: 'University of Virginia',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test-optional',
      'Public Ivy',
      'Strong across disciplines',
      'Jefferson legacy',
    ],
    aLevelReq: 'AAA for competitive applicants (holistic)',
    ibReq: '36-38+ points for competitive applicants (holistic)',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Test-optional for fall 2026 and the 2026-27 cycle. No preference between SAT and ACT. Superscores the SAT but does NOT superscore the ACT. Some admissions advisers expect this policy may not persist much beyond 2026-27.',
    keyFacts: [
      'For recent submitters, middle-50% was roughly 1410-1520 SAT or 32-35 ACT',
      'Founded by Thomas Jefferson, UVA carries genuine "Public Ivy" status with strength across nearly every discipline, not just one or two standout departments',
      'Decision timeline is unusually staggered: Early Decision by Dec 15, Early Action by Feb 15, Regular Decision by Apr 1',
      'The test-optional policy is considered by some admissions advisers to be at genuine risk of reversal in coming cycles, similar to peer institutions',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        'Early Decision & Early Action: 1 November 2026 / Regular Decision: early January 2027',
    url: 'https://admission.virginia.edu/',
  ),

  UniversityEntry(
    name: 'University of North Carolina at Chapel Hill',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Conditional testing policy',
      'Public Ivy',
      'Research-intensive',
      'Strong merit scholarships',
    ],
    aLevelReq: 'AAA for competitive applicants (holistic)',
    ibReq: '36+ points for competitive applicants (holistic)',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Conditional policy, unique among peer institutions. Under UNC System Policy 700.1.1 (effective 2026-27), applicants with a weighted GPA of 2.8+ are NOT required to submit a test score; applicants below 2.8 must submit at least an ACT of 17 or SAT of 930.',
    keyFacts: [
      'This conditional GPA-based testing policy is genuinely unusual among elite US public universities and worth understanding precisely before applying',
      'Virtually every competitive applicant sits well above the 2.8 GPA threshold, making the policy effectively test-optional in practice for strong students',
      'Recent admitted-submitter score ranges sit roughly 1400-1520 SAT or 29-34 ACT',
      'UNC offers genuinely prestigious full-ride merit programs including the Morehead-Cain and Robertson Scholarships',
    ],
    admissionsTest:
        'None required for GPA 2.8+; SAT/ACT/CLT required below that threshold',
    applicationDeadline:
        'Early Action: 15 October 2026 / Regular Decision: 15 January 2027',
    url: 'https://admissions.unc.edu/',
  ),

  UniversityEntry(
    name: 'Carnegie Mellon University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      'Testing policy varies by college',
      'World-leading Computer Science',
      'Strong engineering and drama',
      'Federated college structure',
    ],
    aLevelReq: 'A*A*A to A*AA, especially for STEM programmes',
    ibReq:
        '38+ points with high HL Maths for Computer Science/Engineering applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Three-track policy for fall 2026 applicants, a recent change from full test-optional. School of Computer Science REQUIRES SAT or ACT. College of Fine Arts remains test-optional (portfolio/audition based). Most other colleges (Engineering, Business, Science, Humanities) are test-flexible, requiring some form of standardized submission (SAT/ACT/AP/IB/A-Levels). Superscores SAT but NOT ACT.',
    keyFacts: [
      'CMU applicants apply directly to one specific college, and testing requirements genuinely differ by which college you apply to — check carefully before assuming a blanket policy',
      'The School of Computer Science has an acceptance rate in the low single digits, among the most competitive CS programmes in the world',
      'Most admitted students score 1510-1560 on the SAT even in test-flexible colleges',
      'CMU is genuinely strong beyond just Computer Science, with a globally respected drama and fine arts programme alongside engineering and business',
    ],
    admissionsTest:
        'Required for School of Computer Science (SAT/ACT); test-flexible or optional elsewhere depending on college',
    applicationDeadline:
        'ED I: 1 November 2026 / ED II & Regular Decision: 3 January 2027',
    url: 'https://www.cmu.edu/admission/admission/standardized-testing',
  ),

  UniversityEntry(
    name: 'Purdue University',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Test required',
      'Elite engineering and CS',
      'Tuition frozen since 2012',
      'Non-binding Early Action',
    ],
    aLevelReq: 'AAB to AAA, STEM subjects for engineering/CS programmes',
    ibReq: '34+ points typical',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Test-required ("test expected") for 2026-27. Purdue expects SAT, ACT, or CLT, though exceptional cases without testing are still reviewed. In 2024, 76.3% of applicants submitted a score, and 92.9% of admitted students had done so. Superscores.',
    keyFacts: [
      'Purdue reinstated required testing after previously being test-optional, joining a growing list of engineering-focused public universities doing the same',
      'Overall acceptance rate sits around 43-50%, but Engineering and Computer Science are far more competitive than the university average suggests',
      'Tuition has been frozen since 2012 through at least 2026-27 — genuinely unusual value among strong US engineering schools (in-state roughly \$9,992, out-of-state roughly \$28,794)',
      'No Early Decision option exists; the Nov 1 Early Action deadline covers scholarship and honors college consideration and is non-binding',
    ],
    admissionsTest: 'SAT, ACT, or CLT expected',
    applicationDeadline:
        'Early Action: 1 November 2026 / Regular deadline: 15 January 2027',
    url: 'https://admissions.purdue.edu/become-student/first-year-criteria/',
  ),

  UniversityEntry(
    name: 'Emory University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test-optional',
      'Strong pre-med and business',
      'Two-campus entry',
      'Major new tuition-free program',
    ],
    aLevelReq: 'A*AA to AAA for competitive applicants (holistic)',
    ibReq: '36-38+ points for competitive applicants (holistic)',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Test-optional for the 2026-27 cycle, covering first-year and transfer applicants, both Emory College and Oxford College, all decision plans, and all merit scholarship programmes. Superscores both SAT and ACT.',
    keyFacts: [
      'Applicants who withhold scores are explicitly not disadvantaged in the review process, and Emory encourages self-reporting AP scores of 3+ or IB results instead',
      'Under the newly announced "Emory Advantage Plus" programme, undergraduates from families earning \$200,000 or less will pay \$0 tuition starting fall 2026 — a genuinely major financial aid commitment exceeding \$1 billion over four years',
      'Applicants apply to either Emory College, the smaller Oxford College campus, or both, with Oxford serving as a two-year foundational pathway before transitioning to the main Atlanta campus',
      'Emory is particularly strong in pre-med and business (Goizueta Business School)',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        'ED I: 1 November 2026 / ED II & Regular Decision: 1 January 2027',
    url:
        'https://apply.emory.edu/apply/first-year/tips/standardized-exam-policies.html',
  ),

  UniversityEntry(
    name: 'University of Illinois Urbana-Champaign',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Test-optional',
      'World-class Computer Science',
      'Major-specific admission',
      'Grainger and Gies colleges',
    ],
    aLevelReq: 'AAA, STEM subjects for engineering/CS programmes',
    ibReq: '34-38+ points typical',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration, significantly higher for Computer Science specifically.',
    satNote:
        'Test-optional for 2026 admission — scores are reviewed if submitted, with no penalty for withholding them. Submitter middle-50% roughly 1350-1510 SAT or 28-34 ACT.',
    keyFacts: [
      'Overall admit rate sits around 37-45%, but Computer Science and Aerospace Engineering are hyper-competitive with single-digit acceptance rates within an otherwise more accessible university',
      'Admission is directly to a specific major or college (Grainger Engineering, Gies Business, etc.), not to the university broadly — your intended major significantly affects your odds',
      'Early Action deadline is Nov 1 with supporting materials due by Nov 7',
      'UIUC is genuinely one of the strongest Computer Science programmes in the world, competitive with MIT and Stanford for that specific field',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        'Early Action: 1 November 2026 / Regular Decision: 5 January 2027',
    url: 'https://admissions.illinois.edu/',
  ),

  UniversityEntry(
    name: 'University of Washington',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test-blind',
      'Elite Computer Science',
      'Holistic review',
      'Large public research university',
    ],
    aLevelReq: 'AAB to AAA typical',
    ibReq: '32-36+ points typical',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Genuinely TEST-BLIND — UW does not consider SAT or ACT scores in admission decisions at all, even if submitted. This is stricter than "test-optional," where scores can still help.',
    keyFacts: [
      'UW does not look at test scores under any circumstances — review is based entirely on GPA, course rigor, essays, and holistic factors, so submitting a strong score provides zero admissions benefit here',
      'Overall acceptance rate is roughly 39-46%, but the Paul G. Allen School of Computer Science & Engineering is extremely competitive with a separate direct-to-major admissions process',
      'UW has a single fixed application deadline of Nov 15, simpler than the multi-round systems at many peer institutions',
      "Genuinely strong across Computer Science, medicine, and engineering, with deep industry ties to Seattle's tech sector",
    ],
    admissionsTest:
        'None (test-blind — scores not considered even if submitted)',
    applicationDeadline: '15 November 2026 (for autumn 2027 entry)',
    url: 'https://admit.washington.edu/',
  ),

  UniversityEntry(
    name: 'University of Wisconsin-Madison',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test-optional through 2027',
      'Big Ten research',
      'Strong business and engineering',
      'Early Action available',
    ],
    aLevelReq: 'AAB to AAA typical',
    ibReq: '32-36+ points typical',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Test-optional for students applying through the spring 2027 term, covering both fall 2026 and fall 2027 entry. Only the top composite score is considered — superscores are NOT used. Test scores are not considered at all for transfer admission.',
    keyFacts: [
      'Admitted-student GPA typically sits in the 3.7-4.0 range',
      'Unlike some test-optional policies, Wisconsin does not superscore — if you submit, only your single best composite sitting counts, not a combination of your best sections across multiple sittings',
      'Early Action is non-binding, giving applicants flexibility while still signaling genuine interest',
      'The test-optional choice made on the application is treated as final — applicants control whether submitted scores are actually used, even if scores were already sent to the university',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        'Early Action: 1 November 2026 / Regular Decision: 1 February 2027',
    url: 'https://admissions.wisc.edu/apply-as-a-freshman/',
  ),

  UniversityEntry(
    name: 'Georgia Institute of Technology',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      'Test required',
      'World-leading engineering',
      'Highly competitive CS',
      'Residency-aware planning matters',
    ],
    aLevelReq: 'A*A*A to A*AA, STEM subjects essential',
    ibReq:
        '38+ points with strong HL Maths and Science for competitive applicants',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Test-required as of the 2025-26 cycle, following the Georgia Board of Regents 2024 vote. Georgia Tech superscores, taking only the highest section scores across sittings, so retakes are genuinely worthwhile.',
    keyFacts: [
      'Overall acceptance rate is around 16%, but out-of-state and international applicants compete at admit rates closer to single digits, with an effective competitive band starting around 1500 SAT/33 ACT and rising higher for Computer Science',
      "The Math section carries particularly strong signal here, since Georgia Tech's curriculum begins where many high schools end",
      'International applicants should plan testing timelines carefully around Early Action deadlines, since scores must be finalized and self-reported well in advance',
      'Computer Science and the most subscribed engineering majors are meaningfully more competitive than the university-wide acceptance rate suggests',
    ],
    admissionsTest: 'SAT or ACT required',
    applicationDeadline:
        'Early Action: 1 November 2026 / Regular Decision: early January 2027',
    url: 'https://admission.gatech.edu/',
  ),

  UniversityEntry(
    name: 'University of Southern California',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test-optional',
      'Strong film and business',
      'Los Angeles location',
      'Genuinely holistic review',
    ],
    aLevelReq: 'A*AA to AAA for competitive applicants (holistic)',
    ibReq: '36-38+ points for competitive applicants (holistic)',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Test-optional for the 2026-27 cycle, applying to all applicants including international students.',
    keyFacts: [
      'USC is genuinely strong in film (School of Cinematic Arts), business (Marshall School), and engineering, with the Los Angeles location offering real industry access for creative and entertainment-focused students',
      'USC has become significantly more selective in recent years, no longer the "safety school" reputation it carried decades ago',
      "A strong, specific supplemental essay demonstrating genuine fit with USC's particular programs matters meaningfully in a genuinely holistic review process",
      'Merit scholarships (Trustee, Presidential) are highly competitive and require an additional application beyond standard admission',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        'Early Action: 1 November 2026 / Regular Decision: 15 January 2027',
    url: 'https://admission.usc.edu/apply/',
  ),

  UniversityEntry(
    name: 'Tufts University',
    country: 'United States',
    region: 'USA',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test-optional',
      'Strong international relations',
      'Genuine interdisciplinary focus',
      'Selective liberal arts + research',
    ],
    aLevelReq: 'A*AA to AAA for competitive applicants (holistic)',
    ibReq: '38+ points for competitive applicants (holistic)',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote:
        'Genuinely test-optional for all undergraduate applicants, both first-year and transfer.',
    keyFacts: [
      'Tufts is particularly renowned for international relations through the Fletcher School connection, alongside strong engineering and pre-med programmes',
      'The university explicitly frames test-optional as a genuine choice for applicants to decide whether scores accurately reflect their ability, not a default expectation to submit anyway',
      'Tufts blends a liberal arts college feel with genuine research-university resources, appealing to students who want both intimacy and depth',
      'Supplemental essays at Tufts are known for being distinctive and thoughtfully designed, rewarding genuine reflection over generic responses',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        'Early Decision I: 1 November 2026 / Early Decision II & Regular Decision: 1 January 2027',
    url: 'https://admissions.tufts.edu/apply/',
  ),

  UniversityEntry(
    name: 'Wake Forest University',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test-optional since 2008',
      'Small, personal liberal arts feel',
      'Strong pre-med and business',
      'Genuine faculty accessibility',
    ],
    aLevelReq: 'A*AA to AAA for competitive applicants (holistic)',
    ibReq: '34-38 points for competitive applicants (holistic)',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Test-optional since 2008 — one of the earliest and most established test-optional policies among competitive US universities, well predating the pandemic-era shift most peer institutions made.',
    keyFacts: [
      "Wake Forest's test-optional policy is genuinely one of the longest-standing in competitive US admissions, having started in 2008, over a decade before most peer institutions adopted similar policies",
      'The university deliberately maintains a smaller student body than most peer research universities, prioritizing a genuinely personal, close-knit academic community with real faculty accessibility',
      'Particularly strong in pre-med and business (the School of Business), with the "Wake Forest Fellows" and "Pro Humanitate" service ethos genuinely shaping campus culture',
      "Wake Forest's Winston-Salem, North Carolina location offers a lower cost of living than many peer institutions in bigger cities, while still providing genuine access to a mid-sized city environment",
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        'Early Decision I: 1 November 2026 / Early Decision II & Regular Decision: 1 January 2027',
    url: 'https://admissions.wfu.edu/apply/',
  ),

  UniversityEntry(
    name: 'Ohio State University',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Test required',
      'Large flagship public research university',
      'Strong across most subjects',
      'Major Big Ten athletics culture',
    ],
    aLevelReq: 'AAB to AAA typical',
    ibReq: '30-34+ points typical',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'SAT or ACT required, reinstated for this admissions cycle after a period of test-optional policy during and after the pandemic.',
    keyFacts: [
      'Ohio State reinstated required testing for the current admissions cycle, part of a broader wave of large public research universities moving away from pandemic-era test-optional policies',
      'As one of the largest universities in the United States by enrollment, Ohio State offers a genuinely enormous range of majors and programmes across nearly every academic field',
      'The university carries a major Big Ten athletics culture that genuinely shapes campus life and school spirit, a real consideration for students weighing "big public university energy" versus smaller, quieter campuses',
      "Ohio State's Columbus location offers a large, genuinely affordable city with strong post-graduation employment connections across Ohio's business and healthcare sectors",
    ],
    admissionsTest: 'SAT or ACT required',
    applicationDeadline:
        'Early Action: 1 November 2026 / Regular Decision: early February 2027',
    url: 'https://undergrad.osu.edu/apply',
  ),

  UniversityEntry(
    name: 'University of Texas at Austin',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Test required',
      'Flagship Texas public university',
      'Strong engineering, business, and computer science',
      'Automatic admission for top-ranked Texas students',
    ],
    aLevelReq:
        'AAB to AAA typical, higher for Computer Science and Engineering',
    ibReq:
        '32-38+ points typical, with Computer Science and Engineering sitting at the higher end',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'SAT or ACT required, reinstated beginning with Fall 2025 applications after a period of test-optional policy.',
    keyFacts: [
      'UT Austin reinstated required testing beginning with Fall 2025 applications, joining the broader wave of large public flagships moving away from test-optional policies',
      "Texas high school students in the top 6% of their graduating class receive automatic admission under Texas's Top Ten Percent-style law — a genuinely important pathway for in-state students, though not applicable to international applicants",
      'Computer Science and Engineering (McCombs Business, Cockrell Engineering) are meaningfully more competitive than the university-wide average, with genuinely elite-tier reputations nationally in those specific fields',
      'UT Austin\'s location in Texas\'s state capital offers strong connections to the tech industry (often called "Silicon Hills"), particularly relevant for CS and engineering-focused students',
    ],
    admissionsTest: 'SAT or ACT required',
    applicationDeadline:
        'Priority/Early Action: 1 November 2026 / Regular Decision: 4 December 2026',
    url: 'https://admissions.utexas.edu/apply/',
  ),

  UniversityEntry(
    name: 'University of Miami',
    country: 'United States',
    region: 'USA',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'Test required (reinstated)',
      'Strong marine science and business',
      'Miami location',
      'Diverse international community',
    ],
    aLevelReq: 'A*AA to AAA for competitive applicants (holistic)',
    ibReq: '32-38+ points for competitive applicants (holistic)',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'SAT or ACT required, reinstated beginning with Fall 2026 applicants after being test-optional since 2020. UM joins Brown, Dartmouth, Johns Hopkins, MIT, and UT Austin among AAU institutions that recently reinstated testing. No preference between tests; no ACT science section required.',
    keyFacts: [
      'University of Miami reversed its test-optional policy specifically for Fall 2026 entry, a genuinely recent and significant change worth knowing if researching this university',
      'Recommended competitive SAT score sits around 1420, with the admitted middle-50% range roughly 1300-1460',
      'Genuinely strong in Marine Science (leveraging its coastal Florida location) and Business (Miami Herbert Business School), with acceptance rate around 28%',
      "Miami's genuinely diverse, international, Latin America-connected community gives the university a distinctive cultural identity compared to other similarly-ranked US universities",
    ],
    admissionsTest: 'SAT or ACT required (with hardship exceptions)',
    applicationDeadline:
        'Early Decision/Early Action: 1 November 2026 / Regular Decision: 1 January 2027',
    url: 'https://admissions.miami.edu/undergraduate/',
  ),

  UniversityEntry(
    name: 'Indiana University Bloomington',
    country: 'United States',
    region: 'USA',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'Test-optional',
      'Strong business (Kelley)',
      'Large Big Ten campus',
      'Genuinely accessible selectivity',
    ],
    aLevelReq: 'AAB to AAA typical',
    ibReq: '28-34 points typical',
    qceNote:
        'ATAR typically in the mid-80s to low-90s for competitive consideration.',
    satNote:
        'Test-optional — applicants can choose whether or not to submit SAT/ACT scores for admission review.',
    keyFacts: [
      "Indiana University's Kelley School of Business is genuinely well-regarded nationally, particularly for undergraduate business education, punching above the university's overall selectivity level",
      'IU Bloomington offers a genuinely large, classic Big Ten campus experience, with strong school spirit and a broad range of majors across nearly every field',
      'The university is meaningfully more accessible than many peer institutions on this list, making it a genuinely realistic target for strong students who want a large research university without extreme selectivity',
      "Bloomington's relatively affordable cost of living compared to coastal US cities is a real practical consideration for international students budgeting carefully",
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        "Check Indiana University's official admissions page for current-cycle deadlines",
    url: 'https://admissions.indiana.edu/',
  ),

  UniversityEntry(
    name: 'Arizona State University',
    country: 'United States',
    region: 'USA',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'Test-optional',
      'Largest US university by enrollment',
      'Strong innovation ranking',
      'Genuinely accessible entry',
    ],
    aLevelReq: 'AAB to AAA typical',
    ibReq: '24-32 points typical',
    qceNote:
        'ATAR typically in the mid-80s to low-90s for competitive consideration.',
    satNote:
        'Test-optional — scores not required for admission or for institutional merit scholarships, a genuinely rare combination since some test-optional schools still weight scores heavily for merit aid.',
    keyFacts: [
      'ASU is genuinely one of the largest universities in the United States by enrollment, with an unusually broad range of majors, research centers, and specializations across its Tempe, Phoenix, and other Arizona campuses',
      'ASU has been ranked #1 in the US for innovation by US News & World Report for multiple consecutive years, reflecting genuine investment in entrepreneurship and applied research programmes',
      'Unlike many test-optional universities, ASU explicitly does not require scores for merit scholarships either — a genuinely more accessible policy for students who prefer not to test at all',
      'ASU offers meaningfully more accessible entry than most other universities on this list, making it a realistic option for a broader range of academic profiles while still offering genuine research depth',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        "Check Arizona State University's official admissions page for current-cycle deadlines",
    url: 'https://admission.asu.edu/',
  ),

  // ── Canada ─────────────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'University of Toronto',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Grades-focused',
      'Research university',
      'STEM strong',
      'Supplementary application',
    ],
    aLevelReq:
        'ABB to A*AA for competitive programmes - Engineering and CS require higher',
    ibReq: '36-40 points - Engineering and CS typically require 38+',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required - grades are the primary criterion',
    keyFacts: [
      'UofT is heavily grades-focused. High school average is the primary admission criterion, typically 93%+ for Engineering and Computer Science',
      'Many competitive programmes (Rotman Commerce, Engineering, Architecture) require a supplementary application with essays and activity lists',
      'UofT is one of the top research universities in North America and carries strong global recognition, particularly for STEM and Social Sciences',
      'No SAT or ACT required. International students are evaluated on their own curriculum\'s grade scale',
    ],
    admissionsTest: 'Supplementary application required for some programmes',
    applicationDeadline: '1 February 2027 (most programmes)',
    url: 'https://future.utoronto.ca/apply/',
  ),

  UniversityEntry(
    name: 'McGill University',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Historic institution',
      'Montreal location',
      'Strong across most subjects',
      'International student community',
    ],
    aLevelReq: 'ABB to A*AA depending on programme',
    ibReq:
        '5s or better on each Higher and Standard Level subject is the general minimum for most programmes — more competitive programmes require higher',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      'McGill, established in 1821, is one of the oldest universities in North America, with a genuinely international student body — over 39,000 students from 150 countries',
      'For programmes requiring Mathematics, McGill accepts IB Math Analysis & Approaches (HL or SL) or Math Applications & Interpretation HL only — SL Math AI does not satisfy the requirement for math-dependent programmes',
      'The Montreal location offers a genuinely bilingual, multicultural environment, and McGill values applicants who show interest in engaging with that diversity, not just academic achievement',
      'Admission is based on transcript and predicted IB results, with the January 15 deadline for international IB applicants outside Canada and the US',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        '15 January 2027 for IB Diploma applicants outside Canada and the US',
    url: 'https://www.mcgill.ca/undergraduate-admissions/apply',
  ),

  UniversityEntry(
    name: 'University of British Columbia',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Top-20 global public university',
      'Two campuses',
      'Strong sciences and research',
      'IB-friendly',
    ],
    aLevelReq: 'ABB to A*AA depending on programme',
    ibReq:
        'Competitive applicants typically present strong IB results across the diploma — specific programme pages list exact thresholds',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote: 'Not required',
    keyFacts: [
      'UBC is consistently ranked among the top 20 public universities in the world, with over 375,000 alumni across 160 countries',
      'UBC operates two main campuses — Vancouver and Okanagan — with the same academic standing, so applicants should research which campus fits their preferred environment',
      "For programmes with a math requirement, UBC accepts IB Math Analysis & Approaches (SL or HL) or Math Applications & Interpretation HL only, mirroring McGill's policy",
      'Admission decisions are initially based on interim high school grades, then confirmed once final IB results are released — early strong performance genuinely matters for early offers',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        "Check UBC's official portal for current-cycle deadlines, typically late January for most international applicants",
    url: 'https://you.ubc.ca/applying-ubc/',
  ),

  UniversityEntry(
    name: 'University of Waterloo',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'World-leading co-op programme',
      'Strong engineering and CS',
      'Math faculty largest in the world',
      'Holistic for engineering',
    ],
    aLevelReq:
        'A*AA to A*A*A for competitive Engineering/Computer Science programmes',
    ibReq:
        '36-40+ points competitive for Engineering and Computer Science, with 6s and 7s recommended in HL Math and Science subjects. IB diploma with six total courses (at least three HL) required.',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration, higher for Computer Science and Software Engineering specifically.',
    satNote: 'Not required',
    keyFacts: [
      "Waterloo runs the world's largest co-op programme, giving students up to two years of paid work experience across more than 8,000 employer partners before graduation",
      "Computer Science and Software Engineering are exceptionally competitive — Computer Science's admission average sits around 94%, with accepted students often reporting 98%+",
      'Engineering and Math faculty applicants must complete a supplementary Admission Information Form (AIF) covering extracurriculars, work experience, and goals — Engineering applicants also complete a short video interview',
      'Waterloo strongly encourages Math applicants to write the Euclid Mathematics Contest or Canadian Senior Mathematics Contest, which can influence both scholarship and admission decisions for Math faculty programmes',
    ],
    admissionsTest:
        'Admission Information Form (AIF) required for Engineering, Math, and several other programmes; video interview required for Engineering',
    applicationDeadline:
        'Mid-February for document submission to remain in consideration for early offers',
    url: 'https://uwaterloo.ca/future-students/admissions',
  ),

  UniversityEntry(
    name: 'McMaster University',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'World-famous Health Sciences programme',
      'Problem-based learning pioneer',
      'Research-intensive',
      'Supplementary application system',
    ],
    aLevelReq:
        'Three full A2/A-Level subjects plus two GCSE/IGCSE/O-Level subjects, with programme-specific grades and Maths/Science prerequisites at A2',
    ibReq:
        'Full IB Diploma required (predicted results accepted for current students), with TOK and Extended Essay bonus points added; competitive threshold generally around 33+, varying 29-37 by programme',
    qceNote:
        "Assessed via McMaster's own international-equivalency calculation.",
    satNote:
        'Optional for US-curriculum applicants, and only genuinely helps if the score is strong.',
    keyFacts: [
      'IMPORTANT: the flagship Honours Health Sciences (BHSc) programme does NOT use CASPer as commonly assumed — it requires a mandatory written Supplementary Application weighted heavily (around 50% of the admission decision) alongside a top-six Grade-12 average typically around 90%+ (median admitted closer to 95%)',
      'CASPer is used specifically by the Nursing programme, while iBioMed and Engineering use Kira Talent instead — three genuinely different assessment tools across different McMaster programmes',
      'BHSc is one of the most competitive undergraduate programmes in Canada, enrolling roughly 240 students per year from a very large applicant pool',
      'McMaster pioneered problem-based learning, an educational model now widely adopted by medical and health sciences programmes worldwide',
    ],
    admissionsTest:
        'Supplementary Application required for BHSc; CASPer for Nursing; Kira Talent for iBioMed/Engineering; none universal',
    applicationDeadline:
        'OUAC application: 15 January 2027 (Fall 2027 entry); BHSc Supplementary Application window typically opens early-to-mid February for a strict ~3-day submission period with no extensions',
    url: 'https://future.mcmaster.ca/apply/curriculum-requirements/',
  ),

  UniversityEntry(
    name: "Queen's University",
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Historic Ontario university',
      'Strong business and engineering',
      'Small-town campus feel',
      'Competitive commerce programme',
    ],
    aLevelReq:
        'AAB to A*AA depending on programme, with Commerce and Engineering sitting at the higher end',
    ibReq:
        "32-38 points depending on programme, with the Smith School of Business (Commerce) among the most competitive, generally expecting 38+",
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        "Not required — Queen's evaluates via secondary school qualification results directly.",
    keyFacts: [
      "Queen's Smith School of Business runs one of Canada's most prestigious and competitive undergraduate Commerce programmes, with acceptance meaningfully harder than the university's overall average",
      "The university is known for a genuinely close-knit, small-town campus culture in Kingston, Ontario, distinct from the large-city feel of Toronto or UBC",
      "Queen's Engineering is well-regarded, with strong industry co-op and internship connections across Canada",
      "Queen's has a particularly strong school spirit and alumni network, often cited as a distinguishing factor by current students compared to larger, more anonymous Canadian universities",
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        "Check Queen's official international admissions page for current-cycle deadlines, typically early in the calendar year for the following autumn intake",
    url: 'https://www.queensu.ca/admission/how-apply/international-applicants',
  ),

  UniversityEntry(
    name: 'Western University',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Top-10 Canadian university',
      'Strong business (Ivey)',
      'London, Ontario location',
      'Genuine IB support infrastructure',
    ],
    aLevelReq:
        'Strong A-Level results expected, assessed alongside secondary school qualification',
    ibReq:
        'Full IB Diploma required with a minimum total grade of 27 (including EE and TOK bonus points), passes in at least six subjects (three at Higher Level), and no mark below 4 in any course. Best-chance admission typically needs predicted results in the low-to-mid 30s.',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Not required — Western evaluates via secondary school qualification results directly.',
    keyFacts: [
      "Western is consistently ranked among Canada's top 10 universities, with the Ivey Business School in particular carrying genuine national and international prestige",
      'Western publishes an unusually detailed, transparent IB admissions framework — a minimum total of 27 points is the hard floor, but genuinely competitive applicants should target the low-to-mid 30s',
      'Engineering applicants specifically need IB Math Applications HL or Math Analysis (SL or HL) as a prerequisite subject',
      "Located in London, Ontario, Western offers a genuinely strong campus-town feel distinct from Toronto or Vancouver's big-city university experience",
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        "Check Western's official international admissions page for current-cycle deadlines",
    url:
        'https://welcome.uwo.ca/next-steps/requirements/international-high-school/index.html',
  ),

  UniversityEntry(
    name: 'University of Calgary',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Premier Alberta research university',
      'Genuine full-year IB credit',
      'Strong energy and engineering focus',
      'Entrepreneurial city culture',
    ],
    aLevelReq:
        'Strong A-Level results expected, assessed alongside secondary school qualification',
    ibReq:
        'IB Certificate or Diploma accepted; individual course scores are converted to a percentage (7=100%, 6=91%, 5=83%, 4=75%, 3=68%) and combined with equivalent courses to calculate an overall admission average',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Not required — University of Calgary evaluates via secondary school qualification results directly.',
    keyFacts: [
      'University of Calgary offers a genuinely valuable full year of transfer credit (30 units) for a completed IB Diploma, provided a minimum grade of 5 is achieved in Higher Level courses — a meaningfully strong credit policy compared to many peer institutions',
      "Calgary's transparent IB-to-percentage conversion table (7=100%, 6=91%, 5=83%, and so on) gives applicants unusual clarity about exactly where they stand",
      "The university carries a genuine reputation for energy-sector and engineering-focused research, reflecting Calgary's role as Canada's energy industry hub",
      'Calgary is frequently described as Canada\'s most entrepreneurial city, and the university leans into that identity with a genuinely innovation-focused campus culture',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        "Check University of Calgary's official international admissions page for current-cycle deadlines",
    url: 'https://www.ucalgary.ca/future-students/undergraduate/admissions',
  ),

  UniversityEntry(
    name: 'Simon Fraser University',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Genuine full-year IB credit',
      'Strong business and computing science',
      'Vancouver-area location',
      'Cooperative education focus',
    ],
    aLevelReq:
        'Strong A-Level results expected, assessed alongside secondary school qualification',
    ibReq:
        'Full IB Diploma required, with subject-specific Mathematics requirements varying by faculty/programme',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Not required — SFU evaluates via secondary school qualification results directly.',
    keyFacts: [
      'SFU offers a genuine full year of transfer credit (30 units) for a completed IB Diploma, a meaningfully strong credit policy that can shorten time-to-degree for well-performing students',
      'Strong applicants with a predicted IB score of 31+ points (excluding bonus points) are eligible to compete for the Undergraduate Scholars Entrance Scholarship, a genuinely competitive merit award',
      'SFU is particularly known for its cooperative education (co-op) programmes, embedding real, paid work experience directly into degree structures across most faculties',
      "Located near Vancouver across three campuses (Burnaby, Surrey, Vancouver), SFU offers genuine access to British Columbia's tech and business sectors without the higher cost of a fully downtown-Vancouver campus",
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        "Check Simon Fraser University's official international admissions page for current-cycle deadlines",
    url:
        'https://www.sfu.ca/students/admission/admission-requirements/international-students.html',
  ),

  UniversityEntry(
    name: 'York University',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Strong business (Schulich)',
      'Toronto location',
      'Large, diverse international community',
      'Supplementary application for top programmes',
    ],
    aLevelReq:
        'Strong A-Level results expected, assessed alongside secondary school qualification',
    ibReq:
        'Full IB Diploma required with passes in six courses (three SL, three HL, or two SL and four HL); a minimum diploma score of 30+ is recommended, with scores of 28 still considered',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'SAT score of 1170+ or ACT score of 24+ required for applicants NOT studying a recognized accredited US curriculum; scores are considered in combination with high school grades rather than as a standalone threshold.',
    keyFacts: [
      "York's Schulich School of Business is genuinely one of Canada's most respected business schools, with its most competitive programmes (like the iBBA) requiring a separate supplementary application including a leadership profile, video interview, and timed writing exercise",
      "York is located in Toronto, Canada's largest and most internationally connected city, offering genuine access to business, finance, and cultural opportunities",
      'The overall acceptance rate is estimated around 57%, though this varies significantly by programme — Nursing, Schulich Business, and Computer Science are meaningfully more competitive than the university average',
      'York offers genuine transfer credit for AP exam scores of 4 or 5, up to a maximum of 30 credits depending on the specific programme',
    ],
    admissionsTest:
        'Supplementary application required for select competitive programmes (e.g. Schulich iBBA, Theatre Production & Design)',
    applicationDeadline:
        "Check York University's official international admissions page for current-cycle deadlines",
    url:
        'https://futurestudents.yorku.ca/your-application/how-apply/international-student',
  ),

  UniversityEntry(
    name: 'Dalhousie University',
    country: 'Canada',
    region: 'Canada',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Atlantic Canada's leading research university",
      'Genuinely accessible IB threshold',
      'Strong law and marine science',
      'Real-time application tracking',
    ],
    aLevelReq:
        'Strong A-Level results expected, assessed alongside secondary school qualification',
    ibReq:
        'Minimum 26 points (including bonus points) for general admission — a genuinely more accessible baseline than many peer Canadian universities',
    qceNote:
        'ATAR typically in the low-to-mid 90s for competitive consideration.',
    satNote:
        'Not required — Dalhousie evaluates via secondary school qualification results directly.',
    keyFacts: [
      "Dalhousie is Atlantic Canada's leading research university, based in Halifax, Nova Scotia, and is genuinely well-regarded for Law, Medicine, and Marine/Ocean Sciences given its coastal location",
      'The 26-point IB minimum is notably more accessible than the 30+ typically expected at competitive Ontario universities like Western or York, making Dalhousie a genuinely realistic option for a broader range of strong IB students',
      'Dalhousie provides real-time application status updates through its online portal, and typically completes assessment within 2-3 weeks of a complete application — a genuinely fast and transparent process compared to some peer institutions',
      'Applications for a given intake open October 15 the prior year, giving applicants a clear, predictable timeline to plan around',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        "Applications open 15 October 2026 for September 2027 admission; check Dalhousie's official page for the specific final deadline",
    url:
        'https://www.dal.ca/admissions/how-to-apply/undergraduate-admissions.html',
  ),

  // ── UAE ──────────────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'NYU Abu Dhabi',
    country: 'UAE',
    region: 'UAE',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Need-blind',
      'Global',
      'Research',
      'Leadership',
      'Fully funded possible',
    ],
    aLevelReq: 'A*AA effectively - holistic but academically very selective',
    ibReq: '38-42 points for competitive applicants',
    qceNote:
        'ATAR in the 80s-90s range is typically competitive, though UAE-based applicants are usually assessed via their local curriculum rather than ATAR directly.',
    satNote:
        'SAT optional - strong scores (1450+) helpful for international applicants',
    keyFacts: [
      'NYUAD is need-blind for many applicants and meets 100% of demonstrated financial need - one of the most generous scholarships in the world',
      'NYUAD looks for students who have demonstrated exceptional achievement AND genuine global perspective. Studying in 3 countries is a program feature',
      'Competition wins, research publications, and leadership initiatives carry significant weight. The admitted student profile is extremely high-achieving',
      'The acceptance rate is under 5% - similar competitiveness to Ivy League schools despite being in Abu Dhabi',
    ],
    admissionsTest: 'SAT/ACT optional',
    applicationDeadline:
        'Early Decision: 1 November 2026 / Regular Decision: 1 January 2027',
    url: 'https://admissions.nyuad.nyu.edu/apply/',
  ),

  UniversityEntry(
    name: 'Khalifa University',
    country: 'UAE',
    region: 'UAE',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'STEM focused',
      'UAE resident advantage',
      'Scholarships available',
      'Research university',
    ],
    aLevelReq: 'ABB or higher in relevant STEM subjects',
    ibReq: '34-38 points with strong HL scores in Maths and Science',
    qceNote:
        'ATAR in the 80s-90s range is typically competitive, though UAE-based applicants are usually assessed via their local curriculum rather than ATAR directly.',
    satNote: 'SAT 1300+ strengthens application - not required',
    keyFacts: [
      'Khalifa University is one of the leading STEM research universities in the Arab world with strong industry connections in Abu Dhabi',
      'The Presidential Scholarship covers full tuition, housing, a monthly stipend, medical insurance, and flights - one of the most comprehensive in the region',
      'Scholarship eligibility is assessed automatically at the time of admission based on academic merit - no separate application needed',
      'High school average of 90%+ in STEM subjects is the competitive floor for scholarship consideration',
    ],
    admissionsTest: 'None required',
    applicationDeadline:
        'Fall 2026 applications closed on 2 March 2026. Fall 2027 dates have not been published yet, so check ku.ac.ae/undergraduate-admissions.',
    url: 'https://www.ku.ac.ae/admissions',
  ),

  UniversityEntry(
    name: 'American University of Sharjah',
    country: 'UAE',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'American-style education',
      'Merit scholarships',
      'All disciplines',
      'UAE based',
    ],
    aLevelReq: 'ABB for most programmes - Engineering requires higher',
    ibReq: '30-35 points for most programmes',
    qceNote:
        'ATAR in the 80s-90s range is typically competitive, though UAE-based applicants are usually assessed via their local curriculum rather than ATAR directly.',
    satNote: 'SAT accepted - 1100+ for most programmes, 1200+ for Engineering',
    keyFacts: [
      'AUS offers one of the strongest merit scholarship programmes in the UAE. The Chancellor\'s Scholars Award covers up to 100% of tuition for students with 95%+ average',
      'AUS uses an American-style general education model. Students take courses across disciplines before specialising',
      'Engineering and Architecture at AUS are among the most respected programmes in the region with strong industry placement rates',
      'International students are actively welcomed and represent a significant portion of the student body',
    ],
    admissionsTest: 'None required beyond academic qualifications',
    applicationDeadline:
        'Rolling admissions - apply early for best scholarship consideration',
    url: 'https://www.aus.edu/admissions',
  ),

  UniversityEntry(
    name: 'MBZUAI',
    country: 'UAE',
    region: 'UAE',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      'AI only',
      'Graduate level',
      'Research focused',
      'Fully funded',
      'Abu Dhabi',
    ],
    aLevelReq:
        'Graduate school - requires undergraduate degree in CS or related STEM field',
    ibReq: 'Graduate school - undergraduate degree required',
    qceNote: 'Graduate school - not applicable for high school students',
    satNote: 'Graduate school - not applicable',
    keyFacts: [
      'MBZUAI is a graduate-only university focused exclusively on AI, Machine Learning, Computer Vision, and NLP',
      'High school students should note this is NOT an undergraduate institution. Plan to apply after completing a strong STEM undergraduate degree',
      'Fully funded with stipend for accepted students - one of the most well-resourced AI research institutions in the world',
      'Research publications and competition results in AI/ML/Computing are the primary differentiators for admission',
    ],
    admissionsTest: 'Graduate admissions - GRE/GMAT may be required',
    applicationDeadline: 'Check official website for current cycle',
    url: 'https://mbzuai.ac.ae/admissions/',
  ),

  UniversityEntry(
    name: 'Alfaisal University',
    country: 'Saudi Arabia',
    region: 'Middle East',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'English-taught private university',
      'Strong medicine and business',
      'Genuinely international student body',
      'Multiple qualification pathways accepted',
    ],
    aLevelReq:
        'Accepted as one of several qualification pathways, assessed alongside high school transcript',
    ibReq:
        'Accepted as one of several qualification pathways; note Alfaisal does not award course credit for IB or AP results, unlike many Western universities',
    qceNote:
        'ATAR context is not directly applicable — Alfaisal assesses applicants via high school transcript plus standardized test scores (SAT, ACT, IB, IGCSE, or Saudi Qudurat/Tahsili) rather than an ATAR-style ranking.',
    satNote:
        'SAT accepted as one of several standardized test options alongside ACT, IB results, IGCSE, or the Saudi national Qudurat/Tahsili exams — genuinely flexible about which qualification pathway an applicant uses.',
    keyFacts: [
      'Alfaisal is a private, English-taught university in Riyadh founded by the King Faisal Foundation, with a genuinely international student body — 33% of students come from over 40 countries outside Saudi Arabia',
      'Particularly strong in Medicine, Business, Engineering, and Pharmacy, with six colleges spanning both undergraduate and graduate levels',
      'Non-Saudi students require a valid Iqama (residency permit) and health insurance as part of the enrollment process, a genuinely important logistical step to plan for before applying',
      "Unlike many Western universities, Alfaisal does not award advanced-standing course credit for IB or AP results — strong scores help admission, but won't shorten the degree",
    ],
    admissionsTest:
        'None universally required — accepts SAT, ACT, IB, IGCSE, or Saudi Qudurat/Tahsili scores as qualifying standardized tests',
    applicationDeadline:
        "Check Alfaisal's official admissions portal for current-cycle deadlines, as the university admits for specific semester intakes",
    url: 'https://admissions.alfaisal.edu/en/criteria',
  ),

  UniversityEntry(
    name: 'American University of Kuwait',
    country: 'Kuwait',
    region: 'Middle East',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'American liberal arts model',
      'Dartmouth College affiliation',
      'English-taught',
      'Strong business program',
    ],
    aLevelReq:
        'Accepted as one qualification pathway, assessed alongside high school transcript',
    ibReq:
        'Accepted as one qualification pathway, assessed alongside high school transcript',
    qceNote:
        'ATAR context is not directly applicable — AUK assesses via high school transcript and standardized test results rather than an ATAR-style ranking.',
    satNote:
        'SAT accepted as a standard qualifying test alongside ACT, IB, and A-Level results.',
    keyFacts: [
      'AUK is a private liberal arts institution in Salmiya, Kuwait, established by Amiri decree in 2003, offering both Kuwaiti and international students an American-style higher education',
      'AUK holds a genuine academic affiliation with Dartmouth College, an Ivy League institution, which meaningfully shapes its curriculum design and academic standards',
      'The College of Business and Economics is AACSB-accredited (since 2019), a genuinely internationally recognized business accreditation shared by only a small percentage of business schools worldwide',
      'AUK offers a smaller, more intimate liberal arts campus experience compared to some larger Gulf institutions, appealing to students who want closer faculty contact',
    ],
    admissionsTest:
        'None universally required — accepts SAT, ACT, IB, or A-Level results as qualifying standardized tests',
    applicationDeadline:
        "Check American University of Kuwait's official admissions page for current-cycle deadlines",
    url: 'https://www.auk.edu.kw/',
  ),

  UniversityEntry(
    name: 'Qatar University',
    country: 'Qatar',
    region: 'Middle East',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      "Qatar's national public university",
      'Genuine international admissions pathway',
      'Strong engineering and business',
      'Bilingual campus',
    ],
    aLevelReq:
        'Accepted as one of several qualification pathways, assessed alongside official high school transcript',
    ibReq:
        'Accepted as one of several qualification pathways, assessed alongside official high school transcript',
    qceNote:
        'ATAR context is not directly applicable — Qatar University assesses primarily via high school transcript, SAT/ACT scores, and English proficiency rather than an ATAR-style ranking.',
    satNote:
        'SAT or ACT scores required for undergraduate applicants; a Math sub-score around 24 (ACT scale) is cited as a typical baseline for many programmes, though exact thresholds vary by college.',
    keyFacts: [
      "Qatar University is the country's flagship national public university, located in Doha, and maintains a genuine, documented international admissions pathway rather than being restricted primarily to Qatari nationals",
      'English proficiency is required for applicants whose native language is not English — TOEFL iBT 61 or IELTS 5.5 for undergraduate programmes',
      'The application fee is 200 QR for undergraduate applications, with requirements varying somewhat by specific college and programme, so applicants should check individual programme pages closely',
      "Qatar University is particularly strong in Engineering, Business, and Law, with genuine research investment backed by Qatar's national development strategy",
    ],
    admissionsTest:
        'SAT or ACT required; English proficiency test (TOEFL/IELTS) required for non-native English speakers',
    applicationDeadline:
        "Check Qatar University's official admissions portal for current-cycle deadlines",
    url: 'https://www.qu.edu.qa/admission',
  ),

  UniversityEntry(
    name: 'The American University in Cairo',
    country: 'Egypt',
    region: 'Middle East',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Egypt's leading English-taught university",
      'Genuinely detailed qualification-specific requirements',
      'American liberal arts model',
      'Strong sciences and engineering',
    ],
    aLevelReq:
        'Completion of four O-Level science courses (Mathematics, Physics, and two other science/IT courses) plus either two AS-Level science courses (Mathematics and Physics) or an advanced-level Mathematics course, required to qualify for Sciences and Engineering admission specifically',
    ibReq:
        'Full IB Diploma accepted; specific subject-level requirements vary depending on intended major, particularly for Sciences and Engineering programmes',
    qceNote:
        'ATAR context is not directly applicable — AUC assesses via A-Level, IB, Thanawiya Amma (Egyptian), or US High School Diploma qualifications directly, each with its own detailed subject-specific requirements.',
    satNote:
        'SAT required specifically for American High School Diploma applicants — a minimum SAT Math score of 690 (or ACT Math of 27) is required for Sciences and Engineering programmes; SAT is generally NOT required for applicants from international curricula outside the American system.',
    keyFacts: [
      'AUC publishes genuinely unusually detailed, qualification-specific admission requirements — separate detailed pathways exist for IGCSE/A-Level, Thanawiya Amma (Egyptian national exam), American High School Diploma, German Abitur, French Baccalaureate, and IB, each with its own precise subject and score requirements',
      "AUC is widely regarded as Egypt's leading English-taught liberal arts and research university, offering a genuinely American-style education within an Egyptian and broader Middle Eastern context",
      'A minimum cumulative GPA of 2.0 is required alongside English proficiency evidence, with SAT specifically required only from American-curriculum applicants — not from most international curriculum applicants',
      "AUC's Cairo location gives students genuine access to the wider MENA region's business, diplomatic, and cultural institutions, distinct from the Gulf-focused universities already common in similar directories",
    ],
    admissionsTest:
        'SAT required for American High School Diploma applicants specifically; not required for most other international curricula',
    applicationDeadline:
        "Check AUC's official undergraduate admissions page for current-cycle deadlines",
    url: 'https://www.aucegypt.edu/admissions/undergraduate-requirements',
  ),

  UniversityEntry(
    name: 'American University of Beirut',
    country: 'Lebanon',
    region: 'Middle East',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Historic institution founded 1866',
      'Genuinely precise SAT-weighted admission formula',
      'Strong medicine and liberal arts',
      'Regional academic prestige',
    ],
    aLevelReq:
        "Accepted alongside high school records from grades 10 and 11, assessed within AUB's formula-based admissions review",
    ibReq:
        'Students completing a full IB Diploma with 12 years of schooling can apply directly to sophomore level; applicants lacking IB Mathematics (SL or HL) may need to take remedial coursework after acceptance',
    qceNote:
        'ATAR context is not directly applicable — AUB assesses applicants via a precise formula combining SAT scores and secondary school grades, rather than an ATAR conversion.',
    satNote:
        'AUB uses a genuinely transparent formula: 50% of the admission decision is based on SAT (Evidence-Based Reading and Writing plus Math sections), and 50% on high school averages from grades 10 and 11 — a minimum SAT score around 1250 is a reasonable competitive target.',
    keyFacts: [
      "Founded in 1866, AUB is one of the oldest and most prestigious universities in the Middle East, historically ranked #1 in the Arab region by QS rankings, with a genuinely long-standing academic reputation across the region",
      "AUB's admission formula is unusually transparent and precise — a clean 50/50 weighting between SAT scores and grade 10/11 academic averages, giving applicants real clarity on how decisions are made",
      'The university maintains genuine academic partnerships with Columbia University, Johns Hopkins School of Medicine, George Washington University, and the University of Paris, reflecting real international academic integration',
      "AUB's campus sits on a hill overlooking the Mediterranean Sea, and the university's acceptance rate is reported around 69%, meaningfully more accessible than many Western universities of comparable regional prestige",
    ],
    admissionsTest:
        'SAT required (50% of admission decision), or IB Diploma for direct sophomore-level entry',
    applicationDeadline:
        'Regular application deadline: 20 December 2026 / Early decision: 30 November 2026, with SAT/ACT scores due 17 December 2026',
    url: 'https://www.aub.edu.lb/admissions/Pages/default.aspx',
  ),

  UniversityEntry(
    name: 'American University in Dubai',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'Dubai Media City location',
      'Genuine advanced-standing credit for IB/A-Level',
      'Strong business and architecture',
      'Moderate acceptance rate',
    ],
    aLevelReq:
        'Accepted with genuine advanced-standing credit available, contact Admissions for specific credit evaluation',
    ibReq:
        'Accepted with genuine advanced-standing credit available for full IB Diploma holders, exempting relevant English/Maths placement requirements',
    qceNote:
        'ATAR context is not directly applicable — AUD assesses via high school completion, SAT scores, and holistic review rather than an ATAR conversion.',
    satNote:
        "SAT required as part of the standard application (AUD's official SAT code is 2688); competitive applicants typically present a GPA between 3.2-3.8 alongside their SAT results.",
    keyFacts: [
      'AUD genuinely offers advanced-standing credit for A-Levels, AP, IB Diploma, French Baccalaureate, and German Abitur — a real, structured credit pathway rather than just accepting the qualifications for entry alone',
      "Located in Dubai Media City, AUD offers genuine access to the region's media, marketing, and creative industries, complementing its programmes in those fields",
      'Acceptance rate sits around 70%, meaningfully more accessible than most other universities in your directory, making AUD a realistic option for a broad range of academic profiles',
      'Students with English/Maths equivalent from IB, A-Level, or AP curricula are exempted from submitting separate placement test scores — a genuinely convenient policy reducing application friction',
    ],
    admissionsTest: 'SAT required',
    applicationDeadline:
        "Check American University in Dubai's official admissions page for current-cycle deadlines",
    url:
        'https://www.aud.edu/admissions/undergraduate/undergraduate-admissions/',
  ),

  UniversityEntry(
    name: 'University of Wollongong in Dubai',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'Offshore campus of Australian University of Wollongong',
      'Genuinely Australian-accredited degree',
      'Strong business and IT',
      'Established 1993',
    ],
    aLevelReq:
        "Accepted, assessed via UOWD's international qualification equivalency framework",
    ibReq:
        "Accepted, assessed via UOWD's international qualification equivalency framework",
    qceNote:
        "ATAR context is somewhat relevant given UOWD's Australian accreditation, though the university primarily assesses via its own international-equivalency framework rather than a direct ATAR conversion for this specific offshore campus.",
    satNote:
        'Not typically the primary admission criterion; assessed via secondary school qualification and English proficiency.',
    keyFacts: [
      'UOWD is genuinely an offshore campus of the University of Wollongong in Australia, meaning graduates receive an Australian-accredited degree while studying entirely in Dubai — a real, structured international partnership rather than a locally-branded imitation',
      'Established in 1993, UOWD is one of the longest-running international university campuses in Dubai, with a genuinely established track record in the region',
      "Particularly known for Business, IT, and Engineering programmes, leveraging the parent University of Wollongong's genuine strengths in those fields",
      "UOWD's Dubai Knowledge Village location places it within the region's established free-zone education hub, alongside several other international university campuses",
    ],
    admissionsTest:
        'None universally required — check individual programme pages',
    applicationDeadline:
        "Check University of Wollongong in Dubai's official admissions page for current-cycle deadlines",
    url: 'https://www.uowdubai.ac.ae/',
  ),

  UniversityEntry(
    name: 'Zayed University',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'UAE federal public university',
      'SAT-optional but favorably considered',
      'Strong business and media',
      'Genuinely strong national reputation',
    ],
    aLevelReq:
        'Accepted, assessed alongside secondary school qualification and English proficiency',
    ibReq:
        'Accepted, assessed alongside secondary school qualification and English proficiency',
    qceNote:
        'ATAR context is not directly applicable — Zayed University assesses via secondary qualification and holistic review rather than an ATAR conversion.',
    satNote:
        'SAT-optional — Zayed University does not require SAT scores for admission, but genuinely considers them favorably when submitted as part of a holistic application review.',
    keyFacts: [
      "Zayed University is one of the UAE's federal public universities (alongside UAE University and Higher Colleges of Technology), reflecting genuine national investment in the institution's academic standing",
      'SAT-optional policy genuinely mirrors what several elite Western universities offer — scores help but withholding them does not disqualify a strong applicant',
      'Particularly strong in Business, Media/Communications, and Education, with a genuinely well-regarded reputation within the UAE and broader Gulf region specifically',
      'Zayed University operates campuses in both Abu Dhabi and Dubai, giving applicants a genuine choice of location within the same federal university system',
    ],
    admissionsTest: 'None required (SAT optional but favorably considered)',
    applicationDeadline:
        "Check Zayed University's official admissions page for current-cycle deadlines",
    url: 'https://www.zu.ac.ae/main/en/admission/',
  ),

  UniversityEntry(
    name: 'University of Sharjah',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Sharjah's national university",
      'Founded by the Ruler of Sharjah',
      'Genuinely large, established campus',
      'Blends Islamic heritage and academic excellence',
    ],
    aLevelReq:
        'Accepted, assessed alongside secondary school qualification, with a minimum percentage of 75 typically expected for competitive consideration',
    ibReq: 'Accepted, assessed alongside secondary school qualification',
    qceNote:
        'ATAR context is not directly applicable — University of Sharjah assesses via secondary qualification percentage, SAT scores, and English proficiency rather than an ATAR conversion.',
    satNote:
        'SAT required for undergraduate admission, alongside English proficiency testing (IELTS, TOEFL iBT/ITP, or PTE Academic).',
    keyFacts: [
      'University of Sharjah was founded in October 1997 by Sheikh Dr. Sultan bin Muhammad Al-Qasimi, the Ruler of Sharjah, with a distinctive founding vision to integrate Islamic architectural heritage, Arab culture, and academic excellence',
      'With over 21,000 students, University of Sharjah is genuinely one of the largest universities in the UAE, spread across a substantial University City campus plus several smaller regional campuses',
      'Admission priority is given to UAE citizens and high-achieving students, with quotas, grades, and competitive outcomes all factoring into decisions — meeting the minimum requirements does not guarantee admission',
      'The university does not publish an official institutional acceptance rate, so applicants should focus on meeting or exceeding the stated minimum academic thresholds rather than benchmarking against a known selectivity percentage',
    ],
    admissionsTest: 'SAT required',
    applicationDeadline:
        "Check University of Sharjah's official admissions page for current-cycle deadlines",
    url: 'https://www.sharjah.ac.ae/en/Admission/Pages/default.aspx',
  ),

  UniversityEntry(
    name: 'Ajman University',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'First private university in the GCC',
      'Established 1988',
      'Genuinely diverse, coeducational from founding',
      'Strong health sciences and business',
    ],
    aLevelReq: 'Accepted, assessed alongside secondary school qualification',
    ibReq:
        '33 points typical as a benchmark for competitive admission consideration',
    qceNote:
        'ATAR context is not directly applicable — Ajman University assesses via secondary qualification and IB/A-Level equivalency rather than an ATAR conversion.',
    satNote:
        'Not universally required across all programmes; check specific programme pages, as requirements vary by college.',
    keyFacts: [
      'Ajman University holds genuine historical significance as the very first private university established in the Gulf Cooperation Council, founded in 1988 (originally as Ajman University of Science and Technology)',
      "The university was pioneering in the UAE for welcoming expatriate students of all genders from its founding, a genuinely notable early commitment to accessibility in the region's higher education landscape",
      'Particularly known for Health Sciences (including Pharmacy, Dentistry, and Nursing) and Business programmes, with a genuinely broad range of colleges spanning most major academic fields',
      'Ajman offers a real alternative to the more internationally-branded UAE universities for students seeking a genuinely home-grown, long-established regional institution',
    ],
    admissionsTest: 'Programme-dependent — check individual college pages',
    applicationDeadline:
        "Check Ajman University's official admissions page for current-cycle deadlines",
    url: 'https://www.ajman.ac.ae/en/admission',
  ),

  UniversityEntry(
    name: 'United Arab Emirates University',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "UAE's oldest and largest national university",
      'Founded by Sheikh Zayed in 1976',
      'Genuinely research-intensive',
      'Al Ain location',
    ],
    aLevelReq: 'Accepted, assessed alongside secondary school qualification',
    ibReq:
        '37 points typical as a benchmark for competitive admission consideration',
    qceNote:
        'ATAR context is not directly applicable — UAEU assesses via secondary qualification percentage, SAT scores, and English proficiency rather than an ATAR conversion.',
    satNote:
        'SAT required, with a minimum score around 1300 typically cited as competitive for undergraduate admission.',
    keyFacts: [
      "UAEU is genuinely the UAE's oldest, largest, and flagship national university, founded in 1976 by the late Sheikh Zayed bin Sultan Al Nahyan, the founding father of the UAE — carrying real historical and national significance beyond just academic reputation",
      "Located in Al Ain, a genuinely distinct city from Dubai or Abu Dhabi's coastal urban centers, UAEU offers a calmer, more traditionally academic setting closer to the Omani border",
      'A minimum secondary school percentage around 85% is typically cited as competitive, alongside required SAT scores and English proficiency (IELTS 5.0+ for undergraduate)',
      'UAEU operates nine colleges spanning most major academic fields, with a genuine emphasis on research-intensive higher education distinguishing it from some of the more teaching-focused private universities in the region',
    ],
    admissionsTest: 'SAT required',
    applicationDeadline:
        'Fall intake typically closes around 31 July for the same-year September start',
    url: 'https://uaeu.ac.ae/en/admission/internationalstudent.shtml',
  ),

  UniversityEntry(
    name: 'Abu Dhabi University',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'Multi-campus (Abu Dhabi, Dubai, Al Ain)',
      'EmSAT-integrated admissions',
      'Strong engineering and business',
      'Genuinely accessible entry pathways',
    ],
    aLevelReq:
        'Accepted, assessed alongside secondary school qualification and EmSAT scores',
    ibReq:
        'Accepted, assessed alongside secondary school qualification and EmSAT scores',
    qceNote:
        'ATAR context is not directly applicable — Abu Dhabi University assesses via secondary qualification, EmSAT, and English proficiency rather than an ATAR conversion.',
    satNote:
        "Not universally required; the university relies significantly on EmSAT (the UAE's own standardized test) alongside secondary qualification results for many applicants.",
    keyFacts: [
      'Abu Dhabi University operates across three campuses — Abu Dhabi, Dubai, and Al Ain — giving applicants genuine flexibility in choosing their preferred location within the same institution',
      "The university integrates EmSAT (the UAE's national standardized test) meaningfully into its admissions process, alongside more familiar international qualifications like IGCSE, A-Level, and IB",
      'English proficiency requirements are tiered based on which academic pathway a student is entering, with clear published thresholds across IELTS, EmSAT English, TOEFL, Cambridge, and Pearson PTE — a genuinely transparent, multi-option system',
      'Particularly known for Engineering and Business programmes, with genuinely accessible entry pathways compared to some of the more internationally-branded UAE universities',
    ],
    admissionsTest:
        'Not universally required — EmSAT and English proficiency testing central to the process',
    applicationDeadline:
        "Check Abu Dhabi University's official admissions page for current-cycle deadlines",
    url:
        'https://www.adu.ac.ae/admissions/admission-in-adu/international-students/admissions/undergraduate-requirements',
  ),

  UniversityEntry(
    name: 'American University of Ras Al Khaimah',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'Public, non-profit American-style institution',
      'Genuinely diverse (45+ nationalities)',
      'Sustainability-focused investment policy',
      'Case-by-case international review',
    ],
    aLevelReq:
        'Accepted; international students are considered on a genuine case-by-case basis, with original transcripts and translated copies required if not in English',
    ibReq:
        'Accepted; international students are considered on a genuine case-by-case basis alongside other qualifications',
    qceNote:
        'ATAR context is not directly applicable — AURAK assesses international applicants on a case-by-case basis via secondary qualification and English proficiency rather than an ATAR conversion.',
    satNote:
        'Not universally required; specific programme requirements may vary, with case-by-case international review being the standard approach.',
    keyFacts: [
      'AURAK is genuinely a public, non-profit institution (distinct from many private for-profit universities in the UAE education landscape), delivering integrated American-style undergraduate and graduate programmes',
      'Home to more than 45 nationalities, AURAK offers a genuinely diverse international community on a substantial 1.3 million square foot campus',
      'The university maintains a genuine, documented commitment to sustainable investment, explicitly avoiding fossil fuel investments in favor of local community and environmentally sustainable enterprises — a distinctive institutional value worth knowing about',
      'AURAK maintains strong partnership agreements with regional and international organizations specifically designed to give students genuine work experience opportunities alongside academic study',
    ],
    admissionsTest:
        'Not universally required — case-by-case international review',
    applicationDeadline:
        "Check American University of Ras Al Khaimah's official admissions page for current-cycle deadlines",
    url: 'https://www.aurak.ac.ae/en/',
  ),

  UniversityEntry(
    name: 'Middlesex University Dubai',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'UK university offshore campus',
      'Genuinely wide participation admissions philosophy',
      'Large programme range (60+ courses)',
      'Non-discriminatory admissions policy explicitly stated',
    ],
    aLevelReq:
        'Accepted, assessed alongside secondary school qualification and English proficiency',
    ibReq:
        'Accepted, assessed alongside secondary school qualification and English proficiency',
    qceNote:
        'ATAR context is not directly applicable — Middlesex Dubai assesses via UK-equivalent secondary qualification and English proficiency rather than an ATAR conversion.',
    satNote:
        'Not typically required; assessed primarily via secondary qualification and English proficiency testing (IELTS, PTE, or TOEFL).',
    keyFacts: [
      'Middlesex University Dubai is a genuine offshore campus of Middlesex University in the UK, offering students a UK-accredited degree while studying entirely in Dubai',
      'The university explicitly states its admissions policy is based on the principle of wider participation, believing everyone should have the opportunity to pursue a university degree — a genuinely accessible, less narrowly selective admissions philosophy than some peer institutions',
      'Middlesex Dubai offers a genuinely large range of over 60 undergraduate and postgraduate courses, spanning Business, Law, Media, Computer Science, and Psychology among other fields',
      'The university explicitly states it does not discriminate on the basis of race, colour, or national or ethnic origin in admitting students — a formally stated institutional commitment worth noting',
    ],
    admissionsTest:
        'None universally required — check individual programme pages',
    applicationDeadline:
        "Check Middlesex University Dubai's official admissions page for current-cycle deadlines",
    url: 'https://www.mdx.ac.ae/admissions',
  ),

  UniversityEntry(
    name: 'Amity University Dubai',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'Indian university international branch',
      'Genuinely accessible admissions floor',
      'Strong job placement outcomes',
      '70+ nationalities represented',
    ],
    aLevelReq: 'Accepted, assessed alongside secondary school qualification',
    ibReq: 'Accepted, assessed alongside secondary school qualification',
    qceNote:
        'ATAR context is not directly applicable — Amity Dubai assesses via secondary qualification percentage and English proficiency rather than an ATAR conversion.',
    satNote:
        'Not typically required; admission is based on an academic floor (secondary qualification results) combined with an English proficiency floor (IELTS, TOEFL, or EmSAT).',
    keyFacts: [
      "Amity University Dubai, established in 2011, is the international branch of India's Amity University system, offering an access-oriented admissions model where most applicants meeting the stated academic floor are admitted",
      'Licensed by both the UAE Ministry of Education and Knowledge and Human Development Authority (KHDA), with genuinely internationally recognized accreditation through WASC and QAA alongside UAE-specific accreditation',
      'Job placement rates for Amity Dubai graduates are reported at 94% and above on average, reflecting real emphasis on industry mentorship and career preparation alongside classroom learning',
      'Home to over 2,500 students representing 70+ nationalities, with genuinely more accessible admissions requirements than most other universities in your directory, making it a realistic option for a broad range of academic profiles',
    ],
    admissionsTest:
        'None universally required — academic floor plus English proficiency floor',
    applicationDeadline:
        'Rolling admissions with no fixed deadline — students can apply year-round, though Fall (September) is the primary intake',
    url: 'https://amityuniversity.ae/',
  ),

  UniversityEntry(
    name: 'Canadian University Dubai',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'Canadian curriculum and credit transfer pathway',
      'Strategic appeal for Canadian residency-track students',
      'Genuinely accessible entry',
      'Dubai-based, Canadian-accredited',
    ],
    aLevelReq: 'Accepted, assessed alongside secondary school qualification',
    ibReq: 'Accepted, assessed alongside secondary school qualification',
    qceNote:
        'ATAR context is not directly applicable — Canadian University Dubai assesses via secondary qualification and English proficiency rather than an ATAR conversion.',
    satNote:
        'Not typically required; assessed primarily via secondary qualification and English proficiency testing.',
    keyFacts: [
      "Canadian University Dubai specifically targets students seeking a Canadian education pathway, offering genuine potential to transfer or continue studies within a Canadian academic framework — particularly attractive for students eyeing Canada's favorable post-study work visa (3-year PGWP) and immigration options down the line",
      'This transfer-model approach can genuinely reduce total education costs compared to studying in Canada throughout an entire degree, while still working toward Canadian-aligned outcomes',
      'A genuinely strategic option for students specifically committed to eventual Canadian residency or career pathways, rather than students seeking a purely regional UAE-focused degree',
      'Requires original transcripts (with translated copies if not in English) and, for non-English-speaking country applicants, standard English proficiency test scores as part of the international application process',
    ],
    admissionsTest:
        'None universally required — check individual programme pages',
    applicationDeadline:
        "Check Canadian University Dubai's official admissions page for current-cycle deadlines",
    url: 'https://www.cud.ac.ae/',
  ),

  UniversityEntry(
    name: 'Al Qasimia University',
    country: 'United Arab Emirates',
    region: 'UAE',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      'Islamic studies and Arabic language focus',
      'Fully-funded international scholarships available',
      'No A-Level/IB pathway — secondary certificate based',
      'Genuinely accessible entry',
    ],
    aLevelReq:
        'NOT accepted as a direct pathway — admission is based on secondary school certificate percentage rather than A-Level results specifically',
    ibReq:
        'NOT accepted as a direct pathway — admission is based on secondary school certificate percentage rather than IB results specifically',
    qceNote:
        'ATAR context is not directly applicable — Al Qasimia assesses via secondary school certificate percentage (minimum 70-80% depending on faculty) rather than an ATAR conversion or A-Level/IB pathway.',
    satNote:
        'Not required — Al Qasimia does not use SAT as part of its admissions process.',
    keyFacts: [
      'IMPORTANT: unlike most other universities in this directory, Al Qasimia does not accept A-Level or IB results as a direct admissions pathway — entry is based specifically on secondary school certificate percentage (a minimum of 70% for Sharia/Islamic Studies and Arts/Humanities, rising to 75-80% for Economics/Management)',
      'Instruction is conducted in both Arabic and English depending on the programme, and non-Arabic speakers must pass an Arabic placement test upon arrival, with a supporting language programme available for those who need it',
      'Al Qasimia offers genuinely fully-funded scholarships to international students from over 120 countries, covering tuition, accommodation, and living stipends — a real, substantial financial support system distinguishing it from most other UAE universities',
      'Founded by Sheikh Dr. Sultan bin Muhammad Al Qasimi (also Ruler of Sharjah), the university specializes specifically in five colleges: Sharia and Islamic Studies, Arts and Humanities, Economics and Management, Communication, and Holy Quran studies — a genuinely distinct academic identity focused on Islamic scholarship and Arabic culture rather than a broad general-university offering',
    ],
    admissionsTest:
        'Arabic placement test for non-Arabic speakers; no SAT/ACT required',
    applicationDeadline:
        "Admission opens for the Fall semester each academic year — check Al Qasimia University's official academic calendar for exact current-cycle dates",
    url:
        'https://www.alqasimia.ac.ae/en/AdmissionRegistration/Pages/AdmissionRequirements.aspx',
  ),

  // ── Singapore ────────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'National University of Singapore (NUS)',
    country: 'Singapore',
    region: 'Singapore',
    tier: 'elite',
    profileGroup: 'gradesProfile',
    tags: [
      'Top Asian university',
      'STEM strong',
      'Business',
      'Research',
      'Scholarships',
    ],
    aLevelReq: 'AAA to A*AA for competitive programmes',
    ibReq:
        '38-42 for competitive programmes - Engineering and Computing typically 40+',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants are usually assessed holistically rather than against a published cutoff.',
    satNote: 'SAT 1450+ strengthens application - not required',
    keyFacts: [
      'NUS is consistently ranked #1 in Asia and top 10 globally. It is significantly more accessible than Oxbridge or Ivy League for international students with strong grades',
      'NUS offers generous scholarships for international students including the NUS Development Scholarship which covers tuition, accommodation and a stipend',
      'The application process is straightforward compared to UK/US. Academic grades and predicted grades are the primary criterion',
      'Computing, Engineering, and Business at NUS are globally respected and the Singapore location provides exceptional career opportunities in Asia',
    ],
    admissionsTest:
        'Admissions exercise for some competitive programmes - check course page',
    applicationDeadline: 'February-March 2027 for AY2027/28 intake',
    url: 'https://www.nus.edu.sg/oam/apply-to-nus',
  ),

  UniversityEntry(
    name: 'Nanyang Technological University',
    country: 'Singapore',
    region: 'Singapore',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      "Singapore's second major university",
      'Extremely international faculty',
      'Strong engineering and business',
      'Genuinely global rankings presence',
    ],
    aLevelReq:
        'Strong A-Level results expected, competitive with NUS-tier requirements',
    ibReq:
        "Full IB Diploma expected, with strong overall performance genuinely necessary given NTU's selectivity",
    qceNote:
        'ATAR context is less directly applicable — NTU evaluates via A-Level, IB, or equivalent qualifications directly rather than an ATAR conversion.',
    satNote:
        'SAT accepted, with a minimum score of 1250 cited for applications from March 2016 onward; IELTS (minimum 6.0-6.5 depending on component) or TOEFL iBT also accepted for English proficiency where relevant.',
    keyFacts: [
      'NTU is genuinely one of the most international universities in the world by faculty composition — around 65% of faculty and staff are foreign nationals, tying with NUS for third place globally on this specific metric according to QS',
      "Roughly 31% of NTU's total student body are foreign nationals, reflecting a genuinely global campus community rather than a primarily domestic institution with some international students added on",
      'NTU is particularly strong in Engineering, Business (Nanyang Business School), and increasingly Medicine (Lee Kong Chian School of Medicine, a joint programme with Imperial College London)',
      "Applicants whose Mother Tongue Language requirement applies should note NTU has specific MTL-in-lieu policies for IB Diploma holders — worth checking carefully if this requirement is relevant to your background",
    ],
    admissionsTest:
        'None universally required beyond standard qualification scores; specific programme requirements vary',
    applicationDeadline:
        "Check NTU's official international admissions page for current-cycle deadlines",
    url: 'https://www.ntu.edu.sg/admissions/undergraduate',
  ),

  // ── Asia ──────────────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'University of Hong Kong',
    country: 'Hong Kong',
    region: 'Asia',
    tier: 'elite',
    profileGroup: 'gradesProfile',
    tags: [
      'Highly selective',
      'Genuinely international',
      'Strong across most subjects',
      'Historic institution',
    ],
    aLevelReq:
        'Strong A-Level results expected — competitive scores reviewed against program-specific entrance requirements',
    ibReq:
        'Strong IB Diploma results expected, evaluated against programme-specific entrance requirements — a minimum GPA equivalent of 3.5 is generally expected',
    qceNote:
        'ATAR context is less directly applicable — HKU evaluates via IB, A-Level, SAT, ACT, or AP scores directly rather than an ATAR conversion.',
    satNote:
        'SAT, ACT, or AP scores accepted as part of a genuinely holistic international qualifications review.',
    keyFacts: [
      "HKU, established in 1911, is consistently ranked among the world's top universities and has an acceptance rate of approximately 39% — genuinely selective given the volume and quality of its applicant pool",
      'HKU is one of the most international universities globally, with over 8,000 international students representing more than 90 countries',
      'HKU explicitly warns that meeting the minimum stated entrance requirements does not guarantee admission — competitive scores from previous cycles typically sit well above the published minimums',
      "HKU has publicly warned against fraudulent \"agent\" schemes falsely claiming to offer guaranteed admission or reduced requirements — all genuine applications go directly through HKU's own admissions office",
    ],
    admissionsTest:
        'None required beyond standard qualification scores (IB/A-Level/SAT/ACT/AP)',
    applicationDeadline:
        "Check HKU's official 2026 admissions page for current-cycle international application deadlines",
    url: 'https://admissions.hku.hk/apply/international-qualifications',
  ),

  UniversityEntry(
    name: 'Hong Kong University of Science and Technology',
    country: 'Hong Kong',
    region: 'Asia',
    tier: 'strong',
    profileGroup: 'subjectMastery',
    tags: [
      'Young, fast-rising university',
      'STEM and business strength',
      'Global exchange network',
      'Research-focused',
    ],
    aLevelReq:
        'Strong A-Level results expected — check programme-specific requirements',
    ibReq:
        'Full IB Diploma required, with specific subject and level requirements varying by programme — particularly for programmes with a Mathematics component',
    qceNote:
        'ATAR context is less directly applicable — HKUST evaluates via IB, A-Level, or other listed international qualifications directly.',
    satNote:
        "Not the primary pathway — HKUST's general admissions requirements table lists accepted qualification types directly.",
    keyFacts: [
      'HKUST is a genuinely young but fast-rising research university, ranked among Asia\'s top-tier institutions despite being founded relatively recently compared to HKU',
      'The university offers over 48 undergraduate degree programmes across 4 schools, with particular strength in engineering, business, and computer science',
      "HKUST has a genuinely extensive global exchange network — over 240 partner universities worldwide — and strong industry connections with firms like J.P. Morgan and HSBC",
      'Applicants who do not receive offers in the Early Round are automatically reconsidered together with Main Round applicants, so an early application carries no real downside',
    ],
    admissionsTest:
        'None required beyond standard qualification scores; specific subject/level requirements vary by programme',
    applicationDeadline:
        'Closed for 2026/27 entry. 2027/28 dates are not confirmed yet, so check join.hkust.edu.hk.',
    url: 'https://join.hkust.edu.hk/apply',
  ),

  UniversityEntry(
    name: 'University of Tokyo',
    country: 'Japan',
    region: 'Asia',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      "Asia's top-ranked university",
      'English-taught PEAK programme',
      'No Japanese required',
      'Nobel laureate alumni',
    ],
    aLevelReq:
        'Strong A-Level results expected for the PEAK programme — check current-cycle specific thresholds',
    ibReq:
        '38 out of 42 points is considered a safe target for the PEAK programme, including at least 2 points combined for Theory of Knowledge and the Extended Essay',
    qceNote:
        'ATAR typically expected in the high 90s (98+) for competitive consideration, though QCE applicants for the PEAK programme are usually assessed holistically alongside SAT/ACT/IB scores rather than against a published ATAR cutoff.',
    satNote:
        'SAT, ACT, or IB Diploma scores required for the PEAK programme (JEE/other national exams not accepted). A composite SAT score above 1480 or ACT 33+ is considered competitive.',
    keyFacts: [
      'The University of Tokyo is Asia\'s highest-ranked university (#28 globally in QS 2026), with 19 Nobel laureates among its alumni and a long-standing reputation as "the Harvard of Japan"',
      "PEAK (Programs in English at Komaba) is the university's undergraduate track taught entirely in English — genuinely unusual for a major Japanese university — meaning applicants do not need Japanese proficiency to apply or study, though mandatory Japanese language courses run during the first two years",
      "PEAK is highly competitive for international applicants, with an estimated acceptance rate of 8-15%, despite being less well known internationally than Todai's reputation in Japan would suggest",
      'English proficiency requirements are strict even for an English-taught programme: IELTS 6.5-7.0+, TOEFL iBT 80-100+, or Cambridge English 185+, depending on the specific admissions cycle',
    ],
    admissionsTest:
        'SAT, ACT, or IB Diploma scores required for PEAK; JEE and other national entrance exams not accepted',
    applicationDeadline:
        "Varies by intake — October intake applications typically open in autumn of the prior year; check University of Tokyo's official PEAK admissions page for current-cycle dates",
    url: 'https://www.u-tokyo.ac.jp/en/prospective-students/peak.html',
  ),

  UniversityEntry(
    name: 'Seoul National University',
    country: 'South Korea',
    region: 'Asia',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      "South Korea's #1 university",
      'Korean or English proficiency required',
      'Document-heavy international track',
      'Two intakes per year',
    ],
    aLevelReq:
        'Accepted; a genuinely high academic record is expected for the competitive international track',
    ibReq:
        'Accepted; strong scores expected, though no single published points cutoff exists for the international admissions track',
    qceNote:
        'Assessed via international-admissions document review rather than an ATAR conversion.',
    satNote:
        'SAT, AP, and similar standardized results are accepted as supporting academic documents rather than a primary admissions criterion.',
    keyFacts: [
      'International Admissions Type I (where the student and both parents are non-Korean nationals) is genuinely the cleanest application path; Type II covers students who completed all schooling entirely outside Korea',
      'Language proficiency proof is required and strict — TOPIK Level 3+ for most programmes, rising to Level 5-6 for competitive majors like Design or Business Administration, or equivalent English proficiency for English-taught programmes',
      'The process is genuinely document-heavy and deadline-strict compared to many Western universities, so prepare materials well in advance',
      'SNU sits around #38 in the QS World Rankings, reflecting genuine, well-earned prestige within Asia and globally',
    ],
    admissionsTest:
        'None required (document review plus possible interview); language proficiency is mandatory',
    applicationDeadline:
        'Fall intake international undergraduate applications typically open in early March for the following academic year — verify exact dates per intake cycle',
    url: 'https://en.snu.ac.kr/admission',
  ),

  UniversityEntry(
    name: 'Tsinghua University',
    country: 'China',
    region: 'Asia',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      "China's #1 university (STEM)",
      'Two-round international admission',
      'Language proficiency required',
      'Integrative test/interview stage',
    ],
    aLevelReq:
        'Accepted among recognized international standardized qualifications alongside SAT, ACT, and IB',
    ibReq:
        'Accepted; strong scores expected, though no single published points cutoff exists',
    qceNote:
        'Assessed via international-document review rather than an ATAR conversion.',
    satNote:
        'SAT and ACT accepted as supporting international standardized test scores within a broader document review.',
    keyFacts: [
      'International undergraduate admission genuinely runs in two distinct rounds each cycle, so understand which round fits your timeline before applying',
      'The full application requires a high-school transcript, entrance qualification, standardized test scores, recommendation letters, a personal statement, and a video submission — a genuinely comprehensive package',
      'Applicants must be at least 18 years old by September 1 of their intended entry year',
      'English-taught programmes require TOEFL or IELTS; bilingual programmes require HSK Level 4 at entry, rising to HSK Level 5 within the first year of study',
    ],
    admissionsTest:
        'Integrative test/interview stage required; language proficiency (HSK/TOEFL/IELTS) mandatory',
    applicationDeadline:
        'Round 1 typically closes late November; Round 2 typically closes late February, for Fall entry the following year — verify exact dates per cycle',
    url: 'https://international.join-tsinghua.edu.cn/',
  ),

  UniversityEntry(
    name: 'Peking University',
    country: 'China',
    region: 'Asia',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      "China's top university",
      'Written-exam exemption pathway',
      'Chinese proficiency required for most programs',
      'Historic institution',
    ],
    aLevelReq:
        'Accepted among recognized international standardized qualifications for the written-exam-exemption pathway',
    ibReq:
        'Accepted; strong scores expected for the written-exam-exemption pathway alongside SAT/A-Level/ACT',
    qceNote:
        'Assessed via international-document review rather than an ATAR conversion.',
    satNote:
        'SAT accepted for the written-exam-exemption pathway; a total score of 1400+ is a published threshold, with results from three AP courses in non-overlapping subjects also required to fully qualify.',
    keyFacts: [
      "Peking University offers a genuine written-exam-exemption pathway for international applicants holding strong SAT, IB, A-Level, or ACT results — students meeting the threshold skip China's standard entrance exams entirely",
      'Founded in 1898 as Jingshi University, Peking University (often called "Beida") is China\'s oldest and most prestigious national comprehensive university',
      "Most programmes require Chinese language proficiency — HSK Level 6 with a score of 210+, or equivalent IB Chinese HL / A-Level Chinese results — though some pathways offer more flexibility for genuinely strong academic applicants",
      'Application results are typically released in batches across January, March, and June, so applicants should track their specific batch timeline closely',
    ],
    admissionsTest:
        'Written-exam exemption available for qualifying SAT/IB/A-Level/ACT scores; Chinese proficiency required for most programmes',
    applicationDeadline:
        "Check Peking University's International Students Division for current-cycle deadlines, typically opening in the preceding autumn/winter",
    url: 'https://isd.pku.edu.cn/en/undergraduate_program.php',
  ),

  UniversityEntry(
    name: 'Yonsei University',
    country: 'South Korea',
    region: 'Asia',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'Top-3 Korean university (SKY)',
      'IB Diploma explicitly accepted',
      'Strong business and international studies',
      'UIC track for English-medium study',
    ],
    aLevelReq:
        'Accepted; competitive applicants typically present strong grades across relevant subjects',
    ibReq:
        'Full IB Diploma explicitly accepted for both Korean students who studied abroad and international applicants; results form part of a genuinely holistic document review process rather than a fixed points cutoff',
    qceNote:
        'Assessed via international-document review rather than an ATAR conversion.',
    satNote:
        'Not the primary evaluation criterion; SAT can be submitted as supporting material within the international-document review.',
    keyFacts: [
      'Yonsei is one of Korea\'s "SKY" universities (Seoul National, Korea, Yonsei) — the three most prestigious institutions in the country, carrying genuine national and regional prestige',
      'The Underwood International College (UIC) offers a fully English-medium track, meaning international applicants to UIC specifically do NOT need to submit Korean proficiency test results, unlike most other Yonsei programmes',
      'Programmes in Medicine, Dentistry, Nursing, and Pharmacy require Korean proficiency at TOPIK Level 5 or above, a genuinely high bar reflecting the clinical, in-Korean nature of that coursework',
      'Yonsei strongly encourages STEM-track applicants to take IB Mathematics Analysis & Approaches specifically, rather than Applications & Interpretation, for science, engineering, and medicine-track admission',
    ],
    admissionsTest:
        'None required beyond document review; Korean proficiency required for most programmes except UIC',
    applicationDeadline:
        "Fall 2027 international application typically opens and closes within the preceding year — check Yonsei's official international admissions page for exact current-cycle dates",
    url: 'https://ipsi.yonsei.ac.kr/',
  ),

  UniversityEntry(
    name: 'Indian Institute of Technology (IIT) System',
    country: 'India',
    region: 'Asia',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      "India's top engineering system",
      'Extremely competitive JEE exam',
      'Separate foreign-national pathway (DASA)',
      'STEM-focused',
    ],
    aLevelReq:
        'Not the standard entry route — foreign nationals typically apply via DASA using SAT scores instead',
    ibReq:
        'Not the standard entry route — foreign nationals typically apply via DASA using SAT scores instead',
    qceNote:
        'Not applicable — the IIT system does not use ATAR; Indian citizens compete via JEE Advanced rank, while foreign nationals use the separate DASA pathway.',
    satNote:
        'For the DASA (Direct Admission of Students Abroad) foreign-national pathway, a minimum aggregate SAT score of 1070 out of 1600 is required, with superscoring accepted across the highest section results from multiple sittings.',
    keyFacts: [
      'IMPORTANT: the standard JEE Advanced admission route used by Indian citizens is genuinely NOT open to most international applicants — Indian citizens residing abroad (NRIs) cannot claim a seat purely through overseas residence, and must still compete through JEE Advanced like domestic students',
      'Genuine foreign nationals (non-Indian citizens) and eligible OCI/PIO cardholders instead apply through DASA (Direct Admission of Students Abroad) or foreign-supernumerary seats, using SAT scores rather than the JEE exam',
      'The IIT system spans 23 campuses across India (IIT Bombay, Delhi, Madras, Kanpur, Kharagpur, and others), each independently ranked but sharing the same prestigious IIT brand and JEE-based admission philosophy for domestic students',
      'JEE Advanced itself is one of the most competitive entrance exams in the world, with roughly 180,000 test-takers competing for a comparatively tiny number of seats — genuinely useful context even for foreign applicants using the separate DASA pathway',
    ],
    admissionsTest:
        'JEE Advanced for Indian citizens; SAT (1070+ via DASA) for foreign nationals and eligible OCI/PIO applicants',
    applicationDeadline:
        "DASA foreign-national applications and SAT score submission deadlines typically fall in late May — check the specific IIT campus's official DASA page for exact current-cycle dates",
    url: 'https://josaa.nic.in/',
  ),

  UniversityEntry(
    name: 'Lahore University of Management Sciences (LUMS)',
    country: 'Pakistan',
    region: 'Asia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Pakistan's top-ranked university",
      'SAT-based admission',
      'Strong business and law',
      'Genuine foreign-student programme',
    ],
    aLevelReq:
        'Strong A-Level results expected alongside SAT for holistic review',
    ibReq:
        'Strong IB Diploma results expected alongside SAT for holistic review',
    qceNote:
        'ATAR context is not directly applicable — LUMS evaluates primarily via SAT score alongside academic transcript, not an ATAR-style ranking system.',
    satNote:
        'LUMS relies substantially on SAT-I for undergraduate admission, and is recognized regionally for maintaining genuinely global admission standards. There is no official minimum SAT score published, but a score of 1250+ is generally considered competitive for LUMS specifically, based on regional application data.',
    keyFacts: [
      'LUMS runs a genuine Foreign Student Programme for applicants who are not of Pakistani origin and hold no Pakistani passport/NICOP/CNIC — a real, distinct international pathway rather than just a domestic system with SAT bolted on',
      'Applicants with strong SAT scores can apply across multiple LUMS schools without needing to sit any separate university-specific entry test, a genuinely convenient feature compared to many regional universities',
      "The Shaikh Ahmad Hassan School of Law (SAHSOL) requires an additional Law Admission Test (LCAT) alongside SAT, a requirement set by Pakistan's Supreme Court for LLB admission specifically",
      'LUMS is consistently regarded as Pakistan\'s top-ranked university, with particular strength in business (Suleman Dawood School of Business) and increasingly in computer science and engineering (Syed Babar Ali School of Science and Engineering)',
    ],
    admissionsTest:
        'SAT (or ACT/LCAT) required for most programmes; LCAT additionally required for Law',
    applicationDeadline:
        "Check LUMS's official admissions portal for current-cycle deadlines, typically around January-February for Fall intake",
    url: 'https://admission.lums.edu.pk/',
  ),

  UniversityEntry(
    name: 'Chulalongkorn University',
    country: 'Thailand',
    region: 'Asia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Thailand's oldest and most prestigious university",
      'Genuine English-taught international programmes',
      'SAT-based international pathway',
      'Recent testing-policy shift',
    ],
    aLevelReq:
        'Year 13/British-system completion accepted for the international pathway alongside SAT scores',
    ibReq:
        "IMPORTANT: as of the 2026 admissions intake, IB and AP scores are no longer accepted for at least some programmes (e.g. the Faculty of Psychology's JIPP) — applicants relying on IB results should verify current acceptance directly with their specific target programme before applying",
    qceNote:
        'ATAR context is not directly applicable — Chulalongkorn assesses international applicants via secondary qualification, SAT, or CU-AAT scores directly rather than an ATAR conversion.',
    satNote:
        "SAT required for many international programmes; the minimum threshold recently increased from 1100 to 1200 for at least the Faculty of Psychology's JIPP programme as part 2026-intake policy changes — verify current thresholds per specific programme.",
    keyFacts: [
      "Chulalongkorn is Thailand's oldest and most prestigious university, offering genuine English-taught international programmes (denoted with distinct programme codes) alongside its much larger Thai-language track used by domestic students via the national TCAS system",
      "IMPORTANT recent policy shift: effective from the 2026 intake, at least some programmes (confirmed for the Faculty of Psychology's JIPP) have stopped accepting IB and AP scores entirely, now requiring SAT or the university's own CU-AAT test instead — a genuinely significant and recent change worth flagging to any IB-track applicant considering Chulalongkorn",
      'English proficiency requirements are relatively accessible compared to some Western universities — TOEFL iBT 79-88 or IELTS 6.5 depending on the specific programme',
      'Application fee is a modest 1,000 Thai Baht, and the university runs two distinct application rounds (Early Admissions and general Admissions) each cycle',
    ],
    admissionsTest:
        'SAT or CU-AAT required for many international programmes (IB/AP no longer accepted for at least some programmes from 2026 intake onward)',
    applicationDeadline:
        'International Round 2 typically runs 20 March to 1 May for programmes with unfilled Round 1 seats — verify exact current-cycle dates per specific programme',
    url:
        'https://www.chula.ac.th/en/academics/admissions/undergraduate-admission/',
  ),

  UniversityEntry(
    name: 'Ateneo de Manila University',
    country: 'Philippines',
    region: 'Asia',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      "Philippines' elite Jesuit university",
      'Genuine SAT and IB pathways',
      'Strong business, law, and social sciences',
      'English-taught',
    ],
    aLevelReq:
        'Assessed via the Foreign Admission route for international applicants, alongside SAT or IB results',
    ibReq:
        "IB Diploma applicants may apply using predicted Grade 12 scores in lieu of the standard entrance exam if the total predicted score is 28 or higher, the applicant's school has administered the IB for at least five years, and predicted scores are submitted by the application deadline (acceptance is provisional pending the final awarded diploma)",
    qceNote:
        'ATAR context is not directly applicable — Ateneo assesses international applicants via SAT, IB, or A-Level results directly rather than an ATAR conversion.',
    satNote:
        'A minimum total SAT score of 1100 qualifies eligible international applicants for the SAT admission route, with official results required from within the two years prior to application.',
    keyFacts: [
      'Ateneo is genuinely one of the most prestigious Jesuit Catholic universities in Asia, with particular strength in Business, Law, and the Social Sciences — not a strong choice for students specifically targeting STEM/engineering as a global-leader field',
      'Instruction is entirely in English, and all accepted international students are required to complete two courses in the Filipino national language as part of the standard curriculum',
      'Acceptance rate sits around 15%, genuinely competitive, with admission for most Filipino applicants centered on the Ateneo College Entrance Test (ACET), while international applicants can instead use the SAT or IB predicted-grades pathway',
      "The international student population is relatively small (around 2-3% of the student body), so applicants prioritizing a highly cosmopolitan, internationally diverse campus experience should weigh this honestly against Ateneo's genuine academic and cultural strengths",
    ],
    admissionsTest:
        'ACET (Ateneo College Entrance Test) for most applicants; SAT (1100+) or IB predicted grades (28+) accepted as alternative routes for eligible international applicants',
    applicationDeadline:
        '19 September 2026 via the ACET route / 12 December 2026 via the IB or SAT route, for School Year 2027-2028 entry',
    url:
        'https://www.ateneo.edu/college/admissions/apply/first-year/international',
  ),

  UniversityEntry(
    name: 'Institut Teknologi Bandung',
    country: 'Indonesia',
    region: 'Asia',
    tier: 'strong',
    profileGroup: 'subjectMastery',
    tags: [
      "Indonesia's premier engineering institute",
      'Genuine dedicated International Undergraduate Program',
      'Founded 1920',
      'Presidential alumni',
    ],
    aLevelReq:
        'Accepted via the International Undergraduate Program, alongside SAT/ACT scores and English proficiency',
    ibReq:
        '24 points typical as a benchmark for the International Undergraduate Program, alongside SAT/ACT scores and English proficiency',
    qceNote:
        "ATAR context is not directly applicable — ITB assesses international applicants via its own International Undergraduate Program admissions process rather than an ATAR conversion.",
    satNote:
        "Official SAT or ACT scores required as part of the International Undergraduate Program application, alongside secondary school transcripts and English proficiency (TOEFL iBT 61+ or IELTS 5.5+, or ITB's own optional ELQ Test as an alternative).",
    keyFacts: [
      'ITB runs a genuine, dedicated International Undergraduate Program open to both Indonesian and foreign nationals, with all academic activities conducted entirely in English — a real, structured pathway rather than an add-on to the main Indonesian-language admissions track',
      'Founded in 1920 as the Technische Hoogeschool te Bandoeng during the Dutch colonial era, ITB is genuinely one of the oldest and most prestigious technology-focused universities in Southeast Asia, with two Indonesian presidents (Sukarno and B.J. Habibie) among its alumni',
      "The International Undergraduate Program includes genuine international mobility opportunities with ITB's overseas partner universities, including double-degree programmes and one-to-two-semester exchange options",
      'A Drawing Test is specifically required for applicants to Architecture or programmes within the Faculty of Visual Art and Design, a distinctive additional requirement worth knowing about for those specific fields',
    ],
    admissionsTest:
        'SAT or ACT required; ITB ELQ Test optional alternative to IELTS/TOEFL for English proficiency; Drawing Test required for Architecture/Visual Art and Design',
    applicationDeadline:
        "International Undergraduate Program registration runs in three batches — check ITB's official international admissions page for current-cycle batch dates",
    url: 'https://admission.itb.ac.id/home/international/undergraduate',
  ),

  // ── Australia ─────────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'University of Melbourne',
    country: 'Australia',
    region: 'Australia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Top Australian university',
      'Research strong',
      'QCE friendly',
      'Melbourne Model',
    ],
    aLevelReq: 'ABB to AAA for most undergraduate programmes',
    ibReq: '35-40 depending on programme',
    qceNote:
        'ATAR requirements vary by course and by year; competitive programmes commonly sit in the low-to-mid 90s. Unlike overseas universities, Australian institutions use ATAR directly as an admissions metric for QCE graduates, so confirm the current cutoff for your specific course on Melbourne\'s website.',
    satNote: 'Not required - ATAR/IB/A-Level used for international students',
    keyFacts: [
      'Melbourne uses a unique "Melbourne Model". Students complete a broad 3-year undergraduate degree then specialise in a 2-year graduate professional degree (Law, Medicine, Engineering)',
      'QCE students are well-positioned to apply. Australian qualifications are naturally recognised and ATAR scores translate directly',
      'Melbourne is consistently ranked in the world top 35 and is particularly strong in Medicine, Law, Commerce, and Science',
      'Scholarships for international students include the Melbourne International Undergraduate Scholarship worth up to 50% of fees',
    ],
    admissionsTest: 'UCAT required for graduate Medicine entry',
    applicationDeadline: 'October 2026 for Semester 1 2027 intake',
    url: 'https://study.unimelb.edu.au/how-to-apply',
  ),

  UniversityEntry(
    name: 'University of Sydney',
    country: 'Australia',
    region: 'Australia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Group of Eight',
      'Wide subject range',
      'Sandstone heritage',
      'IB-friendly',
    ],
    aLevelReq:
        'AAB to A*A*A depending on programme — Medicine and Law sit at the top end',
    ibReq:
        '30-42 points depending on programme — Arts and Social Sciences accept from around 30, while Medicine and Law require close to the maximum',
    qceNote:
        'ATAR ranges from 80 (Arts and Social Sciences) up to 99.50-99.95 for Medicine, with most competitive programmes like Commerce sitting around 95-97.',
    satNote:
        'SAT accepted as an alternative pathway — competitive scores typically 1300-1500 depending on programme.',
    keyFacts: [
      "Sydney is one of Australia's oldest and most prestigious universities, and a member of the Group of Eight research-intensive universities alongside Melbourne, ANU, UNSW, and Monash",
      'Entry requirements vary dramatically by programme — Medicine demands an ATAR of 99.50-99.95 plus UCAT and interviews, while Arts and Social Sciences accept from 80',
      'IB students are well supported, with clear ATAR-equivalency tables and the Sydney Scholars Program offering a flexible pathway across disciplines',
      'English proficiency requirements also vary by programme, from IELTS 6.5 up to 7.5 for more competitive degrees',
    ],
    admissionsTest:
        'UCAT required for Medicine; SAT/ATAR pathways for other programmes',
    applicationDeadline:
        'Check official University of Sydney admissions page for current-cycle deadlines — international applications are generally accepted on a rolling basis',
    url:
        'https://www.sydney.edu.au/study/how-to-apply/international-students.html',
  ),

  UniversityEntry(
    name: 'UNSW Sydney',
    country: 'Australia',
    region: 'Australia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Group of Eight',
      'Strong engineering and CS',
      'Trimester system',
      'Diversity pathway bonus points',
    ],
    aLevelReq:
        'Course-dependent — check individual programme pages, generally competitive with other Go8 universities',
    ibReq:
        'Course-dependent, with a minimum international ATAR equivalent of 75 for standard entry',
    qceNote:
        'International ATAR equivalent minimum of 75, with more competitive programmes (Engineering, Computer Science) requiring meaningfully higher.',
    satNote:
        'Not typically required — UNSW primarily uses ATAR-equivalent international assessment.',
    keyFacts: [
      "UNSW maintains a slight edge over Sydney specifically in Engineering and Computer Science, while Sydney holds the advantage in Medicine, Law, and Architecture",
      'UNSW operates on a trimester system rather than the traditional two-semester model, enabling accelerated degree completion for students who want to finish faster',
      'The International Admissions Diversity Pathway (IADP) automatically grants eligible applicants from International Student Award (ISA) countries an additional 5 points toward their International ATAR',
      "UNSW is genuinely strong across engineering, business, and law, with significant industry connections in Sydney's tech and finance sectors",
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        "Rolling admissions — apply early for the best chance of a place, per UNSW's own guidance",
    url: 'https://www.unsw.edu.au/study/international-students/admissions-info',
  ),

  UniversityEntry(
    name: 'Monash University',
    country: 'Australia',
    region: 'Australia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Group of Eight',
      'Largest Australian university',
      'Strong pharmacy and business',
      'Rolling admissions',
    ],
    aLevelReq: 'Course-dependent — check individual programme pages',
    ibReq:
        'Course-dependent — a minimum GPA equivalent of 6.0 out of 7.0 is generally required',
    qceNote:
        "ATAR requirements vary significantly by course — check Monash's official course guide for the specific programme.",
    satNote:
        'Not typically required — Monash primarily uses ATAR-equivalent international assessment.',
    keyFacts: [
      'Monash is the largest university in Australia by enrolment, offering 151 undergraduate courses across 10 faculties, and is a member of the prestigious Group of Eight',
      "Pharmacy is one of Monash's standout strengths among international applicants, alongside strong business and engineering programmes",
      "Admission is rolling with a general late-September deadline for the following year's intake — applying early is genuinely advantageous for popular courses",
      'Monash ranks 42nd in the world by QS and 54th by Times Higher Education, reflecting strong overall research output across disciplines',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        "Rolling admissions, with a general deadline of late September for the following year's intake",
    url: 'https://www.monash.edu/study/apply/international',
  ),

  UniversityEntry(
    name: 'Australian National University',
    country: 'Australia',
    region: 'Australia',
    tier: 'elite',
    profileGroup: 'gradesProfile',
    tags: [
      'Group of Eight',
      'Research-intensive',
      'Strong politics and international relations',
      'Transparent IB-to-ATAR conversion',
    ],
    aLevelReq:
        "Assessed via ANU's international-qualifications equivalency, mapping best subjects to a selection rank",
    ibReq:
        'ANU publishes indicative minimums: IB 30 converts to rank 80, IB 35 to rank 90, IB 40 to rank 96, IB 45 to rank 99.95 — program-specific minimums apply on top of these baseline conversions',
    qceNote:
        "ATAR/selection rank is the primary metric — ANU publishes one of the most transparent IB-to-rank conversion tables of any Australian university.",
    satNote:
        'Not central to admission; international qualifications are assessed on their own scales.',
    keyFacts: [
      "ANU's published IB-to-selection-rank tables give applicants unusually precise certainty about where they stand compared to most universities' vaguer guidance",
      'Meeting the minimum published requirement does not guarantee entry to genuinely competitive programmes — treat published minimums as a floor, not a target',
      "ANU is based in Canberra, Australia's capital, giving genuinely direct access to government, policy, and international affairs institutions for relevant degrees",
      'Particularly strong in politics, international relations, and the sciences, with a research-intensive culture even at undergraduate level',
    ],
    admissionsTest:
        'None required (program-specific criteria apply for some courses)',
    applicationDeadline:
        'International applicants apply directly on a rolling basis, generally well before semester start',
    url: 'https://study.anu.edu.au/apply',
  ),

  UniversityEntry(
    name: 'University of Queensland',
    country: 'Australia',
    region: 'Australia',
    tier: 'elite',
    profileGroup: 'gradesProfile',
    tags: [
      'Group of Eight',
      'Strong life sciences and biomedicine',
      'Guaranteed ATAR entry',
      'Large programme range',
    ],
    aLevelReq: 'Assessed via QTAC selection rank from best subjects',
    ibReq:
        'IB score converted to an ATAR-scale combined rank then to a QTAC selection rank; each programme publishes both ATAR and IB thresholds directly',
    qceNote:
        'Guaranteed entry to most programmes at published ATAR thresholds for domestic students; international students are assessed via the equivalent selection rank system rather than the domestic ATAR guarantee.',
    satNote:
        'Not central to admission; international qualifications are assessed on their own scales.',
    keyFacts: [
      'Home to the Institute for Molecular Bioscience and the Queensland Brain Institute, giving UQ genuine global recognition in biological and marine sciences specifically',
      'Medicine and Dentistry require additional testing (UCAT) and interviews beyond the standard ATAR/selection rank pathway',
      'TOEFL iBT requirement is 87 overall with minimum 19-21 in individual subscores',
      'UQ publishes transparent, program-specific ATAR and IB thresholds directly on course pages, making it easier than many universities to gauge your realistic chances',
    ],
    admissionsTest: 'UCAT for Medicine; none for most other programmes',
    applicationDeadline:
        'International applicants apply directly on a rolling basis for Semester 1 primary intake',
    url:
        'https://study.uq.edu.au/admissions/undergraduate/review-entry-requirements',
  ),

  UniversityEntry(
    name: 'Adelaide University',
    country: 'Australia',
    region: 'Australia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Group of Eight',
      'Guaranteed-entry model',
      'Recently merged institution',
      'Automatic international merit reductions',
    ],
    aLevelReq:
        'Accepted; course-specific benchmarks mapped to a selection rank',
    ibReq:
        'Minimum IB 24 points converted to an equivalent ATAR under the IB Recognition Scheme, plus prerequisite subjects at minimum grade 3 HL; competitive courses require significantly higher, around 36+',
    qceNote:
        'Base minimum ATAR of 50 (before adjustment factors) for guaranteed-entry eligibility on most programmes; Medicine requires a minimum ATAR of 90.',
    satNote:
        'Not central to admission; international qualifications are assessed on their own scales.',
    keyFacts: [
      'IMPORTANT: the University of Adelaide has merged with the University of South Australia to form the new "Adelaide University," which began teaching in 2026 — verify you are looking at current information since both the old and new institutional names may appear in search results',
      'Uses a transparent Guaranteed Entry score system where meeting the published ATAR threshold for a course guarantees an offer',
      'Automatic international merit tuition reductions are applied at the point of offer, without a separate scholarship application needed',
      'Medicine requires UCAT ANZ plus an interview in addition to the ATAR threshold',
    ],
    admissionsTest: 'UCAT ANZ for Medicine; none for most other programmes',
    applicationDeadline:
        'International direct applications are largely rolling — apply at least 3 months before your intended start date; quota courses like Medicine have earlier fixed deadlines',
    url:
        'https://www.adelaide.edu.au/study/international-students/how-to-apply/entry-requirements/',
  ),

  UniversityEntry(
    name: 'University of Auckland',
    country: 'New Zealand',
    region: 'Australia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "New Zealand's top-ranked university",
      'Only NZ university in global top 100',
      'Strong medicine and engineering',
      'Rank-score IB system',
    ],
    aLevelReq: 'AAA to A*A*A depending on subject',
    ibReq:
        'Minimum 24 points required for the base University Entrance standard; competitive programmes require significantly more, up to 38-45 points depending on the course',
    qceNote:
        'Auckland uses its own IB "rank score" system, where the rank score equals the IB total score directly (e.g. 27 IB points = rank score 27, maximum 45) — genuinely simpler than Australian ATAR-conversion systems.',
    satNote:
        'Not central to admission; assessed via A-Level, IB, or equivalent international qualifications directly.',
    keyFacts: [
      'Auckland is the only New Zealand university consistently ranked within the global top 100 (QS World University Rankings 2026: #65), making it the country\'s clear flagship institution',
      'Particularly strong in Medicine, Engineering, and Business, with major NZ employers like Air New Zealand and Fonterra recruiting heavily from its graduates',
      'The Undergraduate Targeted Admission Scheme (UTAS) offers an alternative entry pathway for eligible applicants with a rank score of 25+, useful for students slightly below standard competitive thresholds',
      "Auckland's location as New Zealand's largest and most internationally connected city gives real industry access, particularly for business and tech-focused students",
    ],
    admissionsTest:
        'Programme-specific requirements for portfolio, audition, or interview in some courses; none for most',
    applicationDeadline:
        "Check University of Auckland's official international admissions page for current-cycle deadlines",
    url:
        'https://www.auckland.ac.nz/en/study/applications-and-admissions/entry-requirements.html',
  ),

  UniversityEntry(
    name: 'Macquarie University',
    country: 'Australia',
    region: 'Australia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Strong speech pathology and cognitive science',
      'Sydney location',
      'Rising rankings',
      'Genuine research strength',
    ],
    aLevelReq:
        "Course-dependent, assessed via Macquarie's international-qualification equivalency",
    ibReq:
        'Course-dependent — competitive programmes typically expect 30-36+ points',
    qceNote:
        'ATAR typically in the low-to-mid 80s for general entry, higher for competitive programmes.',
    satNote:
        'SAT accepted as one qualification pathway alongside IB and A-Level results.',
    keyFacts: [
      'Macquarie is genuinely strong in Speech Pathology and Cognitive Science, fields where it holds a distinctive reputation beyond its overall QS ranking (#130 in 2026)',
      "Located in Sydney's northwest, Macquarie offers a somewhat more suburban, spread-out campus feel compared to UNSW or Sydney's inner-city locations",
      'The university has genuinely strong industry links through the Macquarie Park technology precinct directly adjacent to campus',
      'Macquarie is often a genuinely strong "second-tier" alternative to the Group of Eight for students who want research quality without the absolute top-tier selectivity',
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        "Check Macquarie's official international admissions page for current-cycle deadlines",
    url: 'https://www.mq.edu.au/study/admissions-pathways/how-to-apply',
  ),

  UniversityEntry(
    name: 'RMIT University',
    country: 'Australia',
    region: 'Australia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Leading art, design, and architecture',
      'Melbourne location',
      'Industry-embedded curriculum',
      'Strong technology and business',
    ],
    aLevelReq:
        "Course-dependent, assessed via RMIT's international-qualification equivalency",
    ibReq:
        'Course-dependent — competitive programmes typically expect 28-34+ points',
    qceNote:
        'ATAR requirements vary significantly by course — some pathway programmes accept a GPA of 3.0 plus SAT 1200, meaningfully more accessible than Go8 universities.',
    satNote:
        'SAT accepted, with some pathway programmes accepting scores around 1200 for students not meeting direct-entry thresholds.',
    keyFacts: [
      "RMIT is Melbourne's leading institution for Art, Design, and Architecture, alongside genuinely strong Technology and Business programmes",
      'The curriculum is deliberately industry-embedded, meaning coursework often connects directly to real industry projects and partnerships — genuinely useful for students prioritizing employability',
      "RMIT offers meaningfully more accessible entry pathways than Go8 universities for students who don't meet direct-entry thresholds, via foundation and pathway programmes",
      'QS World Ranking sits around #125-140 depending on the year, reflecting solid but not elite-tier prestige — a genuinely good fit for design/creative-focused students prioritizing programme strength over overall ranking',
    ],
    admissionsTest:
        'Course-dependent — creative/design programmes often require a portfolio',
    applicationDeadline:
        "Check RMIT's official international admissions page for current-cycle deadlines",
    url: 'https://www.rmit.edu.au/study-with-us/international-students',
  ),

  UniversityEntry(
    name: 'University of Technology Sydney',
    country: 'Australia',
    region: 'Australia',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Rising rapidly in rankings',
      'Strong data science and design',
      'Sydney location',
      'Modern, tech-forward campus',
    ],
    aLevelReq:
        "Course-dependent, assessed via UTS's international-qualification equivalency",
    ibReq:
        'Course-dependent — competitive programmes typically expect 26-34+ points',
    qceNote:
        'ATAR requirements vary by course; some pathway programmes accept GPA 3.0 plus SAT 1200, meaningfully more accessible than Go8 universities.',
    satNote:
        'SAT accepted, with some pathway programmes accepting scores around 1200 for students not meeting direct-entry thresholds.',
    keyFacts: [
      'UTS has risen rapidly in global rankings in recent years (QS #88 in 2026), a genuinely notable trajectory compared to more established Sydney institutions',
      'Particularly strong in Data Science and Design, with a modern, deliberately tech-forward campus and curriculum built around current industry needs',
      'UTS offers a genuinely distinctive alternative to Sydney and UNSW for students who want a more contemporary, less traditionally academic university culture',
      "Located centrally in Sydney, UTS offers strong access to the city's tech and creative industries for internships and post-graduation employment",
    ],
    admissionsTest: 'Course-dependent — check individual programme pages',
    applicationDeadline:
        "Check UTS's official international admissions page for current-cycle deadlines",
    url: 'https://www.uts.edu.au/study/international-students',
  ),

  // ── Europe ────────────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'ETH Zurich',
    country: 'Switzerland',
    region: 'Europe',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      'STEM only',
      'No SAT/ACT accepted',
      'German-taught',
      'Extremely low tuition',
    ],
    aLevelReq:
        'AAA including strong Maths, though direct admission paths vary by qualification type',
    ibReq:
        "38+ points required, with HL Mathematics Analysis & Approaches at 6 or 7 — this is a hard threshold for ETH specifically, higher than most Swiss universities' general 32-point minimum",
    qceNote:
        "ATAR typically in the low-to-mid 90s for competitive consideration, though ETH's core requirement is really the specific IB/qualification threshold above, not ATAR directly.",
    satNote:
        'ETH does NOT consider SAT or ACT scores at any level of admission — this is a genuinely unusual policy among elite technical universities.',
    keyFacts: [
      'ETH Zurich does not accept SAT or ACT scores under any circumstances — admission is based entirely on a recognized secondary diploma (like a strong IB result) or an entrance examination, unlike TU Munich or Bocconi which do accept SAT for some programmes',
      "Most Bachelor's programmes are taught in German, and non-German-speaking applicants must prove proficiency via TestDaF (minimum 4 in all sections) or Goethe-Zertifikat C1 (80+ points) before they can even apply",
      "Tuition is extraordinarily low — around CHF 1,460 per year — making ETH one of the best value elite STEM educations in the world despite Zurich's high cost of living",
      "ETH ranks among the world's top 10 universities and is particularly renowned in engineering, computer science, and physics — Einstein himself studied and later taught here",
    ],
    admissionsTest:
        'Entrance examination required unless direct admission qualifies via a recognized diploma (IB 38+, strong A-Levels, etc.)',
    applicationDeadline:
        "Typically 30 April for autumn semester entry — verify exact date on ETH's official admissions page",
    url: 'https://ethz.ch/en/studies/bachelor/application.html',
  ),

  UniversityEntry(
    name: 'Bocconi University',
    country: 'Italy',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'Top European business school',
      'English-taught',
      'Milan location',
      'Bocconi Test or SAT',
    ],
    aLevelReq:
        'A minimum of 3 full A-Levels required, with predicted grades in the A-B range — subjects like Economics, Maths, History, or Politics are particularly valued',
    ibReq:
        'A total score of at least 36 points is a reasonable target, with strong results in Mathematics, Economics, or related quantitative subjects specifically valued',
    qceNote:
        'ATAR context is less directly relevant here since Bocconi weighs the admission test score (55%) and 10th/11th grade average (45%) rather than a single national ranking system.',
    satNote:
        'SAT accepted as an alternative to the Bocconi Test — a score of 1450+ is considered strong, with 1500+ genuinely competitive for the most selective programmes.',
    keyFacts: [
      'Bocconi evaluates candidates on two elements: either an SAT/ACT score or the Bocconi Online Test (55% weighting), combined with the average grades from 10th and 11th grade specifically (45% weighting) — 12th grade/IB predicted grades are generally not included in this calculation',
      'Applying in the Early Session (September) rather than the Winter Session meaningfully improves scholarship chances, since funding is disproportionately awarded to early applicants',
      'All English-taught bachelor programmes (including the flagship BSc in International Economics and Management) require no Italian language proficiency — exams, seminars, and daily academic life run entirely in English',
      'Bocconi is consistently ranked among the top 5 European universities and top 10 globally for business, finance, economics, and management by QS and Financial Times rankings',
    ],
    admissionsTest:
        'SAT/ACT or the Bocconi Online Test required; LSAT required for Law specifically',
    applicationDeadline:
        'Early Session: September 2026 (results mid-November) / Winter Session: 25 November 2026 to 26 January 2027',
    url:
        'https://www.unibocconi.it/en/applying-bocconi/bachelor-and-law-programs/application-and-admissions/admissions',
  ),

  UniversityEntry(
    name: 'Trinity College Dublin',
    country: 'Ireland',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Ireland's top-ranked university",
      'Historic institution',
      'English-taught',
      'Strong tech industry links',
    ],
    aLevelReq:
        'Overall requirement varies by course — generally strong grades expected across relevant subjects, check individual course pages',
    ibReq:
        'Overall 60% minimum baseline, including grade 5 in six distinct recognised subjects (English, Mathematics, and another language required among them) — more competitive courses require meaningfully higher',
    qceNote:
        "ATAR typically in the low-to-mid 90s for competitive consideration, though Trinity evaluates via its own points/percentage system rather than a direct ATAR conversion.",
    satNote:
        'Not typically required — Trinity primarily evaluates via secondary school qualification results directly.',
    keyFacts: [
      'Trinity, founded in 1592, is Ireland\'s highest-ranked university (75th globally, QS 2026) and the 35th most international university in the world by Times Higher Education, with a genuinely global student body',
      'Trinity is located directly beside Dublin\'s "Silicon Docks" district, home to European headquarters for Meta, LinkedIn, Stripe, and HubSpot — genuinely useful proximity for students interested in tech industry internships or careers',
      'All programmes are taught in English, and all applicants (including native English speakers in some cases) must demonstrate English proficiency through a recognised qualification',
      "Trinity's alumni include Oscar Wilde, Samuel Beckett, and physicist Ernest Walton — the university has a genuine, longstanding reputation for producing original thinkers across humanities and sciences alike",
    ],
    admissionsTest:
        'None required beyond standard qualification scores and English proficiency; some courses may have additional requirements — check individual course pages',
    applicationDeadline:
        "Rolling admissions with course-specific deadlines — check Trinity's official international applicants portal for current-cycle dates",
    url:
        'https://www.tcd.ie/study/international/how-to-apply/entry-requirements.php',
  ),

  UniversityEntry(
    name: 'Technical University of Munich',
    country: 'Germany',
    region: 'Europe',
    tier: 'elite',
    profileGroup: 'subjectMastery',
    tags: [
      'World-leading engineering and tech',
      'Low tuition',
      'Industry-linked (BMW, Siemens, SAP)',
      'Language-specific programmes',
    ],
    aLevelReq:
        'Accepted as a higher-education entrance qualification, assessed for equivalence to the German Abitur — subject combination genuinely matters',
    ibReq:
        'Full IB Diploma accepted with a required subject and level combination, particularly Mathematics and Sciences for STEM programmes',
    qceNote:
        'Assessed via international-qualification equivalency rather than a direct ATAR conversion.',
    satNote: 'Not used in admissions decisions at TUM.',
    keyFacts: [
      "Language requirement is genuinely decisive: German-taught bachelor's programmes require C1-level German, while English-taught programmes require B2/C1 English — check which track a specific programme runs before applying",
      'Many programmes use a formal Aptitude Assessment (Eignungsfeststellungsverfahren) that can include an interview, separate from standard grade review',
      "Tuition is minimal — semester fees only for most students, though non-EU students may face newer additional fees, making this genuinely excellent value for elite-tier engineering education",
      'Indian applicants specifically need an APS (Akademische Prüfstelle) certificate as part of their application',
    ],
    admissionsTest:
        'Programme-specific Aptitude Assessment for some courses; no SAT/ACT used',
    applicationDeadline:
        'Winter-semester (main intake) applications typically close 15 May for EU applicants, earlier for non-EU — verify per programme',
    url: 'https://www.tum.de/en/studies',
  ),

  UniversityEntry(
    name: 'Sciences Po',
    country: 'France',
    region: 'Europe',
    tier: 'elite',
    profileGroup: 'holisticExcellence',
    tags: [
      'Social sciences and politics focus',
      'Multi-campus',
      'Interview-based admission',
      'Income-based tuition',
    ],
    aLevelReq:
        'Accepted via the International Admissions pathway, assessed on overall academic record with no fixed grade table',
    ibReq:
        'IB Diploma accepted via the International Admissions pathway; a strong academic record is expected, with no single published points cutoff',
    qceNote:
        'Assessed holistically via the International Admissions pathway rather than against an ATAR conversion.',
    satNote: 'Optional and supplementary only — not required for admission.',
    keyFacts: [
      'Which application route you use is determined by the type of secondary diploma you hold, not your nationality — check the correct pathway carefully',
      'Admission genuinely emphasizes argument, rhetoric, and reasoning ability through an interview-based process, rather than the US-style comprehensive CV of achievements',
      "Undergraduate admission is campus-specific — Sciences Po operates several regional campuses across France, each with its own character and focus",
      'Tuition is income-based, and the Émile Boutmy Scholarship specifically supports non-EU international students',
    ],
    admissionsTest: 'None required (interview is central to the process)',
    applicationDeadline:
        'International admissions pathway closes 10 March 2027, 11:59pm Paris time (rolling review — apply earlier for the earliest decisions)',
    url:
        'https://www.sciencespo.fr/admissions/en/undergraduate/foreign-secondary-schools/',
  ),

  UniversityEntry(
    name: 'University of Amsterdam',
    country: 'Netherlands',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Leading Dutch research university',
      'English-taught tracks',
      'Capped selective programmes',
      'Strong economics and business',
    ],
    aLevelReq:
        'Must be equivalent to Dutch VWO level, with programme-specific subject prerequisites such as Mathematics for Economics/Business',
    ibReq:
        'Full IB Diploma accepted as VWO-equivalent, with programme-specific subject and level requirements',
    qceNote:
        "Assessed for VWO-equivalence by the university's Central Admissions Office rather than against an ATAR conversion.",
    satNote: 'Not central to admission decisions.',
    keyFacts: [
      'EEA nationals with an IB diploma in eligible programmes are exempt from part of the standard application file and the €100 application fee',
      'Numerus fixus (capped enrolment) programmes — including Psychology, Business Administration, and Economics & Business Economics — have a firm 15 January deadline and a competitive selection procedure, distinct from the general rolling deadline',
      'UvA, founded in 1632, is genuinely strong in economics and business, with well-regarded English-taught undergraduate tracks',
      'Applications run through the national Studielink system rather than a UvA-specific portal',
    ],
    admissionsTest:
        'Selection procedure/test required for numerus fixus programmes; none for general admission',
    applicationDeadline:
        'Numerus fixus and selective programmes: 15 January 2027 / Non-EU visa applicants: 1 April 2027 / EU non-selective programmes: up to approximately 1 May 2027, via Studielink',
    url:
        'https://www.uva.nl/en/education/admissions/bachelors/applying-for-a-degree-programme.html',
  ),

  UniversityEntry(
    name: 'Sapienza University of Rome',
    country: 'Italy',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Largest university in Europe by enrollment',
      'Founded 1303',
      'Genuinely low tuition',
      'English-taught programme options',
    ],
    aLevelReq:
        'High school diploma equivalent to the Italian "Diploma di Maturità" required, assessed via qualification equivalency',
    ibReq:
        '30 points typical as a benchmark for competitive consideration; IB Diploma holders have their English proficiency requirement waived',
    qceNote:
        'ATAR context is not directly applicable — Sapienza assesses via qualification equivalency and (for some programmes) SAT scores rather than an ATAR conversion.',
    satNote:
        'SAT accepted for some programmes, with a minimum around 960 cited as competitive — genuinely accessible compared to many other European universities that accept SAT.',
    keyFacts: [
      'Sapienza, founded in 1303, is genuinely the largest university in Europe by enrollment, with over 120,000 students across an enormous range of disciplines from engineering and physics to humanities and medicine',
      "Tuition is genuinely low, especially compared to UK or US peer institutions, with fees scaled according to ISEE (Italy's income assessment system) — a real, structural affordability advantage for many international students",
      "A growing number of programmes are taught fully in English, including Engineering, Computer Science, Business Administration, Architecture, Psychology, and Data Sciences, alongside the university's much larger Italian-language offering",
      'Non-EU applicants requiring a visa face a genuinely structured, dated application window (typically December through May) — this timeline should be planned around carefully given visa processing requirements',
    ],
    admissionsTest:
        'Programme-dependent — mandatory pre-selection process for programmes taught in English',
    applicationDeadline:
        'EU/EU-equivalent applicants: until 31 July / Non-EU applicants requiring a visa: 22 December to 15 May, with Universitaly registration by 30 June — verify exact current-cycle dates',
    url: 'https://www.uniroma1.it/en/en/admissions',
  ),

  UniversityEntry(
    name: 'LUISS Guido Carli',
    country: 'Italy',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      'Elite Rome-based political science and economics university',
      'Genuine SAT + selection test combination',
      'Strong ties to Italian business and politics',
      'English-taught international programmes',
    ],
    aLevelReq:
        "Strong A-Level results expected, assessed alongside the university's selection process",
    ibReq:
        "Strong IB Diploma results expected, assessed alongside the university's selection process",
    qceNote:
        "ATAR context is not directly applicable — LUISS assesses primarily via SAT score and its own selection test rather than an ATAR conversion.",
    satNote:
        'SAT genuinely central to admission, with roughly 1200 cited as a reasonable competitive baseline and 1400+ competitive specifically for English-taught programmes.',
    keyFacts: [
      "LUISS is an elite private university in Rome with genuinely strong ties to Italian business and political institutions, distinct from Sapienza's much larger, more general public-university model",
      'Unlike Bocconi (which relies heavily on holistic profile review), LUISS places its own selection test meaningfully at the center of the admissions process for certain degrees — a strong SAT score alone does not guarantee the outcome',
      'English-language programmes include International Management, Economics and Business, and Political Science, with SAT/selection-test weighting genuinely varying between faculties and degree types',
      'LUISS is one of five Italian universities (alongside Bocconi, Bologna, Politecnico di Milano, and Università Cattolica) most commonly targeted by international students specifically seeking SAT-based Italian admission pathways',
    ],
    admissionsTest:
        'SAT plus university-specific selection test, weighted differently depending on the programme',
    applicationDeadline:
        "Check LUISS's official international admissions page for current-cycle deadlines",
    url: 'https://www.luiss.edu/admission',
  ),

  UniversityEntry(
    name: 'Humboldt University of Berlin',
    country: 'Germany',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Birthplace of the "Humboldtian model"',
      '29 Nobel laureates',
      'Genuinely tuition-free public model',
      'Strong humanities and natural sciences',
    ],
    aLevelReq:
        'Strong A-Level results generally accepted as equivalent to the German Abitur; verify equivalency status through uni-assist',
    ibReq:
        '33 points typical as a benchmark for competitive admission consideration; full IB Diploma is generally considered equivalent to the Abitur, so most IB holders skip the mandatory Studienkolleg preparatory year required for less-equivalent qualifications',
    qceNote:
        'ATAR context is not directly applicable — Humboldt assesses via qualification equivalency to the German Abitur, plus SAT/ACT where applicable, rather than an ATAR conversion.',
    satNote:
        "SAT score between 970-1200 (or ACT 17-25) cited as a general competitive range for applicants whose qualification isn't automatically Abitur-equivalent.",
    keyFacts: [
      "IMPORTANT: applicants whose secondary qualification is NOT automatically considered equivalent to the German Abitur (which includes most 12th-grade-only qualifications, like many Indian state boards) must complete a one-year Studienkolleg preparatory programme and pass the Feststellungsprüfung exam before beginning a Bachelor's degree — IB Diploma holders are generally exempt from this requirement, a genuinely significant practical distinction",
      "Following the German public university model, Humboldt charges no tuition fees for most Bachelor's and consecutive Master's programmes — only a modest semester contribution fee (around €355) covering administrative services and public transport access",
      'Founded in 1810, Humboldt is renowned as the birthplace of the "Humboldtian model" of higher education, which integrates research and teaching as a unified academic philosophy — a genuinely influential idea that shaped university design worldwide',
      "The university boasts 29 Nobel laureates among its faculty and alumni, with particular strength in Humanities, Social Sciences, and Natural Sciences, and ranks among Europe's top 50 universities by Times Higher Education",
    ],
    admissionsTest:
        'None universally required — Studienkolleg preparatory year required for applicants without an Abitur-equivalent qualification (IB Diploma holders generally exempt)',
    applicationDeadline:
        "Check Humboldt University of Berlin's official international admissions page for current-cycle deadlines",
    url: 'https://www.hu-berlin.de/en/studies',
  ),

  UniversityEntry(
    name: 'Université Paris-Saclay',
    country: 'France',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'subjectMastery',
    tags: [
      'Genuine science and engineering research powerhouse',
      'Extremely low tuition',
      'Founded 2015 from institution merger',
      'Rapidly rising global rankings',
    ],
    aLevelReq:
        "Accepted via the DAP (Demande d'Admission Préalable) preliminary admission process for non-French/European baccalaureate holders",
    ibReq:
        '30 points typical as a benchmark for competitive admission consideration',
    qceNote:
        'ATAR context is not directly applicable — Paris-Saclay assesses via the French DAP admissions process and SAT scores rather than an ATAR conversion.',
    satNote:
        'SAT accepted, with an average admitted score around 1150 and a middle-50% range of roughly 1050-1250 — genuinely accessible compared to many other European universities requiring SAT.',
    keyFacts: [
      'Paris-Saclay, established in 2015 by merging several top French institutions and research centres, has rapidly climbed global rankings (#69 QS World University Rankings) despite being a genuinely young institution',
      'Tuition is remarkably low by international standards — as low as €170 per year for certain programmes, reflecting the French public university funding model',
      "Non-French/European baccalaureate holders must complete a Preliminary Request for Admission (Demande d'Admission Préalable, or DAP), submitted between November and January the year before intended entry — a genuinely important, dated process to plan around carefully",
      'The university genuinely excels in Science, Engineering, and Innovation, bringing together multiple grande école-style institutions and research centres under one collaborative academic umbrella spanning 1,345 hectares',
    ],
    admissionsTest:
        'None universally required — DAP preliminary admission process for non-French/European baccalaureate holders',
    applicationDeadline:
        "DAP submission window: November to January the year prior to intended entry — verify exact current-cycle dates via the Ministry's official portal",
    url:
        'https://www.universite-paris-saclay.fr/en/admission/international-students',
  ),

  UniversityEntry(
    name: 'Charles University',
    country: 'Czech Republic',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "One of Europe's oldest universities (founded 1348)",
      'Genuinely precise, published SAT/IB thresholds',
      'Top 1-2% globally ranked',
      'Strong medicine and sciences',
    ],
    aLevelReq:
        'Accepted with automatic recognition for applicants who completed secondary education abroad, subject to equivalency documentation',
    ibReq:
        'Programme-specific, with genuinely precise published thresholds — for example, Mathematics & Physics requires a minimum 6 in IB Mathematics: Analysis (or equivalent AP/SAT/ACT scores)',
    qceNote:
        'ATAR context is not directly applicable — Charles University assesses via qualification equivalency and SAT/ACT/IB scores rather than an ATAR conversion.',
    satNote:
        'For the Faculty of Mathematics and Physics specifically, a minimum SAT Total Score of 1250 (including 720+ in Math) or ACT Composite of 26 (including 32+ in Math) is required — genuinely precise published thresholds rather than vague estimates. Requirements vary by faculty.',
    keyFacts: [
      'Charles University, founded in 1348, is one of the oldest universities in Europe in continuous operation, and consistently ranks among the top 1-2% of universities worldwide',
      'The university publishes genuinely unusually precise, faculty-specific admission thresholds — for example, English proficiency alone has 15+ distinct accepted test options with exact minimum scores listed (IELTS 6.5, TOEFL iBT 85, SAT EBRW 550, etc.)',
      'Secondary school graduation certificates from Slovakia, Poland, Hungary, and Slovenia are automatically recognized in the Czech Republic without further official processing — a genuinely convenient regional recognition arrangement for students from those specific countries',
      'With 17 faculties spanning medicine, law, humanities, and sciences, and over 50,000 students, Charles University offers genuine breadth alongside its historic prestige',
    ],
    admissionsTest:
        'Faculty-specific — SAT/ACT/AP/IB thresholds vary by programme; check individual faculty pages',
    applicationDeadline:
        'Faculty of Mathematics and Physics: documents due by 30 June 2027 (30 September 2027 absolute latest) — deadlines vary by faculty, verify per programme',
    url: 'https://www.cuni.cz/UKEN-1.html',
  ),

  UniversityEntry(
    name: 'Jagiellonian University',
    country: 'Poland',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Poland's oldest and most prestigious university",
      'Founded 1364',
      'English-taught international programmes',
      'Genuine interview fallback for language proof',
    ],
    aLevelReq:
        'Accepted, alongside secondary school diploma and maturity certificate equivalency review',
    ibReq:
        'Accepted (full IB Diploma or European Baccalaureate certificate), alongside standard admission review',
    qceNote:
        'ATAR context is not directly applicable — Jagiellonian assesses via qualification equivalency rather than an ATAR conversion.',
    satNote:
        'Not the primary admission criterion; assessed via secondary qualification and English proficiency documentation instead.',
    keyFacts: [
      "Jagiellonian University, founded in 1364, is Poland's oldest university and one of the oldest in Europe, with a genuinely long and continuous academic tradition",
      'Candidates without a language proficiency certificate at application time are invited for a genuine interview to verify English proficiency directly — achieving at least 60% of the total interview points is required to pass, a real fallback pathway for students without a formal test score in hand',
      'The university requires B2-level English proficiency (per Polish Minister of Education decree) for programmes taught in English, with a specific list of approved certificates published directly by the university',
      "Notable alumni include astronomer Nicolaus Copernicus and Pope John Paul II, reflecting the university's genuine, centuries-deep role in Polish and European intellectual history",
    ],
    admissionsTest:
        'None required beyond standard qualification review; English proficiency interview available as a fallback for those without a formal test certificate',
    applicationDeadline:
        "Check Jagiellonian University's official international admissions page for current-cycle deadlines",
    url: 'https://en.uj.edu.pl/en_GB/admission',
  ),

  UniversityEntry(
    name: 'Babeș-Bolyai University',
    country: 'Romania',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Romania's largest and top-ranked university",
      'Genuinely multilingual (5 languages of instruction)',
      'Strong research reputation in the Balkans',
      'Transylvania location',
    ],
    aLevelReq:
        'Accepted, assessed alongside official high school transcript and equivalency review',
    ibReq:
        '24 points typical as a benchmark for competitive admission consideration',
    qceNote:
        'ATAR context is not directly applicable — Babeș-Bolyai assesses via secondary qualification equivalency rather than an ATAR conversion.',
    satNote:
        'Not typically the primary admission criterion; assessed via secondary qualification transcript and English proficiency documentation instead.',
    keyFacts: [
      "Babeș-Bolyai is genuinely Romania's largest and most highly-ranked university, formed in 1959 from the merger of Cluj-Napoca's Romanian- and Hungarian-language universities, tracing roots back to 1581",
      "The university offers programmes across five distinct languages of instruction — Romanian, Hungarian, German, English, and French — a genuinely unusual linguistic breadth, with 11 English-taught Bachelor's programmes specifically among its 40 total English-language offerings",
      'Consistently ranked first in Romania for research (2002-2011) and first among Balkan-region universities by multiple independent international rankings bodies, reflecting real, sustained academic strength beyond just size',
      'International applicants should note the admission process involves both university-level review AND a separate Ministry of Education recognition step (echivalarea studiilor), which can take 30-40 days after initial university acceptance — a genuinely important extra timeline consideration',
    ],
    admissionsTest:
        'None universally required — check individual programme pages',
    applicationDeadline:
        'Registration period typically runs 1 April to 19 August, with early registration genuinely recommended given the multi-step Ministry recognition process',
    url: 'https://infoadmitere.ubbcluj.ro/en/internationalstudents/',
  ),

  UniversityEntry(
    name: 'Comenius University Bratislava',
    country: 'Slovakia',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Slovakia's largest and oldest university",
      'WHO-recognized Medicine programme',
      'Genuinely international student body',
      'Founded 1919',
    ],
    aLevelReq:
        'Accepted, assessed alongside official high school transcript and university entrance exam where applicable',
    ibReq:
        'Accepted, assessed alongside official high school transcript and university entrance exam where applicable',
    qceNote:
        'ATAR context is not directly applicable — Comenius assesses via secondary qualification percentage and entrance exam rather than an ATAR conversion.',
    satNote:
        'Not typically required; assessed via secondary qualification, entrance exam, and English proficiency documentation for non-native speakers.',
    keyFacts: [
      "Comenius University, founded in 1919, is genuinely Slovakia's largest and most prestigious university, playing a pivotal role in the country's higher education landscape",
      "The Faculty of Medicine's General Medicine and Dentistry programmes are approved by the (UK) General Medical Council pathway recognition and recognized by the WHO, taught fully in English — a genuinely credible option for international medical students",
      'The university welcomes a genuinely diverse international community, with students from Germany, Austria, Ukraine, Norway, Iceland, Iran, and Spain among others, reflecting real geographic breadth',
      'Comenius offers Slovak language courses specifically for non-Slovak-speaking international students, alongside dormitory accommodation and dedicated orientation and counseling services — a genuinely structured international-student support system',
    ],
    admissionsTest:
        'University entrance exam for some faculties (notably Medicine); check individual faculty pages',
    applicationDeadline:
        "Check Comenius University's official international admissions page for current-cycle deadlines",
    url: 'https://uniba.sk/en/',
  ),

  UniversityEntry(
    name: 'Taras Shevchenko National University of Kyiv',
    country: 'Ukraine',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Ukraine's oldest and most prestigious university",
      'Founded 1834',
      'Genuinely broad academic range',
      'Important: verify current operating status before applying',
    ],
    aLevelReq:
        'Accepted, assessed alongside official high school certificate and required visa/consular documentation',
    ibReq:
        '24 points typical as a benchmark for competitive admission consideration',
    qceNote:
        'ATAR context is not directly applicable — Taras Shevchenko assesses via secondary qualification equivalency rather than an ATAR conversion.',
    satNote:
        'Not typically the primary admission criterion; assessed via secondary qualification, visa documentation, and Ukrainian-translated paperwork.',
    keyFacts: [
      "IMPORTANT: given the ongoing war in Ukraine, prospective applicants should verify the university's current operating status, format of instruction (in-person vs. remote), and Ministry of Foreign Affairs travel advisories directly and carefully before pursuing an application — this entry reflects the university's historical academic standing and standard pre-conflict admissions structure, not a current-conditions guarantee",
      "Founded in 1834, Taras Shevchenko National University of Kyiv is genuinely Ukraine's oldest and most prestigious university, with a historically broad academic offering spanning sciences, humanities, law, and more",
      'The standard international application process requires a genuinely extensive document package, including a formal visa invitation letter, health certificate, liability insurance contract, and Ukrainian-translated paperwork — a more involved administrative process than most universities in this directory',
      "Given the current situation, students genuinely interested in Ukrainian higher education should contact the university's international admissions office directly for the most current, accurate information before beginning any application process",
    ],
    admissionsTest: 'None universally required beyond standard document review',
    applicationDeadline:
        "Contact the university's international admissions office directly for current-cycle status and deadlines given the current situation",
    url: 'https://knu.ua/en',
  ),

  UniversityEntry(
    name: 'Eötvös Loránd University',
    country: 'Hungary',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Hungary's top-ranked university",
      'IB legally recognized as equivalent to Hungarian graduation',
      '100+ English-taught degree programmes',
      'Central European location with low cost of living',
    ],
    aLevelReq:
        'Accepted, assessed alongside official high school transcript and statement of purpose',
    ibReq:
        'IB graduation certificates are legally recognized in Hungary as equivalent to Hungarian secondary graduation certificates — a genuinely favorable, legislated equivalency rather than a case-by-case review',
    qceNote:
        'ATAR context is not directly applicable — ELTE assesses via secondary qualification equivalency rather than an ATAR conversion.',
    satNote:
        'Not typically the primary admission criterion; average admitted SAT sits around 1050 where reported, though most programmes assess via transcript and English proficiency instead.',
    keyFacts: [
      'Hungarian legislation specifically states that IB graduation certificates are equivalent to Hungarian secondary graduation certificates — a genuinely favorable, legally codified recognition rather than requiring case-by-case equivalency review',
      'ELTE (Eötvös Loránd University) offers over 100 degree programmes taught entirely in English to a genuinely international community of 5,300+ international students, with diplomas acknowledged worldwide and credits transferable across the EU',
      'Budapest offers a genuinely lower cost of living than most Western European capitals, while providing convenient, affordable travel access to Vienna, Prague, and other Central European cities during academic breaks',
      "As Hungary's top-ranked university, ELTE is accredited by the Hungarian Accreditation Committee and participates in joint degree programmes with other European universities as part of various academic consortia",
    ],
    admissionsTest:
        'None universally required — check individual programme pages',
    applicationDeadline:
        "Check ELTE's official international admissions portal for current-cycle deadlines",
    url: 'https://apply.elte.hu/',
  ),

  UniversityEntry(
    name: 'University of Ljubljana',
    country: 'Slovenia',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Slovenia's largest and oldest university",
      'Founded 1919',
      'Genuinely underrated, safe student city',
      'Regional Western Balkans scholarship access',
    ],
    aLevelReq:
        'Accepted, assessed alongside official high school transcript and university entrance exam',
    ibReq:
        '24 points typical as a benchmark for competitive admission consideration',
    qceNote:
        'ATAR context is not directly applicable — University of Ljubljana assesses via secondary qualification equivalency to the Slovenian matura certificate rather than an ATAR conversion.',
    satNote:
        'Not typically the primary admission criterion; assessed via secondary qualification, university entrance exam, and English proficiency documentation.',
    keyFacts: [
      "The Faculty of Economics and Business (FELU) is particularly well-regarded for its English-medium programmes, alongside other genuinely strong English-taught Master's offerings in computer science, electrical engineering, and social sciences",
      "Ljubljana is genuinely one of Europe's most underrated student cities — compact, walkable, extremely safe, with a largely car-free city center and easy access to skiing (45 minutes to Krvavec), the Adriatic coast (2 hours to Piran), and the Italian and Austrian borders",
      'The Public Scholarship, Development, Disability and Maintenance Fund of Slovenia offers a genuine, substantial scholarship (€9,600/year for living expenses) specifically for candidates from Western Balkan countries — Bosnia and Herzegovina, Montenegro, Kosovo, North Macedonia, and Serbia',
      'Monthly living costs average a genuinely reasonable €600-900 for a European capital, and applicants requiring a secondary school diploma equivalency should note Slovenia specifically compares foreign qualifications against its own matura certificate, typically awarded after 13 years of schooling',
    ],
    admissionsTest:
        'University entrance exam for some programmes; check individual programme pages',
    applicationDeadline:
        "Check University of Ljubljana's official international admissions page for current-cycle deadlines and enrolment limitations for non-EU citizens specifically",
    url: 'https://www.uni-lj.si/en/study/international-students',
  ),

  UniversityEntry(
    name: 'University of Belgrade',
    country: 'Serbia',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Serbia's oldest and largest university",
      'Founded 1808',
      'Genuinely enormous student body (94,000+)',
      'Strong regional Balkans academic network',
    ],
    aLevelReq:
        'Accepted, assessed alongside official high school transcript and language proficiency requirements',
    ibReq:
        '24 points typical as a benchmark for competitive admission consideration',
    qceNote:
        'ATAR context is not directly applicable — University of Belgrade assesses via secondary qualification equivalency rather than an ATAR conversion.',
    satNote:
        'Not typically the primary admission criterion; assessed via secondary qualification and language proficiency (Serbian or the language of instruction for the chosen programme) instead.',
    keyFacts: [
      'Founded in 1808, University of Belgrade is genuinely one of the oldest universities in Southeastern Europe, and with over 94,000 students is also genuinely one of the largest universities on this entire list',
      "The university is part of UniAdrion, a formal academic network spanning Italy, Greece, Slovenia, Albania, Croatia, Serbia, Montenegro, and Bosnia & Herzegovina, enabling genuine joint Master's programmes, summer schools, and cross-border research collaboration",
      "Notable alumni include artists, writers, and religious leaders across multiple fields, reflecting the university's genuinely broad academic and cultural influence across the Balkans region specifically",
      'Faculties are organized into four broad categories — Social Sciences and Humanities, Medical Sciences, Natural Sciences and Mathematics, and Technological Sciences — offering genuine breadth across nearly every major academic discipline',
    ],
    admissionsTest:
        'None universally required — language proficiency in Serbian (or programme language of instruction) required',
    applicationDeadline:
        "Check University of Belgrade's official international admissions page for current-cycle deadlines",
    url: 'https://www.bg.ac.rs/en/',
  ),

  UniversityEntry(
    name: 'University of Zagreb',
    country: 'Croatia',
    region: 'Europe',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      'Oldest and largest university in Southeastern Europe',
      'Founded 1669',
      'Genuinely broad academic range',
      'Growing English-taught programme offering',
    ],
    aLevelReq:
        'Accepted, assessed alongside official high school transcript and equivalency review',
    ibReq:
        '24 points typical as a benchmark for competitive admission consideration',
    qceNote:
        'ATAR context is not directly applicable — University of Zagreb assesses via secondary qualification equivalency rather than an ATAR conversion.',
    satNote:
        'Not typically the primary admission criterion; assessed via secondary qualification transcript and English proficiency documentation (TOEFL 60+ typical minimum).',
    keyFacts: [
      'University of Zagreb, established in 1669, is genuinely the oldest and largest university in both Croatia and Southeastern Europe, with a centuries-deep academic tradition',
      'The university offers a genuinely wide range of programmes across nearly every major academic discipline, fostering both undergraduate teaching and serious research output',
      "Croatia's EU membership means genuine, structured recognition pathways for qualifications from other EU/EEA countries, alongside a defined equivalency process for qualifications from further afield",
      "Zagreb offers a genuinely lower cost of living than most Western European capitals, while still providing central access to the rest of Europe via Croatia's EU membership and Schengen-area travel",
    ],
    admissionsTest:
        'None universally required — check individual programme pages',
    applicationDeadline:
        "Check University of Zagreb's official international admissions page for current-cycle deadlines",
    url: 'https://www.unizg.hr/homepage/study-in-zagreb/',
  ),

  UniversityEntry(
    name: 'Ss. Cyril and Methodius University in Skopje',
    country: 'North Macedonia',
    region: 'Europe',
    tier: 'solid',
    profileGroup: 'gradesProfile',
    tags: [
      "North Macedonia's oldest and largest university",
      'Founded 1949',
      'State-regulated recognition process',
      'Genuinely low cost of living',
    ],
    aLevelReq:
        "Accepted, but must undergo official recognition by North Macedonia's Ministry of Education and Science before enrollment",
    ibReq:
        "Accepted, but must undergo official recognition by North Macedonia's Ministry of Education and Science before enrollment",
    qceNote:
        'ATAR context is not directly applicable — UKIM assesses via a state-regulated secondary qualification recognition process rather than an ATAR conversion.',
    satNote:
        'IMPORTANT: UKIM does NOT accept SAT scores as part of its standard state-regulated admissions process — this is a genuinely different model from most other universities in this directory, which do incorporate SAT as one accepted pathway.',
    keyFacts: [
      "UKIM, founded in 1949, is North Macedonia's oldest and largest public university, with 23 faculties spanning nearly every academic field, named after the 9th-century Byzantine missionaries Cyril and Methodius",
      "International applicants must have their secondary school diploma officially recognized by North Macedonia's Ministry of Education and Science BEFORE enrollment can proceed — this recognition step, not a standardized test score, is the central gatekeeper of the admissions process",
      'The primary language of instruction is Macedonian, so genuine language proficiency (or a foundation year) is a real practical consideration for most international applicants, distinct from the many English-taught options elsewhere in this directory',
      'Skopje offers a genuinely low cost of living compared to most other European study destinations, making UKIM a real, budget-conscious option for students prioritizing affordability within Europe',
    ],
    admissionsTest:
        'None universally required — SAT explicitly NOT accepted; official secondary qualification recognition by the Ministry of Education and Science required instead',
    applicationDeadline:
        'Application window typically runs from 19 August to 29 September — verify exact current-cycle dates directly with the university',
    url: 'https://ukim.edu.mk/en',
  ),

  // ── Africa ────────────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'University of Cape Town',
    country: 'South Africa',
    region: 'Africa',
    tier: 'strong',
    profileGroup: 'holisticExcellence',
    tags: [
      "Africa's highest-ranked university",
      'Genuine international admissions pathway',
      'Diverse global student body',
      'Strong across most subjects',
    ],
    aLevelReq:
        'Strong A-Level results expected, assessed as part of a holistic international admissions process',
    ibReq:
        'Full IB Diploma required (pass required, not just partial completion); a minimum score around 30 is a reasonable competitive target, considered holistically alongside the rest of the application',
    qceNote:
        "ATAR context is less directly applicable — UCT assesses via A-Level, IB, or equivalent international qualifications through its own holistic international admissions process rather than an ATAR conversion.",
    satNote:
        'Not the primary admission criterion for most programmes; UCT evaluates chiefly via A-Level, IB Diploma, or other recognized international qualifications alongside English proficiency (TOEFL iBT 88+ or IELTS 7.0+ for non-native English speakers).',
    keyFacts: [
      'UCT is consistently ranked the highest-performing university in Africa across major global rankings (QS, Times Higher Education), making it a genuinely credible option for students who want strong academics with a distinctly African context',
      'The university has a genuinely large and diverse international community — roughly 29,000 students total, drawn from all over South Africa and over 100 countries worldwide',
      "UCT's dedicated International Academic Programmes Office (IAPO) provides real, structured support for international applicants navigating visas, tuition, and orientation, reflecting a mature, well-established international admissions infrastructure",
      "Set on a stunning campus beneath Devil's Peak on the slopes of Table Mountain, UCT offers a genuinely distinctive setting alongside strong academics across Science, Engineering, Commerce, and Humanities",
    ],
    admissionsTest:
        'None universally required — assessed via A-Level/IB/equivalent qualifications plus English proficiency test',
    applicationDeadline:
        "Check UCT's official international applicants page for current-cycle deadlines",
    url: 'https://uct.ac.za/students/applications/international-applicants',
  ),

  // ── South America ─────────────────────────────────────────────────────────
  UniversityEntry(
    name: 'Pontificia Universidad Católica de Chile',
    country: 'Chile',
    region: 'South America',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Latin America's leading university",
      'Genuine international admissions track',
      'Spanish-taught (most programmes)',
      'Catholic-founded, broad academic range',
    ],
    aLevelReq:
        "Accepted via the university's dedicated international student admission track, which bypasses Chile's national PAES exam requirement",
    ibReq:
        "Accepted via the university's dedicated international student admission track, as an alternative to the national PAES exam",
    qceNote:
        "ATAR context is not directly applicable — UC Chile assesses international applicants through its own dedicated admissions track using IB, A-Level, or SAT results in place of Chile's domestic PAES exam.",
    satNote:
        "SAT accepted as one of several qualifying international standardized tests for the university's dedicated international student admission track, bypassing the need to sit Chile's national PAES exam.",
    keyFacts: [
      "UC Chile maintains a genuine, dedicated international admissions track distinct from its domestic Chilean pathway, allowing applicants educated outside Chile to apply using SAT or IB Diploma results instead of the national PAES exam most Chilean students must take",
      'Most undergraduate programmes are taught in Spanish, so genuine Spanish language proficiency is expected for the bulk of degree offerings — a small number of English-taught options and exchange pathways exist for exceptions',
      'Consistently ranked among the top 1-2 universities in Latin America across QS and other major rankings, UC Chile is genuinely one of the most credible options on the continent for ambitious students',
      'Engineering applicants specifically may be required to complete an intensive pre-semester Spanish language course before beginning regular coursework, worth factoring into application planning timelines',
    ],
    admissionsTest:
        "SAT or IB accepted via the international admissions track in place of Chile's domestic PAES exam",
    applicationDeadline:
        "Check UC Chile's official international admissions page for current-cycle deadlines, since the international track timeline differs from the domestic Chilean cycle",
    url: 'https://www.uc.cl/en/',
  ),

  UniversityEntry(
    name: 'Instituto Tecnológico Autónomo de México (ITAM)',
    country: 'Mexico',
    region: 'South America',
    tier: 'strong',
    profileGroup: 'gradesProfile',
    tags: [
      "Mexico's elite economics and finance school",
      'Genuine international admissions pathway',
      'Small, highly selective',
      'Strong scholarship support',
    ],
    aLevelReq:
        "Accepted via ITAM's international access pathway, assessed alongside secondary school qualification",
    ibReq:
        'Accepted; IB course credit accreditation is available once formally admitted and enrolled, subject to department head approval and the qualifying score stipulated by ITAM',
    qceNote:
        'ATAR context is not directly applicable — ITAM assesses international applicants via SAT scores and secondary qualification directly rather than an ATAR conversion.',
    satNote:
        "SAT (or GRE/GMAT for graduate study) accepted directly as part of ITAM's dedicated International Access pathway, sent straight from the testing agency to the university.",
    keyFacts: [
      "ITAM maintains a genuine, documented International Access pathway (dreamers.itam.mx) specifically for non-Mexican applicants, accepting SAT scores sent directly from the testing agency rather than requiring Mexico's national exams",
      'ITAM is genuinely one of Mexico\'s most prestigious and selective private universities, with a sharp focus on Economics, Finance, Law, and Data-related fields — not a broad general university',
      'Despite being a private elite institution with tuition exceeding one million Mexican pesos for a full degree, roughly one in three students receives some form of scholarship support, worth investigating before ruling ITAM out on cost alone',
      "ITAM's flexible curriculum allows students to combine undergraduate programmes to earn a second degree with an average of just two additional semesters of study, a genuinely distinctive academic structure",
    ],
    admissionsTest:
        'SAT (or GRE/GMAT for graduate programmes) required via the International Access pathway',
    applicationDeadline:
        "Check ITAM's official International Access page for current-cycle deadlines",
    url: 'http://dreamers.itam.mx/',
  ),
];

const kUniversityRegions = <String>[
  'UAE',
  'UK',
  'USA',
  'Canada',
  'Australia',
  'Singapore',
  'Asia',
  'Europe',
  'Africa',
  'South America',
];

UniversityEntry? findUniversityByName(String? name) {
  if (name == null || name.isEmpty) return null;
  for (final u in kUniversities) {
    if (u.name == name) return u;
  }
  return null;
}
