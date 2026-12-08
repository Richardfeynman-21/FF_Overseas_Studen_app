/// Rule-based deterministic NLP Bot Engine for Fly & Flourish AI Counselor.
/// Matches keyword intents and outputs rich replies with interactive widget payloads.

class NLPBotResponse {
  final String text;
  final String? embeddedWidgetType;
  final Map<String, dynamic>? widgetPayload;

  const NLPBotResponse({
    required this.text,
    this.embeddedWidgetType,
    this.widgetPayload,
  });
}

class NLPBotEngine {
  NLPBotEngine._();

  /// Evaluates student query and generates contextual response with optional widget triggers.
  static NLPBotResponse evaluate(String query) {
    final lower = query.toLowerCase().trim();

    // 1. Scholarships & Funding
    if (_matches(lower, [
      'scholarship',
      'funding',
      'financial aid',
      'grant',
      'fellowship',
      'fees waiver'
    ])) {
      return const NLPBotResponse(
        text:
            "We offer guidance on both merit-based and need-based global scholarships! For Fall 2026:\n\n"
            "• **USA**: Up to \$30,000/yr (Institutional merit + graduate research assistantships)\n"
            "• **Canada**: Lester B. Pearson full-ride & International Major Entrance Awards\n"
            "• **UK**: Clarendon Fund & Gates Cambridge full tuition\n"
            "• **Germany**: DAAD monthly stipend up to €1,200/mo\n\n"
            "Use our Scholarship Assessor below to calculate your estimated funding eligibility!",
        embeddedWidgetType: 'scholarship_calculator',
        widgetPayload: {
          'countries': ['USA', 'Canada', 'UK', 'Australia', 'Germany'],
          'suggestedExcellence': 'CAD \$17,500 Base Stipend',
        },
      );
    }

    // 2. Visa & Mock Interview
    if (_matches(lower, [
      'visa',
      'f1',
      'f-1',
      'sevis',
      'ds-160',
      'ds160',
      'consulate',
      'embassy',
      'mock interview',
      'interview'
    ])) {
      return const NLPBotResponse(
        text:
            "Your visa readiness score is currently **60%**! You have completed your I-20 verification and SEVIS fee payment, and your DS-160 form is active.\n\n"
            "Key next step: Schedule your Mock Interview with Ms. Priya Sharma to prepare for common consular questions regarding student intent and financial solvency.",
        embeddedWidgetType: 'visa_guide',
        widgetPayload: {
          'targetCountry': 'USA',
          'activeStep': 'DS-160 Form Filing',
          'visaReadinessScore': 60,
        },
      );
    }

    // 3. Counselor / Human Callback
    if (_matches(lower, [
      'counselor',
      'advisor',
      'agent',
      'priya',
      'human',
      'call',
      'callback',
      'talk',
      'speak',
      'contact',
      'support'
    ])) {
      return const NLPBotResponse(
        text:
            "Your dedicated Senior Overseas Advisor is **Ms. Priya Sharma**. She specializes in North American STEM admissions.\n\n"
            "• **Email**: priya.sharma@ffoverseas.in\n"
            "• **Hotline**: +91 98765 43210\n"
            "• **Office Hours**: Mon–Sat, 9:00 AM – 6:00 PM IST\n\n"
            "You can request an immediate callback using the button below:",
        embeddedWidgetType: 'advisor_card',
        widgetPayload: {
          'counselorName': 'Ms. Priya Sharma',
          'phone': '+91 98765 43210',
          'rating': 4.9,
          'specialty': 'North American STEM Admissions',
        },
      );
    }

    // 4. Document Vault & Missing Documents
    if (_matches(lower, [
      'document',
      'vault',
      'lor',
      'sop',
      'transcript',
      'passport',
      'upload',
      'checklist',
      'certificate'
    ])) {
      return const NLPBotResponse(
        text: "Your Document Vault progress: **3 of 7 documents approved**!\n\n"
            "✅ Verified: Passport Copy, Academic Transcripts, IELTS Score\n"
            "⏳ Pending Review: SOP, Financial Statement\n"
            "❌ Required Action: **Letters of Recommendation (LOR)** and **Passport Photos** are still missing.\n\n"
            "Tap below to jump directly to the Document Vault dropzone:",
        embeddedWidgetType: 'vault_shortcut',
        widgetPayload: {
          'missingDocs': [
            'Letters of Recommendation (LOR)',
            'Passport Size Photographs'
          ],
          'verifiedCount': 3,
          'totalCount': 7,
        },
      );
    }

    // 5. Shortlist & Universities
    if (_matches(lower, [
      'shortlist',
      'timeline',
      'university',
      'universities',
      'college',
      'colleges',
      'rank',
      'ranking',
      'course',
      'programs'
    ])) {
      return const NLPBotResponse(
        text:
            "You currently have **3 shortlisted applications** in progress:\n\n"
            "1. **University of Toronto** (MS in Computer Science) — Offer Letter Review\n"
            "2. **University of British Columbia** (Master of Data Science) — Application Sent\n"
            "3. **McGill University** (MSc in AI) — Curation & Shortlisting\n\n"
            "Would you like to browse our full catalog of 17 global universities?",
        embeddedWidgetType: 'shortlist_timeline',
        widgetPayload: {
          'activeCount': 3,
          'topChoice': 'University of Toronto',
          'totalAvailable': 17,
        },
      );
    }

    // 6. Intake Deadlines & Application Dates
    if (_matches(lower, [
      'deadline',
      'intake',
      'fall',
      'spring',
      'dates',
      'when to apply',
      'schedule'
    ])) {
      return const NLPBotResponse(
        text: "📅 **Upcoming Application Deadlines (Fall 2026 Intake)**:\n\n"
            "• **USA**: Priority: Dec 15, 2025 | Regular: Jan 15, 2026\n"
            "• **Canada**: Jan 15 – Feb 01, 2026\n"
            "• **UK**: UCAS Equal Consideration: Jan 31, 2026\n"
            "• **Germany**: July 15, 2026 (for Oct 2026 semester)\n\n"
            "We recommend submitting all files at least 4 weeks before the deadline for early scholarship consideration.",
      );
    }

    // 7. Default Guidance (Fallback)
    return const NLPBotResponse(
      text:
          "Hello! I'm your Fly & Flourish AI Counselor, here to guide your study abroad journey! 🎓 You can ask me about:\n\n"
          "• **Scholarship opportunities** & funding estimates\n"
          "• **Visa documentation** & consular appointment wait times\n"
          "• **Document vault checklist** & SOP tips\n"
          "• **Fall 2026 intake deadlines**\n\n"
          "Or type 'counselor' if you would like to connect with Ms. Priya Sharma directly!",
    );
  }

  static bool _matches(String query, List<String> keywords) {
    for (final kw in keywords) {
      if (query.contains(kw)) return true;
    }
    return false;
  }
}
