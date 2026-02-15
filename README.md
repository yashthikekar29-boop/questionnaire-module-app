# Questionnaire Module App

A production-ready Flutter application for creating accounts, logging in, filling questionnaires during site visits, and tracking submission history. Built with **Flutter**, **GetX**, **Clean Architecture**, **Mock API** (mockapi.io), and **Hive** with an **offline-first** approach.

---

## Tech Stack

| Layer        | Technology                          |
|-------------|--------------------------------------|
| Framework   | Flutter (latest stable)              |
| State       | GetX                                 |
| Architecture| Clean (UI / Controllers / Models / Services) |
| API         | Mock API (https://mockapi.io)         |
| Local DB    | Hive                                 |
| Location    | Geolocator                           |

---

## Project Structure

```
lib/
├── core/
│   ├── constants/     # API URLs, storage keys
│   ├── services/     # StorageService (Hive)
│   └── utils/        # Validators, date helpers
├── data/             # (models live under features)
├── features/
│   ├── auth/
│   │   ├── controllers/
│   │   ├── models/
│   │   ├── services/  # AuthApiService
│   │   └── ui/
│   ├── home/
│   │   ├── controllers/
│   │   └── ui/
│   ├── questionnaire/
│   │   ├── controllers/
│   │   ├── models/
│   │   ├── services/  # QuestionnaireApiService, SubmissionApiService
│   │   └── ui/
│   └── profile/
│       ├── controllers/
│       └── ui/
├── app/
│   └── routes/       # AppRoutes, AppPages, Bindings
└── main.dart
```

---

## Setup (Step-by-Step)

### 1. Prerequisites

- Flutter SDK (latest stable): [Install Flutter](https://docs.flutter.dev/get-started/install)
- Dart 3.11+

### 2. Clone / Open project

```bash
cd questionnaire_app
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Mock API on mockapi.io

Create a project at [mockapi.io](https://mockapi.io) and add these **endpoints** under the same base URL (e.g. `https://YOUR_PROJECT_ID.mockapi.io/api/v1`):

#### **users** (Auth)

- **Method:** GET, POST  
- **Fields:**  
  - `id` (string, optional – auto)  
  - `email` (string)  
  - `password` (string)  
  - `name` (string, optional)  
  - `createdAt` (string, optional)

#### **questionnaires** (Home list)

- **Method:** GET  
- **Fields:**  
  - `id` (string)  
  - `title` (string)  
  - `description` (string) or `shortDescription` (string)

#### **questions** (MCQ per questionnaire)

- **Method:** GET  
- **Fields:**  
  - `id` (string)  
  - `questionnaireId` (string) – links to questionnaire `id`  
  - `question` (string)  
  - `options` (array of strings, 3–4 items)

#### **submissions** (optional sync)

- **Method:** POST  
- **Fields:**  
  - `id`, `questionnaireId`, `questionnaireName`, `selectedAnswers` (object), `dateTime`, `latitude`, `longitude`

### 5. Point app to your Mock API

Edit `lib/core/constants/api_constants.dart` and set your base URL:

```dart
static const String baseUrl =
    'https://YOUR_PROJECT_ID.mockapi.io/api/v1';
```

Also update the auth base URL in `lib/features/auth/services/auth_api_service.dart` to the same base (e.g. `$_baseUrl/users`).

### 6. Run the app

```bash
flutter run
```

---

## Dependencies (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  get: ^4.6.6
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  http: ^1.2.2
  geolocator: ^13.0.2
  permission_handler: ^11.3.1
  uuid: ^4.5.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  hive_generator: ^2.0.1
  build_runner: ^2.4.9
```

---

## Features

1. **Authentication**  
   - Register (email, password, confirm password, validation).  
   - Login (email, password, validate, save session in Hive, navigate to Home).  
   - Logout (clear session from Hive, navigate to Login).

2. **Home**  
   - Fetches questionnaire list from Mock API.  
   - Shows title and short description.  
   - Tap → navigate to Questionnaire screen.  
   - Profile icon → Profile screen.  
   - Pull-to-refresh.

3. **Questionnaire**  
   - 5 MCQ questions, 3–4 options each, single choice per question.  
   - All questions mandatory; submit validates and highlights unanswered.  
   - On submit: questionnaire ID/name, selected answers, date/time, lat/long saved in Hive (mandatory).  
   - Optional sync to Mock API.  
   - Success snackbar and navigate back to Home.

4. **Offline storage (Hive)**  
   - All submissions stored locally.  
   - Data persists after app restart and logout/login.  
   - Used for submission history and total questionnaires filled.

5. **Profile**  
   - Logged-in email.  
   - Total questionnaires filled (from Hive).  
   - Submission history (questionnaire name, date & time) from local storage only.  
   - Logout clears session and navigates to Login.

---

## Routing (GetX)

- **GetMaterialApp** with **GetPage** and **Bindings**.  
- Routes: `/login`, `/register`, `/home`, `/questionnaire`, `/profile`.  
- Initial route: Home if session exists in Hive, else Login.

---

## Implementation notes

- **GetX:** Reactive state (`.obs`), GetBuilder where needed, Bindings for controllers.  
- **No business logic in UI:** Controllers handle validation, API, and storage.  
- **Offline-first:** Submissions always written to Hive first; Mock API sync is optional.  
- **Error handling:** Try/catch in services/controllers; user-facing messages and retry where appropriate.  
- **Mobile-friendly:** Responsive layout and clean UI.

---

## License

Private / assignment project.
