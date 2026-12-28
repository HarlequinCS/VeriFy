# VeriFy

VeriFy is an Android app that checks messages, links and screenshots for signs of a scam, in English and Malay. It is a student project for ITT632.

## Download

**[Get the latest APK](https://github.com/HarlequinCS/VeriFy/releases/latest)** (Android 7.0 or later)

1. Download the `.apk` file from the release page and open it.
2. If Android asks, allow your browser to install apps. Turn this off again afterwards.
3. Open VeriFy and create an account.

Only download VeriFy from this page. Anyone can copy an app, so you can check that yours is genuine:

- The file's SHA-256 must match the one in the release notes: `Get-FileHash VeriFy-2.0.0.apk` (Windows) or `sha256sum VeriFy-2.0.0.apk`.
- From 2.0.0, the signing certificate's SHA-256 is:
  `11:4F:20:9B:90:10:77:23:5F:0F:49:40:D7:B6:DB:8A:6A:12:01:3C:84:0F:35:02:E9:03:BD:13:D4:E7:63:22`

If you have version 1.x, uninstall it first. Your account and history are kept online.

## What it does

- Checks messages, links and text in images, and explains the warning signs
- Accepts messages and screenshots from other apps' Share menu
- Keeps a private history you can search, filter and delete
- Teaches common Malaysian scams, with a quiz
- Gives quick access to 997 and Semak Mule
- Has a profile, data download and account deletion

VeriFy can make mistakes. "No threats found" doesn't mean something is safe.

## Documents

| Document | For |
|---|---|
| [User guide](docs/user-guide.md) | People using the app |
| [Developer guide](docs/developer-guide.md) | Setting up, running and testing the code |
| [API reference](docs/api.md) | The web service |
| [Database](docs/database.md) | What is stored and where |
| [Deployment](docs/deployment.md) | Server, releases and backups |
| [Security](SECURITY.md) | Protections, known limits and reporting a problem |
| [Changelog](CHANGELOG.md) | What changed in each version |

## Structure

- `app/`: Flutter Android app
- `backend/`: Laravel API, public web pages and MySQL database
- `firestore.rules`: access rules for the check history
- `docs/`: guides, report draft and test results
