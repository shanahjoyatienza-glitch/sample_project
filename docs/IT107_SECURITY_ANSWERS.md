# IT 107 Security Answers — Eventra

**System:** Eventra — Campus Event Management System
**Repository:** `sample_project` (Flutter client)
**Handout:** IT 107 Final Laboratory Project, 1st Semester A.Y. 2026–2027

> **Read this first.** This repository contains the Eventra Flutter client. The
> IT 107 handout requires a PHP/MySQL server. The client cannot enforce
> server-side security: a user can edit it. The answers below document the
> required design, the exact rules, and which layer must enforce each control.
> Implement the same rules in the PHP/MySQL API before the demo.

---

## 1. System proposal

| Item | Answer |
|---|---|
| System name | Eventra — Campus Event Management System |
| Who uses it | CSU students (reserve events), organization officers and faculty organizers (publish events), and a campus administrator (monitor accounts and events) |
| What it stores | Full name, campus email, student ID, program, year level, optional organization, password hash, consent timestamp, event reservations, and audit events |
| Why accounts need protecting | An account can reserve limited slots, view personal reservations, and (for organizers/admins) publish or moderate events. A takeover could block other students, leak personal data, or damage event records. |
| Sensitive field to encrypt | Student ID (`student_id`) using AES-256-GCM |

### System fields (at least four, three kinds)

| Field | Kind | Required | Rule | Error message |
|---|---|---|---|---|
| Student ID | formatted number | Yes | `^\d{4}-\d{4}$` | Student ID must follow the format xxxx-xxxx. |
| Program | dropdown | Yes | One of the approved program values | Please select your program. |
| Year level | dropdown | Yes | 1st–5th year | Please select your year level. |
| Organization / club | free text | No | Letters, digits, spaces and `&`, `.`, `-`; 2–80 characters | Organization may contain letters, digits, spaces and & . - only. |

---

## 2. Seed table

Fill `D1` and `D2` from **your** student number: `D2` is the last digit and `D1`
is the second-to-last digit. The values below are formulas, not guesses.

| Parameter | Formula | Mine |
|---|---|---|
| Min username length | `6 + (D1 mod 3)` | |
| Max username length | `16 + (D2 mod 5)` | |
| Min password length | `8 + (D2 mod 4)` | |
| Max length of each name field | `20 + D2` | |
| Failed log-ins before “Forgot Password?” appears | `2 + (D1 mod 2)` | |
| Lockout tier 1 (seconds) | `15 + D1` | |
| Lockout tier 2 (seconds) | `30 + (2 × D1)` | |
| Lockout tier 3 (seconds) | `60 + (4 × D1)` | |
| OTP expiry (minutes) | `3 + (D2 mod 3)` | |
| Idle session timeout (minutes) | `5 + (D1 mod 5)` | |
| IP block threshold (failures in 10 min, any account) | `8 + D2` | |
| Auth question A | `Q[(D2 mod 8) + 1]` | |
| Auth question B | `Q[((D2 + 3) mod 8) + 1]` | |
| Auth question C | `Q[((D2 + 5) mod 8) + 1]` | |

Question bank: Q1 first pet, Q2 best friend in elementary, Q3 favorite high
school teacher, Q4 mother’s maiden first name, Q5 street in Grade 1, Q6 first
song learned by heart, Q7 elementary school, Q8 first dish cooked.

---

## 3. Design decisions

### 3.1 Password hashing algorithm
Use **Argon2id** through PHP’s `password_hash(PASSWORD_ARGON2ID)` when the host
supports it; otherwise **bcrypt with cost 12**. Both are deliberately slow and
salted. Argon2id also resists GPU cracking. Passwords are verified with
`password_verify`; the plain password never reaches the database or a log.

### 3.2 What makes a password Weak, Medium or Strong
- **Weak:** fewer than 8 characters, or fewer than two character classes.
  Weak cannot be submitted.
- **Medium:** 8–11 characters with at least two of lowercase, uppercase, digit,
  symbol.
