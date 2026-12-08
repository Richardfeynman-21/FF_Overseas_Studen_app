# Project: FF Overseas Educational Consultancy Flutter Client App

## Architecture
- **Paradigm**: Feature-First Clean Architecture with Riverpod 2.6+ state management, GoRouter 14.8+ declarative routing with 5-branch `StatefulShellRoute`, and Material 3 Stitch Phygital Trust UI design system.
- **Layers**:
  - `presentation`: Screens, feature-specific widgets, Riverpod `StateNotifier` / `Notifier` providers, UI state classes.
  - `domain`: Pure Dart data models (`freezed`/standard immutable models with `copyWith`, `toJson`, `fromJson`), repository interfaces.
  - `data`: Repository implementations, local `MockDataStore` (persisted via `SharedPreferences`), remote datasources (`DioClient`, `WebSocketClient`).
  - `core`: Theme tokens (`AppColors`, `AppTheme`), router (`AppRouter`), network (`DioClient`, `WebSocketClient`), storage (`SecureStorageService`), utilities & validators.
- **Data Flow**:
  - UI triggers events on Riverpod Notifiers -> Notifier calls Repository -> Repository delegates to `MockDataStore` (with simulated 200-300ms latency and `SharedPreferences` persistence for offline capability) or remote HTTP/WebSocket datasources -> Notifier emits new immutable state -> UI rebuilds reactively without layout overflow.
