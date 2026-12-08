/// Authoritative reference mock datasets derived directly from web frontend
/// (my-frontend/src/components/student/constants.ts) and PROJECT.md.
class MockFixtures {
  MockFixtures._();

  /// 7 canonical application stages.
  static const List<Map<String, dynamic>> defaultApplicationStages = [
    {
      'id': 1,
      'title': 'Profile Assessment',
      'description':
          'Academic credential evaluation and preliminary eligibility check',
      'tasks': [
        'Complete academic profile',
        'Upload unofficial transcripts',
        'Initial counselor evaluation',
      ],
    },
    {
      'id': 2,
      'title': 'University Shortlisting',
      'description':
          'Select reach, target, and safe universities with counselor guidance',
      'tasks': [
        'Review counselor recommendations',
        'Finalize 3-5 target universities',
        'Confirm course intake deadlines',
      ],
    },
    {
      'id': 3,
      'title': 'Application Submission',
      'description':
          'Compile documents, finalize SOP & LORs, submit portal applications',
      'tasks': [
        'Draft Statement of Purpose (SOP)',
        'Acquire 2 academic/professional LORs',
        'Pay university application fees',
        'Submit official application',
      ],
    },
    {
      'id': 4,
      'title': 'Offer & Acceptance',
      'description':
          'Receive conditional/unconditional offers and pay tuition deposit',
      'tasks': [
        'Review offer conditions',
        'Accept offer letter',
        'Pay tuition deposit / obtain I-20 or CAS',
      ],
    },
    {
      'id': 5,
      'title': 'Visa Processing',
      'description':
          'Prepare financial proof, schedule biometrics, and attend visa interview',
      'tasks': [
        'Compile financial solvency proof',
        'Submit student visa application form',
        'Schedule consulate appointment',
        'Complete mock visa interview',
      ],
    },
    {
      'id': 6,
      'title': 'Pre-Departure Briefing',
      'description':
          'Flight booking, accommodation search, and pre-departure orientation',
      'tasks': [
        'Book flights',
        'Secure campus/off-campus housing',
        'Attend FF Overseas pre-departure session',
      ],
    },
    {
      'id': 7,
      'title': 'Arrived & Enrolled',
      'description':
          'Arrival at university destination and course orientation kickoff',
      'tasks': [
        'Airport immigration clearance',
        'Check-in at accommodation',
        'University campus registration',
      ],
    },
  ];

  /// 7 mandatory vault documents.
  static const List<Map<String, dynamic>> mandatoryDocuments = [
    {
      'id': 'doc_passport',
      'name': 'International Passport',
      'category': 'Identity',
      'required': true,
      'description':
          'Valid passport copy with at least 6 months validity from intake date',
    },
    {
      'id': 'doc_transcripts',
      'name': 'Academic Transcripts',
      'category': 'Academics',
      'required': true,
      'description':
          'High school / undergraduate official consolidated transcripts',
    },
    {
      'id': 'doc_english_test',
      'name': 'English Proficiency Scorecard',
      'category': 'Testing',
      'required': true,
      'description': 'IELTS, TOEFL iBT, PTE, or Duolingo scorecard',
    },
    {
      'id': 'doc_sop',
      'name': 'Statement of Purpose (SOP)',
      'category': 'Application',
      'required': true,
      'description':
          'Detailed personal essay covering academic background and study goals',
    },
    {
      'id': 'doc_lors',
      'name': 'Letters of Recommendation (LORs)',
      'category': 'Application',
      'required': true,
      'description':
          '2 letters from academic professors or professional managers',
    },
    {
      'id': 'doc_financial',
      'name': 'Financial Proof & Bank Statements',
      'category': 'Finance',
      'required': true,
      'description':
          'Bank statements / loan sanction letters covering 1-year tuition and living costs',
    },
    {
      'id': 'doc_resume',
      'name': 'Updated Curriculum Vitae (Resume)',
      'category': 'Application',
      'required': true,
      'description':
          'Comprehensive CV highlighting education, projects, and work experience',
    },
  ];

  /// 5 consulate cities for live slot tracking.
  static const List<String> consulateCities = [
    'New Delhi',
    'Mumbai',
    'Hyderabad',
    'Chennai',
    'Kolkata',
  ];

  /// Canonical list of sample universities matching constants.ts.
  static const List<Map<String, dynamic>> sampleUniversities = [
    {
      'id': 'uni_toronto',
      'name': 'University of Toronto',
      'country': 'Canada',
      'city': 'Toronto, ON',
      'ranking': 21,
      'acceptanceRate': '43%',
      'annualTuition': 45000,
      'currency': 'CAD',
      'popularPrograms': ['Computer Science', 'Data Science', 'MBA'],
    },
    {
      'id': 'uni_ubc',
      'name': 'University of British Columbia',
      'country': 'Canada',
      'city': 'Vancouver, BC',
      'ranking': 34,
      'acceptanceRate': '52%',
      'annualTuition': 42000,
      'currency': 'CAD',
      'popularPrograms': ['Artificial Intelligence', 'Software Engineering'],
    },
    {
      'id': 'uni_mcgill',
      'name': 'McGill University',
      'country': 'Canada',
      'city': 'Montreal, QC',
      'ranking': 30,
      'acceptanceRate': '46%',
      'annualTuition': 38000,
      'currency': 'CAD',
      'popularPrograms': ['Biomedical Engineering', 'Management'],
    },
    {
      'id': 'uni_oxford',
      'name': 'University of Oxford',
      'country': 'UK',
      'city': 'Oxford, England',
      'ranking': 3,
      'acceptanceRate': '17%',
      'annualTuition': 34000,
      'currency': 'GBP',
      'popularPrograms': ['PPE', 'Computer Science', 'Law'],
    },
  ];
}