- **Strong:** 12+ characters with at least three classes, including a symbol.
- **Very strong:** 16+ characters with all four classes.
The meter is advice, not the security boundary; the server repeats the rule.

### 3.3 Why security answers are hashed
A security answer is a shared secret: anyone who knows it can reset the
password. If the database leaks and answers are plain text, every account is
immediately resettable. Answers are lowercased, hashed with Argon2id, and
compared with `password_verify`. The same answer in different case still matches.

### 3.4 Does a failed CAPTCHA count as a failed log-in?
**No for the account lockout; yes for the IP rate limit.** Counting CAPTCHA
failures toward the account would let an attacker lock a victim by submitting
wrong CAPTCHAs with the victim’s username. The system logs `CAPTCHA_FAILED`,
increments the IP counter and applies the IP block, but does not advance the
account’s tier.

### 3.5 Is disabling the back button enough?
No. The back button is a browser convenience; a user can reopen the URL, use
another browser, or call the endpoint directly. The real protection is a
server-side session check on every protected page, plus `Cache-Control:
no-store` so the browser does not show a cached page after logout.

### 3.6 How does a verified user reach Change Password?
After the reset OTP is accepted, the server stores a one-time
`reset_verified_user_id` and `reset_verified_at` in the session, valid for 10
minutes. `change_password.php` refuses to render unless that flag exists.
Submitting the new password consumes the flag and rotates the session ID.
Opening the page directly does nothing.

### 3.7 Can the app’s database account delete log rows?
No. The application user gets `INSERT` and `SELECT` on `activity_log` only, with
no `UPDATE` or `DELETE`. A separate read-only reporting account may read it.
This makes the log append-only even if a bug tries to delete a row.

### 3.8 Scheduling the monitoring script
Run `php scripts/monitor.php` every 15 minutes with **Windows Task Scheduler**
(`schtasks /create /sc minute /mo 15 ...`) or cron (`*/15 * * * *`). Keep the
script outside the web root and write its report to a log file outside the web
root.

### 3.9 Can a JavaScript file be hidden?
No. A `<script src="js/validate.js">` request is the same HTTP request as typing
the URL. If the file were blocked, the page would break. JavaScript is public;
the server-side validation is the real defence. Directory listing can be
disabled, but that does not hide a file that the page loads.

### 3.10 Encryption at rest
Encrypt `student_id` with **AES-256-GCM**: a random 12-byte IV per value, the
ciphertext, and the authentication tag stored together. The key lives in
`config.php` outside the web root and is never committed. Decrypt only for the
owner or an admin who needs it.

### 3.11 SMTP secrets
Use PHPMailer with an SMTP account and an App Password. Keep host, username,
password and port in `config.php` outside the web root. `config.sample.php`
contains fake values and is the only config file committed. `.gitignore` lists
`config.php`, `vendor/` and `logs/`.

### 3.12 IP blocking
Count failures from one IP across all accounts in a rolling 10-minute window.
When the count reaches the seeded threshold, insert the IP into `ip_blocks` with
`blocked_until = now + 10 minutes`. While blocked, login returns the normal
failure screen and logs `IP_BLOCKED`; the server does not process the password.

### 3.13 Session hardening
Regenerate the session ID after login, set `HttpOnly` and `SameSite=Lax`,
enforce the seeded idle timeout with a one-minute warning, and destroy the
session and cookie on logout. Protected pages call `require_login()` before any
output.

---

## 4. Privacy notice (RA 10173)

**What we collect.** Full name, campus email, student ID, program, year level,
optional organization, password hash, consent timestamp, event reservations,
and security logs (IP address, browser, time).

**Why we need it.** To create and protect the account, verify the student,
reserve event slots, send event updates, and investigate security incidents.

**How it is protected.** Passwords and security answers are one-way hashes.
Student ID is encrypted at rest with AES-256-GCM. Access is role-based. Logs are
append-only. Secrets live outside the web root.

**How long it is kept.** Account data is kept for the current academic year and
the retention period required by the university. Security logs are kept for one
year. Expired data is deleted or anonymized.

