# VeriFy: An AI-Powered Flutter Application for Detecting Scam Messages and Links

> Draft. Items in **[brackets]** still need the group's input. Rewrite it in your own words and follow your lecturer's rules on declaring AI assistance.

## 1. Cover page
- Course: ITT632
- Group: **[group]**
- Members: **[name, student ID]**

## 2. Table of contents
**[Generate in Word once the text is final]**

## 3. Introduction
Scam messages often imitate banks, couriers, authorities or family members, and many people cannot easily tell them from genuine ones. **[Add recent Malaysian scam statistics with a source.]**

VeriFy is an Android app for checking a suspicious message, link or screenshot. It returns a verdict (Likely scam, Suspicious or No threats found), a risk score, the reasons and what to do next. It handles English and Bahasa Melayu.

Objectives:
1. Help users assess suspicious messages and links.
2. Combine cloud AI, a threat database and in-house rules in one result.
3. Let users warn each other through community reports.

## 4. Cloud services used
| Service | Provider | What it does | Why we chose it |
|---|---|---|---|
| Firebase Authentication | Google | Registration, login and password reset | Handles passwords securely, so our server never stores them |
| Cloud Firestore | Google | Stores each user's scan history | Updates the app in real time, with per-user access rules |
| Safe Browsing API | Google | Checks links against known dangerous sites | Uses an existing threat list; free for non-commercial use |
| DeepSeek API | DeepSeek | Analyses the meaning of messages | Can recognise scams that fixed rules miss, and returns JSON |

**In-house web service:** a Laravel REST API with MySQL. It checks logins, applies our rules, calls the cloud services, calculates the score and stores community reports. It runs on our own virtual private server (VPS), described in section 5.6.

## 5. Design
### 5.1 Architecture
```mermaid
flowchart LR
  App[Flutter app] -->|Log in| Auth[Firebase Authentication]
  App -->|Login token and message, over HTTPS| API[Laravel API on our VPS]
  App -->|Read and delete history| FS[Cloud Firestore]
  API -->|Masked text| DS[DeepSeek API]
  API -->|Links| SB[Safe Browsing API]
  API -->|Save result| FS
  API --> DB[(MySQL)]
```
API keys stay on the server, because keys inside an app can be extracted.

### 5.2 Detection process
For an image, Google ML Kit first reads the text on the phone. The image is not uploaded, and the user can correct the text before sending it. ML Kit runs on the device, so we do not count it as a cloud service.

1. Check the user's login token.
2. Find links in the text. The server never opens them.
3. Mask phone, IC and account numbers, codes and email addresses in the text sent to the AI.
4. Run the in-house rules, Safe Browsing and DeepSeek.
5. Combine the results:
   - A Safe Browsing match scores 100.
   - Otherwise the score is 70% AI and 30% rules, and never more than 15 points below the AI score.
   - If the rules score 70 or more, the result stays at least Suspicious, so a message cannot simply tell the AI to call it safe.
   - A website reported by three different users scores at least 75.
6. Scores of 70 and above mean Likely scam, and 35 to 69 mean Suspicious.
7. If a service is unavailable, the user sees a partial result notice.

### 5.3 Database
| Store | Data | Main fields |
|---|---|---|
| Firestore `users/{uid}/scans/{id}` | Private scan history | content, verdict, score, scam_type, reasons, advice, created_at |
| MySQL `scam_patterns` | In-house rules | code, regex, weight, reason |
| MySQL `reports` | Community reports | firebase_uid, scam_type, content, domain |

### 5.4 Web service endpoints
| Endpoint | Purpose |
|---|---|
| `POST /api/scan/message` | Check a message |
| `POST /api/scan/url` | Check a link |
| `POST /api/reports` | Report a scam |
| `GET /api/scan/limits` | Checks left today for the logged-in account |
| `GET /api/reports/trending` | Reports from the last 30 days |
| `GET /api/health` | Service status |

All except `/api/health` require login. Each account can check 10 messages, 10 links and 5 images a day, which limits DeepSeek costs, and can send 20 reports a day. The check limits reset at midnight Malaysian time. The server counts each check, and the app shows how many are left. To reduce cost further, the AI is given short instructions, the advice comes from our own server, a link already listed by Safe Browsing is not sent to the AI, and the AI's answer to the same text is reused for 24 hours. These changes cut a sample check from 474 to 318 DeepSeek tokens.

