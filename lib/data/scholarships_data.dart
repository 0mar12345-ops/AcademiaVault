class ScholarshipEntry {
  final String name;
  final String provider;
  final String region; // 'UAE' | 'UK' | 'USA' | 'Global'
  final String category; // 'merit' | 'need' | 'exchange'
  final DateTime deadline;
  final String amount;
  final String description;
  final String url;
  final String ageRange;
  final String eligibility;

  const ScholarshipEntry({
    required this.name,
    required this.provider,
    required this.region,
    required this.category,
    required this.deadline,
    required this.amount,
    required this.description,
    required this.url,
    required this.ageRange,
    required this.eligibility,
  });

  bool get isPast => deadline.isBefore(DateTime.now());
  bool get isClosing => !isPast && daysUntil <= 30;
  int get daysUntil => deadline.difference(DateTime.now()).inDays;
}

final kScholarships = <ScholarshipEntry>[
  ScholarshipEntry(
    name: 'NYU Abu Dhabi Undergraduate Scholarship',
    provider: 'New York University Abu Dhabi',
    region: 'UAE',
    category: 'need',
    deadline: DateTime(2027, 1, 15),
    amount:
        'Full need-blind financial aid - up to full tuition, housing and living expenses',
    description:
        'One of the world\'s most generous need-blind undergraduate programs. NYUAD considers applicants regardless of financial need and meets 100% of demonstrated need for admitted students.',
    url: 'https://admissions.nyuad.nyu.edu/apply/financial-aid/',
    ageRange: 'High school seniors / Year 13',
    eligibility:
        'Open internationally. No minimum GPA specified. Holistic review.',
  ),
  ScholarshipEntry(
    name: 'AUS Chancellor\'s Scholars Award',
    provider: 'American University of Sharjah',
    region: 'UAE',
    category: 'merit',
    deadline: DateTime(2027, 2, 1),
    amount: 'Up to 100% tuition coverage',
    description:
        'The most prestigious merit scholarship at AUS, covering full tuition for all degree programs including Architecture, Engineering, and Business. Awarded to the highest-achieving incoming students.',
    url: 'https://www.aus.edu/admissions/scholarships',
    ageRange: 'High school seniors / Year 13',
    eligibility: 'Requires high school average of 95% or higher.',
  ),
  ScholarshipEntry(
    name: 'Khalifa University Presidential Scholarship',
    provider: 'Khalifa University, Abu Dhabi',
    region: 'UAE',
    category: 'merit',
    deadline: DateTime(2026, 9, 15),
    amount: 'Full tuition + AED 20,000/month stipend + housing + flights',
    description:
        'One of the most comprehensive scholarships in the Arab world. Covers full tuition, on-campus accommodation, monthly stipend, medical insurance, and return flights for international students in STEM programs.',
    url: 'https://www.ku.ac.ae/scholarships',
    ageRange: 'Undergraduate applicants',
    eligibility:
        'Open internationally. STEM programs. Assessed automatically during admission.',
  ),
  ScholarshipEntry(
    name: 'UWC (United World Colleges) Scholarship',
    provider: 'United World Colleges',
    region: 'Global',
    category: 'merit',
    deadline: DateTime(2026, 11, 1),
    amount:
        'Fully funded - tuition, housing, and all academic costs (\$60,000–\$140,000 value)',
    description:
        'One of the most transformative scholarships available to teenagers worldwide. Students complete their final two years of high school (IB Diploma) at one of 18 UWC campuses globally, fully funded based on potential rather than academic results alone.',
    url: 'https://www.uwc.org/scholarships',
    ageRange: 'Ages 16–17 (for IB Diploma years)',
    eligibility:
        'Apply through your national UWC committee. Students in the UAE can check the UWC GCC committee at gcc.uwc.org for dates, which vary by committee.',
  ),
  ScholarshipEntry(
    name: 'Kennedy-Lugar Youth Exchange and Study (YES)',
    provider: 'US Department of State',
    region: 'USA',
    category: 'exchange',
    deadline: DateTime(2026, 10, 31),
    amount:
        'Fully funded US exchange year - flights, housing, stipend, and J-1 visa',
    description:
        'Fully funded academic year in the United States for students from eligible countries. Live with an American host family, attend a US high school, and build cross-cultural leadership skills. Highly competitive and prestigious.',
    url: 'https://www.yesprograms.org/',
    ageRange: 'Ages 15–17',
    eligibility:
        'Only open to students in a short list of countries. When checked in November 2026, the countries listed for the Spring 2027 round did not include the UAE. Check yesprogram.org for your country.',
  ),
  ScholarshipEntry(
    name: 'Coca-Cola Scholars Program',
    provider: 'Coca-Cola Scholars Foundation',
    region: 'USA',
    category: 'merit',
    deadline: DateTime(2026, 9, 30),
    amount: '\$20,000',
    description:
        'An achievement-based scholarship recognizing high school seniors for their capacity to lead and serve, and their commitment to making a significant impact on their schools and communities. 150 Coca-Cola Scholars are selected each year from a pool of exceptional applicants nationwide.',
    url: 'https://www.coca-colascholarsfoundation.org/apply/',
    ageRange: 'High school seniors graduating during the 2026-2027 school year',
    eligibility:
        'IMPORTANT: US Citizens, US Nationals, US Permanent Residents, Refugees, Asylees, Cuban-Haitian Entrants, or Humanitarian Parolees only — not open to international students without one of these specific statuses. Relevant primarily to US-citizen or permanent-resident students, including those attending international schools abroad.',
  ),
  ScholarshipEntry(
    name: 'Davis UWC Scholars Program',
    provider:
        'Davis United World College Scholars Program (Shelby Davis family)',
    region: 'USA',
    category: 'need',
    deadline: DateTime(2027, 1, 1),
    amount:
        'Need-based, up to full cost of attendance depending on partner university (e.g. up to \$40,000/year at some institutions)',
    description:
        'The world\'s largest privately funded international undergraduate scholarship programme, providing need-based financial aid to graduates of United World College (UWC) high schools pursuing undergraduate study at over 100 partner universities across the United States.',
    url: 'https://uwc.org/davis-uwc-scholars-program/',
    ageRange: 'Graduating UWC students (typically ages 18-19)',
    eligibility:
        'IMPORTANT: restricted specifically to graduates of one of the 18 United World College (UWC) high schools worldwide who complete the IB Diploma Programme there — not open to students from other schools. There is no separate application; eligible students are automatically nominated by their university upon admission and demonstrated financial need.',
  ),
  ScholarshipEntry(
    name: 'QuestBridge National College Match',
    provider: 'QuestBridge',
    region: 'USA',
    category: 'need',
    deadline: DateTime(2026, 9, 30),
    amount:
        'Full four-year scholarship (tuition, housing, meals, and other costs), some awards valued over \$325,000 total',
    description:
        'A combination college-admission and scholarship program connecting high-achieving high school seniors from low-income backgrounds with early admission and full four-year scholarships at 55 top US partner colleges, including Stanford, Yale, and MIT. Applications are reviewed holistically with no absolute GPA or test-score cutoffs.',
    url:
        'https://www.questbridge.org/apply-to-college/programs/national-college-match/apply',
    ageRange: 'High school seniors',
    eligibility:
        'IMPORTANT: open to high school seniors currently attending high school in the US, and US Citizens/Permanent Residents living abroad — international students living outside the US without US citizenship/permanent residency are NOT eligible. Primarily intended for students from low-income backgrounds (households earning roughly under \$65,000/year for a family of four, though the programme reviews holistically without a strict cutoff).',
  ),
  ScholarshipEntry(
    name: 'Jack Kent Cooke Foundation College Scholarship',
    provider: 'Jack Kent Cooke Foundation',
    region: 'USA',
    category: 'need',
    deadline: DateTime(2027, 1, 1),
    amount:
        'Up to \$55,000/year (last-dollar funding covering tuition, living expenses, books, and required fees after other institutional aid)',
    description:
        'The largest undergraduate scholarship programme available to high-achieving high school seniors with financial need, supporting students through four-year colleges and universities alongside comprehensive educational advising, cohort-based programming, and a network of nearly 3,200 Cooke Scholars and Alumni.',
    url: 'https://www.jkcf.org/our-scholarships/college-scholarship-program/',
    ageRange: 'High school seniors',
    eligibility:
        'IMPORTANT: requires completing all four years of high school in the US or a US territory. Financial need is central to eligibility — families are typically considered up to an adjusted gross income of roughly \$95,000, alongside a strong academic record (a minimum unweighted GPA around 3.75 is typically expected). Applications open through the Common App in August.',
  ),
  ScholarshipEntry(
    name: 'Edinburgh Global Undergraduate Mathematics Scholarship',
    provider: 'University of Edinburgh',
    region: 'UK',
    category: 'merit',
    deadline: DateTime(2027, 3, 31),
    amount:
        '£5,000/year (typical undergraduate award range for Edinburgh Global scholarships; confirm exact amount on official page)',
    description:
        'A merit-based undergraduate scholarship awarded to international applicants demonstrating outstanding academic performance in mathematics, part of the University of Edinburgh\'s broader Edinburgh Global scholarship programme supporting talented students from around the world.',
    url:
        'https://registryservices.ed.ac.uk/student-funding/undergraduate/international',
    ageRange: 'Undergraduate applicants (roughly ages 17-19)',
    eligibility:
        'International (non-UK/EU) applicants applying for undergraduate Mathematics study at the University of Edinburgh, demonstrating outstanding academic performance. Applicants must already have applied for admission to the University before applying for the scholarship.',
  ),
  ScholarshipEntry(
    name: 'Reach Oxford Scholarship',
    provider: 'University of Oxford',
    region: 'UK',
    category: 'need',
    deadline: DateTime(2027, 2, 4),
    amount:
        'Full tuition and college fees, living expenses grant, and one return airfare per year, for 3-4 years depending on course length',
    description:
        'A highly competitive scholarship for students from developing countries who, for political or financial reasons, cannot pursue an equivalent degree in their home country. Covers all Oxford undergraduate courses except Medicine. Only 2-3 scholarships are awarded each year.',
    url:
        'https://www.ox.ac.uk/admissions/undergraduate/fees-and-funding/oxford-support/reach-oxford-scholarship',
    ageRange: 'Undergraduate applicants (roughly ages 17-19)',
    eligibility:
        'IMPORTANT: applicants must be nationals of a country on the OECD Development Assistance Committee (DAC) list of countries receiving official development assistance — check the official list before applying, as this excludes many countries. Applicants must first apply to Oxford via UCAS and receive an offer before applying for the scholarship itself; priority is given to those who have not previously undertaken undergraduate study.',
  ),
  ScholarshipEntry(
    name: 'Sutton Trust Fulbright US Programme',
    provider: 'Sutton Trust / US-UK Fulbright Commission',
    region: 'UK',
    category: 'need',
    deadline: DateTime(2027, 1, 11),
    amount:
        'Fully funded — covers all residentials, accommodation, travel, food, admissions test preparation, and admissions guidance',
    description:
        'A free, fully-funded programme introducing UK state school students to the American higher education system, including SAT preparation support, US-application guidance, and residential events, culminating in support to actually apply to US universities.',
    url: 'https://us.suttontrust.com/',
    ageRange:
        'Year 12 (England/Wales), S5 (Scotland), or Year 13 (Northern Ireland)',
    eligibility:
        'IMPORTANT: restricted specifically to students at UK STATE-FUNDED (non-fee-paying) schools — not open to students at private/independent schools, and not open to students outside the UK state school system. Also intended for students from low or middle income families (generally household income around £50,000 or less).',
  ),
  ScholarshipEntry(
    name: 'AUS President\'s Scholarship',
    provider: 'American University of Sharjah',
    region: 'UAE',
    category: 'merit',
    deadline: DateTime(2027, 4, 1),
    amount: 'Full tuition, housing, monthly stipend, and medical insurance',
    description:
        'AUS\'s flagship merit scholarship for new first-year students who completed secondary education outside the UAE, covering full tuition alongside housing, a living stipend, and medical insurance. AUS also offers the related Chancellor\'s Scholars Award (75-100% coverage) and tiered Merit Scholarships (10-30% coverage) for students within different eligibility bands.',
    url: 'https://www.aus.edu/admissions/financial-grants-and-scholarships',
    ageRange: 'Incoming first-year undergraduate students',
    eligibility:
        'For students who completed their secondary education outside the UAE. Applicants must express interest in the scholarship as part of their AUS admission application; nominations from schools must be submitted by the stated deadline. A high school average typically around 95% or higher is expected for the top-tier awards.',
  ),
  ScholarshipEntry(
    name: 'NYU Abu Dhabi Need-Blind Financial Aid',
    provider: 'New York University Abu Dhabi',
    region: 'UAE',
    category: 'need',
    deadline: DateTime(2027, 1, 5),
    amount:
        'Meets 100% of demonstrated financial need, up to full cost of attendance',
    description:
        'NYU Abu Dhabi is genuinely need-blind for undergraduate admission — a student\'s financial situation does not affect their chances of admission — and the university commits to meeting 100% of every admitted student\'s demonstrated financial need through grants.',
    url: 'https://nyuad.nyu.edu/en/admissions/tuition-and-financial-aid.html',
    ageRange: 'Undergraduate applicants (roughly ages 17-19)',
    eligibility:
        'Automatically considered for all admitted students as part of the standard NYU Abu Dhabi application — no separate scholarship application is required. Financial aid is based on demonstrated need as assessed through the standard financial aid application process (e.g. CSS Profile or equivalent international documentation).',
  ),
  ScholarshipEntry(
    name: 'AUS Merit Scholarship',
    provider: 'American University of Sharjah',
    region: 'UAE',
    category: 'merit',
    deadline: DateTime(2027, 3, 5),
    amount:
        '10-30% of tuition and lab fees (e.g. roughly AED 22,175/year at the 20% tier, based on current AUS tuition)',
    description:
        'A renewable merit scholarship automatically awarded at the time of admission processing to students with strong academic records, open to both international and UAE-based students. Distinct from AUS\'s higher-tier President\'s and Chancellor\'s Scholarships, this is a more accessible entry-level merit award covering a smaller but still meaningful share of costs.',
    url: 'https://www.aus.edu/admissions/financial-grants-and-scholarships',
    ageRange: 'Incoming and current undergraduate students',
    eligibility:
        'Automatically considered based on strong academic record during the standard admission application — no separate scholarship application is typically needed. A minimum GPA (typically in the 3.0-3.5 range) is expected, and the scholarship is renewable each semester provided the student maintains their GPA and continues to meet eligibility standards.',
  ),
  ScholarshipEntry(
    name: 'AFS Global STEM Changemakers',
    provider: 'AFS Intercultural Programs (funded by bp)',
    region: 'Global',
    category: 'merit',
    deadline: DateTime(2027, 1, 15),
    amount:
        'Full scholarship (covers programme costs; verify exact coverage details on official page)',
    description:
        'A full-scholarship intercultural exchange programme combining STEM and sustainability focus, helping students develop skills for a sustainable future while broadening global awareness through an international AFS exchange experience.',
    url: 'https://afs.org/study-abroad/',
    ageRange: 'High school age (typically 15-18)',
    eligibility:
        'Open to students interested in STEM and sustainability applying through AFS\'s network of national partner organizations; specific eligibility (home country, exact age range) varies by AFS national partner — confirm via your local AFS office or the official programme page before applying.',
  ),
];
