class CompetitionEntry {
  final String name;
  final String organizer;
  final String category;
  final String categoryKey;
  final DateTime deadline;
  final String description;
  final String url;
  final String ageRange;
  final String cost;
  final bool inviteOnly;
  final String eligibility;
  final List<String> prepTips;

  CompetitionEntry({
    required this.name,
    required this.organizer,
    required this.category,
    required this.categoryKey,
    required this.deadline,
    required this.description,
    required this.url,
    required this.ageRange,
    required this.cost,
    this.inviteOnly = false,
    this.eligibility = '',
    this.prepTips = const [],
  });

  bool get isPast => deadline.isBefore(DateTime.now());
  bool get isClosing => !isPast && daysUntil <= 7;
  bool get isUrgent => !isPast && daysUntil <= 30;
  int get daysUntil => deadline.difference(DateTime.now()).inDays;
}

final kCompetitions = <CompetitionEntry>[
  CompetitionEntry(
    name: 'ICSC - International Computer Science Competition',
    organizer: 'ICSC',
    category: 'Computer Science',
    categoryKey: 'computerScience',
    deadline: DateTime(2026, 7, 5),
    description:
        'Three-round global CS competition with conceptual and programming problems. Qualification is free.',
    url: 'https://icscompetition.org/en/',
    ageRange: 'All school & university students',
    cost: 'Free (Qualification) · €15 (Pre-Final)',
  ),
  CompetitionEntry(
    name: 'G42 Advanced Technologies Art Award',
    organizer: 'ADMAF & G42',
    category: 'Arts & Technology',
    categoryKey: 'arts',
    deadline: DateTime(2026, 8, 14),
    description:
        'Create original visual art integrating advanced technologies. Winner receives AED 50,000 and a showcase at Abu Dhabi Festival 2027. Open to Emirati and UAE-based artists aged 18 and over.',
    url: 'https://admaf.org/award/g42-advanced_technology-arts-award/',
    ageRange: 'UAE residents · 18 and above',
    cost: 'Free',
  ),
  CompetitionEntry(
    name: 'Breakthrough Junior Challenge',
    organizer: 'Breakthrough Prize Foundation',
    category: 'Science',
    categoryKey: 'science',
    deadline: DateTime(2026, 9, 15),
    description:
        'A worldwide science communication competition asking high school students to explain a scientific concept in life sciences, physics, or mathematics through a short, original video (up to 2 minutes) that is clear, engaging, and creative.',
    url: 'https://breakthroughjuniorchallenge.org/',
    ageRange: '13-18 years old',
    cost: 'Free to enter',
    eligibility:
        'Students must be at least 13 and no older than 18 by the competition\'s specified date range. Open internationally, not restricted to any single country.',
    prepTips: [
      'This is a communication challenge, not a research challenge — clarity, originality, and creativity matter more than technical complexity, so focus on making a concept genuinely understandable, not impressively complicated',
      'The main prize is a genuinely substantial \$250,000 post-secondary scholarship, with additional prizes for the winning student\'s teacher (\$50,000) and school (\$100,000 science lab) — a rare structure that rewards the whole educational ecosystem, not just the student',
      'Pick a concept you can explain with a strong visual or narrative hook within 2 minutes — judges review an enormous volume of entries, so the first 15 seconds genuinely matter for holding attention',
    ],
  ),
  CompetitionEntry(
    name: 'UOWD × Media Team Film Festival',
    organizer: 'University of Wollongong Dubai',
    category: 'Film & Media',
    categoryKey: 'arts',
    deadline: DateTime(2026, 9, 30),
    description:
        "Short film or advertising short on the theme 'This Wasn't The Plan'. Prizes up to AED 40,000.",
    url: 'https://www.uowdubai.ac.ae/film-festival',
    ageRange: 'High school & university students',
    cost: 'Free',
  ),
  CompetitionEntry(
    name: 'IYEC - International Youth Environmental Challenge',
    organizer: 'IYEC',
    category: 'Environmental Science',
    categoryKey: 'science',
    deadline: DateTime(2026, 11, 1),
    description:
        'Submit an environmental project - essay, video, or creative media - addressing a local challenge.',
    url: 'https://www.globalenvironmentchallenge.org/',
    ageRange: 'Youth 18 and under',
    cost: 'Free',
  ),
  CompetitionEntry(
    name: 'Global Academic Championship',
    organizer: 'Oxford International Education',
    category: 'Academic',
    categoryKey: 'general',
    deadline: DateTime(2027, 3, 29),
    description:
        'UK-based school-team competition covering debate, public speaking, and strategic challenges.',
    url:
        'https://www.oxfordinternationaljuniors.com/global-academic-championship/',
    ageRange: 'Ages 12–16 · School teams',
    cost: 'Paid programme (school-organized travel)',
  ),
  CompetitionEntry(
    name: 'HIPA Flame Tree Season Photography Competition',
    organizer: 'Hamdan International Photography Award & Dubai Culture',
    category: 'Arts & Technology',
    categoryKey: 'arts',
    deadline: DateTime(2026, 7, 31),
    description:
        'Photograph Dubai\'s flame tree season and submit via Instagram tagging @FlameTreeSeason, @dubaiculture and @hipaae. Open to all ages.',
    url: 'https://hipa.ae/hipa/HIPA_Flame_Tree_Season_2026',
    ageRange: 'Open to all',
    cost: 'Free',
  ),
  CompetitionEntry(
    name: 'CaseCatalyst Case Competition 2026',
    organizer: 'CaseCatalyst - Stanford, California',
    category: 'Business',
    categoryKey: 'business',
    deadline: DateTime(2026, 7, 5),
    description:
        'Four-week virtual case competition: solve a real startup problem, pitch to founders, and the winning team interns to implement their solution. Mentored by Stanford, Harvard and Berkeley students.',
    url: 'https://www.casecatalyst.org/',
    ageRange: 'Grades 8-12, worldwide',
    cost: '\$120-\$200 per student',
  ),
  CompetitionEntry(
    name: 'Teen Investor Cup - Fall 2026',
    organizer: 'Teach Me Wall Street',
    category: 'Business',
    categoryKey: 'business',
    deadline: DateTime(2026, 9, 28),
    description:
        'Eight-week real-world investing competition managing a \$100,000 virtual portfolio. Weekly coaching calls, certificate, and cash prizes for top performers. Open internationally.',
    url: 'https://www.teachmewallstreet.com/teen-investor-cup',
    ageRange: 'Grades 8-12',
    cost:
        'Paid. As listed in December 2026: \$200 for alumni, \$597 for new students, plus a \$997 Elite Coaching Track. Check teachmewallstreet.com for current prices.',
  ),
  CompetitionEntry(
    name: 'Verge Challenge - Business Pitch Competition',
    organizer: 'Verge Challenge',
    category: 'Business',
    categoryKey: 'business',
    deadline: DateTime(2026, 9, 30),
    description:
        'Online two-round pitch competition. Submit a written business concept in Round 1. No product, deck or revenue required. Top submissions pitch by video in Round 2 for cash prizes. The official site says Round 1 closes in December 2026 (exact day not published). Check vergechallenge.org.',
    url: 'https://vergechallenge.org/',
    ageRange: 'Grades 9-12, worldwide',
    cost: 'Free to apply',
  ),
  CompetitionEntry(
    name: 'Regeneron Science Talent Search 2027',
    organizer: 'Society for Science',
    category: 'Science',
    categoryKey: 'science',
    deadline: DateTime(2026, 11, 5),
    description:
        'One of the most prestigious STEM research competitions in the world. Submit an original research project in science, math, engineering, or medicine. Finalists are selected based on research ability, scientific knowledge, creativity, and communication skills.',
    url: 'https://www.societyforscience.org/regeneron-sts/',
    ageRange: 'High school students (Year 12 / Grade 12)',
    cost: 'Free',
  ),
  CompetitionEntry(
    name: 'IYMC - International Youth Math Challenge 2026',
    organizer: 'International Youth Math Challenge',
    category: 'Math',
    categoryKey: 'math',
    deadline: DateTime(2026, 11, 30),
    description:
        'Online mathematics competition open to high school and university students worldwide. Three rounds of creative problem-solving covering geometry, number theory, algebra, and combinatorics. Over 36,000 students from 140+ countries have participated.',
    url: 'https://iymc.info',
    ageRange: 'High school and university students worldwide',
    cost: 'Free (Pre-Final Round: 15 EUR)',
  ),
  CompetitionEntry(
    name: 'LSE Economics Essay Competition 2026',
    organizer: 'LSE Students Union Economics Society',
    category: 'Essay',
    categoryKey: 'essay',
    deadline: DateTime(2026, 9, 1),
    description:
        'Prestigious economics essay competition run by the London School of Economics Students Union. Open to high school students worldwide. Submit a well-argued essay on a current economics question. Excellent for university applications.',
    url: 'https://lsesueconsoc.org/competitions/',
    ageRange: 'High school students worldwide',
    cost: 'Free',
  ),
  CompetitionEntry(
    name: 'World Robot Olympiad 2026',
    organizer: 'World Robot Olympiad Association',
    category: 'Computer Science',
    categoryKey: 'computerScience',
    deadline: DateTime(2026, 10, 15),
    description:
        'Annual international robotics competition where teams design, build, and program robots to solve real-world challenges. Compete through national qualifiers to reach the international final. Develops engineering, programming, and teamwork skills.',
    url: 'https://wro-association.org/',
    ageRange: 'Ages 8-19, teams of 2-3',
    cost: 'Varies by national organizer',
  ),
  CompetitionEntry(
    name: 'Emirates Young Scientist Competition 2026',
    organizer: 'UAE Ministry of Education & ATRC',
    category: 'Science',
    categoryKey: 'science',
    deadline: DateTime(2026, 9, 20),
    description:
        'UAE national science competition organised by the Ministry of Education. Students develop original scientific research and engineering projects. Teams of 2-3 from the same school compete through three stages. Winners gain national recognition and potential international exposure. Open to UAE school students in Grades 5 to 12, in teams of 2 to 3 from the same school, with a supervising teacher submitting the proposal.',
    url: 'https://challengeon.atrc.ae/en/challenges/eysc2026',
    ageRange: 'Grades 5-12, UAE school students',
    cost: 'Free',
  ),
  CompetitionEntry(
    name: 'Diamond Challenge 2027',
    organizer: 'University of Delaware Horn Entrepreneurship',
    category: 'Business',
    categoryKey: 'business',
    deadline: DateTime(2027, 1, 15),
    description:
        'Global entrepreneurship competition for high school students. Develop a viable business concept and present to a panel of judges. Focuses on practical business planning, creativity, and strategic thinking. Cash prizes and mentorship for winners.',
    url: 'https://www.diamondchallenge.org/',
    ageRange: 'High school students worldwide',
    cost: 'Free',
  ),
  CompetitionEntry(
    name: 'Regeneron ISEF 2027 - National Qualifier',
    organizer: 'Society for Science',
    category: 'Science',
    categoryKey: 'science',
    deadline: DateTime(2026, 12, 1),
    description:
        'The world\'s largest international pre-college science competition. Students must first win or place at a local or regional affiliated fair to qualify. Grand Award winners earn scholarships and international recognition. Over 1,800 finalists from 60+ countries annually. There is no direct application. Students qualify by winning at a Society-affiliated science fair. ISEF 2027 is in May 2027 in Los Angeles.',
    url: 'https://www.societyforscience.org/isef/',
    ageRange: 'Grades 9-12, worldwide via national affiliates',
    cost: 'Free (via affiliated fair)',
  ),
  CompetitionEntry(
    name: 'Stockholm Junior Water Prize',
    organizer: 'Stockholm Water Foundation / Water Environment Federation (US)',
    category: 'Science',
    categoryKey: 'science',
    deadline: DateTime(2026, 4, 15),
    description:
        'The world\'s most prestigious youth award for a water-related science research project. Open to grade 9-12 students who have conducted original research on water quality, scarcity, treatment, or related environmental challenges.',
    url:
        'https://www.wef.org/membership--community/students--young-professionals/sjwp/',
    ageRange: 'Grades 9-12, minimum age 15 by August 1',
    cost: 'Free',
    eligibility:
        'High school students grades 9-12, minimum age 15 by August 1 of the competition year. Teams of up to two (varies slightly by country/region) may enter with a completed water-related research project. US students only. Entry is through a US state competition.',
    prepTips: [
      'Choose a genuinely original water-related research angle — judges have seen countless generic "water filtration" projects, so specificity and real experimental rigor stand out',
      'Start early: regional and state competitions run through winter before the national round in spring, so a project needs to be well underway by autumn',
      'The US national winner receives a \$10,000 scholarship and represents the US at World Water Week in Stockholm each August — a genuinely prestigious international stage',
    ],
  ),
  CompetitionEntry(
    name: 'Genes in Space',
    organizer: 'Boeing, miniPCR bio, New England Biolabs, Math for America',
    category: 'Science',
    categoryKey: 'science',
    deadline: DateTime(2027, 4, 10),
    description:
        'A national contest where students design an original DNA-based experiment proposal to be tested aboard the International Space Station. No lab access or prior biotechnology equipment is required — entries are judged on the creative and scientific merit of the idea itself.',
    url: 'https://www.genesinspace.org/us-contest/',
    ageRange: 'Grades 7-12, US students only',
    cost: 'Free',
    eligibility:
        'Students in grades 7-12 attending a US public, private, or home school, enrolled within the US or US territories. One proposal per student per contest year.',
    prepTips: [
      'You do not need lab access or expensive equipment to compete — this is a proposal-based contest judged on the strength and creativity of the experimental idea itself',
      'Finalists present their ideas in person to judges each summer, so a written proposal alone can lead to a genuinely significant real-world opportunity',
      'Focus specifically on a DNA-based experiment relevant to space biology (e.g. how spaceflight affects gene expression) — generic biology proposals unrelated to the space context will not be competitive',
    ],
  ),
  CompetitionEntry(
    name: 'BioGENEius Challenge',
    organizer: 'Biotechnology Innovation Organization (BIO)',
    category: 'Science',
    categoryKey: 'science',
    deadline: DateTime(2026, 5, 13),
    description:
        'A biotechnology research competition recognizing high school student projects addressing real-world challenges in healthcare, agriculture, sustainability, and environmental biotechnology.',
    url: 'https://www.bio.org/biogeneius',
    ageRange: 'High school students',
    cost: 'Free (regional fees may vary)',
    eligibility:
        'High school students with an original biotechnology research project; regional participation typically required before advancing to national/international rounds.',
    prepTips: [
      'Most regional BioGENEius events are free or low-cost to enter, and sponsors often help cover travel costs for students who advance to national or international rounds',
      'A complete submission requires a research abstract, mentor verification form, and consent documents — start gathering mentor sign-off well before the deadline since this can take time',
      'The competition genuinely rewards real biotech innovation over polish — a scientifically sound, well-explained project focused on a genuine healthcare, agricultural, or environmental problem stands out most',
    ],
  ),
  CompetitionEntry(
    name: '3M Young Scientist Challenge',
    organizer: '3M and Discovery Education',
    category: 'Science',
    categoryKey: 'science',
    deadline: DateTime(2027, 4, 30),
    description:
        'The nation\'s premier middle school science competition, inviting students in grades 5-8 to submit a short video proposing an original solution to an everyday problem across categories including robotics, home improvement, automotive, safety, AR/VR, and climate technology.',
    url: 'https://www.youngscientistlab.com/',
    ageRange: 'Grades 5-8 (roughly ages 10-14)',
    cost: 'Free to enter',
    eligibility:
        'US students in grades 5-8. A parent or legal guardian must create an account and submit a parental consent form before the student can enter. One entry per student.',
    prepTips: [
      'The idea must be a genuinely new innovation or solution, not simply a behavioral change suggestion or a new use for an existing product — judges specifically screen for originality here',
      'Ten finalists are chosen for an exclusive summer mentorship with an actual 3M scientist, followed by a live, head-to-head final at 3M\'s Innovation Center — a genuinely rare, hands-on opportunity for a middle schooler',
      'Entries are judged on communication skills, creativity, and scientific knowledge together — a clearly explained, well-communicated idea can beat a more complex one that\'s poorly presented',
    ],
  ),
  CompetitionEntry(
    name: 'Genius Olympiad',
    organizer:
        'Terra Science and Education, hosted by Rochester Institute of Technology',
    category: 'Science',
    categoryKey: 'science',
    deadline: DateTime(2027, 3, 1),
    description:
        'An international high school project competition centered on environmental issues and sustainability, spanning nine disciplines including science, engineering, robotics, business, art, film, music, and creative writing. Finalists from over 80 countries present in person at RIT in New York each June.',
    url: 'https://geniusolympiad.org/',
    ageRange: '13-21 years old',
    cost: 'Free to apply',
    eligibility:
        'High school students aged 13-21 from any country worldwide. Individual or team entry depending on category, up to 2 students for science projects.',
    prepTips: [
      'Every category requires a genuine environmental angle — a strong project in any discipline (art, business, robotics) will not be competitive without a clearly defined environmental issue and proposed solution at its core',
      'Science entries need a research description paper with real data, graphics, or design drawings; a physical model or prototype is encouraged but not strictly required',
      'Winners in the science category are encouraged to submit their research to the International Journal of High School Research for publication — a genuinely rare, real academic credential for a high schooler to add to a resume',
      'The competition is genuinely global, with country-based Genius Olympiad partnerships now running in places like Kenya, Pakistan, South Korea, and Indonesia — check whether a local/national pathway exists before assuming you need to apply directly to the US event',
    ],
  ),
  CompetitionEntry(
    name: 'Congressional App Challenge',
    category: 'Computer Science',
    categoryKey: 'computerScience',
    organizer: 'U.S. House of Representatives',
    description:
        'A nationwide competition where students design and submit an original software application (mobile, tablet, or computer) representing their own congressional district. No prior coding experience is required to participate.',
    eligibility:
        'Middle and high school students who live in or attend school in a participating US congressional district. Individuals or small teams may enter.',
    deadline: DateTime(2026, 10, 26),
    ageRange: 'Middle and high school (roughly ages 11-18)',
    cost: 'Free to enter',
    url: 'https://www.congressionalappchallenge.us/',
    prepTips: [
      'Confirm your specific congressional district is actively participating before starting — not every district runs the challenge every year, so check the official registration page first',
      'This competition explicitly does not require prior coding experience, making it a genuinely good entry point for students newer to programming compared to more advanced CS competitions',
      'The winning app is displayed in the US Capitol for a full year and featured on the House of Representatives\' website — a genuinely rare, tangible form of recognition for a student project',
    ],
  ),
  CompetitionEntry(
    name: 'VEX Robotics Competition',
    category: 'Computer Science',
    categoryKey: 'computerScience',
    organizer: 'Robotics Education & Competition (REC) Foundation',
    description:
        'A global student robotics competition where teams design, build, and program robots to compete in a new annual game challenge, progressing through regional and national events toward the VEX Robotics World Championship.',
    eligibility:
        'Team-based, open to high school students internationally through registered teams, typically with adult mentor support. Registration and event structure vary by region.',
    deadline: DateTime(2027, 2, 27),
    ageRange:
        'High school (roughly ages 14-18); VEX IQ and VEX U also exist for younger/older students',
    cost:
        'Registration and event fees apply, varying by region and event tier (typically several hundred dollars per team per season)',
    url: 'https://www.vexrobotics.com/',
    prepTips: [
      'VEX is a genuine season-long commitment, not a single one-off event — teams compete through multiple regional/state qualifying events before potentially reaching the World Championship in spring',
      'Colleges and employers value depth and progression here more than a single entry — climbing from local qualifiers toward higher-tier events over multiple years tells a stronger story than one season alone',
      'Both a hands-on driving/build skills component and a separate engineering notebook/documentation component are judged — strong teams take the notebook seriously, not just the robot itself',
    ],
  ),
  CompetitionEntry(
    name: 'CyberPatriot',
    category: 'Computer Science',
    categoryKey: 'computerScience',
    organizer: 'Air & Space Forces Association (AFA)',
    description:
        'The world\'s largest cybersecurity competition for students, where teams of high school and middle school students act as newly hired IT professionals tasked with finding and fixing security vulnerabilities in virtual operating systems while keeping critical services running.',
    eligibility:
        'Teams of 2-6 students enrolled in a participating school or organization, plus a coach. Divisions include Open (general high school), All Service (JROTC, Civil Air Patrol, Naval Sea Cadet Corps), and Middle School.',
    deadline: DateTime(2026, 10, 1),
    ageRange: 'Middle school and high school (roughly ages 11-18)',
    cost: 'Free to register',
    url: 'https://www.uscyberpatriot.org/',
    prepTips: [
      'No prior cybersecurity experience is required — the programme is genuinely designed to teach students from scratch through provided training materials, so a beginner team can realistically compete',
      'Competition rounds run entirely online from home, school, or library across multiple weekends between autumn and winter, with only the National Finals held in person in Baltimore, MD',
      'Teams are scored on how securely they harden a set of virtual operating systems within a fixed time window — practicing on virtual machines before competition day meaningfully improves speed and confidence',
    ],
  ),
  CompetitionEntry(
    name: 'MIT THINK Scholars Program',
    category: 'Computer Science',
    categoryKey: 'computerScience',
    organizer: 'MIT TechX',
    description:
        'An MIT-run programme where high school students submit original research or engineering project proposals in STEM. Selected scholars receive funding and direct mentorship from MIT undergraduate students to help bring their idea to life.',
    eligibility:
        'High school students across the US with an original STEM project proposal, even at an early or undeveloped stage.',
    deadline: DateTime(2027, 1, 15),
    ageRange: 'High school (roughly ages 14-18)',
    cost: 'Free to apply',
    url: 'https://think.mit.edu/',
    prepTips: [
      'This is genuinely one of the best options for students who have a strong idea but haven\'t started research yet — THINK provides mentorship and funding specifically to help develop a proposal into a real project, unlike competitions that require completed research upfront',
      'Applications open around November and close in mid-January, so start drafting a proposal in the autumn rather than waiting until the deadline approaches',
      'Being mentored directly by MIT undergraduates through MIT TechX is a genuinely rare form of access for a high schooler, and worth highlighting distinctly in future applications regardless of competition outcome',
    ],
  ),
  CompetitionEntry(
    name: 'USA Computing Olympiad (USACO)',
    category: 'Computer Science',
    categoryKey: 'computerScience',
    organizer: 'Computing Olympiad Foundation',
    description:
        'A free, fully online competitive programming series testing algorithmic problem-solving across four progressive divisions — Bronze, Silver, Gold, and Platinum. Top performers are invited to a summer training camp and can earn a spot representing the USA at the International Olympiad in Informatics (IOI) or European Girls\' Olympiad in Informatics (EGOI).',
    eligibility:
        'Open to students at all levels, worldwide — no prior qualification required. Every contestant starts in Bronze division regardless of prior experience and advances by scoring above each contest\'s promotion cutoff.',
    deadline: DateTime(2026, 12, 1),
    ageRange:
        'High school (roughly ages 14-18), though genuinely open to any skill level',
    cost: 'Free',
    url: 'https://usaco.org/',
    prepTips: [
      'You do not need to qualify or apply to start — anyone can register a free account and begin in Bronze division, making USACO one of the most genuinely accessible entry points into competitive programming',
      'The competition provides hundreds of hours of free online training resources directly on its own site, so a motivated beginner can realistically prepare without needing paid coaching',
      'Gold and Platinum divisions offer "certified" results for students who start the contest within a specific time window — this distinction matters for university applications, so plan your contest timing carefully once you reach those tiers',
    ],
  ),
  CompetitionEntry(
    name: 'Technovation Girls',
    category: 'Computer Science',
    categoryKey: 'computerScience',
    organizer: 'Technovation (Iridescent)',
    description:
        'A global technology entrepreneurship competition exclusively for girls, where teams of up to 5 identify a real problem in their community and design a mobile app or AI project to address it, then pitch it as a business.',
    eligibility:
        'Girls and young women aged 8-18 (as of August 1 of the competition year), organized into Beginner, Junior, and Senior divisions by age. No prior programming experience required. Teams of 1-5 students plus mentors.',
    deadline: DateTime(2027, 3, 18),
    ageRange: '8-18 years old (girls only)',
    cost:
        'Free (regional training programmes may charge separate optional fees)',
    url: 'https://technovationchallenge.org/',
    prepTips: [
      'No prior coding experience is required, and the programme is explicitly designed to welcome complete beginners alongside more experienced participants — a genuinely good entry point for a first tech competition',
      'All written submission materials must be in English (or include English subtitles for videos), even if your team\'s primary spoken language is different — plan translation time into your production schedule',
      'Team formation and mentor registration typically opens in August and runs through mid-March, well before the April submission deadline — starting team formation early gives genuinely more time for real app development rather than a rushed final sprint',
    ],
  ),
  CompetitionEntry(
    name: 'picoCTF',
    category: 'Computer Science',
    categoryKey: 'computerScience',
    organizer: 'Carnegie Mellon University',
    description:
        'A beginner-friendly cybersecurity Capture-the-Flag (CTF) competition where students solve hacking-style puzzles covering programming, networking, cryptography, and reverse engineering, created by security researchers at Carnegie Mellon University.',
    eligibility:
        'Open to middle and high school students worldwide; teams of up to 4 or individual participation, depending on the event format.',
    deadline: DateTime(2026, 3, 13),
    ageRange: 'Middle and high school (roughly ages 11-18)',
    cost: 'Free',
    url: 'https://picoctf.org/',
    prepTips: [
      'Challenges are genuinely designed to gradually increase in difficulty, with built-in educational framing, so this is a realistic starting point even for students with zero prior cybersecurity background',
      'picoCTF also maintains a permanent, always-available practice platform outside the annual competition window — using it beforehand to build familiarity with the flag-capture format meaningfully improves competition-day performance',
      'Detailed write-ups from past competitions are publicly available and genuinely worth studying — understanding how top competitors approached similar puzzle types builds pattern recognition for the current year\'s challenges',
    ],
  ),
  CompetitionEntry(
    name: 'AMC 10/12',
    category: 'Math',
    categoryKey: 'math',
    organizer: 'Mathematical Association of America (MAA)',
    description:
        'A 25-question, 75-minute multiple-choice mathematics examination serving as the entry point to the US\'s most prestigious math competition pipeline, leading toward the AIME and eventually the USA Mathematical Olympiad. Over 300,000 students in 30+ countries take the AMC series each year. Students cannot register directly with the MAA. A school, college, math circle or learning center hosts the test. Outside the US and Canada, check whether your country takes part in the AMC International program.',
    eligibility:
        'AMC 10 is open to students in grade 10 or below, under 17.5 years old on competition day. AMC 12 is open to students in grade 12 or below, under 19.5 years old. Students register through their school\'s competition manager, not individually.',
    deadline: DateTime(2026, 10, 15),
    ageRange:
        'Grades up to 10 (AMC 10) or up to 12 (AMC 12), roughly ages 14-19',
    cost:
        'Registration fee paid by the school (typically \$75-115 per school, covering multiple students)',
    url: 'https://maa.org/student-programs/amc/',
    prepTips: [
      'Students cannot register individually — ask your school\'s math department whether they already register for AMC, and if not, whether a teacher can become a registered competition manager well before the October deadline',
      'Two separate administrations exist each year (A and B versions), giving two distinct opportunities to qualify for the AIME — sitting both, where your school allows it, genuinely improves your odds',
      'Scoring for the AIME is genuinely competitive: roughly the top 6-8% of AMC 10 scorers and top 13-15% of AMC 12 scorers qualify, so understand this isn\'t a guaranteed follow-on step even for strong students',
    ],
  ),
  CompetitionEntry(
    name: 'American Invitational Mathematics Examination (AIME)',
    category: 'Math',
    categoryKey: 'math',
    organizer: 'Mathematical Association of America (MAA)',
    description:
        'A selective, invitation-only 15-question, 3-hour exam where each answer is an integer from 0 to 999, sitting between the AMC 10/12 and the USA Mathematical Olympiad in the US math competition pipeline. Invitations go to roughly the top 6-8% of AMC 10 scorers and top 13-15% of AMC 12 scorers.',
    eligibility:
        'By invitation only, based on strong performance in the AMC 10 or AMC 12 earlier in the same competition cycle. Domestic students sit AIME I by default (with rescheduling options); international students sit AIME II.',
    deadline: DateTime(2027, 3, 19),
    ageRange:
        'Same as AMC eligibility (roughly ages 14-19), by invitation only',
    cost: 'No separate fee beyond the original AMC registration',
    url: 'https://maa.org/student-programs/amc/',
    prepTips: [
      'This is an invitation-only exam — you cannot register directly, so the real preparation goal is performing well enough on the AMC 10/12 first to receive an AIME invitation',
      'Every answer is an integer between 0 and 999, meaning there\'s no multiple-choice guessing to fall back on — the problem-solving depth required is meaningfully higher than the AMC itself',
      'A strong AIME score can qualify a student for the USA (Junior) Mathematical Olympiad, the pathway by which the US selects its International Mathematical Olympiad team — genuinely elite-tier recognition for a high schooler',
    ],
  ),
  CompetitionEntry(
    name: 'Harvard-MIT Math Tournament (HMMT)',
    category: 'Math',
    categoryKey: 'math',
    organizer: 'Harvard University and MIT students',
    description:
        'One of the largest and most prestigious high school math tournaments in the world, entirely student-organized by Harvard and MIT students. Held twice annually (November and February), each drawing close to 1,000 students globally, including top national and international Olympiad scorers. Teams apply once a year through an organization such as a school, with an adult coach. Registration for the November 2026 and February 2027 tournaments has closed.',
    eligibility:
        'Open to high school students worldwide, competing individually and in teams. November tournament requires teams of 6; February requires teams of 8. An online format is also available with no advance registration or coach required.',
    deadline: DateTime(2026, 11, 9),
    ageRange: 'High school (roughly ages 14-18)',
    cost:
        'Registration fee applies for in-person attendance; the online tournament is free and requires only an internet connection',
    url: 'https://www.hmmt.org/',
    prepTips: [
      'The online format is genuinely accessible to any student worldwide with an internet connection — no coach, team formation in advance, or travel is required, making it a realistic option even without a strong school math team infrastructure',
      'Problems go genuinely beyond standard school curriculum into advanced topics, so students should have already worked through AMC/AIME-level material before attempting HMMT for a realistic shot at scoring well',
      'The signature "guts round" is a fast-paced team event distinct from most math competitions — reviewing past guts round problems specifically (available in HMMT\'s public archives) is a genuinely useful, competition-specific preparation step',
    ],
  ),
  CompetitionEntry(
    name: 'USA Physics Olympiad (USAPhO)',
    category: 'Physics',
    categoryKey: 'physics',
    organizer: 'American Association of Physics Teachers (AAPT)',
    description:
        'A selective, invitation-only physics exam series that selects the US Physics Team. Students first take the F=ma qualifying exam (a 75-minute, 25-question mechanics exam), with top scorers invited to the more advanced USAPhO.',
    eligibility:
        'F=ma qualifying exam is open to US citizens, permanent residents, or students currently attending a US school, physically located within the US on exam day. Both F=ma and USAPhO must be taken in person under proctored conditions — parents, relatives, or close acquaintances cannot serve as proctors.',
    deadline: DateTime(2027, 1, 20),
    ageRange: 'High school (roughly ages 14-18)',
    cost: 'Free to register',
    url: 'https://aapt.org/physicsteam/',
    prepTips: [
      'IMPORTANT: as of 2026, both the F=ma and USAPhO exams are conducted online via Educational Vistas only — there are no printable paper versions available, so confirm current-year technical requirements before exam day',
      'Homeschooled students need to arrange proctoring through a community college, university, or library well in advance — parents cannot proctor, and this arrangement can take real lead time to organize',
      'Registration for F=ma opens several months before the January deadline, so start the proctor-arrangement process early, especially if your school does not already have an established physics competition programme',
    ],
  ),
  CompetitionEntry(
    name: 'MathWorks Math Modeling Challenge (M3 Challenge)',
    category: 'Math',
    categoryKey: 'math',
    organizer:
        'Society for Industrial and Applied Mathematics (SIAM), sponsored by MathWorks',
    description:
        'A free, internet-based mathematical modeling competition where teams have a continuous 14-hour window over Challenge weekend to use math and data to analyze a real-world problem, unknown to them until they download it. Since 2006, the competition has awarded over \$2 million in scholarships to nearly 80,000 students.',
    eligibility:
        'High school juniors and seniors in the US (including territories and DoDEA schools), or sixth form students (age 16-19) in England and Wales. Teams of 3-5 students plus one teacher coach; each school may register up to two teams.',
    deadline: DateTime(2027, 2, 20),
    ageRange: '16-19 years old (US juniors/seniors or UK sixth form)',
    cost: 'Free to register and participate',
    url: 'https://m3challenge.siam.org/',
    prepTips: [
      'Assemble a team with genuinely complementary skills before registering — a strong writer, a mathematician/modeler, a coder or data analyst, and an organizer each play a real role once the 14-hour clock starts, and no single skill set can carry the whole challenge',
      'The problem topic is unknown until Challenge weekend itself, so preparation should focus on general modeling technique and comfort with tools like MATLAB (a free license is available to registered teams) rather than memorizing specific content',
      'Winning teams receive scholarship money paid directly to the college or university they attend, split equally among team members — a genuinely different prize structure from most competitions, worth explaining clearly when discussing this opportunity with family',
    ],
  ),
  CompetitionEntry(
    name: 'PhysicsBowl',
    category: 'Physics',
    categoryKey: 'physics',
    organizer: 'American Association of Physics Teachers (AAPT)',
    description:
        'An international high school physics competition where school teams take a 40-question, 45-minute multiple-choice test under school supervision, competing regionally against other schools in one of two divisions based on physics course experience.',
    eligibility:
        'High school students taking a typical physics course, split into Division I (first-year physics students) and Division II (second-year physics students). Genuinely international, with dedicated regions covering Asia and the Middle East including UAE, Saudi Arabia, Qatar, and 12 other countries.',
    deadline: DateTime(2027, 2, 23),
    ageRange: 'High school (roughly ages 14-18)',
    cost: 'Registration fee applies (paid at school level)',
    url: 'https://aapt.org/programs/physicsbowl/',
    prepTips: [
      'This competition is genuinely accessible to first-year physics students specifically, through the separate Division I category — you don\'t need advanced physics coursework to compete meaningfully',
      'The exam is based on standard high school physics course content, not olympiad-level material, making dedicated review of your existing coursework a genuinely sufficient preparation strategy for a strong first attempt',
      'Since schools in the UAE and broader Middle East region register through the ASEEDER system specifically, confirm with your school\'s physics teacher whether they already participate before assuming registration isn\'t available locally',
    ],
  ),
  CompetitionEntry(
    name: 'American Rocketry Challenge (TARC)',
    category: 'Engineering',
    categoryKey: 'engineering',
    organizer:
        'National Association of Rocketry (NAR) and Aerospace Industries Association (AIA)',
    description:
        'The world\'s largest student rocket competition, where teams design, build, and launch model rockets to meet precise altitude and flight duration targets that change every year. The top 100 qualifying teams nationwide advance to the National Finals.',
    eligibility:
        'US secondary school students, grades 6-12, sponsored by a school or a nonprofit youth organization (e.g. Scouts, 4-H, Civil Air Patrol). Teams of 3-10 students.',
    deadline: DateTime(2026, 12, 6),
    ageRange: 'Grades 6-12 (roughly ages 11-18)',
    cost: 'Registration fee of \$175 per team',
    url: 'https://www.rocketrychallenge.org/',
    prepTips: [
      'This is genuinely a full academic-year commitment, not a one-off event — teams typically spend several months designing, testing, and refining rockets between registration in December and the qualification flight deadline in spring',
      'A "Friend of the Team" programme connects registered teams with adult supporters offering rocketry expertise, fundraising advice, or mentorship — genuinely worth applying for if your team lacks an experienced rocketry mentor already',
      'Northrop Grumman Foundation STEM Innovation Grants specifically support first-time teams from Title I (lower-income) US schools, so financial barriers to entry are genuinely addressed for eligible schools, worth checking if cost is a concern',
    ],
  ),
  CompetitionEntry(
    name: 'Wharton Global High School Investment Competition',
    category: 'Business',
    categoryKey: 'business',
    organizer: 'Wharton School, University of Pennsylvania',
    description:
        'A free, global investment simulation where teams of high school students act as financial consultants for a real Wharton alum, managing a virtual \$500,000 portfolio on the Wharton Investment Simulator to build a long-term strategy aligned with the client\'s actual financial goals. Success is judged on strategy quality and reasoning, not portfolio performance. Teams register through a teacher advisor at their own school. Registration for 2026-2027 closed on 11 September 2026.',
    eligibility:
        'High school students in grades 9-12, worldwide. Teams of 4-6 members, each with one teacher/educator advisor. Students may only participate on one team.',
    deadline: DateTime(2026, 9, 12),
    ageRange: 'Grades 9-12 (roughly ages 14-18)',
    cost: 'Free',
    url:
        'https://globalyouth.wharton.upenn.edu/competitions/investment-competition/',
    prepTips: [
      'This is genuinely NOT judged on investment returns — teams are evaluated on the quality of their strategy, how well it fits the client\'s actual stated goals, and how clearly they communicate and defend their reasoning, so focus preparation on research and presentation skill rather than trying to "win" at trading',
      'The trading window itself only opens in late September, but teams must complete at least one trade within roughly two weeks of that opening to remain eligible for Semifinals — mark this early checkpoint carefully, not just the final deadline',
      'Top-performing teams advance to a Global Finale held in person at Wharton\'s Philadelphia campus — a genuinely tangible, prestigious in-person opportunity beyond the online simulation itself',
    ],
  ),
  // Date is an estimated one-year-forward placeholder based on the prior
  // cycle's confirmed date — verify against the official site before this
  // deadline approaches.
  CompetitionEntry(
    name: 'DECA Competitive Events',
    category: 'Business',
    categoryKey: 'business',
    organizer: 'DECA Inc.',
    description:
        'A chapter-based business and marketing organization offering nearly 60 competitive events spanning marketing, finance, hospitality, entrepreneurship, and business management, combining a knowledge exam with a role-play or written project component, culminating in the International Career Development Conference (ICDC).',
    eligibility:
        'High school students who join through an existing school DECA chapter. If your school doesn\'t have one, a business or economics teacher can typically help start one.',
    deadline: DateTime(2027, 4, 24),
    ageRange: 'High school (roughly ages 14-18)',
    cost:
        'Chapter membership fee applies (typically modest, covering local/state/international event access)',
    url: 'https://www.deca.org/',
    prepTips: [
      'IMPORTANT: DECA is genuinely chapter-based, not something you apply to individually — you join through your school\'s existing chapter, or work with a teacher to start one if none exists yet',
      'Events combine both a written/computer-based exam AND a live role-play or presentation component, so preparation needs to cover both business knowledge and genuine composure presenting under pressure to judges',
      'With nearly 60 distinct competitive events across specializations like Sports & Entertainment Marketing, Finance Operations Research, and Business Growth Plan, picking the event category that genuinely matches your specific interest matters more than entering broadly',
    ],
  ),
  // Date is an estimated one-year-forward placeholder based on the prior
  // cycle's confirmed date — verify against the official site before this
  // deadline approaches.
  CompetitionEntry(
    name: 'FBLA Competitive Events',
    category: 'Business',
    categoryKey: 'business',
    organizer: 'Future Business Leaders of America (FBLA)',
    description:
        'A chapter-based student business organization offering competitive events across business fields, including a distinct Entrepreneurship Competition where participants complete a 100-question objective test, with top scorers advancing to a live role-play round presenting a solution to a realistic business scenario.',
    eligibility:
        'Active FBLA members in grades 9-12, qualifying through district and state competitions before reaching higher levels. Individual or small-team participation depending on the event.',
    deadline: DateTime(2027, 3, 1),
    ageRange: 'Grades 9-12 (roughly ages 14-18)',
    cost:
        'FBLA membership fee applies (typically modest, set at chapter/school level)',
    url: 'https://www.fbla.org/',
    prepTips: [
      'IMPORTANT: like DECA, FBLA is chapter-based — you must be an active FBLA member through your school\'s chapter to compete, so check whether your school already has one or ask a business teacher about starting one',
      'The Entrepreneurship Competition\'s role-play round gives you only 20 minutes to prepare before a 7-minute presentation to judges — practicing this exact time-pressured format in advance (not just studying business theory) meaningfully improves performance',
      'Advancement runs through district and state competitions before any national-level recognition, so understand your specific qualification pathway early in the school year rather than assuming direct entry',
    ],
  ),
  CompetitionEntry(
    name: 'Conrad Challenge',
    category: 'Business',
    categoryKey: 'business',
    organizer: 'Conrad Foundation',
    description:
        'A global, virtual innovation and entrepreneurship competition where teams develop solutions to real-world problems across categories including Aerospace & Aviation, Cyber-Technology & Security, Energy & Environment, Health & Nutrition, and Oceans: The Plastic Problem, using the Lean Canvas business model with structured mentorship throughout.',
    eligibility:
        'High school student teams worldwide, choosing one or more of the competition\'s defined challenge categories. Teams may submit to multiple categories if desired.',
    deadline: DateTime(2027, 1, 8),
    ageRange: 'High school (roughly ages 14-18)',
    cost: 'Free to enter',
    url: 'https://www.conradchallenge.org/',
    prepTips: [
      'Genuine mentorship and step-by-step guidance are provided throughout the process, making this a realistic option for teams without prior business or entrepreneurship experience, unlike more purely pitch-based competitions',
      'Each team must produce three distinct deliverables — an Innovation Brief, a website, and a pitch video — so budget real time across all three rather than over-investing in just one component',
      'Top 5 teams per category are invited to present in person at the Innovation Summit in Newark, Delaware, competing for recognition as "Pete Conrad Scholars" — a genuinely tangible, named honor beyond just a cash prize',
    ],
  ),
  CompetitionEntry(
    name: 'John Locke Institute Essay Competition',
    category: 'Writing',
    categoryKey: 'writing',
    organizer: 'John Locke Institute (Oxford, UK)',
    description:
        'A prestigious international essay competition spanning ten subject categories including Philosophy, Politics, Economics, History, Law, and Psychology. Students write a 2,000-word essay answering one question from their chosen category, judged by academics from universities including Oxford, Princeton, and Brown.',
    eligibility:
        'Open to students of any nationality, no minimum age requirement. Senior category is for students under 19 as of the submission deadline; students under 15 compete separately in the Junior category. Individual entries only, no team submissions.',
    deadline: DateTime(2027, 5, 31),
    ageRange:
        'No fixed minimum age; Junior category under 15, Senior category under 19',
    cost:
        'Free to enter by the regular deadline; late entry carries a fee (£25 for a 7-day extension, £75 for 21 days)',
    url: 'https://www.johnlockeinstitute.com/essay-competition',
    prepTips: [
      'Registration and submission are two genuinely separate steps with different deadlines — you must register first to receive a candidate ID before you can submit, so don\'t wait until the submission window to start the registration process',
      'The best overall essay across all categories wins an honorary John Locke Institute Junior Fellowship and a \$10,000 scholarship, with individual category prizes of \$5,000, \$2,000, and \$1,000 for first through third place — a genuinely substantial scholarship opportunity even without cash prizes for most entrants',
      'Attending the academic conference and awards dinner in London is entirely optional and not required to win — you can receive a prize and certificate without traveling, which matters for international applicants weighing travel costs',
    ],
  ),
  CompetitionEntry(
    name: 'Scholastic Art & Writing Awards',
    category: 'Writing',
    categoryKey: 'writing',
    organizer: 'Alliance for Young Artists & Writers',
    description:
        'One of the most respected and long-running creative recognition programmes for teens in the US, spanning 28 categories across writing and visual art, including poetry, short stories, journalism, and more. Past winners include figures like Sylvia Plath, Andy Warhol, and Stephen King.',
    eligibility:
        'Students in grades 7-12 who live in the US, US territories, military bases or Canada. Multiple pieces may be submitted across different categories. Deadlines vary by region, from 1 December 2026 to as late as 4 January 2027.',
    deadline: DateTime(2027, 1, 4),
    ageRange: 'Grades 7-12 (roughly ages 12-18)',
    cost:
        'Minimal entry fee per submission, with fee waivers available for students who need financial support',
    url: 'https://www.artandwriting.org/',
    prepTips: [
      'Deadlines genuinely vary by region — some regions close as early as December 1, others as late as January 6, so confirm your specific region\'s deadline directly rather than assuming a single national date',
      'Submitting multiple pieces across different categories is explicitly allowed and can meaningfully improve your overall odds of recognition, since each piece is judged independently',
      'Regional recognition (Honorable Mention, Silver Key, Gold Key) leads toward national medals and scholarship consideration — a strong regional result is a real, standalone achievement worth listing even without advancing further',
    ],
  ),
  CompetitionEntry(
    name: 'Bennington College Young Writers Awards',
    category: 'Writing',
    categoryKey: 'writing',
    organizer: 'Bennington College',
    description:
        'One of the longest-running high school writing competitions in the US (since 1985), inviting entries in Poetry, Fiction, or Nonfiction. Winners receive cash prizes, and finalists/winners become eligible for substantial undergraduate scholarships specifically tied to Bennington College enrollment.',
    eligibility:
        'High school students in grades 9-12, worldwide. Free to enter, one submission per student to a single category. Grades 9-11 submit directly through the Bennington portal; grade 12 students submit via the Common Application or Coalition Application for Bennington.',
    deadline: DateTime(2026, 11, 1),
    ageRange: 'Grades 9-12 (roughly ages 14-18)',
    cost: 'Free',
    url: 'https://www.bennington.edu/events/young-writers-awards',
    prepTips: [
      'Winners who go on to enroll at Bennington College receive a full-tuition scholarship worth over \$240,000 across four years, and finalists who enroll receive \$100,000 — a genuinely rare, substantial college scholarship tie directly connected to this specific competition, not just a certificate or one-time cash prize',
      'All entries must be reviewed and approved by a high school sponsor teacher before submission (homeschooled students should arrange a mentor for this role instead) — build in time to secure this sponsorship well before the deadline',
      'Judges evaluate primarily on literary quality, originality, and a distinct authorial voice — generic or formulaic writing is explicitly cited as the most common reason strong students don\'t advance, so genuine creative risk-taking is rewarded over safe, conventional structure',
    ],
  ),
  CompetitionEntry(
    name: 'YoungArts National Arts Competition',
    category: 'Writing',
    categoryKey: 'writing',
    organizer: 'YoungArts',
    description:
        'A prestigious national arts competition across 10 disciplines including Writing (fiction, nonfiction, play/script, poetry, spoken word), Classical Music, Dance, Film, Photography, Theater, Visual Arts, and Voice. Award winners receive financial awards from \$250 to \$10,000 and eligibility for professional development support throughout their careers.',
    eligibility:
        'Artists ages 15-18 or in grades 10-12 as of December 1 of the application year. Must be a US citizen, permanent resident, or legally able to receive taxable income in the US.',
    deadline: DateTime(2026, 10, 6),
    ageRange: '15-18 years old or grades 10-12',
    cost:
        'Application fee applies (fee waivers available for eligible students)',
    url: 'https://youngarts.org/',
    prepTips: [
      'Applications are adjudicated through a genuinely rigorous blind process by discipline-specific artist panels — this is not a light-touch recognition programme, and past winners include names like Timothée Chalamet, Amanda Gorman, and Viola Davis, reflecting the real caliber of the alumni network',
      'Award winners "with distinction" are invited to National YoungArts Week, an all-expenses-paid, weeklong intensive programme in Miami with access to esteemed working artists — a genuinely rare, immersive opportunity beyond just a cash prize',
      'This is a US-specific competition requiring citizenship, permanent residency, or legal ability to receive taxable income in the US — international students without one of these statuses are not eligible, worth confirming honestly before investing preparation time',
    ],
  ),
  CompetitionEntry(
    name: 'Ocean Awareness Contest (Bow Seat)',
    category: 'Writing',
    categoryKey: 'writing',
    organizer: 'Bow Seat Creative Action for Conservation',
    description:
        'An international creative contest inviting students to explore their personal connection to the ocean and climate action through art, writing, performance, film, or multimedia. Part of the largest youth environmental arts collection in the world, with over 42,000 past participants globally.',
    eligibility:
        'Students ages 11-18 currently enrolled in middle or high school (or homeschool equivalent) worldwide. Junior division (ages 11-14) and Senior division (ages 15-18). Students already enrolled in college are not eligible.',
    deadline: DateTime(2026, 6, 8),
    ageRange: '11-18 years old',
    cost: 'Free',
    url: 'https://bowseat.org/programs/ocean-awareness-contest/',
    prepTips: [
      'You do not need to enter as part of a school assignment — while many teachers assign this as a class project, independent students can enter on their own with support from any adult sponsor (teacher, parent, or mentor), not just a school-based one',
      'Up to seven different submissions are allowed, one per category (writing, art, film, and others) — students with genuine interdisciplinary interests can meaningfully increase their chances by entering multiple categories rather than just one',
      'Submissions must be created during the current academic year specifically — work submitted to a previous year\'s Ocean Awareness Contest will not be considered again, so this needs to be a genuinely new piece each year',
    ],
  ),
  CompetitionEntry(
    name: 'Sony World Photography Awards Youth Competition',
    category: 'Visual Arts',
    categoryKey: 'visualArts',
    organizer: 'World Photography Organisation',
    description:
        'A global photography competition for young photographers, with monthly changing themes such as Composition and Design, Culture and Travel, Landscape, Portraits, and Street Photography. Open internationally to students aged 12-19.',
    eligibility:
        'Photographers aged 12-19 years old, open globally (confirm no country-specific exclusions apply on the official rules page).',
    deadline: DateTime(2027, 1, 6),
    ageRange: '12-19 years old',
    cost: 'Free to enter',
    url: 'https://www.worldphoto.org/sony-world-photography-awards/youth',
    prepTips: [
      'Themes change monthly, so submitting a photograph aligned with the currently open theme (rather than a generic strong image) genuinely matters for how the entry is judged',
      'Winners receive Sony digital imaging equipment and an all-expenses-paid trip to the London awards ceremony — a genuinely substantial prize for a youth-division photography competition',
      'Youth divisions like this one are typically free to enter even when the adult/open divisions of the same competition charge per-image fees, so don\'t assume a cost barrier without checking the youth-specific rules first',
    ],
  ),
  CompetitionEntry(
    name: 'Doodle for Google',
    category: 'Visual Arts',
    categoryKey: 'visualArts',
    organizer: 'Google',
    description:
        'An annual K-12 art competition inviting students to reimagine the Google homepage logo around a yearly theme, using any visual medium including drawing, painting, sculpture (photographed), collage, or digital illustration, paired with a short written statement.',
    eligibility:
        'K-12 students in participating countries (primarily the US). One original entry per student; teachers, parents, or youth-programme leaders may submit on a student\'s behalf.',
    deadline: DateTime(2026, 12, 17),
    ageRange: 'K-12 (roughly ages 5-18)',
    cost: 'Free to enter',
    url: 'https://doodles.google/doodle-for-google/',
    prepTips: [
      'Genuinely try multiple sketches before committing to a final concept — adults and mentors involved are specifically advised to encourage this rather than accepting the first idea, and it shows in stronger entries',
      'Judging weighs both the visual artwork AND the accompanying written statement explaining the creative choices — a technically strong doodle with a weak or generic explanation is less competitive than one with a clear, thoughtful artist statement',
      'This is genuinely extremely competitive — around 30 winners are selected from thousands of entries across 40+ countries, so treat the process itself (building a thoughtful, original project) as the primary goal rather than expecting to become a finalist',
    ],
  ),
  CompetitionEntry(
    name: 'Congressional Art Competition',
    category: 'Visual Arts',
    categoryKey: 'visualArts',
    organizer: 'Congressional Institute / US House of Representatives',
    description:
        'A national visual art competition where high school students submit an original 2D artwork (painting, drawing, collage, print, mixed media, computer-generated art, or photograph) to their congressional district. Each Member of Congress selects one district winner, whose work is displayed in the US Capitol for nearly a year.',
    eligibility:
        'High school students residing in a participating congressional district within the US. One original 2D piece per student. US residents only. Open to high school students in a US congressional district, and each office sets its own deadline.',
    deadline: DateTime(2026, 5, 1),
    ageRange: 'High school (roughly ages 14-18)',
    cost: 'Free to enter',
    url:
        'https://www.house.gov/educators-and-students/congressional-art-competition',
    prepTips: [
      'Confirm your specific congressional district is participating and check for the exact local submission process — this varies by representative\'s office, not a single national portal',
      'This competition is genuinely distinctive for its civic dimension — the winning piece is displayed in the Cannon Tunnel or a comparable US Capitol corridor for nearly a year, viewed by Members of Congress, staff, and hundreds of thousands of visitors, and featured on House.gov',
      'Judging happens at the district level by local panels of artists and educators, so understanding the specific judges\' backgrounds and past winning styles in your district (if publicly available) can meaningfully inform your artistic approach',
    ],
  ),
  CompetitionEntry(
    name: 'Nikon Small World Photomicrography Competition',
    category: 'Visual Arts',
    categoryKey: 'visualArts',
    organizer: 'Nikon Instruments Inc.',
    description:
        'A globally recognized photography competition celebrating images and videos captured through a light microscope, open to researchers, photographers, and hobbyists of any skill level. Now in its sixth decade, it accepts all light microscopy methods including fluorescence, confocal, polarised light, and darkfield.',
    eligibility:
        'Open to anyone with an interest in microscope photography, genuinely international with entries received from every continent. No age restriction specified, making it accessible to motivated high school students with access to a light microscope.',
    deadline: DateTime(2027, 4, 30),
    ageRange: 'Open to all ages',
    cost: 'Free to enter',
    url: 'https://www.nikonsmallworld.com/',
    prepTips: [
      'IMPORTANT: images must genuinely be taken through a light microscope using a microscope objective — macro photography (close-up shots without a true microscope) is explicitly not eligible, and images taken with electron or other non-optical microscopes are also excluded',
      'The image does not need to be captured with Nikon-branded equipment — any light microscope qualifies, which genuinely widens access for students using school or university lab equipment rather than requiring specific brand gear',
      'AI-generated images are explicitly not permitted, and the sponsor reserves the right to request the original image file for verification — submit only genuine, unedited-beyond-standard-processing photomicrographs',
    ],
  ),
  CompetitionEntry(
    name: 'All American High School Film Festival',
    category: 'Visual Arts',
    categoryKey: 'visualArts',
    organizer: 'All American High School Film Festival (AAHSFF)',
    description:
        'One of the largest high school student film festivals in the US, held annually in New York City, showcasing short films, documentaries, and animations created by high schoolers, culminating in the Teen Indie Awards Show and red carpet event.',
    eligibility:
        'High school students creating an original film of 20 minutes or less (unless a specific category states otherwise). Entries submitted after the deadline are ineligible.',
    deadline: DateTime(2027, 7, 2),
    ageRange: 'High school (roughly ages 14-18)',
    cost: 'Entry fee applies (varies by submission timing/category)',
    url: 'https://www.hsfilmfest.com/',
    prepTips: [
      'The submission window is genuinely long, running from November through early July — this gives real flexibility to complete a polished film across a full school year rather than rushing production around a single tight deadline',
      'Beyond the core film competition, the festival hosts additional side opportunities like a Festival Photography Challenge for attendees, worth exploring if you\'re attending the New York event in person and want additional recognition beyond your main film submission',
      'The event culminates in a genuine red-carpet Teen Indie Awards Show at a real NYC venue — a tangible, memorable industry-style experience distinct from most other student film competitions that only offer online recognition',
    ],
  ),
  CompetitionEntry(
    name: 'National Speech & Debate Tournament',
    category: 'Humanities',
    categoryKey: 'humanities',
    organizer: 'National Speech & Debate Association (NSDA)',
    description:
        'The largest academic competition in the world, serving as the annual national championship for middle and high school speech and debate. Held since 1931, the 2026 tournament brought together over 7,000 students from 1,500 schools across formats including Congressional Debate, Public Forum, Lincoln-Douglas, and World Schools Debate. Students qualify through district tournaments held earlier in the season, not by registering directly for Nationals.',
    eligibility:
        'Students must qualify through NSDA district tournaments or a last-chance qualifier — this is not a direct-entry competition. Individual event limits apply (e.g. up to 4 speech events, no double entry between debate and speech).',
    deadline: DateTime(2027, 6, 13),
    ageRange: 'Middle and high school (roughly ages 11-18)',
    cost:
        'Registration and judge bond fees apply at the qualifying/national level',
    url: 'https://www.speechanddebate.org/',
    prepTips: [
      'IMPORTANT: you cannot register directly for Nationals — qualification happens through your local NSDA district tournament earlier in the season, so the real first step is finding and competing well at your district level, not applying to Nationals itself',
      'Legislation and topics for Congressional Debate and other formats are released well in advance of the tournament and are genuinely voted on in part by qualifying students themselves — following these releases (typically from spring onward) gives real lead time for research',
      'Beyond competitive results, NSDA explicitly recognizes dedication, leadership, and service alongside performance — building a genuine multi-year track record with your team matters for certain recognitions, not just single-tournament wins',
    ],
  ),
  CompetitionEntry(
    name: 'MIT Inspire Research Competition',
    category: 'Humanities',
    categoryKey: 'humanities',
    organizer: 'MIT Inspire',
    description:
        'A national high school research competition dedicated exclusively to the arts, humanities, and social sciences, where students conduct original research (not a summary essay) conveying an innovative idea or new perspective. Finalists present at MIT.',
    eligibility:
        'High school students across the US, competing individually or in teams of up to 2.',
    deadline: DateTime(2026, 11, 30),
    ageRange: 'High school (roughly ages 14-18)',
    cost: 'Free to enter',
    url: 'https://www.mitinspire.org/',
    prepTips: [
      'IMPORTANT: judges explicitly distinguish original research from a summary essay — your submission needs to convey a genuinely novel analysis or new perspective on your topic, not just synthesize existing sources, so pick a research question you can actually investigate rather than simply summarize',
      'This is genuinely one of the only major national research competitions dedicated exclusively to arts, humanities, and social sciences — a strong option for students whose research interests don\'t fit typical STEM-focused competitions',
      'For team submissions specifically, judges evaluate the balance of work shared between partners — choose a genuine collaborator who will contribute substantively, since an uneven division of labor is explicitly part of the judging criteria',
    ],
  ),
  CompetitionEntry(
    name: 'National High School Model United Nations (NHSMUN)',
    category: 'Humanities',
    categoryKey: 'humanities',
    organizer: 'International Model United Nations Association (IMUNA)',
    description:
        'The world\'s largest, most diverse, and most prestigious Model UN conference for secondary school students, established in 1975. Held annually in New York City at the New York Hilton Midtown, with delegates simulating major UN committees and, availability permitting, meeting at UN Headquarters itself. Registration is through a school delegation. Late registration opened on 1 November 2026 with no published end date. The 2027 conference runs 12 to 20 March 2027 in New York.',
    eligibility:
        'Open to schools and students from all countries worldwide; NHSMUN has hosted students from 130+ countries across its history. Delegates register as part of a school group.',
    deadline: DateTime(2026, 8, 31),
    ageRange: 'High school (roughly ages 14-18)',
    cost:
        'Conference fee applies, scaled by delegation size (non-refundable after January 1, with partial refunds available for earlier cancellations)',
    url: 'https://imuna.org/nhsmun/nyc/',
    prepTips: [
      'Registration genuinely fills to capacity every year with a waiting list — early registration opens months before the conference itself, so confirming your school\'s participation and securing a spot well ahead of the deadline matters more than last-minute preparation quality',
      'Delegates receive genuinely extensive individualized background guides for their assigned committee and country, including position-paper guidance and parliamentary procedure resources — using these thoroughly before the conference is the single most effective preparation step available',
      'NHSMUN is run entirely by an all-volunteer staff of top university students, and depending on scheduling, conference sessions may be held partly at actual UN Headquarters — a genuinely rare and prestigious venue distinction from most other Model UN conferences',
    ],
  ),
];
