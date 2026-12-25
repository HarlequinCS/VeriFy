# Video outline (about 12 minutes; the limit is 15)

| Time | Section | Show |
|---|---|---|
| 0:00-1:00 | Introduce the group and the scam problem | Title slide |
| 1:00-2:00 | What VeriFy does | App home screen |
| 2:00-4:00 | Architecture and the four cloud services | Diagram from report section 5.1 |
| 4:00-8:00 | Live demo | Steps below |
| 8:00-10:00 | How detection and the Laravel API work | `ScamAnalyzer.php`, MySQL tables, Firestore console |
| 10:00-11:00 | Test results | Results table |
| 11:00-12:00 | Limitations and conclusion | Closing slide |

## Demo steps
1. Register and log in.
2. Check a scam message, then explain the score and reasons.
3. Check a genuine one-time code message that warns against sharing.
4. Check an imitation bank link.
5. Choose a screenshot, review the text and check it.
6. Report the scam and open Trending.
7. Open History, view a result and delete it.

## Before recording
- Never show `.env`, API keys or private messages.
- Each account gets 10 message, 10 link and 5 image checks a day, so don't use them up rehearsing.
- Open https://verify.chendawan.com/api/health and confirm the status is ok, then run one check and make sure there is no "Partial result" notice.
