# Test Infrastructure & E2E Testing Architecture
## Fly & Flourish (FF) Overseas Client Application

---

## 1. Executive Summary & Testing Philosophy

The testing architecture for the **FF Overseas Client App** is designed to provide end-to-end, deterministic, requirement-driven verification across the entire Flutter student portal. The test suite guarantees functional correctness, accessibility, responsiveness, and aesthetic fidelity to the **Stitch Phygital Trust Design System**.

### Core Tenets

1. **Opaque-Box Requirement-Driven Testing**:
   - Tests exercise the application strictly from the user's perspective via observable UI controls, semantics, and rendered widgets.
   - Tests never introspect private internal implementation state; they verify behavior through widget finders, text assertions, and user interactions.

2. **Authoritative Expected Output Derivation**:
   - Every assertion is grounded in the authoritative reference specification:
     - **Web Reference Frontend**: `/media/rishi/Ubuntu/SummerProjects/FFoverseas/my-frontend/src/components/student/` (`constants.ts`, `StudentDashboard.tsx`, `UniversitiesTab.tsx`, `ProgressTab.tsx`, `VaultTab.tsx`, `VisaTab.tsx`, `ChatTab.tsx`, `ReferTab.tsx`, `ProfileTab.tsx`).
     - **Original User Request**: `ORIGINAL_REQUEST.md` (§R1 Student Portal, §R2 Stitch UI/UX, §R3 Standalone Interactive State).
     - **Project Specification**: `PROJECT.md` (§Feature Inventory, §Interface Contracts, §Code Layout).
   - When testing deterministic data (e.g. 17 universities, 7 stages, 7 mandatory documents), expected values match the reference datasets exactly.

3. **Progressive Testability**:
   - In accordance with milestone rollouts (M1 through M7), tests for each milestone are self-contained and execute against only the implemented features and their completed dependencies.
   - Tier 1 tests for M1 validate core foundations: Stitch theme tokens, the 5-tab `StatefulShellRoute` navigation shell, authentication guard redirects, and test harness infrastructure.

4. **Zero-Facade & Anti-Pattern Prohibition**:
   - **No Facade Tests**: Tests must pump real widget trees with genuine Riverpod state notifiers and verify authentic UI rendering. Tests that unconditionally pass without exercising logic are strictly prohibited.
   - **Zero RenderFlex Overflow**: Layout overflow assertions (`A RenderFlex overflowed by ... pixels`) are treated as hard failures. Every screen must render cleanly on viewports from small mobile screens (320x568) to tablets (820x1180).
   - **Isolation & Independence**: Every test case sets up its own clean state and cleans up after itself. No test depends on the execution order of other tests.

---

## 2. Five-Tier Testing Architecture

The test suite is structured into five progressive tiers:

```
                  ┌─────────────────────────────────────┐
                  │ Tier 5: Adversarial & Chaos Stress  │
                  ├─────────────────────────────────────┤
                  │ Tier 4: End-to-End User Journeys    │
                  ├─────────────────────────────────────┤
                  │ Tier 3: Combinations & State Sync   │
                  ├─────────────────────────────────────┤
                  │ Tier 2: Boundary & Viewport Matrix  │
                  ├─────────────────────────────────────┤
                  │ Tier 1: Feature Smoke & Happy Path  │
                  └─────────────────────────────────────┘
```

### Tier 1: Feature Smoke & Happy Path
- **Goal**: Verify every individual feature renders correctly with its initial state and satisfies its primary user action under standard conditions.
- **Scope**: All 33 core user features mapped in `PROJECT.md`.
- **Target Folder**: `test/e2e/tier1_features/`
- **Examples**: App launch, theme palette validation, 5-tab navigation switching, dashboard bento metric cards, university search, document upload simulation.

### Tier 2: Boundary Conditions & Viewport Stress
- **Goal**: Push each feature to its mathematical, data, and layout boundaries.
- **Scope**: Input boundaries, empty states, zero/extreme numeric values, text wrapping, and multi-device viewport constraints.
- **Target Folder**: `test/e2e/tier2_boundaries/`
- **Key Test Cases**:
  - Empty search results ("xyz12345nonexistent") displaying empty illustration state.
  - Tuition slider at extremes ($0 to $100,000+).
  - Empty document vault, zero completed tasks, zero referral points.
  - Responsive layout assertions across 4 canonical viewports:
    - iPhone SE (320 × 568) — extreme compact constraint.
    - iPhone 14 / Standard Mobile (390 × 844) — primary phone target.
    - Tablet Portrait (820 × 1180) — tablet multi-column layout.
    - Landscape (844 × 390) — horizontal orientation check.

