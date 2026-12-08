# 🚀 Flutter App Development Plan — FF Overseas Student Portal

> **Generated from**: Complete codebase analysis of the live website at `ffoverseas.in`
> **Scope**: Student Portal only (no Admin or Agent portals)
> **Target**: Android & iOS via Flutter
> **Date**: August 16, 2026

---

## Table of Contents

1. [Architecture Overview](#1-architecture-overview)
2. [Existing Backend Summary](#2-existing-backend-summary)
3. [Complete API Endpoint Map](#3-complete-api-endpoint-map)
4. [Database Schema](#4-database-schema)
5. [WebSocket Protocol](#5-websocket-protocol)
6. [Flutter Project Architecture](#6-flutter-project-architecture)
7. [Phase 1: Project Setup & Core Infrastructure](#phase-1-project-setup--core-infrastructure)
8. [Phase 2: Authentication](#phase-2-authentication)
9. [Phase 3: Dashboard & Profile](#phase-3-dashboard--profile)
10. [Phase 4: University Search & Shortlisting](#phase-4-university-search--shortlisting)
11. [Phase 5: Applications & Progress Tracking](#phase-5-applications--progress-tracking)
12. [Phase 6: Document Vault & File Uploads](#phase-6-document-vault--file-uploads)
13. [Phase 7: Real-time Chat & Notifications](#phase-7-real-time-chat--notifications)
14. [Phase 8: Visa Tracking, Consultation Booking & Refer](#phase-8-visa-tracking-consultation-booking--refer)
15. [Recommended Packages](#recommended-packages)
16. [Data Models (Dart)](#data-models-dart)
17. [Screen-by-Screen Specifications](#screen-by-screen-specifications)
18. [Testing Strategy](#testing-strategy)
19. [Deployment Checklist](#deployment-checklist)

---

## 1. Architecture Overview

```mermaid
graph TB
    subgraph "Flutter Mobile App"
        A["Flutter App<br/>(Android + iOS)"]
    end

    subgraph "Backend Services (Existing - No Changes)"
        B["Rust/Axum Backend<br/>:8080<br/>(Auth, Students, Apps,<br/>Docs, Chat, Visa)"]
        C["Python/FastAPI Backend<br/>:8000<br/>(AI Chat, Universities,<br/>Course Catalog)"]
    end

    subgraph "Data Stores"
        D["PostgreSQL<br/>(Primary DB)"]
        E["PostgreSQL<br/>(Universities DB)"]
        F["Local Filesystem<br/>(Document Storage)"]
    end

    A -->|"REST API + JWT"| B
    A -->|"REST API"| C
    A -->|"WebSocket<br/>(wss://)"| B
    B --> D
    B --> F
    C --> E
```

> [!IMPORTANT]
> The Flutter app will communicate **directly** with the backend APIs. The Next.js BFF (Backend-For-Frontend) proxy layer used by the website is **NOT needed** for the mobile app. The app will hit the Rust backend (`:8080`) and Python backend (`:8000`) directly via their production domains.

### Key Architectural Decisions

| Decision | Choice | Rationale |
|---|---|---|
| State Management | **Riverpod 2.0** | Type-safe, testable, supports code generation |
| Navigation | **GoRouter** | Declarative, deep linking support, auth guards |
| HTTP Client | **Dio** | Interceptors for JWT, retry logic, multipart upload |
| WebSocket | **web_socket_channel** | Native Dart WebSocket with reconnection |
| Local Storage | **flutter_secure_storage** + **SharedPreferences** | Secure token storage + general caching |
| Code Generation | **Freezed + json_serializable** | Immutable models with JSON serialization |
| Architecture | **Feature-first Clean Architecture** | Scalable folder structure |

---

## 2. Existing Backend Summary

The website runs on a **dual-backend architecture**:

### Backend 1: Rust/Axum (Core — Port 8080)
- **Authentication** (JWT with token rotation & family reuse detection)
- **Student profile** management
- **Applications** CRUD + pipeline progress tracking
- **Documents** upload/download (multipart, local filesystem storage)
- **Chat** (REST + WebSocket real-time)
- **Shortlisting** universities/courses
- **Visa tracking** (step-by-step checklist)
- **Consultation booking** (slot availability + booking)
- **Email notifications** (welcome, status updates via SMTP/Lettre)

### Backend 2: Python/FastAPI (Catalog — Port 8000)
- **University catalog** (search, filter, detail, rankings)
- **Course search** (autocomplete, filtering)
- **AI chatbot** (Gemini/OpenRouter with session management)
- **Scholarship data**

### Security
- All routes protected by `X-ORBIT-API-KEY` header (API key middleware)
- Student routes require `Authorization: Bearer <JWT>` header
- JWT claims contain `sub` (user UUID), `role` ("student")

---

## 3. Complete API Endpoint Map

### 🔐 Authentication (`/api/auth`) — Rust Backend

| # | Method | Endpoint | Purpose | Auth | Request Body | Response |
|---|---|---|---|---|---|---|
| 1 | POST | `/api/auth/student/register` | Register student | ❌ | `{email, password, full_name, phone?, country?, preferred_destination?, preferred_degree_level?, preferred_intake?}` | `Student` object |
| 2 | POST | `/api/auth/student/login` | Student login | ❌ | `{email, password, device_fingerprint?}` | `{access_token, refresh_token}` |
| 3 | POST | `/api/auth/refresh` | Refresh tokens | ❌ | `{refresh_token, device_fingerprint?}` | `{access_token, refresh_token}` |
| 4 | POST | `/api/auth/logout` | Logout (single session) | ❌ | `{refresh_token}` | `{status: "success"}` |
| 5 | POST | `/api/auth/logout-all` | Logout all sessions | ✅ | — | `{status: "success"}` |

### 👤 Students (`/api/students`) — Rust Backend

| # | Method | Endpoint | Purpose | Request Body | Response |
|---|---|---|---|---|---|
| 6 | GET | `/me` | Get student profile | — | `Student` |
| 7 | PUT | `/me` | Update profile | `{full_name?, phone?, country?, preferred_destination?, preferred_degree_level?, preferred_intake?, profile_data?}` | `Student` |
| 8 | PUT | `/me/password` | Change password | `{current_password, new_password}` | `{status: "success"}` |
| 9 | GET | `/shortlist` | Get shortlisted items | — | `Vec<Shortlist>` |
| 10 | POST | `/shortlist` | Add to shortlist | `{university_id, course_name, degree_level}` + additional fields | `Shortlist` |
| 11 | DELETE | `/shortlist/:id` | Remove from shortlist | — | `204 No Content` |
| 12 | GET | `/me/visa-steps` | Get visa checklist | — | `Vec<VisaStep>` |
| 13 | PUT | `/me/visa-steps/:step_index` | Update visa step | `{status, checklist, date_completed?}` | `VisaStep` |
| 14 | GET | `/me/consultations/availability?date=YYYY-MM-DD` | Check slot availability | — | `Vec<SlotAvailability>` |
| 15 | POST | `/me/consultations/book` | Book consultation | `{booking_date, booking_time}` | `Consultation` |
| 16 | POST | `/me/active` | Activate student account | — | `Student` |

### 📋 Applications (`/api/applications`) — Rust Backend

| # | Method | Endpoint | Purpose | Request Body | Response |
|---|---|---|---|---|---|
| 17 | GET | `/` | List all student applications | — | `Vec<Application>` |
| 18 | POST | `/` | Create new application | `{university_id, university_name, course_name, degree_level, metadata?}` | `Application` |
| 19 | GET | `/:id` | Get application detail | — | `Application` |
| 20 | PUT | `/:id` | Update application (draft only) | `{university_name?, course_name?, degree_level?, metadata?}` | `Application` |
| 21 | GET | `/:id/progress` | Get pipeline progress | — | `Vec<StageProgress>` or custom milestones |

### 📄 Documents (`/api/documents`) — Rust Backend

| # | Method | Endpoint | Purpose | Request Body | Response |
|---|---|---|---|---|---|
| 22 | GET | `/?student_id=UUID` | List documents | — | `Vec<Document>` |
| 23 | POST | `/upload` | Upload document | `multipart/form-data: {file, doc_type, application_id?}` | `Document` |
| 24 | GET | `/:id` | Download document | — | `binary file stream` |
| 25 | DELETE | `/:id` | Delete document (pending only) | — | `204 No Content` |

### 💬 Chat (`/api/chat`) — Rust Backend

| # | Method | Endpoint | Purpose | Request Body | Response |
|---|---|---|---|---|---|
| 26 | GET | `/rooms` | List chat rooms | — | `Vec<ChatRoom>` |
| 27 | POST | `/rooms` | Create/get chat room | `{student_id, agent_id, room_type?}` | `ChatRoom` |
| 28 | GET | `/rooms/:id/messages?limit=X&offset=Y` | Get paginated messages | — | `Vec<ChatMessage>` |

### 🏫 Universities (`/api/universities`) — Python Backend

| # | Method | Endpoint | Purpose | Query Params |
|---|---|---|---|---|
| 29 | GET | `/` | Search/filter universities | `search, countries, degree_levels, course_search, course_types, fee_range, min_ranking, sort_by, page, page_size, featured` |
| 30 | GET | `/:id` | University detail + courses + rankings + scholarships | — |
| 31 | GET | `/:id/courses` | University courses | `page_size` |
| 32 | GET | `/courses/search?q=` | Course name autocomplete | `q` (query string) |

### 🤖 AI Chat — Python Backend

| # | Method | Endpoint | Purpose | Request Body |
|---|---|---|---|---|
| 33 | POST | `/api/public-chat` | AI chatbot (Gemini/OpenRouter) | `{sessionId, message}` |

---

## 4. Database Schema

> [!NOTE]
> The Flutter app does **not** directly access the database. This schema is documented here for data model reference when designing Dart classes.

```mermaid
erDiagram
    students {
        UUID id PK
        VARCHAR email UK
        VARCHAR password_hash
        VARCHAR full_name
        VARCHAR phone
        VARCHAR country
        VARCHAR preferred_destination
        VARCHAR preferred_degree_level
        VARCHAR preferred_intake
        JSONB profile_data
        BOOLEAN is_verified
        BOOLEAN is_active
        VARCHAR status
        UUID assigned_agent_id FK
        TIMESTAMP created_at
    }

    applications {
        UUID id PK
        UUID student_id FK
        UUID agent_id FK
        INT university_id
        VARCHAR university_name
        VARCHAR course_name
        VARCHAR degree_level
        VARCHAR status
        JSONB metadata
        TIMESTAMP submitted_at
        TIMESTAMP created_at
    }

    documents {
        UUID id PK
        UUID student_id FK
        UUID application_id FK
        VARCHAR file_name
        VARCHAR file_path
        VARCHAR mime_type
        BIGINT file_size_bytes
        VARCHAR doc_type
        VARCHAR status
        UUID verified_by
        TIMESTAMP created_at
    }

    chat_rooms {
        UUID id PK
        UUID student_id FK
        UUID agent_id FK
        VARCHAR room_type
        BOOLEAN is_active
        TIMESTAMP last_message_at
        TIMESTAMP created_at
    }

    chat_messages {
        UUID id PK
        UUID room_id FK
        UUID sender_id
        VARCHAR sender_role
        TEXT content
        JSONB attachments
        BOOLEAN is_read
        TIMESTAMP created_at
    }

    student_shortlists {
        UUID id PK
        UUID student_id FK
        INT university_id
        VARCHAR university_name
        VARCHAR course_name
        VARCHAR degree_level
        VARCHAR country
        VARCHAR ranking
        VARCHAR tuition
        VARCHAR scholarship
        VARCHAR acceptance_rate
        TIMESTAMP created_at
    }

    student_visa_steps {
        UUID id PK
        UUID student_id FK
        INT step_index
        VARCHAR name
        VARCHAR status
        VARCHAR date_completed
        TEXT description
        JSONB checklist
        JSONB documents
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }

    consultations {
        UUID id PK
        UUID student_id FK
        DATE booking_date
        VARCHAR booking_time
        VARCHAR status
        TIMESTAMP created_at
    }

    students ||--o{ applications : "has"
    students ||--o{ documents : "uploads"
    students ||--o{ chat_rooms : "participates"
    students ||--o{ student_shortlists : "shortlists"
    students ||--o{ student_visa_steps : "tracks"
    students ||--o{ consultations : "books"
    applications ||--o{ documents : "has"
    chat_rooms ||--o{ chat_messages : "contains"
```

---

## 5. WebSocket Protocol

### Connection

```
URL: wss://api.ffoverseas.in/ws/chat?token=<JWT_ACCESS_TOKEN>
```

### Heartbeat
- Server sends **Ping** every 30 seconds
- Client must respond within 40 seconds or gets disconnected
- Client can also send `Ping` → receives `Pong`

### Client → Server Messages

```json
// Send a chat message
{"type": "SendMessage", "payload": {"room_id": "UUID", "content": "Hello!", "attachments": null}}

// Typing indicator
{"type": "Typing", "payload": {"room_id": "UUID"}}

// Stop typing
{"type": "StopTyping", "payload": {"room_id": "UUID"}}

// Mark message as read
{"type": "MarkRead", "payload": {"room_id": "UUID", "message_id": "UUID"}}

// Keep-alive ping
{"type": "Ping", "payload": null}
```

### Server → Client Messages

```json
// New incoming message
{"type": "NewMessage", "payload": {"room_id": "UUID", "message": {<ChatMessage>}}}

// Agent is typing
{"type": "UserTyping", "payload": {"room_id": "UUID", "user_id": "UUID", "user_name": "Agent Name"}}

// Agent stopped typing
{"type": "UserStoppedTyping", "payload": {"room_id": "UUID", "user_id": "UUID"}}

// Message read receipt
{"type": "ReadReceipt", "payload": {"room_id": "UUID", "message_id": "UUID", "reader_id": "UUID"}}

// Online/Offline presence
{"type": "UserOnline", "payload": {"user_id": "UUID"}}
{"type": "UserOffline", "payload": {"user_id": "UUID"}}

// Pong response
{"type": "Pong", "payload": null}

// Error
{"type": "Error", "payload": {"message": "reason"}}
```

---

## 6. Flutter Project Architecture

```
lib/
├── main.dart                          # App entry point
├── app.dart                           # MaterialApp + GoRouter setup
│
├── core/
│   ├── constants/
│   │   ├── api_constants.dart         # Base URLs, endpoints
│   │   ├── app_constants.dart         # App-wide constants
│   │   └── color_constants.dart       # Theme colors
│   ├── errors/
│   │   ├── exceptions.dart            # Custom exceptions
│   │   └── failures.dart              # Failure classes
│   ├── network/
│   │   ├── dio_client.dart            # Dio setup + interceptors
│   │   ├── api_interceptor.dart       # JWT attach + refresh interceptor
│   │   ├── api_key_interceptor.dart   # X-ORBIT-API-KEY interceptor
│   │   └── websocket_client.dart      # WebSocket manager
│   ├── router/
│   │   ├── app_router.dart            # GoRouter config
│   │   └── route_names.dart           # Route constants
│   ├── theme/
│   │   ├── app_theme.dart             # Light/Dark themes
│   │   └── text_styles.dart           # Typography
│   └── utils/
│       ├── validators.dart            # Form validators
│       ├── formatters.dart            # Date, currency formatters
│       └── extensions.dart            # Dart extensions
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── models/               # Token, RegisterRequest models
│   │   │   ├── repositories/         # AuthRepository implementation
│   │   │   └── datasources/          # Remote auth data source
│   │   ├── domain/
│   │   │   ├── entities/             # User entity
│   │   │   └── repositories/         # Abstract AuthRepository
│   │   └── presentation/
│   │       ├── providers/            # Riverpod providers
│   │       ├── screens/              # LoginScreen, RegisterScreen, OTPScreen
│   │       └── widgets/              # AuthFormField, SocialLoginButton
│   │
│   ├── dashboard/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/              # DashboardScreen
│   │       └── widgets/              # StatsCard, TimelineWidget, QuickActions
│   │
│   ├── profile/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/              # ProfileScreen, ChangePasswordScreen
│   │       └── widgets/              # ProfileForm sections
│   │
│   ├── universities/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/              # UniversityListScreen, UniversityDetailScreen
│   │       └── widgets/              # UniversityCard, FilterSheet, CourseList
│   │
│   ├── applications/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/              # ApplicationListScreen, ApplicationDetailScreen, NewApplicationScreen
│   │       └── widgets/              # ApplicationCard, StatusBadge, ProgressStepper
│   │
│   ├── documents/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/              # DocumentVaultScreen
│   │       └── widgets/              # DocumentCard, UploadSheet, DocTypeSelector
│   │
│   ├── chat/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   ├── repositories/
│   │   │   └── datasources/
│   │   │       ├── chat_remote_source.dart
│   │   │       └── chat_websocket_source.dart
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/              # ChatListScreen, ChatDetailScreen, AIChatScreen
│   │       └── widgets/              # MessageBubble, TypingIndicator, ChatInput
│   │
│   ├── visa/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/              # VisaTrackingScreen
│   │       └── widgets/              # VisaStepCard, ChecklistTile
│   │
│   ├── consultation/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/              # BookConsultationScreen
│   │       └── widgets/              # DatePicker, SlotGrid
│   │
│   └── refer/
│       └── presentation/
│           └── screens/              # ReferAndEarnScreen
│
├── shared/
│   ├── models/
│   │   ├── student.dart
│   │   ├── application.dart
│   │   ├── document.dart
│   │   ├── chat_room.dart
│   │   ├── chat_message.dart
│   │   ├── university.dart
│   │   ├── course.dart
│   │   ├── shortlist.dart
│   │   ├── visa_step.dart
│   │   └── consultation.dart
│   ├── widgets/
│   │   ├── app_scaffold.dart         # Shared scaffold with bottom nav
│   │   ├── loading_widget.dart
│   │   ├── error_widget.dart
│   │   ├── empty_state_widget.dart
│   │   ├── status_badge.dart
│   │   └── country_flag.dart
│   └── providers/
│       └── student_provider.dart     # Global student state
│
└── generated/                         # Freezed/json_serializable output
```

---

## Phase 1: Project Setup & Core Infrastructure

> **Duration**: 3-4 days
> **Goal**: Scaffold the Flutter project and set up all foundational layers

### Tasks

- [ ] **1.1** Create Flutter project with `flutter create --org in.ffoverseas ff_overseas_student`
- [ ] **1.2** Configure `pubspec.yaml` with all dependencies (see [Recommended Packages](#recommended-packages))
- [ ] **1.3** Set up folder structure as defined in Section 6
- [ ] **1.4** Configure Dio HTTP client with:
  - Base URL configuration (production vs development)
  - `X-ORBIT-API-KEY` interceptor (attach on every request)
  - JWT `Authorization: Bearer` interceptor
  - Token refresh interceptor (intercept 401 → call `/api/auth/refresh` → retry)
  - Logging interceptor (debug builds only)
- [ ] **1.5** Set up `flutter_secure_storage` for token storage:
  - `access_token`, `refresh_token` stored securely
  - `device_fingerprint` generated and stored
- [ ] **1.6** Set up GoRouter with initial route config and auth redirect guard
- [ ] **1.7** Define app theme (Material 3 based):
  - Primary: `#1e40af` (Blue)
  - Secondary: `#f59e0b` (Amber accent — matching website)
  - Surface colors, typography scale
- [ ] **1.8** Configure Riverpod with `ProviderScope` in `main.dart`
- [ ] **1.9** Set up Freezed + json_serializable code generation with `build_runner`
- [ ] **1.10** Create environment configuration (dev/staging/prod base URLs)
- [ ] **1.11** Set up app icons and splash screen (`flutter_launcher_icons`, `flutter_native_splash`)

### Key Implementation: Dio Client

```dart
// core/network/dio_client.dart (conceptual)
class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio(BaseOptions(
      // For production: points directly to backend, NOT the Next.js proxy
      baseUrl: AppConstants.rustApiBaseUrl, // e.g. https://api.ffoverseas.in
      connectTimeout: Duration(seconds: 10),
      receiveTimeout: Duration(seconds: 15),
    ));

    _dio.interceptors.addAll([
      ApiKeyInterceptor(),       // Adds X-ORBIT-API-KEY header
      AuthInterceptor(),         // Adds Bearer token, handles 401 refresh
      LogInterceptor(),          // Debug logging
    ]);
  }

  // Separate Dio instance for Python backend (universities/AI chat)
  Dio get pythonClient => Dio(BaseOptions(
    baseUrl: AppConstants.pythonApiBaseUrl, // e.g. https://catalog.ffoverseas.in
  ))..interceptors.add(ApiKeyInterceptor());
}
```

---

## Phase 2: Authentication

> **Duration**: 4-5 days
> **Goal**: Complete auth flow with login, registration, token management, and session persistence

### Screens

#### 2A. Welcome/Onboarding Screen
- App logo + tagline
- "Login" and "Register" buttons
- Optional onboarding carousel (3-4 slides about FF Overseas services)

#### 2B. Login Screen
- Email field with validation
- Password field with visibility toggle
- "Forgot Password?" link
- "Login" button with loading state
- "Don't have an account? Register" link
- Matching the website's glassmorphism aesthetic

#### 2C. Registration Screen (Multi-step)
- **Step 1**: Email + Password + Confirm Password
- **Step 2**: Full Name + Phone Number
- **Step 3**: Country + Preferred Destination + Preferred Degree Level + Preferred Intake
- Progress indicator at top
- Form validation at each step (Zod-equivalent using custom validators)

#### 2D. Forgot Password Screen
- Email input
- "Send Reset Link" button

### Tasks

- [ ] **2.1** Create `Student` Freezed model from backend schema
- [ ] **2.2** Create `TokenResponse` model (`{access_token, refresh_token}`)
- [ ] **2.3** Implement `AuthRemoteDataSource` with all 5 auth endpoints
- [ ] **2.4** Implement `AuthRepository` with error handling
- [ ] **2.5** Create Riverpod `authProvider` (StateNotifier) managing auth state:
  - `AuthState.initial` → `AuthState.authenticated(student)` → `AuthState.unauthenticated`
- [ ] **2.6** Implement auto-login on app startup (check stored tokens → call `/me`)
- [ ] **2.7** Implement token refresh logic in Dio interceptor
- [ ] **2.8** Build Login screen with form validation
- [ ] **2.9** Build Registration screen with multi-step form
- [ ] **2.10** Build Forgot Password screen
- [ ] **2.11** Configure GoRouter redirect: unauthenticated → `/login`
- [ ] **2.12** Generate and store `device_fingerprint` for token binding
- [ ] **2.13** Handle logout (clear tokens, navigate to login)

### Auth State Flow

```mermaid
stateDiagram-v2
    [*] --> Initializing: App Launch
    Initializing --> Authenticated: Stored token valid
    Initializing --> Unauthenticated: No token / expired
    Unauthenticated --> Authenticating: Login/Register
    Authenticating --> Authenticated: Success
    Authenticating --> Unauthenticated: Failure
    Authenticated --> Unauthenticated: Logout / Token expired
    Authenticated --> Authenticated: Token Refreshed
```

---

## Phase 3: Dashboard & Profile

> **Duration**: 5-6 days
> **Goal**: Main dashboard with stats, timeline, and complete profile management

### Screens

#### 3A. Dashboard Screen (Home)
- **Welcome Banner**: "Welcome back, {first_name}!" with avatar
- **Stats Cards Row** (horizontal scroll on mobile):
  - Total Applications (count)
  - Pending (count, yellow)
  - Accepted (count, green)
  - Documents Uploaded (count)
- **Application Timeline**: Visual stepper showing current stage across all active applications
- **Upcoming Deadlines**: List of nearest deadlines
- **Quick Actions Grid**: 4 buttons — New Application, Upload Document, Browse Universities, Chat with Agent
- **Assigned Agent Card**: Agent name + "Chat Now" button (if agent assigned)

#### 3B. Profile Screen (Multi-section, matching website's ProfileTab.tsx)
- **Section 1 — Personal Info**: Full name, email (read-only), phone, country
- **Section 2 — Study Preferences**: Preferred destination, degree level, intake
- **Section 3 — Extended Profile (profile_data JSON)**: 
  - Date of birth, gender, address
  - Passport number (encrypted)
  - Emergency contact
- **Section 4 — Academic Info (profile_data JSON)**:
  - Highest qualification, institution, year of passing, percentage/CGPA
- **Section 5 — Test Scores (profile_data JSON)**:
  - IELTS, TOEFL, GRE, GMAT scores (encrypted)
- **Profile Photo**: Upload/change with camera or gallery picker
- **Save** button per section (calls `PUT /api/students/me`)

#### 3C. Change Password Screen
- Current password input
- New password input + confirm
- Submit button (calls `PUT /api/students/me/password`)

### Tasks

- [ ] **3.1** Create `DashboardRemoteDataSource` → calls `/me`, applications list, documents list
- [ ] **3.2** Build dashboard stats aggregation logic
- [ ] **3.3** Build `StatsCard` widget (animated counter)
- [ ] **3.4** Build `ApplicationTimeline` widget (horizontal stepper)
- [ ] **3.5** Build `QuickActions` grid widget
- [ ] **3.6** Build `AssignedAgentCard` widget
- [ ] **3.7** Implement `ProfileRemoteDataSource` (GET/PUT `/me`)
- [ ] **3.8** Build multi-section profile form with `TextFormField` + validation
- [ ] **3.9** Implement profile photo upload (image_picker → multipart form)
- [ ] **3.10** Build change password screen
- [ ] **3.11** Handle `profile_data` JSONB field (parse/serialize nested JSON for academic, scores, etc.)

---

## Phase 4: University Search & Shortlisting

> **Duration**: 5-6 days
> **Goal**: Full university/course catalog with search, filters, and shortlisting

### Screens

#### 4A. University List Screen
- **Search Bar**: Real-time search by university name
- **Filter Sheet** (bottom sheet):
  - Country multi-select (with flags)
  - Degree Level multi-select (Bachelors, Masters, PhD, Diploma)
  - Fee Range slider
  - Minimum ranking input
  - Sort by (Ranking, Tuition, Name, Course Count)
- **Course Search**: Autocomplete input (calls `/courses/search?q=`)
- **University Cards**: 
  - Logo + University name
  - Country flag + country name
  - QS Ranking badge
  - Tuition range
  - Number of courses
  - Scholarship count badge
  - "Shortlist ♡" toggle button
- **Pagination**: Infinite scroll with `page` + `page_size`

#### 4B. University Detail Screen
- Hero section: Cover image + logo + name
- Rankings section (QS + National)
- Courses tab: Full list of courses with degree, duration, tuition
- Scholarships tab: Available scholarships with details
- Info section: Website link, acceptance rate
- "Apply to this University" button → navigates to New Application
- "Add to Shortlist" button

#### 4C. Shortlist Screen (Tab within Universities)
- Toggle between "All Universities" and "My Shortlist"
- Shortlisted items from `GET /api/students/shortlist`
- Swipe-to-remove or tap delete icon
- "Apply" button per shortlisted item

### Tasks

- [ ] **4.1** Create `University`, `Course`, `Scholarship`, `Shortlist` Freezed models
- [ ] **4.2** Implement `UniversityRemoteDataSource` (Python backend client)
  - `fetchUniversities(params)` with all query params
  - `fetchUniversityDetail(id)`
  - `fetchUniversityCourses(id)`
  - `fetchCourseAutocomplete(query)`
- [ ] **4.3** Implement `ShortlistRemoteDataSource` (Rust backend client)
  - `getShortlist()`
  - `addToShortlist(request)`
  - `removeFromShortlist(id)`
- [ ] **4.4** Build `UniversityCard` widget with all data points
- [ ] **4.5** Build filter bottom sheet with multi-select chips
- [ ] **4.6** Build course autocomplete search widget
- [ ] **4.7** Implement infinite scroll pagination
- [ ] **4.8** Build University Detail screen with tabs
- [ ] **4.9** Build shortlist toggle with optimistic UI update
- [ ] **4.10** Implement `CountryFlag` widget (mapping alpha_two_code to flag emoji)

> [!TIP]
> The Python backend uses a **separate** base URL from the Rust backend. Ensure the Dio client for university endpoints points to the Python API URL and still includes the `X-ORBIT-API-KEY` header.

---

## Phase 5: Applications & Progress Tracking

> **Duration**: 4-5 days
> **Goal**: Complete application lifecycle management with visual progress tracking

### Screens

#### 5A. Application List Screen
- **Filter Tabs**: All | Draft | Submitted | Under Review | Accepted | Rejected
- **Application Cards**:
  - University name + course name
  - Degree level badge
  - Status badge (color-coded)
  - Submitted date
  - Tap → Application Detail
- **FAB**: "+ New Application"

#### 5B. Application Detail Screen
- **Header**: University + Course + Status
- **Progress Pipeline**: Visual stepper (vertical) showing all pipeline stages
  - Each stage: Name + Status (not_started / in_progress / completed) + Notes + Date
  - Color coding: Green (completed), Blue (in_progress), Grey (not_started)
- **Attached Documents** section: List of documents linked to this application
- **Metadata/Notes** section
- **Actions**: Edit (only if draft), Withdraw

#### 5C. New Application Screen (Wizard)
- **Step 1**: Select University (search from catalog)
- **Step 2**: Select Course from chosen university
- **Step 3**: Select Degree Level
- **Step 4**: Add Notes/Metadata (optional)
- **Step 5**: Review & Submit

### Tasks

- [ ] **5.1** Create `Application`, `StageProgress` Freezed models
- [ ] **5.2** Implement `ApplicationRemoteDataSource`
- [ ] **5.3** Build application list with filter tabs
- [ ] **5.4** Build `ApplicationCard` widget with status badge
- [ ] **5.5** Build application detail with progress stepper
- [ ] **5.6** Build `ProgressStepper` widget (vertical timeline with stage status)
- [ ] **5.7** Build new application wizard with university search integration
- [ ] **5.8** Handle draft editing
- [ ] **5.9** Implement pull-to-refresh on application list

### Application Status Flow

```mermaid
graph LR
    A["Draft"] -->|Submit| B["Submitted"]
    B -->|Agent Review| C["Under Review"]
    C -->|Accept| D["Accepted ✅"]
    C -->|Reject| E["Rejected ❌"]
    C -->|Waitlist| F["Waitlisted ⏳"]
    D -->|Enroll| G["Enrolled 🎓"]
    A -->|Withdraw| H["Withdrawn"]
    B -->|Withdraw| H
```

---

## Phase 6: Document Vault & File Uploads

> **Duration**: 4-5 days
> **Goal**: Document upload, management, and download with type categorization

### Screen: Document Vault

- **Document Type Categories** (horizontal chip filter):
  - All | Passport | Transcript | SOP | LOR | Resume | Financial | Other
- **Document List**:
  - Document icon (based on type)
  - File name
  - Document type badge
  - File size
  - Upload date
  - Status badge: Pending (yellow) | Verified (green) | Rejected (red)
  - Download button
  - Delete button (only if status = "pending")
- **Upload FAB / Upload Section**:
  - Bottom sheet with:
    - Document type selector (dropdown)
    - Optional application link (dropdown of student's applications)
    - File picker (camera, gallery, file manager)
  - Upload progress bar
  - Max size: 25MB
  - Accepted formats: PDF, JPEG/JPG

### Tasks

- [ ] **6.1** Create `Document` Freezed model
- [ ] **6.2** Implement `DocumentRemoteDataSource`
  - `getDocuments(studentId)`
  - `uploadDocument(file, docType, applicationId?)` via multipart
  - `downloadDocument(id)` → save to device
  - `deleteDocument(id)`
- [ ] **6.3** Build document list with type filter chips
- [ ] **6.4** Build `DocumentCard` widget with status badge
- [ ] **6.5** Build upload bottom sheet with file picker integration
- [ ] **6.6** Implement upload progress tracking
- [ ] **6.7** Implement file download + save to device (`path_provider` + `open_file`)
- [ ] **6.8** Add file type/size validation before upload
- [ ] **6.9** Handle upload errors with retry option
- [ ] **6.10** Show confirmation dialog before delete

> [!IMPORTANT]
> The backend stores files **locally on the server filesystem** (not S3). Downloads are streamed via `GET /api/documents/:id`. The Flutter app should use `Dio` with `responseType: ResponseType.bytes` to handle binary downloads.

---

## Phase 7: Real-time Chat & Notifications

> **Duration**: 6-7 days
> **Goal**: Real-time chat with agent via WebSocket + AI chatbot

### Screens

#### 7A. Chat List Screen
- **Two Sections**:
  - 🤖 **AI Assistant** (always available) — card at top
  - 👤 **Agent Chat** (if assigned) — room from `/api/chat/rooms`
- Chat room card shows: Agent name, last message preview, timestamp, unread count

#### 7B. Agent Chat Screen (WebSocket-powered)
- **Message List**: 
  - Student messages (right, blue bubble)
  - Agent messages (left, grey bubble)
  - Timestamps
  - Read receipts (double tick)
- **Typing Indicator**: "Agent is typing..." animation
- **Message Input**: Text field + Send button + Attachment button
- **Online Status**: Green dot if agent is online
- **Auto-reconnect**: WebSocket reconnects on network change
- **Message Persistence**: Cache messages locally for offline viewing

#### 7C. AI Chat Screen
- Chat interface for `/api/public-chat` endpoint
- Session-based (5 free questions limit)
- "Sign up for more" prompt after limit
- Gemini-powered responses about overseas education

### Tasks

- [ ] **7.1** Create `ChatRoom`, `ChatMessage` Freezed models
- [ ] **7.2** Create WebSocket message types (`ClientMessage`, `ServerMessage`) as Freezed unions
- [ ] **7.3** Implement `WebSocketClient`:
  - Connect with JWT token via query param
  - Auto-reconnect with exponential backoff
  - Ping/Pong heartbeat handling
  - Parse incoming `ServerMessage` JSON
  - Send `ClientMessage` JSON
  - Handle connection lifecycle (online → offline → reconnect)
- [ ] **7.4** Implement `ChatRemoteDataSource` (REST):
  - `getRooms()`
  - `createRoom(studentId, agentId)`
  - `getMessages(roomId, limit, offset)`
- [ ] **7.5** Implement `ChatRepository` combining REST + WebSocket sources
- [ ] **7.6** Create Riverpod `chatProvider` managing:
  - Active WebSocket connection state
  - Message stream
  - Typing indicator state
  - Online/offline presence state
  - Unread count
- [ ] **7.7** Build Chat List screen
- [ ] **7.8** Build Agent Chat screen with message bubbles
- [ ] **7.9** Build typing indicator widget
- [ ] **7.10** Build AI Chat screen (separate, REST-based)
- [ ] **7.11** Implement message pagination (load older messages on scroll up)
- [ ] **7.12** Handle `MarkRead` events when user views messages
- [ ] **7.13** Set up Firebase Cloud Messaging (FCM) for push notifications when app is backgrounded

### WebSocket State Machine

```mermaid
stateDiagram-v2
    [*] --> Disconnected
    Disconnected --> Connecting: connect()
    Connecting --> Connected: WS Open
    Connecting --> Disconnected: WS Error (retry with backoff)
    Connected --> Disconnected: WS Close / Error
    Connected --> Connected: Ping/Pong
    Connected --> Connected: SendMessage / ReceiveMessage
    Disconnected --> Connecting: Auto-reconnect (after delay)
```

---

## Phase 8: Visa Tracking, Consultation Booking & Refer

> **Duration**: 4-5 days
> **Goal**: Visa checklist tracking, consultation slot booking, and referral program

### Screens

#### 8A. Visa Tracking Screen
- **Visa Step Cards** (vertical list, matching website's VisaTab):
  - Step name + description
  - Status badge: Not Started | In Progress | Completed
  - Expandable checklist (checkbox items within each step)
  - Date completed (if applicable)
  - Required documents list
- **Update Step**: Tap to update checklist items → calls `PUT /me/visa-steps/:step_index`
- **Overall Progress**: Progress bar at top showing % of steps completed

#### 8B. Book Consultation Screen
- **Date Picker**: Calendar widget to select date
- **Available Slots Grid**: Fetched from `GET /me/consultations/availability?date=`
  - Each slot shows time + availability (available / booked)
- **Confirm Booking**: Modal with date + time summary → calls `POST /me/consultations/book`
- **Booked Consultations List**: Show upcoming booked consultations

#### 8C. Refer & Earn Screen
- Referral code display
- Share button (native share sheet)
- Referral stats (if available)
- Terms and conditions

### Tasks

- [ ] **8.1** Create `VisaStep`, `Consultation`, `SlotAvailability` Freezed models
- [ ] **8.2** Implement `VisaRemoteDataSource`
- [ ] **8.3** Build visa step list with expandable checklist
- [ ] **8.4** Implement checklist toggle + save
- [ ] **8.5** Implement consultation availability fetching
- [ ] **8.6** Build calendar date picker + slot grid
- [ ] **8.7** Implement booking flow with confirmation
- [ ] **8.8** Build Refer & Earn screen with share functionality

---

## Recommended Packages

```yaml
dependencies:
  # Core
  flutter_riverpod: ^2.6.0        # State management
  riverpod_annotation: ^2.6.0     # Riverpod code generation
  go_router: ^14.0.0              # Navigation
  dio: ^5.7.0                     # HTTP client
  web_socket_channel: ^3.0.0      # WebSocket

  # Storage
  flutter_secure_storage: ^9.2.0  # Secure token storage
  shared_preferences: ^2.3.0      # General preferences
  
  # Models & Serialization
  freezed_annotation: ^2.4.0      # Immutable models
  json_annotation: ^4.9.0         # JSON serialization

  # UI
  cached_network_image: ^3.4.0    # Image caching
  shimmer: ^3.0.0                 # Loading skeleton
  flutter_svg: ^2.0.0             # SVG support
  lottie: ^3.1.0                  # Animations
  percent_indicator: ^4.2.0       # Progress indicators
  table_calendar: ^3.1.0          # Calendar widget
  
  # File Handling
  image_picker: ^1.1.0            # Camera/gallery picker
  file_picker: ^8.0.0             # File selection
  open_file: ^3.5.0               # Open downloaded files
  path_provider: ^2.1.0           # File system paths
  
  # Utilities
  intl: ^0.19.0                   # Date formatting, i18n
  url_launcher: ^6.3.0            # Open URLs
  share_plus: ^9.0.0              # Native sharing
  connectivity_plus: ^6.0.0       # Network monitoring
  flutter_local_notifications: ^17.0.0  # Local notifications
  firebase_messaging: ^15.0.0     # Push notifications

dev_dependencies:
  build_runner: ^2.4.0
  freezed: ^2.5.0
  json_serializable: ^6.8.0
  riverpod_generator: ^2.6.0
  flutter_launcher_icons: ^0.14.0
  flutter_native_splash: ^2.4.0
  mockito: ^5.4.0
  flutter_test:
    sdk: flutter
```

---

## Data Models (Dart)

### Student

```dart
@freezed
class Student with _$Student {
  const factory Student({
    required String id,
    required String email,
    required String fullName,
    String? phone,
    String? country,
    String? preferredDestination,
    String? preferredDegreeLevel,
    String? preferredIntake,
    Map<String, dynamic>? profileData,
    @Default(false) bool isVerified,
    @Default(true) bool isActive,
    String? status,
    String? assignedAgentId,
    String? assignedAgentName,
    DateTime? createdAt,
  }) = _Student;
  
  factory Student.fromJson(Map<String, dynamic> json) => _$StudentFromJson(json);
}
```

### Application

```dart
@freezed
class Application with _$Application {
  const factory Application({
    required String id,
    String? studentId,
    String? agentId,
    required int universityId,
    required String universityName,
    required String courseName,
    required String degreeLevel,
    @Default('draft') String status,
    Map<String, dynamic>? metadata,
    DateTime? submittedAt,
    DateTime? createdAt,
  }) = _Application;
  
  factory Application.fromJson(Map<String, dynamic> json) => _$ApplicationFromJson(json);
}
```

### Document

```dart
@freezed
class Document with _$Document {
  const factory Document({
    required String id,
    String? studentId,
    String? applicationId,
    required String fileName,
    required String filePath,
    required String mimeType,
    required int fileSizeBytes,
    required String docType, // passport, transcript, sop, lor, resume, financial, other
    @Default('pending') String status, // pending, verified, rejected
    String? verifiedBy,
    DateTime? createdAt,
  }) = _Document;
  
  factory Document.fromJson(Map<String, dynamic> json) => _$DocumentFromJson(json);
}
```

### ChatMessage

```dart
@freezed
class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    String? roomId,
    required String senderId,
    required String senderRole, // student, agent
    required String content,
    List<Map<String, dynamic>>? attachments,
    @Default(false) bool isRead,
    DateTime? createdAt,
  }) = _ChatMessage;
  
  factory ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);
}
```

### WebSocket Messages

```dart
@freezed
sealed class ClientMessage with _$ClientMessage {
  const factory ClientMessage.sendMessage({required String roomId, required String content, List<dynamic>? attachments}) = _SendMessage;
  const factory ClientMessage.typing({required String roomId}) = _Typing;
  const factory ClientMessage.stopTyping({required String roomId}) = _StopTyping;
  const factory ClientMessage.markRead({required String roomId, required String messageId}) = _MarkRead;
  const factory ClientMessage.ping() = _Ping;
}

@freezed
sealed class ServerMessage with _$ServerMessage {
  const factory ServerMessage.newMessage({required String roomId, required ChatMessage message}) = _NewMessage;
  const factory ServerMessage.userTyping({required String roomId, required String userId, required String userName}) = _UserTyping;
  const factory ServerMessage.userStoppedTyping({required String roomId, required String userId}) = _UserStoppedTyping;
  const factory ServerMessage.readReceipt({required String roomId, required String messageId, required String readerId}) = _ReadReceipt;
  const factory ServerMessage.userOnline({required String userId}) = _UserOnline;
  const factory ServerMessage.userOffline({required String userId}) = _UserOffline;
  const factory ServerMessage.pong() = _Pong;
  const factory ServerMessage.error({required String message}) = _Error;
}
```

---

## Screen-by-Screen Specifications

### Navigation Structure

```
Bottom Navigation Bar (5 tabs):
├── 🏠 Home           → Dashboard Screen
├── 🏫 Explore        → University List Screen (with Shortlist toggle)
├── 📋 Applications   → Application List Screen
├── 💬 Chat           → Chat List Screen (AI + Agent)
└── 👤 Profile        → Profile Screen

Additional screens accessible via navigation:
├── Document Vault    → Accessible from Dashboard Quick Actions + Profile menu
├── Visa Tracking     → Accessible from Dashboard + Profile menu
├── Book Consultation → Accessible from Dashboard + floating action
├── Refer & Earn      → Accessible from Profile menu
├── Settings          → Accessible from Profile menu (Change Password)
├── Notifications     → Accessible from app bar bell icon (global)
```

### Screen Count Summary

| Screen | Priority | Est. Complexity |
|---|---|---|
| Welcome/Onboarding | P0 | Simple |
| Login | P0 | Medium |
| Registration (multi-step) | P0 | Complex |
| Forgot Password | P1 | Simple |
| Dashboard | P0 | Complex |
| Profile (multi-section) | P0 | Complex |
| Change Password | P1 | Simple |
| University List | P0 | Complex |
| University Detail | P0 | Complex |
| Application List | P0 | Medium |
| Application Detail | P0 | Complex |
| New Application (wizard) | P0 | Complex |
| Document Vault | P0 | Complex |
| Chat List | P0 | Medium |
| Agent Chat (WebSocket) | P0 | Very Complex |
| AI Chat | P1 | Medium |
| Visa Tracking | P1 | Medium |
| Book Consultation | P1 | Medium |
| Refer & Earn | P2 | Simple |
| **Total** | — | **19 screens** |

---

## Testing Strategy

### Unit Tests
- All repositories (mocking data sources)
- All Riverpod providers (state transitions)
- JSON serialization/deserialization
- Form validators
- WebSocket message parsing

### Widget Tests
- Key widgets: `UniversityCard`, `ApplicationCard`, `DocumentCard`, `MessageBubble`
- Form submissions
- Empty/loading/error states

### Integration Tests
- Auth flow: Register → Login → Dashboard
- Application flow: Browse University → Shortlist → Apply → Track
- Document upload flow
- Chat flow: Open room → Send message → Receive response

---

## Deployment Checklist

### Before Release
- [ ] Configure production API URLs (separate from Next.js frontend)
- [ ] Set up `X-ORBIT-API-KEY` for mobile app (may need a separate key)
- [ ] Configure CORS on Rust backend to allow requests from mobile (or ensure CORS is not blocking non-browser clients)
- [ ] Set up Firebase project for FCM push notifications
- [ ] Configure deep linking for notification taps
- [ ] Add app signing keys (Android keystore + iOS certificates)
- [ ] Set minimum SDK versions (Android API 24+, iOS 14+)
- [ ] Enable ProGuard/R8 for Android release builds
- [ ] Test on physical devices (Android + iOS)
- [ ] Performance profiling (smooth scrolling, no jank)
- [ ] Crash reporting setup (Firebase Crashlytics or Sentry)

### Backend Changes Needed
- [ ] **CORS Update**: Add mobile app's user-agent or remove CORS checks for non-browser clients (mobile apps don't send CORS headers the same way)
- [ ] **API Key**: Generate a separate `X-ORBIT-API-KEY` for the mobile app
- [ ] **Push Notifications**: Add FCM token storage in students table + notification sending service
- [ ] **sec-fetch-mode check**: The proxy's open-relay mitigation (`sec-fetch-mode === "navigate"`) won't affect the mobile app since it hits the backend directly, but verify the backend doesn't have similar browser-only checks

---

## Timeline Summary

| Phase | Duration | Cumulative |
|---|---|---|
| Phase 1: Setup & Infrastructure | 3-4 days | Week 1 |
| Phase 2: Authentication | 4-5 days | Week 1-2 |
| Phase 3: Dashboard & Profile | 5-6 days | Week 2-3 |
| Phase 4: Universities & Shortlist | 5-6 days | Week 3-4 |
| Phase 5: Applications & Progress | 4-5 days | Week 4-5 |
| Phase 6: Document Vault | 4-5 days | Week 5-6 |
| Phase 7: Chat & Notifications | 6-7 days | Week 6-7 |
| Phase 8: Visa, Consultation, Refer | 4-5 days | Week 7-8 |
| Testing & Polish | 3-5 days | Week 8-9 |
| **Total** | **~38-48 working days** | **~8-10 weeks** |

> [!NOTE]
> This timeline assumes a single developer working full-time. With 2 developers working in parallel (one on UI, one on data/business logic), the timeline can be compressed to **5-6 weeks**.

---

## Key Risks & Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Backend CORS blocks mobile requests | Auth fails | Mobile apps make direct HTTP calls (no CORS) — verify Rust backend doesn't enforce browser-only headers |
| WebSocket reconnection flakiness | Chat unreliable | Implement robust reconnection with exponential backoff + local message caching |
| File upload on slow networks | Upload fails/hangs | Implement chunked upload with progress + retry mechanism |
| Profile data JSONB complexity | Hard to serialize | Use `Map<String, dynamic>` with typed wrapper methods |
| Different base URLs for two backends | API routing errors | Use separate Dio instances for Rust vs Python APIs |
| No push notifications in current backend | Users miss updates | Phase 7 includes FCM setup; requires minor backend addition for FCM token storage |
