# Local Storage (Hive)

All local persistence uses **Hive** as required by the assignment.

## Services

| Service | Hive box | Purpose |
|--------|----------|---------|
| **StorageService** | `user` | User session (userId, email, token). Saved on login; cleared on logout. |
| **LocalSubmissionService** | `submissions` | Questionnaire submissions. Mandatory offline storage. |

## Persistence

- **Session**: Persists across app restarts. Logout clears only the session box.
- **Submissions**: Persist across app restart and across logout/login. Submission history and total count on Profile come from Hive only (offline storage).

## Usage

- **Auth**: On login success → `StorageService.saveUser()`. On logout → `StorageService.clearUserSession()`.
- **Submit**: On submit → `LocalSubmissionService.saveSubmission()`. Profile reads via `getAllSubmissions()` and `getSubmissionCount()`.