### Tier 3: Combinatorial & Multi-Parameter Interactions
- **Goal**: Validate complex interactions where multiple parameters or multi-step state mutations occur simultaneously.
- **Scope**: Multi-filter queries, cross-feature state synchronizations, and concurrent state changes.
- **Target Folder**: `test/e2e/tier3_combinations/`
- **Key Test Cases**:
  - Universities multi-filter matrix: `Country: Canada` + `Degree: Master` + `Max Tuition: $35,000` + `Search: "Computer"` returning exact filtered intersect.
  - Shortlist synchronicity: Shortlisting University of Toronto on Explore tab updates Shortlisted tab count and reflects in Dashboard priority action items.
  - Pipeline & Vault synchronicity: Uploading SOP in Vault marks Stage 3 "Statement of Purpose" task complete in Applications Pipeline.
  - Dual Chat state isolation: Messages in AI Assistant mode do not bleed into Counselor thread and vice-versa.

### Tier 4: Full End-to-End User Journeys
- **Goal**: Exercise complete, multi-screen student lifecycles from start to finish.
- **Scope**: Realistic multi-step user workflows traversing 3+ tabs and interactive modals.
- **Target Folder**: `test/e2e/tier4_scenarios/`
- **Canonical Journeys**:
  1. **Discovery to Application Journey**: Student logs in -> discovers courses in UK -> uses Compare Tray to compare 2 universities -> selects course -> clicks "Apply Now" -> fills application details -> verifies new application in Applications tab.
  2. **Application Pipeline & Vault Upload Journey**: Student opens active Toronto application -> expands Stage 2 tasks -> navigates to Vault -> selects and uploads Passport with simulated 4-stage progress -> verifies "Under Verification" badge -> verifies stage timestamp updated.
  3. **Visa Readiness & Mock Interview Journey**: Student checks Visa Processing center -> tracks 6-step visa progression -> selects New Delhi consulate appointment slot -> requests mock interview -> switches to AI Chat to ask "What questions are asked in US F1 visa interview?".
  4. **Consultation Booking & Referral Journey**: Student selects date on 7-day rolling calendar -> picks 2:30 PM slot -> confirms booking -> navigates to Refer tab -> copies referral code -> verifies toast feedback -> verifies referral rewards ledger.

### Tier 5: Adversarial, Chaos & Security Hardening
- **Goal**: White-box adversarial testing, double-submit prevention, network latency simulation, storage corruption recovery, and XSS/malformed text safety.
- **Scope**: Edge security and system resilience.
- **Target Folder**: `test/e2e/tier5_adversarial/`
- **Key Test Cases**:
  - Rapid double-tap on "Apply Now", "Book Slot", and "Send Message" buttons (idempotency).
  - Special character / emoji injection in chat and search (`<script>alert(1)</script>`, `🔥✈️🎓`, RTL Arabic strings).
  - Simulated network failure recovery: SharedPreferences data persistence when network drops.

---

## 3. Complete Feature Coverage Mapping Matrix