### 5.5 User interface
The app has Login, Scan, Result, History and Trending screens. The Scan screen has Message, Link and Image options and shows the checks left today for each. Verdicts use an icon and words as well as colour, and links in results cannot be tapped.

### 5.6 Deployment
| Part | Where it runs |
|---|---|
| Laravel API and MySQL | Our VPS **[hosting provider]**, using the Nginx web server |
| Web address | `https://verify.chendawan.com`, with its traffic passing through Cloudflare |
| Login and scan history | Firebase |
| Android app | APK file on GitHub Releases: https://github.com/HarlequinCS/VeriFy/releases/latest |

The app connects to the API only over HTTPS, and plain HTTP requests are redirected to it. Debug messages are turned off on the live server, and the API keys are kept in a settings file outside the public website folder. The app works on Android 7 or newer and does not need our computers to be switched on.

## 6. Screenshots
Taken from VeriFy on an Android emulator, connected to the live server. The messages shown are examples.

| Login | Scan | Result |
|---|---|---|
| ![Login](screenshots/01-login.png) | ![Scan](screenshots/02-check.png) | ![Result](screenshots/03-result-scam.png) |

| Image | Text read from the image |
|---|---|
| ![Image](screenshots/06-image.png) | ![Text from image](screenshots/07-image-text.png) |

| History | Trending |
|---|---|
| ![History](screenshots/04-history.png) | ![Trending](screenshots/05-trending.png) |

### Testing
We tested 40 sample messages: 20 scam and 20 genuine, half in each language.

| Mode | Scams flagged | False alarms | Accuracy |
|---|---|---|---|
| In-house rules only | 19 of 20 | 0 of 20 | 97.5% |
| Rules and DeepSeek | 20 of 20 | 0 of 20 | 100% |
| All services, including Safe Browsing | 20 of 20 | 0 of 20 | 100% |

These samples were written for the project alongside the rules, so real-world accuracy is likely to be lower.

Safe Browsing correctly flagged both of Google's test links and cleared google.com.

We also tested two sample screenshots, one in English and one in Malay. Both were read correctly and flagged as likely scams.

We then tried 10 harder messages with the rules and DeepSeek. The first version got 9 right and missed a friendly "old friend" message that only hinted at money (score 31, just below the Suspicious level of 35). After we shortened the AI instructions, all 10 were correct, but that message scored only 40, so similar ones could still be missed. An attempt to instruct the AI to call a scam safe was flagged both times.

After deployment, we tested version 1.0.1 with a real account on the live server:

| Check | Result |
|---|---|
| Sample parcel scam message | Likely scam, score 90 |
| Google's Safe Browsing test link | Likely scam, score 100 |
| Results saved in History | Yes |
| Requests without a valid login | Refused |

We also have 28 automated tests for the API and 13 for the app, and all of them pass.

## 7. Conclusion, limitations and recommendations
**Conclusion.** VeriFy meets the brief: a mobile app using four third-party cloud services and one in-house web service.

**Limitations**
- Results can be wrong, and "No threats found" does not guarantee safety.
- The test samples are not real collected messages.
- Scams that begin as friendly conversation can be missed, because each message is judged alone.
- Masking covers common number formats and email addresses, not names or addresses. Message text is sent to DeepSeek, an outside company.
- Links are not opened, so the final destination of a shortened link is unknown.
- Email addresses are not verified, so someone could create several accounts to submit false reports or get around the daily limits.
- Blurry images may be misread. Image checks cover the words only, not whether a photo or receipt is genuine, and QR codes are not read.
- The API runs on a single server, so new checks stop if that server is down.
- The app is for Android only and is installed from an APK file, so Android may show an unknown developer warning.

**Recommendations**
- Test with real scam messages, collected with consent.
- Publish the app on Google Play and build an iPhone version.
- Add server monitoring and regular database backups.
- Require email verification before checking or reporting.
- Add sharing from WhatsApp and QR code scanning.

## 8. References
- DeepSeek API documentation: https://api-docs.deepseek.com/
- Firebase documentation: https://firebase.google.com/docs
- Google Safe Browsing Lookup API: https://developers.google.com/safe-browsing/v4/lookup-api
- Google ML Kit text recognition: https://developers.google.com/ml-kit/vision/text-recognition/v2
- Flutter documentation: https://docs.flutter.dev/
- Laravel documentation: https://laravel.com/docs
- **[Source for scam statistics; format all references in your required style]**

## 9. Video presentation
**[Link]**