- **Design System Tokens (Stitch Phygital Trust System)**:
  - Deep Authority Blue: `#0F172A` (Primary background, header, deep accents)
  - Vibrant Amber: `#F59E0B` (Action buttons, highlights, badges, alerts)
  - Trust Teal / Emerald: `#0D9488` (Success states, progress indicators, verified badges)
  - Canvas: `#F8FAFC` (Clean off-white scaffold background)
  - Surface Card: `#FFFFFF` with 1.0px tactile micro-border `#E2E8F0` and `BorderRadius.circular(16)`
  - Typography: Inter font hierarchy with high legibility and explicit text overflow truncation (`TextOverflow.ellipsis`).

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Stitch Design System Tokens | Deep Authority Blue, Vibrant Amber, Trust Teal, off-white canvas, micro-borders, Inter typography | M1 | ORIGINAL_REQUEST §R2 |
| 2 | MockDataStore & Offline Engine | Seeded with 17 universities, 7 stages, 7 docs, 5 consulate slots; SharedPreferences persistence with simulated latency | M1 | ORIGINAL_REQUEST §R3 |
| 3 | Navigation Shell & Route Guards | 5-tab persistent StatefulShellRoute (Dashboard, Universities, Applications, Chat, Profile) with sub-routes | M1 | FLUTTER_APP_PLAN |
| 4 | Student Dashboard Hero & Metrics | Hero banner with resume application CTA, 3-4 metric bento cards (Active Apps, Offers, Docs, Visa score) | M2 | Web Ref (DashboardTab.tsx) |
| 5 | Dashboard Priority Actions | Action cards dynamically derived from pending documents, upcoming consultations, or unsubmitted stages | M2 | Web Ref (DashboardTab.tsx) |
| 6 | Dashboard Timeline Stepper | 7-stage connected application lifecycle progression ring & application switcher | M2 | Web Ref (DashboardTab.tsx) |
| 7 | Dashboard Counselor Card | Assigned counselor card with photo, credentials, direct message and callback triggers | M2 | Web Ref (DashboardTab.tsx) |
| 8 | Student Profile General Info | Personal details, contact, passport info, emergency contacts with in-session editing & persistence | M2 | Web Ref (ProfileTab.tsx) |
| 9 | Student Education History | Dynamic school/college list with GPA/percentage, degree level, graduation year, add/edit/delete | M2 | Web Ref (ProfileTab.tsx) |
| 10 | Student Test Scores & Visa History | English proficiency tests (IELTS, TOEFL, PTE, Duolingo) & GRE/GMAT scores, prior visa refusal tracking | M2 | Web Ref (ProfileTab.tsx) |
| 11 | University Catalog & Search | Full list of 17 global universities with real-time text search across name, location, and programs | M3 | Web Ref (UniversitiesTab.tsx) |
| 12 | Multi-Parameter Filters | Filtering by country (USA, UK, Canada, Australia, Germany), degree level, intake season, and tuition fee range | M3 | Web Ref (UniversitiesTab.tsx) |
| 13 | University & Course Detail Screens | In-depth university profiles: rankings, campus locations, tuition, courses offered, eligibility criteria | M3 | Web Ref (UniversitiesTab.tsx) |
| 14 | University Shortlisting Toggle | One-tap bookmark/shortlist toggle with persistent shortlist collection and tab filtering (Explore vs Shortlisted) | M3 | Web Ref (UniversitiesTab.tsx) |
| 15 | University Comparison Tray & Matrix | Select up to 3 universities for side-by-side comparison across tuition, ranking, acceptance rate, and requirements | M3 | Web Ref (UniversitiesTab.tsx) |
| 16 | Course Application Trigger | Direct "Apply Now" button on course cards that initiates an application in the student pipeline | M3 | Web Ref (UniversitiesTab.tsx) |
| 17 | Multi-Stage Applications Pipeline | Multi-stage lifecycle tracking across 7 stages (Assessment, Shortlisting, Submission, Offer, Visa, Pre-Departure, Departed) | M4 | Web Ref (ProgressTab.tsx) |
| 18 | Interactive Stage Checklists | Expandable task checklists within each stage with interactive toggles and completion timestamps | M4 | Web Ref (ProgressTab.tsx) |
| 19 | Active Application Switcher | Seamless switching between multiple university applications (e.g. Toronto CS, UBC DS, McGill AI) with independent progress | M4 | Web Ref (ProgressTab.tsx) |
| 20 | Document Vault Checklist | 7 mandatory documents list with conic/circular progress indicator and status badges (Approved, Pending, Rejected, Not Uploaded) | M4 | Web Ref (VaultTab.tsx) |
| 21 | Document Upload Simulation | Simulated file/image picker with 4-stage upload progress animation (10%->40%->80%->100%) and metadata capture (size, date) | M4 | Web Ref (VaultTab.tsx) |
| 22 | Document Preview & Security Modal | Document preview sheet with watermark, SHA256 checksum badge, upload metadata, and FF Approved verification stamp | M4 | Web Ref (VaultTab.tsx) |
| 23 | Visa Processing Center Stages | 6 country-specific visa stages (Financial Proof, Form Submission, Biometrics, Interview, Decision, Stamping) with sub-tasks | M5 | Web Ref (VisaTab.tsx) |
| 24 | Consulate Appointment Live Slots | 5-city embassy/consulate appointment slot availability tracker (New Delhi, Mumbai, Hyderabad, Chennai, Kolkata) | M5 | Web Ref (VisaTab.tsx) |
| 25 | Visa Interview Prep & Resource Hub | Mock interview tips, frequently asked questions, country visa checklists, and mock interview booking request | M5 | Web Ref (VisaTab.tsx) |
| 26 | Consultation Calendar & Slot Booking | Interactive 7-day rolling calendar with morning/afternoon time slots, counselor selection, and instant booking confirmation | M5 | Web Ref (StudentDashboard.tsx) |
| 27 | Referral Hub & Code Generator | Student referral code display, one-tap clipboard copy with toast feedback, and native share sheet integration | M5 | Web Ref (ReferTab.tsx) |
| 28 | Referral Rewards Tracking | Bento reward cards ($100 cash, free visa consultation, priority shortlisting), referee tracker list, and earned rewards ledger | M5 | Web Ref (ReferTab.tsx) |
| 29 | Dual Chat System Mode Switching | Seamless toggle between "Fly & Flourish AI Assistant" and "Assigned Human Counselor" conversation streams | M6 | Web Ref (ChatTab.tsx) |
| 30 | AI Counselor Chat Assistant | Rule-based NLP bot providing instant answers on universities, eligibility, visa documents, and intake deadlines | M6 | Web Ref (ChatTab.tsx) |
| 31 | Assigned Counselor Messaging | Real-time counselor chat interface with message bubbles, timestamps, delivery receipts, and simulated counselor replies | M6 | Web Ref (ChatTab.tsx) |
| 32 | Chat Embedded Interactive Widgets | In-chat interactive cards: Advisor contact card with callback request, Shortlist timeline, and Vault upload shortcut | M6 | Web Ref (ChatTab.tsx) |
| 33 | Quick Prompt Suggestion Chips | Suggestion chips ("What documents do I need for Canada?", "Top CS universities in USA", "Book a visa mock interview") | M6 | Web Ref (ChatTab.tsx) |
| 34 | E2E Testing Suite (Tiers 1-4) | Comprehensive opaque-box test suite covering all features, boundaries, cross-feature flows, and real-world scenarios | M7 | Dual Track Plan |
| 35 | Adversarial Coverage Hardening (Tier 5) | White-box stress testing, boundary condition validation, and edge case coverage | M7 | Dual Track Plan |
| 36 | Zero-Warning Quality Audit | Full `flutter analyze` audit with 0 errors and 0 warnings, zero RenderFlex overflow validation | M7 | ORIGINAL_REQUEST §Quality |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Design System & Mock Architecture | Stitch tokens, color/theme overhaul, MockDataStore & persistence, updated GoRouter | none | DONE |
| M2 | Dashboard & Student Profile | Dashboard hero, stats, actions, timeline, counselor card, full Profile tabs & persistence | M1 | DONE |
| M3 | Universities Catalog & Shortlisting | 17 Universities, multi-filter grid, details screen, compare tray/matrix, shortlist toggle | M1 | DONE |
| M4 | Applications Pipeline & Document Vault | 7-stage pipeline with checklists & switcher, 7-doc vault with upload simulation & preview | M1 | DONE |
| M5 | Visa Center, Consultations & Referrals | 6 visa stages, 5 consulate slots, calendar slot booking, referral code, copy/share & rewards | M1 | DONE |
| M6 | Dual Chat System | AI Assistant with NLP engine, Human Counselor messaging, embedded widgets, prompt chips | M1 | DONE |
| M7 | Final Integration, E2E Testing & Audit | Tier 1-4 E2E test verification, Tier 5 hardening, zero flutter analyze warnings, zero layout overflow | M2, M3, M4, M5, M6 | DONE |