| Feature # | Feature Name | Tier(s) | Primary Test File | Authoritative Reference | Verification Points |
|---|---|---|---|---|---|
| 1 | Stitch Design Tokens | T1, T2 | `test/e2e/tier1_features/core_theme_nav_test.dart` | `PROJECT.md §Tokens`, `ORIGINAL_REQUEST.md §R2` | Deep Authority Blue `#1E40AF`/`#0F172A`, Amber `#F59E0B`, Teal `#0D9488`, Canvas `#F8FAFC`, micro-borders `#E2E8F0`, Inter font. |
| 2 | MockDataStore & Offline Engine | T1, T5 | `test/e2e/tier1_features/mock_engine_test.dart` | `ORIGINAL_REQUEST.md §R3`, `constants.ts` | 17 universities, 7 stages, 7 documents, 5 consulate slots; offline persistence. |
| 3 | Navigation Shell & Guards | T1, T2 | `test/e2e/tier1_features/core_theme_nav_test.dart` | `FLUTTER_APP_PLAN.md`, `app_router.dart` | 5 tabs (Dashboard, Universities, Applications, Chat, Profile); unauthenticated redirects to login. |
| 4 | Dashboard Hero & Metrics | T1, T2 | `test/e2e/tier1_features/dashboard_test.dart` | `DashboardTab.tsx:18-80` | Welcome banner, active app CTA, 4 metric cards (Active Apps, Offers, Docs, Visa). |
| 5 | Dashboard Priority Actions | T1, T3 | `test/e2e/tier1_features/dashboard_test.dart` | `DashboardTab.tsx:82-120` | Dynamic pending document action cards, mock interview reminders. |
| 6 | Dashboard Timeline Stepper | T1, T3 | `test/e2e/tier1_features/dashboard_test.dart` | `DashboardTab.tsx:122-170` | 7-stage connected progression ring & application switcher. |
| 7 | Dashboard Counselor Card | T1 | `test/e2e/tier1_features/dashboard_test.dart` | `DashboardTab.tsx:172-205` | Counselor name, photo, direct call/message action triggers. |
| 8 | Student Profile General Info | T1, T2 | `test/e2e/tier1_features/profile_test.dart` | `ProfileTab.tsx:30-110` | Personal details, passport info, emergency contacts, in-session editing. |
| 9 | Student Education History | T1, T2 | `test/e2e/tier1_features/profile_test.dart` | `ProfileTab.tsx:112-180` | Add/edit/delete dynamic school entries, GPA/percentage validation. |
| 10 | Test Scores & Visa History | T1, T2 | `test/e2e/tier1_features/profile_test.dart` | `ProfileTab.tsx:182-250` | IELTS/TOEFL/GRE test scores, prior visa refusal toggles. |
| 11 | University Catalog & Search | T1, T2 | `test/e2e/tier1_features/universities_test.dart` | `UniversitiesTab.tsx:20-75`, `constants.ts` | Search across 17 universities by name, location, program; real-time query updates. |
| 12 | Multi-Parameter Filters | T1, T3 | `test/e2e/tier1_features/universities_test.dart` | `UniversitiesTab.tsx:78-140` | Country filter chips (USA, UK, Canada, Australia, Germany), degree selector, tuition slider. |
| 13 | University & Course Details | T1, T2 | `test/e2e/tier1_features/universities_test.dart` | `UniversitiesTab.tsx:142-230` | Ranking, campus location, tuition, course list, admission requirements modal. |
| 14 | University Shortlist Toggle | T1, T3 | `test/e2e/tier1_features/universities_test.dart` | `UniversitiesTab.tsx:232-280` | Bookmark toggle, persistence in shortlist tab, badge counter update. |
| 15 | University Comparison Tray | T1, T3 | `test/e2e/tier1_features/universities_test.dart` | `UniversitiesTab.tsx:282-360` | Select up to 3 universities, compare matrix (tuition, rank, acceptance, TOEFL/IELTS). |
| 16 | Course Application Trigger | T1, T4 | `test/e2e/tier1_features/universities_test.dart` | `UniversitiesTab.tsx:362-400` | Direct "Apply Now" CTA creating application in student pipeline. |
| 17 | Multi-Stage Pipeline | T1, T4 | `test/e2e/tier1_features/applications_test.dart` | `ProgressTab.tsx:20-90`, `constants.ts` | 7 stages: Assessment, Shortlisting, Submission, Offer, Visa, Pre-Departure, Departed. |
| 18 | Interactive Stage Checklists | T1, T3 | `test/e2e/tier1_features/applications_test.dart` | `ProgressTab.tsx:92-160` | Expandable sub-tasks, checkbox toggling, timestamp logging, progress %. |
| 19 | Active App Switcher | T1, T3 | `test/e2e/tier1_features/applications_test.dart` | `ProgressTab.tsx:162-210` | Switching between Toronto, UBC, McGill applications with isolated progression. |
| 20 | Document Vault Checklist | T1, T2 | `test/e2e/tier1_features/vault_test.dart` | `VaultTab.tsx:20-80`, `constants.ts` | 7 mandatory documents, conic progress indicator, Approved/Pending/Rejected badges. |
| 21 | Document Upload Simulation | T1, T2 | `test/e2e/tier1_features/vault_test.dart` | `VaultTab.tsx:82-150` | File picker trigger, 4-stage progress animation (10%->40%->80%->100%), metadata capture. |
| 22 | Document Preview & Security | T1, T2 | `test/e2e/tier1_features/vault_test.dart` | `VaultTab.tsx:152-210` | Watermark, SHA-256 checksum badge, FF Approved verification stamp. |
| 23 | Visa Processing Stages | T1, T4 | `test/e2e/tier1_features/visa_test.dart` | `VisaTab.tsx:20-100` | 6 country-specific stages (Finance, Form, Biometrics, Interview, Decision, Stamping). |
| 24 | Consulate Live Slots Tracker | T1, T2 | `test/e2e/tier1_features/visa_test.dart` | `VisaTab.tsx:102-160` | 5 embassy cities (New Delhi, Mumbai, Hyderabad, Chennai, Kolkata) slot tracker. |
| 25 | Visa Interview Prep Hub | T1 | `test/e2e/tier1_features/visa_test.dart` | `VisaTab.tsx:162-220` | Mock interview Q&A guides, country checklists, booking request trigger. |
| 26 | Consultation Calendar Booking | T1, T4 | `test/e2e/tier1_features/consultation_test.dart` | `StudentDashboard.tsx:220-310` | 7-day rolling calendar, morning/afternoon slot selection, instant booking confirmation. |
| 27 | Referral Hub & Code Generator| T1, T2 | `test/e2e/tier1_features/referral_test.dart` | `ReferTab.tsx:20-80` | Referral code display, one-tap clipboard copy toast, native share trigger. |
| 28 | Referral Rewards Tracking | T1, T3 | `test/e2e/tier1_features/referral_test.dart` | `ReferTab.tsx:82-160` | Bento reward cards, referee status list, earned rewards tally ledger. |
| 29 | Dual Chat Mode Switching | T1, T3 | `test/e2e/tier1_features/chat_test.dart` | `ChatTab.tsx:20-70` | Toggle between "Fly & Flourish AI Assistant" and "Assigned Human Counselor". |
| 30 | AI Counselor Chat Assistant | T1, T2 | `test/e2e/tier1_features/chat_test.dart` | `ChatTab.tsx:72-150`, `constants.ts` | Rule-based NLP responses for visa docs, deadlines, eligibility queries. |
| 31 | Assigned Counselor Messaging | T1, T3 | `test/e2e/tier1_features/chat_test.dart` | `ChatTab.tsx:152-220` | Real-time chat bubbles, delivery receipts, simulated counselor responses. |
| 32 | Chat Embedded Widgets | T1, T3 | `test/e2e/tier1_features/chat_test.dart` | `ChatTab.tsx:222-280` | Advisor contact card with callback button, shortlist timeline, vault upload chip. |
| 33 | Quick Prompt Suggestion Chips| T1 | `test/e2e/tier1_features/chat_test.dart` | `ChatTab.tsx:282-320` | Tappable prompt chips ("What documents do I need for Canada?", "Top CS in USA"). |
| 34 | E2E Testing Suite (T1-T4) | T1-T4 | `test/e2e/` | `PROJECT.md §Milestones M7` | Complete test suite coverage across all tiers. |
| 35 | Adversarial Coverage | T5 | `test/e2e/tier5_adversarial/` | `PROJECT.md §Milestones M7` | Rapid multi-tap, XSS injection strings, layout stress under 320x568. |
| 36 | Zero-Warning Quality Audit | All | CI / Static Analyzer | `ORIGINAL_REQUEST.md §Quality` | Zero compile errors, zero warnings, zero RenderFlex overflow assertions. |

