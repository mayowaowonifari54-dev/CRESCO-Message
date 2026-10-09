# CRESCO Message — Chat Feature v1

This package replaces the prototype/hardcoded chat and contacts flow.

## What is included

- Firebase-backed 1-to-1 chat list.
- Firebase-backed messages.
- Contact-driven conversations — no hardcoded Alex/Mom/Sarah/etc.
- Add contacts by CRESCO ID through the public CRESCO directory.
- Contact search.
- Message timestamps.
- Sent / delivered / read status model.
- Unread counts.
- Blocked-contact state shared through the user's contact document.
- Blocked badge in Contacts.
- Blocked badge/state in Chats.
- Blocked banner inside a conversation.
- Sending is disabled while a contact is blocked.
- Sender-side block/unblock controls.
- Safety details shortcut.
- CRESCO brand used from the project's existing CrescoBrand widget.

## Important architecture decision

Contacts are the source of truth for who a user can start a normal conversation with.
A chat list is derived from contacts + chat documents. The UI does not invent conversations.

Blocking is stored at:

users/{currentUid}/contacts/{contactUid}

with `isBlocked: true/false`.

This gives Contacts and Chats the same state. The existing prototype SafetyStore is still an in-memory prototype; to make Safety Center and these chat blocks fully identical, the next Safety integration should read/write this same contact document.

## Public profile directory

The app creates a minimal public discovery document at:

cresco_public_profiles/{uid}

Only these discovery-safe fields are written:

- uid
- crescoId
- displayName
- isOfficial
- updatedAt

This avoids exposing the private profile document for CRESCO ID discovery.

The current user publishes their directory entry when the Contacts screen opens. Existing accounts therefore become discoverable after opening the updated Contacts screen once.

## Install

1. Delete the existing project folder:

lib/features/chats

2. Copy this package's `lib/features/chats` into the project.

3. Replace the existing contacts feature with this package's:

lib/features/contacts

4. Apply ROUTER_PATCH.txt manually to `lib/app/router.dart`.

5. Apply FIRESTORE_RULES_CHAT_PATCH.txt to your existing Firestore rules. Do not delete the existing `cresco_profiles` rules.

6. Confirm `cloud_firestore` and `firebase_auth` are already in pubspec.yaml.

7. Run:

flutter pub get
flutter analyze

8. Then:

flutter run

## Current limitation

The package intentionally does not fake offline remote delivery. Firebase-backed messages require a supported connection. Local outgoing queue/retry and emergency relay transport are separate reliability work and should not be represented as already implemented here.