## Interface Contracts
### `MockDataStore` ↔ Feature Repositories
```dart
abstract class IMockDataStore {
  // Universities
  Future<List<University>> getUniversities({String? country, String? query, String? degree});
  Future<University?> getUniversityById(String id);
  Future<void> toggleShortlist(String universityId);
  Future<List<String>> getShortlistedIds();

  // Applications
  Future<List<Application>> getApplications();
  Future<Application?> getApplicationById(String id);
  Future<void> updateStageTask(String applicationId, int stageId, String taskId, bool completed);
  Future<Application> createApplication({required String universityId, required String courseName});

  // Document Vault
  Future<List<VaultDocument>> getDocuments();
  Future<VaultDocument> uploadDocument({required String docId, required String fileName, required int fileSizeBytes});
  Future<void> deleteDocument(String docId);

  // Visa
  Future<VisaStatusModel> getVisaStatus();
  Future<void> toggleVisaTask(int stepId, String taskId, bool completed);
  Future<List<ConsulateSlot>> getConsulateSlots();

  // Consultations & Referrals
  Future<List<ConsultationSlot>> getAvailableSlots(DateTime date);
  Future<ConsultationBooking> bookConsultation({required DateTime date, required String slotTime, required String counselorId});
  Future<ReferralData> getReferralData();

  // Chat
  Future<List<ChatMessage>> getMessages({required String threadType}); // 'ai' or 'counselor'
  Future<ChatMessage> sendMessage({required String threadType, required String content});
}
```

## Code Layout
```
lib/
├── core/
│   ├── constants/ (color_constants.dart, api_constants.dart)
│   ├── theme/ (app_theme.dart)
│   ├── router/ (app_router.dart)
│   ├── network/ (dio_client.dart, websocket_client.dart)
│   ├── storage/ (secure_storage_service.dart, mock_data_store.dart)
│   └── widgets/ (app_scaffold.dart, stitch_card.dart, status_badge.dart)
├── features/
│   ├── auth/ (presentation, domain, data)
│   ├── dashboard/ (presentation, domain, data)
│   ├── universities/ (presentation, domain, data)
│   ├── applications/ (presentation, domain, data)
│   ├── vault/ (presentation, domain, data)
│   ├── visa/ (presentation, domain, data)
│   ├── consultation/ (presentation, domain, data)
│   ├── referrals/ (presentation, domain, data)
│   ├── chat/ (presentation, domain, data)
│   └── profile/ (presentation, domain, data)
test/
├── e2e/ (tier1_features, tier2_boundaries, tier3_combinations, tier4_scenarios, tier5_adversarial)
└── unit/ (models, repositories, providers)
```