---

## 4. Test Helper Harness Architecture

The test harness (`test/helpers/test_app_harness.dart`) serves as the central orchestration utility for all E2E and widget tests. It eliminates boilerplate and ensures uniform state initialization.

### Capabilities

1. **Full Riverpod Provider Overrides**:
   - Easily inject custom `authProvider`, `mockDataStoreProvider`, and feature notifiers.
   - Inject pre-authenticated student sessions with rich profile data.
2. **Deterministic App Pumping**:
   - `pumpFullApp`: Mounts the complete `FFOverseasApp` with `GoRouter` navigation shell.
   - `pumpHarnessWidget`: Mounts an isolated screen or component within a themed `MaterialApp`.
3. **Viewport Dimension Presets**:
   - Helper methods to simulate mobile viewports (`iphoneSE`, `iphone14`, `ipad`, `landscapeMobile`) using `tester.view.physicalSize` and `devicePixelRatio`.
4. **Convenience Finders & Interaction Helpers**:
   - `findNavDestination(label)`: Finds bottom navigation destinations by name.
   - `tapNavDestination(tester, label)`: Taps navigation bar destination and calls `pumpAndSettle()`.
   - `assertThemeTokens(context)`: Verifies Stitch color tokens are actively applied.

### Harness API Contract Example

