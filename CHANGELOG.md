# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Project foundations: feature-first folder structure, Git Flow branches, CI pipeline,
  issue and pull request templates, license and contributing guide.
- "Aurora" design system: light and dark themes, hero gradient, bundled Plus Jakarta Sans font.
- Localization in Spanish and English with an in-app language selector (system, Spanish, English).
- Routing with `go_router` and placeholder splash, login and home screens.
- Firebase initialization with Firestore offline persistence.
- Email and Google sign-in, registration and password reset, with live validation and localized errors.
- Auth gate that keeps the session offline.
- Account section in settings: sign out and in-app account deletion, including the user's data.
- `firestore.rules`: each user can only access their own documents.