**Your rights.** Under RA 10173 you may ask to access, correct, block or erase
your personal data, and you may complain to the National Privacy Commission.
Contact the campus Data Protection Officer at `dpo@csucc.edu.ph`.

**Consent.** Registration stores the date and time when the required checkbox
was ticked. Registration is refused if it is not ticked.

---

## 5. Error message mapping

### Core fields

| Input | Field | Exact message |
|---|---|---|
| empty | ID Number | ID Number is required. |
| `1234-567` | ID Number | ID Number must follow the format xxxx-xxxx. |
| duplicate | ID Number | This ID Number is already registered. |
| `juan` | First Name | First letter of your name must be capital. |
| `JUAN` | First Name | Do not use all capital letters. |
| `Ju4n` | First Name | Numbers are not allowed in First Name. |
| `Juan!` | First Name | Special characters are not allowed in First Name. |
| `Juan  Carlo` | First Name | Double space is not allowed. |
| `Juaaan` | First Name | Three consecutive identical letters are not allowed. |
| empty | First Name | First Name is required. |
| too long | First Name | First Name is too long. |
| future date | Birthdate | Birthdate cannot be in the future. |
| age < 18 | Birthdate | You must be at least 18 years old to register. |
| `juan@` | Email | Please enter a valid email address. |
| duplicate | Email | This email is already registered. |
| empty | Username | Username is required. |
| too short | Username | Username is too short. |
| taken | Username | This username is already taken. |
| empty | Password | Password is required. |
| too short | Password | Password is too short. |
| weak | Password | Weak passwords cannot be submitted. |
| mismatch | Re-enter Password | Passwords do not match. |
| unticked | Privacy consent | You must agree to the Privacy Notice to register. |
| empty | Security answer | Please answer all three security questions. |

### Eventra fields

| Input | Field | Exact message |
|---|---|---|
| empty | Full name | Enter your full name. |
| `Juan  Cruz` | Full name | Double spaces are not allowed. |
| empty | Student ID | Enter your student ID. |
| `1234567` | Student ID | Student ID must follow the format xxxx-xxxx. |
| empty | Program | Please select your program. |
| empty | Year level | Please select your year level. |
| too long | Organization | Organization must be at most 80 characters. |
| unknown value | Program | Please select a valid program. |
| unknown value | Year level | Please select a valid year level. |

---

## 6. Threat model (one row per protection)

| # | Threat | Vulnerability | Countermeasure | CIA | How I tested it |
|---|---|---|---|---|---|
| 1 | SQL injection | Input joined into SQL | Prepared statements everywhere | C, I | `' OR '1'='1` rejected |
| 2 | XSS | Raw output of user data | `htmlspecialchars` on every echo, including logs | C, I | `<script>alert(1)</script>` shown as text |
| 3 | CSRF | No token on POST | Session CSRF token checked server-side | I | Token deleted; request rejected |
| 4 | Username enumeration | Different messages | One identical message for wrong user/password | C | Side-by-side comparison |
| 5 | Brute force | Unlimited attempts | Seeded lockout + IP block | C, A | Nine failures; tiers and IP block |
| 6 | Session theft | Long-lived session | Regenerate ID, HttpOnly, SameSite, idle timeout | C | Idle and back-button test |
| 7 | Password reuse | No history | Last three hashes checked | C | Change to current password refused |
| 8 | Bot registration | No bot check | Honeypot + CAPTCHA | I | Hidden field filled; rejected |
| 9 | No accountability | No event trail | Append-only activity log | I | Dashboard shows events |
| 10 | Error leakage | PHP/SQL errors shown | Generic error page; log outside web root | C | Broken input shows generic page |
| 11 | Secret leakage | Config committed | Config outside web root; `.gitignore` | C | `git log -S` finds nothing |
| 12 | Clickjacking/MIME | Missing headers | `X-Frame-Options: DENY`, `nosniff` | C, I | Network tab shows headers |
| 13 | Data at rest | Plain student ID | AES-256-GCM with random IV | C | Database shows ciphertext |