```dart
// Pumping full app with authenticated student on iPhone 14:
await TestAppHarness.pumpFullApp(
  tester,
  initialAuthState: AuthAuthenticated(student: TestAppHarness.sampleStudent),
  deviceSize: TestDeviceSizes.iphone14,
);

// Switching navigation tabs:
await TestAppHarness.tapNavDestination(tester, 'Universities');
expect(find.byType(UniversitiesScreen), findsOneWidget);
```

---

## 5. Directory Layout

The test suite directory tree is organized co-located under `test/`:

```
test/
├── helpers/
│   ├── test_app_harness.dart       # Core test harness & widget pump utilities
│   ├── mock_fixtures.dart          # Authoritative reference datasets (17 unis, 7 stages)
│   └── device_sizes.dart           # Standard viewport configurations
├── e2e/
│   ├── tier1_features/             # Tier 1: Smoke & Happy-path feature tests
│   │   ├── core_theme_nav_test.dart # Theme tokens, shell navigation, auth redirect
│   │   ├── dashboard_test.dart     # Dashboard metrics, hero, actions
│   │   ├── universities_test.dart  # Catalog, search, filters, details
│   │   ├── applications_test.dart  # Pipeline stages & checklists
│   │   ├── vault_test.dart         # Vault checklist & upload simulation
│   │   ├── visa_test.dart          # Visa stages & consulate slots
│   │   ├── consultation_test.dart  # Calendar & slot booking
│   │   ├── referral_test.dart      # Referral code & rewards
│   │   └── chat_test.dart          # Dual AI/Counselor chat & widgets
│   ├── tier2_boundaries/           # Tier 2: Boundaries & Viewport stress
│   │   ├── search_filter_boundary_test.dart
│   │   ├── viewport_overflow_test.dart
│   │   └── vault_limits_test.dart
│   ├── tier3_combinations/         # Tier 3: Cross-feature & multi-filter
│   │   ├── multi_filter_matrix_test.dart
│   │   ├── shortlist_pipeline_sync_test.dart
│   │   └── dual_chat_concurrency_test.dart
│   ├── tier4_scenarios/            # Tier 4: End-to-end user journeys
│   │   ├── journey_discover_and_apply_test.dart
│   │   ├── journey_vault_verification_test.dart
│   │   └── journey_consultation_referral_test.dart
│   └── tier5_adversarial/          # Tier 5: Stress, chaos, injection
│       ├── rapid_tap_idempotency_test.dart
│       ├── malicious_input_fuzz_test.dart
│       └── storage_recovery_test.dart
└── widget_test.dart                # Basic root smoke test
```

---

## 6. Execution Commands & Pass/Fail Semantics

### Test Execution Commands

```bash
# Run the complete test suite:
flutter test

# Run only Tier 1 tests:
flutter test test/e2e/tier1_features/

# Run a specific feature test:
flutter test test/e2e/tier1_features/core_theme_nav_test.dart

# Run with verbose output and coverage:
flutter test --coverage test/e2e/
```

### Pass/Fail Semantics

1. **Exit Code 0 (Success)**:
   - All tests pass without uncaught exceptions.
   - Zero `RenderFlex` overflow assertions recorded in test logs.
   - Zero timeout failures.
2. **Exit Code != 0 (Failure)**:
   - Any test assertion failure.
   - Any unhandled async exception or assertion triggered during widget pumping.
   - Layout overflow assertion encountered on any verified viewport.
