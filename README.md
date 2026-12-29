# My Hissab

A simple Android diary for everyday income and expenses in Pakistani rupees. My Hissab is designed for people who want to keep track of their own money without creating an account or relying on an internet connection.

**Developed by Habib ur Rahman — Future Wala Technologies**

This repository contains the Flutter implementation, version `1.0.0+1`. It is separate from the native Android APK implementation and does not import a Rozana database.

## Version and development status

Updated 29 December 2026.

| Track | Version | Availability |
| --- | --- | --- |
| Flutter source | `1.0.0+1` | Editable source in this repository |
| Native Android test APK | `2.3` (version code 5) | Latest produced native preview; its editable source is not yet in this repository |
| Accounts and wallet redesign | `2.4+` | Proposed design and engineering roadmap, not a released build |

The native test build is a **separate implementation**, not a compiled release of the Flutter source in this repository. Its build notes describe a green dashboard, seven-day income/expense charts, monthly category breakdown, searchable loan records and repayment tracking, read-only transaction history, local backup and private balance display. Physical-device upgrade testing has not been verified here.

The native v2.2 and v2.3 APK manifest metadata both show package `pk.futurewala.myhissab` and the same embedded signing certificate fingerprint; their version codes are 4 and 5 respectively. APK archive integrity checks passed. This is not a full Android signature verification or a test of a real ledger migration. No native APK or signing keys are committed here.

**Important for existing installations:** Do not uninstall the app or clear its data to upgrade. First create a separate local ledger backup from the installed app's backup feature. Proceed only when Android offers an in-place update with the original signing identity, and verify records and totals afterwards. If Android refuses the update, stop and keep the original installation. Do not install the Flutter build over a native ledger on the assumption that both implementations are compatible.

### Proposed next version (design only)

- Manually tracked cash, bank and mobile-wallet accounts, with a balance and statement for each account.
- Record internal transfers as linked movements; keep principal transfers separate from income and expenses and count a transfer fee once.
- On-device recent-entry suggestions and per-account low-balance alerts, with no automatic transaction recording or live banking access.
- Optional PIN and Android biometrics, independent from the backup recovery mechanism.
- Local-first storage with optional encrypted backup to the user's own Google Drive, subject to implementation, permission review, and a successful new-device restore test. No developer-hosted financial database is planned.

These are specifications, not existing functionality. Preserve legacy records, IDs, loans and repayments through additive, tested migration. Keep unassigned historical transactions visible, never overwrite user data, and use integer paisa across accounting calculations. Require a signed in-place upgrade test with fictional populated records before any release. The proposed backup must be encrypted and authenticated on-device before upload, independently reviewed, and verified on restore before claiming end-to-end encryption.

## What the Flutter source can do

- Record income and expenses in PKR with a title, category, date and amount.
- See today's net change and the latest eight transactions on Home.
- Edit or delete records from My Total, with a confirmation before deletion.
- Check your daily, weekly and monthly totals. Weeks start on Monday.
- See which categories account for the largest share of spending in Breakdown.
- Export the full ledger as a UTF-8 CSV file and save or share it with Android's share sheet.
- Receive four local reminders each day at 9 AM, 1 PM, 5 PM and 9 PM (device time), subject to notification permission and Android scheduling.

The app uses Flutter Material 3 with a light teal theme. There is no server, account registration, ads or analytics in this source version.

## How it works

My Hissab stores transactions in SQLite, inside the Android app's local storage. Amounts are represented as integer paisa rather than floating-point values, so everyday calculations do not introduce rounding errors. The transaction amount is always positive; its income or expense direction is stored separately.

A report computes the income, expenses and net amount for the selected calendar period. The daily Home balance means today's income minus today's expenses, not the total money in a bank account. The "Show all dates" switch in My Total extends the transaction list without changing the selected period's totals.

### Technology

| Area | Tools |
| --- | --- |
| Interface | Flutter / Dart, Material 3 |
| State | Provider / ChangeNotifier |
| Storage | SQLite via sqflite |
| Reports | Dart calendar and arithmetic logic |
| Reminders | flutter_local_notifications, timezone, Android time-zone channel |
| Export | csv, path_provider, share_plus |

## Build locally

Install Flutter stable with Dart 3.9 or newer, JDK 17 and the Android SDK tooling. Start with `flutter doctor -v` and resolve any Android toolchain issues. The first build requires an internet connection to download dependencies. The installed diary itself uses local storage and does not require internet access.

```sh
flutter pub get
dart tool/check.dart
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

On Windows, the `build-android.bat` script runs these steps from the project directory. The Flutter APK will be at `build/app/outputs/flutter-apk/app-release.apk` if the build succeeds.

This source is configured for personal testing with Android's debug signing key even for release builds. Configure a private production signing key before distributing release builds. Never commit private signing files or local machine configuration. The pinned dependency lockfile should be generated and committed after successful dependency resolution.

The bundled Gradle wrapper JAR is the original Gradle 2.10 bootstrap binary from the source archive, which points at Gradle 8.13 in the wrapper properties. Its SHA-256 matches Gradle's official [release checksums](https://gradle.org/release-checksums/), but a complete toolchain build remains unverified; regenerate a current wrapper with the trusted Android/Flutter tooling if needed.

## Project layout

```text
lib/
  main.dart             App theme, navigation and lifecycle
  models/entry.dart     Transactions, amounts and period reports
  providers/book.dart   Ledger state and serialized writes
  repositories/ledger.dart  SQLite schema and data access
  screens/              Home, Add, Breakdown and My Total
  services/             Local reminders and CSV export
android/                Android runner and native device time-zone channel
test/                  Flutter tests
tool/check.dart        Standalone model checks
```

## Privacy and data handling

- Transactions stay in the local SQLite database. The Android manifest disables normal app backup and does not request internet access.
- This version does not provide an additional database encryption or biometric lock layer.
- A CSV export contains readable transaction information. The share sheet may send the file to another app or service if you choose that destination; select local storage if you want the file to remain offline.
- Clearing app data or uninstalling removes the local records. Export allows keeping a copy, but CSV import and automatic recovery are not implemented in this version.

## Status and testing

The original project packaging reported that the standalone financial checks passed. The source includes tests for paisa precision, period boundaries, totals, category breakdowns and CSV content (including Urdu and formula-like titles). A new full Flutter build and device-level testing are still required.

Suggested device checks:

1. Turn on airplane mode, enter income of Rs 1,000 and food spending of Rs 125.50, then verify a daily net of Rs 874.50.
2. Edit the food expense, restart the app and verify that the record remains. Test cancellation and confirmation when deleting a record.
3. Add transactions on Sunday and the following Monday and verify separate weekly reports.
4. Export a title containing Urdu, quotation marks and a comma and check all five CSV columns.
5. Verify notification permission, reminder scheduling after reboot, and layout on a small screen with large text.

The focus of this version is a straightforward personal diary. Budgets, custom categories, PIN or biometric locks, adjustable reminder times and CSV import are possible future additions, not current features.

## Author

Habib ur Rahman — [GitHub profile](https://github.com/habiburrahman849)

The project is published for viewing and learning. No license has been assigned to the application source in this repository. Third-party dependencies and the bundled Gradle wrapper retain their own licenses; see [third-party notices](THIRD_PARTY_NOTICES.md).