---

## 7. Activity log and dashboard

**Events:** `REGISTERED`, `ACCOUNT_VERIFIED`, `LOGIN_SUCCESS`, `LOGIN_FAILED`,
`OTP_SENT`, `OTP_FAILED`, `LOCKOUT_TIER_1/2/3`, `IP_BLOCKED`,
`ALERT_EMAIL_SENT`, `RESET_REQUESTED`, `PASSWORD_CHANGED`, `CAPTCHA_FAILED`,
`CSRF_REJECTED`, `ADMIN_VIEWED_DASHBOARD`, `ADMIN_ACCESS_DENIED`.

**Each row:** id, event_type, username_typed, user_id, ip_address, user_agent,
details, created_at.

**Dashboard (admin only):** summary cards; failed log-ins per hour; top five
IPs; flags from the monitor; latest 50 events with filters. It is read-only,
auto-refreshes every 60 seconds, escapes every value, and logs
`ADMIN_VIEWED_DASHBOARD`. A non-admin sees “Access denied” and the attempt is
logged as `ADMIN_ACCESS_DENIED`.

**Monitor:** `php scripts/monitor.php` reads the last 24 hours and detects
IP-over-threshold, account-targeted, OTP guessing, and off-hours success. It
writes `security_flags` without duplicates for the same pattern/target/day and
prints a summary.

---

## 8. Self-test checklist

- [ ] Database shows no readable password, answer, OTP or student ID.
- [ ] JavaScript off: bad input is still rejected by the server.
- [ ] Three failed log-ins, reload, clear cookies, re-enable the button: still locked.
- [ ] Alert email contains time, IP and browser, but no password.
- [ ] At the OTP step, typing the user page URL does not open it.
- [ ] Typing the Change Password URL directly does not open it.
- [ ] Three wrong OTPs cancel the code; the correct code then fails.
- [ ] Expired OTP does not work.
- [ ] `' OR '1'='1` as username causes no SQL error and no login.
- [ ] `<script>alert(1)</script>` in a username does not run on the dashboard.
- [ ] Deleting the CSRF token or CAPTCHA causes rejection.
- [ ] Wrong username and wrong password show the same message.
- [ ] Reusing the current password is refused.
- [ ] Idle past the seeded timeout logs the user out.
- [ ] A normal user cannot open the dashboard.
- [ ] Logged out, the dashboard JSON endpoint returns nothing.
- [ ] `scripts/monitor.php` opened in a browser returns “Page Not Found.”
- [ ] No code path updates or deletes a log row.
- [ ] Git history contains no real password, App Password or key.
- [ ] Countdown matches the seeded seconds exactly.

---

## 9. Test accounts and demo

| Account | Role | Email | Password |
|---|---|---|---|
| Admin | admin | `admin@eventra.test` | Set locally; never commit |
| Student 1 | student | `student1@eventra.test` | Set locally; never commit |
| Student 2 | student | `student2@eventra.test` | Set locally; never commit |

Create the admin directly in the database. Do not create it through
registration. Use inboxes you can open on demo day.

**Demo order:** register with one bad input, verify by OTP, log in with OTP,
fail three times and show the alert email, run Forgot/Change Password, run the
monitor script, open the admin dashboard.

---

## 10. Client/server boundary (important)

The Flutter client in this repository demonstrates the screens, inline
validation, password strength, consent and countdown. It **cannot** provide the
IT 107 security guarantees because the user controls the client. The following
must be implemented and enforced in PHP/MySQL:

- password and answer hashing, OTP hashing;
- prepared statements and server-side validation;
- lockout, IP blocks, CAPTCHA and CSRF checks;
- session regeneration, idle timeout and protected-page checks;
- AES-256-GCM encryption of the student ID;
- append-only activity log and the admin dashboard;
- the monitoring script and `security_flags`.

Do not claim that the Flutter UI alone satisfies the security rubric. Use the
answers in this document as the server specification, and demo the PHP/MySQL
system for the security criteria.
