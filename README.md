# Eventra

Eventra is a campus event portal built with Flutter. Students can sign in,
create an account, browse events, filter by category and reserve a slot. The
authentication screens follow the IT 107 form rules: labels above fields,
required/optional markers, inline errors, a password strength meter, a consent
checkbox, and a visible lockout countdown.

> **Demo only.** This repository is the Flutter client. The real security
> controls (hashed passwords, hashed OTPs, server-side lockout, IP blocking,
> CSRF, prepared statements, audit logs) must be enforced by the PHP/MySQL API.
> See `docs/IT107_SECURITY_ANSWERS.md` for the design answers and the boundary
> between the client and the server.

## Screens

- **Login** — email/username, password visibility toggle, inline validation,
  demo lockout after three failures, forgot-password dialog, register link.
- **Register** — full name, campus email, student ID (`xxxx-xxxx`), password,
  confirm password, strength meter, privacy consent.
- **Home** — event feed, search, category chips, seat-fill indicators, logout.

## Demo account

| Field | Value |
|---|---|
| Email | `demo@eventra.app` |
| Password | `Eventra@123` |

The demo account exists only in memory for the UI walkthrough. It is not a real
account and no password is sent anywhere.

## Run locally

```bash
flutter pub get
flutter run -d chrome
```

## Project structure

```
lib/
  app.dart                 MaterialApp, routes, theme
  main.dart                entry point
  data/mock_events.dart    sample event feed
  models/campus_event.dart event model
  screens/
    login_screen.dart      login + lockout countdown
    register_screen.dart   registration + strength + consent
    home_screen.dart       event feed
  services/auth_service.dart  in-memory demo auth
  theme/app_theme.dart     colors and component theme
  widgets/                 reusable fields, button, brand panel, auth shell
docs/
  IT107_SECURITY_ANSWERS.md  written answers for the security handout
```

## Security boundary

The client mirrors messages and countdowns, but it is not the security boundary.
A user can edit the client. The server must validate every input, hash every
secret, enforce lockout and IP blocks, check CSRF tokens, escape output, and keep
an append-only activity log. The answers document maps each IT 107 requirement
to the layer that should enforce it.
