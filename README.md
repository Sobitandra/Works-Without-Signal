# Works Without Signal

A small offline-first Flutter app for recording shop visits in the field.

## Run and test

- `flutter pub get`
- `flutter run`
- `flutter test`

## Storage and sync

Visits are written to SQLite on the phone immediately. The app stores timestamps in UTC and groups visits by the device's local calendar date. Sync sends pending and failed visits oldest first, one at a time. Every status update is written to SQLite before it is shown.

`pending → syncing → synced`

`syncing → failed` (attempt count increases; retry sends the same phone-generated ID)

The in-app stub keeps a set of saved IDs so a repeated request does not create a duplicate. On launch, any `syncing` record returns to `pending`.

## Decisions

- The stub's no-signal switch forces each send to fail, which makes the failure path easy to review without changing device connectivity.
- This is a foreground-only demo as requested; it has no background worker or real service.
- A small SQLite table stores the structured visit record and sync metadata together so updates remain atomic per visit.

## AI use

Built with Codex from my written instructions.

## What I'd do next

TODO: written by me

## One thing I'd change

TODO: written by me
