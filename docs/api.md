# API reference

Base address: `https://verify.chendawan.com/api`

Send `Authorization: Bearer <Firebase ID token>` with every request except `/health`. Send `Accept-Language: ms` for Malay answers.

| Method and path | Body | Purpose |
|---|---|---|
| `GET /health` | | Service and database status |
| `POST /scan/message` * | `text` (max 5,000), `source`: `text` or `image` | Check a message |
| `POST /scan/url` * | `url` (max 2,048) | Check a link |
| `POST /scan/{history id}/feedback` * | `correct`: true or false | Rate a result |
| `GET /scan/limits` | | Checks left today |
| `POST /reports` * | `content`, `scam_type` | Report a scam (20 a day) |
| `GET /reports/trending` | | Totals for the last 30 days |
| `GET /profile` | | Name, picture, best quiz score and report count |
| `PUT /profile` | `name` (max 50 or null), `avatar` | Change the profile |
| `PUT /profile/quiz` | `percent` (0–100) | Save a quiz score if it is the best |
| `GET /account/export` | | Download the data kept in MySQL |
| `DELETE /account` | | Delete all data. Needs a login from the last 10 minutes. |

\* Needs a verified email.

## Example result

```json
{
  "id": "abc", "saved": true, "kind": "message", "content": "Pay RM3.50 ...",
  "verdict": "scam", "score": 90, "scam_type": "parcel",
  "reasons": ["It asks for payment to release a parcel."],
  "advice": ["Check the tracking number in the courier's official app or website."],
  "partial": false, "unavailable": []
}
```

## Errors

Errors contain a `message` that can be shown to the user.

| Code | Meaning |
|---|---|
| 401 | Login missing or expired |
| 403 | Email not verified (`"code": "email_unverified"`), or password needed again |
| 404 | Not found, or belongs to someone else |
| 422 | Invalid input |
| 429 | Daily or per-minute limit reached |
| 503 | A service VeriFy needs is unavailable |
