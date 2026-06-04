# Authentication Flow

This document steps through every authentication path in the app and the page
the user ends up on at each branch.

## How routing works

There are two things that decide which screen is shown:

1. **The central gate — `AuthBloc._updateSession`**
   (`lib/features/auth/presentation/bloc/auth_bloc.dart`).
   Every time the session changes, the user is run through one gate, in order:

   ```
   if (!user.isEmailVerified)      -> AuthenticatedButEmailUnverified
   else if (user.businessId == "") -> AuthenticatedButNoBusinessProfile
   else                            -> Authenticated
   ```

   > The backend `POST /auth/signin` returns the user **even when the email is
   > not verified** — it never errors for an unverified account. So this gate is
   > the only thing enforcing verification; the server does not block sign-in.

2. **The reactive home — `App` in `lib/core/presentation/pages/app.dart`.**
   `MaterialApp.home` is a `BlocConsumer<AuthBloc, AuthState>`. The `builder`
   maps the current state to a root screen, and the `listener` keeps
   `AppUserCubit` in sync and clears any stale pushed routes (sign-up, the
   post-signup verify page, etc.) so the state's screen is always what's shown.

### State → page mapping

| `AuthState`                          | Root page shown                  | Meaning                                  |
| ------------------------------------ | -------------------------------- | ---------------------------------------- |
| `Unauthenticated`                    | `SignInPage`                     | No valid session                         |
| `AuthenticatedButEmailUnverified`    | `EmailVerificationPage(user)`    | Logged in, email not verified yet        |
| `AuthenticatedButNoBusinessProfile`  | `CreateBusinessProfilePage(user)`| Verified, but no business profile yet    |
| `Authenticated`                      | `MainScreen`                     | Fully signed in (verified + business)    |

Only `Authenticated` reaches `MainScreen`. Every other state lands on the
screen that lets the user resolve what's missing.

---

## Path 1 — App launch / session resume

Entry: `main.dart` dispatches `AppStarted` to `AuthBloc`.

```
AppStarted
└─ LocalGetUser
   ├─ no stored user ──────────────────────────────► Unauthenticated → SignInPage
   └─ stored user found
      ├─ offline ─────────► _updateSession(localUser) ─┐
      └─ online → RemoteGetUser                         │
         ├─ success ─────► _updateSession(remoteUser) ──┤
         └─ failure ─────► _updateSession(localUser) ───┤
                                                        ▼
                          gate decides the page (see mapping table):
                          unverified  → EmailVerificationPage
                          no business → CreateBusinessProfilePage
                          complete    → MainScreen
```

**Result:** a returning user lands directly on the correct screen for their
account state. A brand-new install with no stored user lands on `SignInPage`.

---

## Path 2 — Sign in with email & password

Entry: `SignInPage` → `SignInForm` (`signIn` on `LoginCubit`).

```
LoginCubit.signIn
├─ LoginError (e.g. 401 "Invalid credentials.") ─► toast, stay on SignInPage
└─ LoginSuccess
   └─ form dispatches AuthSessionUpdated(user) ─► _updateSession gate:
        unverified  → EmailVerificationPage
        no business → CreateBusinessProfilePage
        complete    → MainScreen
```

**Results by account state:**
- **Wrong credentials** → stays on `SignInPage`, error toast.
- **Correct creds, unverified email** → `EmailVerificationPage`.
- **Correct creds, verified, no business** → `CreateBusinessProfilePage`.
- **Correct creds, verified, has business** → `MainScreen` (signed in).

---

## Path 3 — Sign in / sign up with Google

Entry: `SignInWithGoogle` widget (used on `WelcomePage`, `SignInPage`,
`SignUpPage`) → `LoginCubit.signInWithGoogle`.

```
signInWithGoogle
├─ LoginError ─► toast
└─ LoginSuccess
   ├─ dispatches AuthSessionUpdated(user)   (updates the gate)
   └─ ALSO Navigator.pushAndRemoveUntil(MainScreen, (_) => false)
```

**Result:** lands on `MainScreen`.

> ⚠️ **Known inconsistency.** Unlike the email/password path, the Google widget
> force-navigates to `MainScreen` with `pushAndRemoveUntil` (clearing the
> reactive home) regardless of the gate. A Google user who is unverified or has
> no business profile is pushed straight into `MainScreen`, bypassing
> `EmailVerificationPage` / `CreateBusinessProfilePage`. To make Google match
> the rule ("only fully authenticated → signed in"), drop the manual
> `pushAndRemoveUntil` and let `AuthSessionUpdated` drive the screen, the same
> way the email/password path does.
> See `lib/features/auth/presentation/widgets/sign_in_with_google.dart:150-160`.

---

## Path 4 — Sign up (email & password)

Entry: `SignUpPage` → `SignUpForm` (pushed from the "Sign Up" link on
`SignInForm`, or from `WelcomePage`).

```
RegistrationCubit.signUp
├─ RegistrationError ─► toast, stay on SignUpPage
└─ RegistrationAwaitingVerification   (server created the user + sent a code)
   └─ pushes VerifyCodePage with { email, shortToken, userId }
```

On `VerifyCodePage` (`lib/features/auth/presentation/pages/verify_code_page.dart`):

```
EmailVerificationCubit.verifyCode
├─ EmailVerificationError ─► toast
└─ EmailVerificationVerified
   └─ dispatches AuthSessionUpdated(user) ─► gate (now verified):
        no business → CreateBusinessProfilePage
        complete    → MainScreen
   └─ app.dart listener then pops the stale SignUpPage + VerifyCodePage
```

