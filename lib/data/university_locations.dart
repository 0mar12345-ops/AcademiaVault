class UniversityLocation {
  final String city;
  final double lat;
  final double lng;
  const UniversityLocation(this.city, this.lat, this.lng);
}

const Map<String, UniversityLocation> universityLocations = {
  // ── United States ──────────────────────────────────────────────────────────
  'MIT': UniversityLocation('Cambridge, MA', 42.36, -71.09),
  'Harvard University': UniversityLocation('Cambridge, MA', 42.37, -71.12),
  'Yale University': UniversityLocation('New Haven, CT', 41.31, -72.93),
  'Princeton University': UniversityLocation('Princeton, NJ', 40.35, -74.66),
  'Columbia University': UniversityLocation('New York, NY', 40.81, -73.96),
  'Cornell University': UniversityLocation('Ithaca, NY', 42.45, -76.48),
  'Brown University': UniversityLocation('Providence, RI', 41.83, -71.40),
  'Dartmouth College': UniversityLocation('Hanover, NH', 43.70, -72.29),
  'University of Pennsylvania': UniversityLocation(
    'Philadelphia, PA',
    39.95,
    -75.19,
  ),
  'Stanford University': UniversityLocation('Stanford, CA', 37.43, -122.17),
  'New York University (NYU)': UniversityLocation(
    'New York, NY',
    40.73,
    -74.00,
  ),
  'Duke University': UniversityLocation('Durham, NC', 36.00, -78.94),
  'University of Chicago': UniversityLocation('Chicago, IL', 41.79, -87.60),
  'Northwestern University': UniversityLocation('Evanston, IL', 42.06, -87.68),
  'Johns Hopkins University': UniversityLocation(
    'Baltimore, MD',
    39.33,
    -76.62,
  ),
  'Georgetown University': UniversityLocation(
    'Washington, DC',
    38.91,
    -77.07,
  ),
  'UC Berkeley': UniversityLocation('Berkeley, CA', 37.87, -122.26),
  'UCLA': UniversityLocation('Los Angeles, CA', 34.07, -118.44),
  'University of Michigan': UniversityLocation('Ann Arbor, MI', 42.28, -83.74),
  'Vanderbilt University': UniversityLocation('Nashville, TN', 36.14, -86.80),
  'Rice University': UniversityLocation('Houston, TX', 29.72, -95.40),
  'University of Virginia': UniversityLocation(
    'Charlottesville, VA',
    38.03,
    -78.50,
  ),
  'University of North Carolina at Chapel Hill': UniversityLocation(
    'Chapel Hill, NC',
    35.91,
    -79.05,
  ),
  'Carnegie Mellon University': UniversityLocation(
    'Pittsburgh, PA',
    40.44,
    -79.94,
  ),
  'Purdue University': UniversityLocation(
    'West Lafayette, IN',
    40.43,
    -86.92,
  ),
  'Emory University': UniversityLocation('Atlanta, GA', 33.79, -84.32),
  'University of Illinois Urbana-Champaign': UniversityLocation(
    'Urbana-Champaign, IL',
    40.10,
    -88.23,
  ),
  'University of Washington': UniversityLocation('Seattle, WA', 47.66, -122.31),
  'University of Wisconsin-Madison': UniversityLocation(
    'Madison, WI',
    43.08,
    -89.41,
  ),
  'Georgia Institute of Technology': UniversityLocation(
    'Atlanta, GA',
    33.78,
    -84.40,
  ),
  'University of Southern California': UniversityLocation(
    'Los Angeles, CA',
    34.02,
    -118.29,
  ),
  'Tufts University': UniversityLocation('Medford, MA', 42.41, -71.12),
  'Wake Forest University': UniversityLocation(
    'Winston-Salem, NC',
    36.13,
    -80.28,
  ),
  'Ohio State University': UniversityLocation('Columbus, OH', 40.00, -83.02),
  'University of Texas at Austin': UniversityLocation(
    'Austin, TX',
    30.28,
    -97.73,
  ),
  'University of Miami': UniversityLocation('Coral Gables, FL', 25.72, -80.28),
  'Indiana University Bloomington': UniversityLocation(
    'Bloomington, IN',
    39.17,
    -86.52,
  ),
  'Arizona State University': UniversityLocation('Tempe, AZ', 33.42, -111.93),

  // ── Canada ─────────────────────────────────────────────────────────────────
  'University of Toronto': UniversityLocation('Toronto, ON', 43.66, -79.40),
  'McGill University': UniversityLocation('Montreal, QC', 45.50, -73.58),
  'University of British Columbia': UniversityLocation(
    'Vancouver, BC',
    49.26,
    -123.25,
  ),
  'University of Waterloo': UniversityLocation('Waterloo, ON', 43.47, -80.54),
  'McMaster University': UniversityLocation('Hamilton, ON', 43.26, -79.92),
  "Queen's University": UniversityLocation('Kingston, ON', 44.23, -76.50),
  'Western University': UniversityLocation('London, ON', 43.01, -81.27),
  'University of Calgary': UniversityLocation('Calgary, AB', 51.08, -114.13),
  'Simon Fraser University': UniversityLocation('Burnaby, BC', 49.28, -122.92),
  'York University': UniversityLocation('Toronto, ON', 43.77, -79.50),
  'Dalhousie University': UniversityLocation('Halifax, NS', 44.64, -63.58),

  // United Kingdom
  'University of Oxford': UniversityLocation('Oxford, England', 51.75, -1.26),
  'University of Cambridge': UniversityLocation(
    'Cambridge, England',
    52.21,
    0.12,
  ),
  'Imperial College London': UniversityLocation(
    'London, England',
    51.50,
    -0.17,
  ),
  'London School of Economics': UniversityLocation(
    'London, England',
    51.51,
    -0.12,
  ),
  'University College London (UCL)': UniversityLocation(
    'London, England',
    51.52,
    -0.13,
  ),
  "King's College London": UniversityLocation(
    'London, England',
    51.51,
    -0.12,
  ),
  'University of Edinburgh': UniversityLocation(
    'Edinburgh, Scotland',
    55.95,
    -3.19,
  ),
  'University of Warwick': UniversityLocation(
    'Coventry, England',
    52.38,
    -1.56,
  ),
  'University of Manchester': UniversityLocation(
    'Manchester, England',
    53.47,
    -2.23,
  ),
  'University of Bristol': UniversityLocation(
    'Bristol, England',
    51.46,
    -2.60,
  ),
  'Durham University': UniversityLocation('Durham, England', 54.78, -1.58),
  'University of Bath': UniversityLocation('Bath, England', 51.38, -2.33),
  'University of Leeds': UniversityLocation('Leeds, England', 53.81, -1.55),
  'University of Southampton': UniversityLocation(
    'Southampton, England',
    50.93,
    -1.40,
  ),
  'University of Nottingham': UniversityLocation(
    'Nottingham, England',
    52.94,
    -1.19,
  ),
  'University of St Andrews': UniversityLocation(
    'St Andrews, Scotland',
    56.34,
    -2.80,
  ),
  'University of Glasgow': UniversityLocation(
    'Glasgow, Scotland',
    55.87,
    -4.29,
  ),
  'University of Exeter': UniversityLocation('Exeter, England', 50.74, -3.53),
  'University of Sheffield': UniversityLocation(
    'Sheffield, England',
    53.38,
    -1.49,
  ),
  'Cardiff University': UniversityLocation('Cardiff, Wales', 51.48, -3.18),
  'University of Birmingham': UniversityLocation(
    'Birmingham, England',
    52.45,
    -1.93,
  ),
  'Newcastle University': UniversityLocation(
    'Newcastle upon Tyne, England',
    54.98,
    -1.61,
  ),
  'Queen Mary University of London': UniversityLocation(
    'London, England',
    51.52,
    -0.04,
  ),
  'Royal Holloway, University of London': UniversityLocation(
    'Egham, England',
    51.43,
    -0.56,
  ),
  'Lancaster University': UniversityLocation(
    'Lancaster, England',
    54.04,
    -2.78,
  ),
  'Loughborough University': UniversityLocation(
    'Loughborough, England',
    52.76,
    -1.24,
  ),
  'University of Leicester': UniversityLocation(
    'Leicester, England',
    52.62,
    -1.12,
  ),
  'University of Sussex': UniversityLocation(
    'Falmer, England',
    50.86,
    -0.09,
  ),
  'Aston University': UniversityLocation('Birmingham, England', 52.49, -1.89),
  'University of East Anglia': UniversityLocation(
    'Norwich, England',
    52.62,
    1.24,
  ),
  'Heriot-Watt University': UniversityLocation(
    'Edinburgh, Scotland',
    55.91,
    -3.32,
  ),
  'University of Dundee': UniversityLocation('Dundee, Scotland', 56.46, -2.98),

  // Australia
  'University of Melbourne': UniversityLocation(
    'Melbourne, VIC',
    -37.80,
    144.96,
  ),
  'University of Sydney': UniversityLocation('Sydney, NSW', -33.89, 151.19),
  'UNSW Sydney': UniversityLocation('Sydney, NSW', -33.92, 151.23),
  'Monash University': UniversityLocation('Melbourne, VIC', -37.91, 145.13),
  'Australian National University': UniversityLocation(
    'Canberra, ACT',
    -35.28,
    149.12,
  ),
  'University of Queensland': UniversityLocation(
    'Brisbane, QLD',
    -27.50,
    153.01,
  ),
  'Adelaide University': UniversityLocation('Adelaide, SA', -34.92, 138.60),
  'Macquarie University': UniversityLocation('Sydney, NSW', -33.77, 151.11),
  'RMIT University': UniversityLocation('Melbourne, VIC', -37.81, 144.96),
  'University of Technology Sydney': UniversityLocation(
    'Sydney, NSW',
    -33.88,
    151.20,
  ),

  // Middle East
  'NYU Abu Dhabi': UniversityLocation('Abu Dhabi, UAE', 24.52, 54.43),
  'Khalifa University': UniversityLocation('Abu Dhabi, UAE', 24.43, 54.65),
  'American University of Sharjah': UniversityLocation(
    'Sharjah, UAE',
    25.31,
    55.49,
  ),
  'MBZUAI': UniversityLocation('Masdar City, Abu Dhabi, UAE', 24.43, 54.61),
  'Alfaisal University': UniversityLocation('Riyadh, Saudi Arabia', 24.73, 46.63),
  'American University of Kuwait': UniversityLocation(
    'Salmiya, Kuwait',
    29.33,
    48.08,
  ),
  'Qatar University': UniversityLocation('Doha, Qatar', 25.38, 51.49),
  'The American University in Cairo': UniversityLocation(
    'New Cairo, Egypt',
    30.02,
    31.50,
  ),
  'American University of Beirut': UniversityLocation(
    'Beirut, Lebanon',
    33.90,
    35.48,
  ),
  'American University in Dubai': UniversityLocation(
    'Dubai, UAE',
    25.12,
    55.24,
  ),
  'University of Wollongong in Dubai': UniversityLocation(
    'Dubai Knowledge Park, Dubai, UAE',
    25.10,
    55.17,
  ),
  'Zayed University': UniversityLocation(
    'Abu Dhabi (also Dubai campus)',
    24.45,
    54.60,
  ),
  'University of Sharjah': UniversityLocation('Sharjah, UAE', 25.33, 55.51),
  'Ajman University': UniversityLocation('Al Jurf, Ajman, UAE', 25.42, 55.47),
  'United Arab Emirates University': UniversityLocation(
    'Al Ain, UAE',
    24.22,
    55.71,
  ),
  'Abu Dhabi University': UniversityLocation('Abu Dhabi, UAE', 24.43, 54.62),
  'American University of Ras Al Khaimah': UniversityLocation(
    'Ras Al Khaimah, UAE',
    25.78,
    55.94,
  ),
  'Middlesex University Dubai': UniversityLocation(
    'Dubai Knowledge Park, Dubai, UAE',
    25.10,
    55.17,
  ),
  'Amity University Dubai': UniversityLocation(
    'Dubai International Academic City, Dubai, UAE',
    25.12,
    55.41,
  ),
  'Canadian University Dubai': UniversityLocation(
    'City Walk, Dubai, UAE',
    25.20,
    55.26,
  ),
  'Al Qasimia University': UniversityLocation('Sharjah, UAE', 25.30, 55.46),

  // Asia
  'National University of Singapore (NUS)': UniversityLocation(
    'Singapore',
    1.30,
    103.77,
  ),
  'Nanyang Technological University': UniversityLocation(
    'Singapore',
    1.35,
    103.68,
  ),
  'University of Hong Kong': UniversityLocation('Hong Kong', 22.28, 114.14),
  'Hong Kong University of Science and Technology': UniversityLocation(
    'Hong Kong',
    22.34,
    114.26,
  ),
  'University of Tokyo': UniversityLocation('Tokyo, Japan', 35.71, 139.76),
  'Seoul National University': UniversityLocation(
    'Seoul, South Korea',
    37.46,
    126.95,
  ),
  'Tsinghua University': UniversityLocation('Beijing, China', 40.00, 116.33),
  'Peking University': UniversityLocation('Beijing, China', 39.99, 116.31),
  'Yonsei University': UniversityLocation('Seoul, South Korea', 37.56, 126.94),
  // Network of campuses; pin is a placeholder at New Delhi
  'Indian Institute of Technology (IIT) System': UniversityLocation(
    'India (23 campuses)',
    28.54,
    77.19,
  ),
  'Lahore University of Management Sciences (LUMS)': UniversityLocation(
    'Lahore, Pakistan',
    31.47,
    74.41,
  ),
  'Chulalongkorn University': UniversityLocation(
    'Bangkok, Thailand',
    13.74,
    100.53,
  ),
  'Ateneo de Manila University': UniversityLocation(
    'Quezon City, Philippines',
    14.64,
    121.08,
  ),
  'Institut Teknologi Bandung': UniversityLocation(
    'Bandung, Indonesia',
    -6.89,
    107.61,
  ),

  // Other
  'University of Auckland': UniversityLocation(
    'Auckland, New Zealand',
    -36.85,
    174.77,
  ),
  'ETH Zurich': UniversityLocation('Zurich, Switzerland', 47.38, 8.55),
  'Bocconi University': UniversityLocation('Milan, Italy', 45.45, 9.19),
  'Trinity College Dublin': UniversityLocation('Dublin, Ireland', 53.34, -6.26),
  'Technical University of Munich': UniversityLocation(
    'Munich, Germany',
    48.15,
    11.57,
  ),
  'Sciences Po': UniversityLocation('Paris, France', 48.85, 2.33),
  'University of Amsterdam': UniversityLocation(
    'Amsterdam, Netherlands',
    52.37,
    4.90,
  ),
  'Sapienza University of Rome': UniversityLocation('Rome, Italy', 41.90, 12.51),
  'LUISS Guido Carli': UniversityLocation('Rome, Italy', 41.93, 12.48),
  'Humboldt University of Berlin': UniversityLocation(
    'Berlin, Germany',
    52.52,
    13.39,
  ),
  'Université Paris-Saclay': UniversityLocation(
    'Gif-sur-Yvette, France',
    48.71,
    2.17,
  ),
  'Charles University': UniversityLocation('Prague, Czech Republic', 50.09, 14.42),
  'Jagiellonian University': UniversityLocation('Krakow, Poland', 50.06, 19.92),
  'Babeș-Bolyai University': UniversityLocation(
    'Cluj-Napoca, Romania',
    46.77,
    23.59,
  ),
  'Comenius University Bratislava': UniversityLocation(
    'Bratislava, Slovakia',
    48.15,
    17.08,
  ),
  'Taras Shevchenko National University of Kyiv': UniversityLocation(
    'Kyiv, Ukraine',
    50.44,
    30.51,
  ),
  'Eötvös Loránd University': UniversityLocation(
    'Budapest, Hungary',
    47.49,
    19.06,
  ),
  'University of Ljubljana': UniversityLocation('Ljubljana, Slovenia', 46.05, 14.51),
  'University of Belgrade': UniversityLocation('Belgrade, Serbia', 44.82, 20.46),
  'University of Zagreb': UniversityLocation('Zagreb, Croatia', 45.81, 15.98),
  'Ss. Cyril and Methodius University in Skopje': UniversityLocation(
    'Skopje, North Macedonia',
    41.99,
    21.43,
  ),
  'University of Cape Town': UniversityLocation(
    'Cape Town, South Africa',
    -33.96,
    18.46,
  ),
  'Pontificia Universidad Católica de Chile': UniversityLocation(
    'Santiago, Chile',
    -33.44,
    -70.65,
  ),
  'Instituto Tecnológico Autónomo de México (ITAM)': UniversityLocation(
    'Mexico City, Mexico',
    19.36,
    -99.18,
  ),
};
