# Database

## Firestore: private check history

`users/{Firebase user ID}/scans/{id}`

| Field | Contents |
|---|---|
| `kind` | `message` or `url` |
| `content` | Checked text after masking, up to 1,000 characters |
| `verdict`, `score`, `scam_type` | The result |
| `reasons`, `advice`, `unavailable` | Lists of text |
| `partial`, `created_at` | Whether a check was missing, and the time |

Only the owner can read, add or delete these. Nobody can edit them.

## MySQL: the web service

| Table | Purpose | Main columns |
|---|---|---|
| `profiles` | One row per person | `firebase_uid`, `name`, `avatar`, `quiz_best` |
| `scans` | Outcomes, without the checked text | `firebase_uid`, `history_id`, `source`, `verdict`, `score`, `scam_type`, `partial`, `was_correct` |
| `reports` | Community reports, after masking | `firebase_uid`, `scam_type`, `content`, `domain` |
| `scam_patterns` | Detection rules | `code`, `regex`, `weight`, `reason` |
| `cache` | Daily limits and AI answers kept for 24 hours | |

`profiles`, `scans` and `reports` are linked to a person by `firebase_uid`. Emails and passwords are kept only in Firebase Authentication. Deleting an account removes its rows from all three tables and its Firestore history.