**Result:** after entering the code, the pushed sign-up/verify pages are cleared
and the user lands on `CreateBusinessProfilePage` (new accounts have no business
yet), or `MainScreen` if a business already exists.

A "Resend Code" button re-requests a code; the back button returns to the
sign-up form.

---

## Path 5 — Verify email after signing in unverified (the fixed dead-end)

Entry: the gate returns `AuthenticatedButEmailUnverified`, so `app.dart` shows
`EmailVerificationPage(user)`
(`lib/features/auth/presentation/pages/email_verification_page.dart`). This is
reached by signing in with a correct-but-unverified account, or by resuming a
stored unverified session on launch.

```
EmailVerificationPage (opens)
└─ auto-sends a code via EmailVerificationCubit.sendVerificationCode(email)
   (confirmEmail → returns shortToken)

User actions:
├─ Confirm Code → verifyCode(code, email, shortToken)
│   ├─ error ─► toast (stay on page)
│   └─ verified ─► AuthSessionUpdated(user) ─► gate:
│        no business → CreateBusinessProfilePage
│        complete    → MainScreen
├─ Resend Code ─► sends a fresh code
└─ "Use a different account" ─► AuthSignOut ─► Unauthenticated → SignInPage
```

**Result:** the user can actually complete verification and move on, or escape
back to sign-in. (Previously this state rendered `SignInPage`, a dead-end with
no way to verify.)

---

## Path 6 — Forgot / reset password

Entry: "Forgot Password?" on `SignInForm` pushes `VerifyEmailForm`
(`lib/features/auth/presentation/widgets/verify_email_form.dart`). The whole
flow shares one `PasswordRecoveryCubit` and is plain `Navigator` pushes; it does
**not** change `AuthBloc` state.

```
Step 1 — VerifyEmailForm: enter email → sendResetCode (confirmEmail)
├─ PasswordRecoveryError (e.g. 404 "User not found") ─► toast
└─ PasswordRecoveryCodeSent ─► push VerifyCodeForm

Step 2 — VerifyCodeForm: enter code → verifyResetCode (confirmVerificationCode)
├─ PasswordRecoveryError ─► toast
└─ PasswordRecoveryCodeVerified ─► push NewPasswordForm

Step 3 — NewPasswordForm: enter new password (+ confirm) → resetPassword
├─ passwords don't match ─► toast, stay
├─ PasswordRecoveryError ─► toast
└─ PasswordRecoverySuccess ─► success toast + popUntil(first route)
```

**Result:** after a successful reset the stack pops back to the root, which is
`SignInPage` (the user is still unauthenticated), where they sign in with the
new password. Each step's failure keeps the user on that step with an error
toast.

---

## Path 7 — Create business profile

Entry: the gate returns `AuthenticatedButNoBusinessProfile`, so `app.dart` shows
`CreateBusinessProfilePage(user)`. This is a multi-step `PageView` driven by
`BusinessCreationCubit`.

```
BusinessCreationCubit
├─ BusinessCreateFailed ─► toast, stay on the wizard
└─ BusinessCreateSuccess
   ├─ dispatches BusinessProfileCreated(user, business)
   │   └─ AuthBloc copies businessId onto the user → _updateSession → Authenticated
   └─ Navigator.pushAndRemoveUntil(MainScreen, (_) => false)
```

**Result:** lands on `MainScreen`. (The manual `pushAndRemoveUntil` is redundant
with the gate now emitting `Authenticated`, but harmless here since the
destination is the same.)

The page uses `PopScope(canPop: false)` so the device back button walks the
wizard backwards instead of leaving the flow.

---

## Path 8 — Sign out

Entry: profile screen / settings dispatch `AuthSignOut`
(`lib/features/auth/presentation/pages/profile.dart:244`,
`lib/features/auth/presentation/widgets/profile_section.dart:56`), and the
"Use a different account" button on `EmailVerificationPage`.

```
AuthSignOut
└─ LocalSignOut + AppUserCubit.clearUser ─► Unauthenticated → SignInPage
   └─ app.dart listener pops any pushed routes back to the root
```

**Result:** lands on `SignInPage` with the session cleared.

---

## Summary of every terminal page

| Path                                   | Branch                                  | Resulting page             |
| -------------------------------------- | --------------------------------------- | -------------------------- |
| Launch                                 | no stored user                          | `SignInPage`               |
| Launch                                 | stored user, unverified                 | `EmailVerificationPage`    |
| Launch                                 | stored user, no business                | `CreateBusinessProfilePage`|
| Launch                                 | stored user, complete                   | `MainScreen`               |
| Sign in (email)                        | wrong credentials                       | `SignInPage` + toast       |
| Sign in (email)                        | unverified                              | `EmailVerificationPage`    |
| Sign in (email)                        | verified, no business                   | `CreateBusinessProfilePage`|
| Sign in (email)                        | verified, has business                  | `MainScreen`               |
| Sign in (Google)                       | success                                 | `MainScreen` ⚠️ (skips gate)|
| Sign up                                | error                                   | `SignUpPage` + toast       |
| Sign up                                | success → verify code                   | `CreateBusinessProfilePage`/`MainScreen` |
| Verify email (unverified login)        | verified                                | `CreateBusinessProfilePage`/`MainScreen` |
| Verify email                           | "use a different account"               | `SignInPage`               |
| Forgot password                        | each step error                         | stays on step + toast      |
| Forgot password                        | success                                 | `SignInPage`               |
| Create business profile                | success                                 | `MainScreen`               |
| Sign out                               | —                                       | `SignInPage`               |
