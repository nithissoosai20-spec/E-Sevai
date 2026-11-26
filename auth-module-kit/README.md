# E-Sevai & Enterprise Auth Module Kit

> **Extracted from Lending Grievance Management System for the E-Sevai Portal**
> This kit contains the exact user onboarding, registration, activation, OTP verification, security, and login flow requested by the mentor.

---

## 1. Mentor Flowchart Alignment

This module directly satisfies **Section 1 (User Registration & Approval)** and **Section 2 (Existing User Login & Role-Based Access)** of the Integrated Application Flow:

```
[1. User Registration & Approval]
User ➔ Home Page ➔ Registration ➔ Send Activation Link (Email/Phone/WhatsApp)
     ➔ User Activation Page ➔ Send OTP ➔ Verify OTP & Create Password
     ➔ Subscription Process ➔ Send for Approval ➔ Admin Approval
     ➔ [✓] User Added / Approved / Account Activated

[2. Existing User Login & Role-Based Access]
User ➔ Home Page ➔ Existing User?
     ➔ Yes: Login ➔ Dashboard (Role Based)
     ➔ Roles:
        • User / Job Seeker (Browse / Apply / Track Jobs)
        • E-Sevai Maiyam / Partner (Create / Manage Job Order)
        • Admin (Approval / Management)
        • Third Party / Employer (Provide Job Details / Mapping)
```

---

## 2. Directory Structure of This Kit

```
auth-module-kit/
├── controllers/
│   ├── AuthController.groovy          # Login, OTP verification, 2FA, Set Password, Forgot Password, Logout
│   ├── UserController.groovy          # User registration, email verification OTP, Profile & Settings
│   └── UserActivityInterceptor.groovy # Session timeout, activity auditing, route security guards
├── services/
│   ├── UserService.groovy             # User creation, credential hashing (PBKDF2), activation token generator
│   ├── AuthService.groovy             # Session tokens, login history tracking, active session limits
│   ├── EmailService.groovy            # Asynchronous activation & OTP dispatch
│   └── PermissionService.groovy       # Role-based access control (RBAC) & permission checks
├── domain/
│   ├── User.groovy                    # User account entity (status: PENDING/ACTIVE, roles, profile, credentials)
│   ├── Role.groovy                    # Role entity (ADMIN, USER, PARTNER, EMPLOYER)
│   ├── UserRole.groovy                # Mapping table for multi-role support
│   ├── ActiveSession.groovy           # Real-time concurrent login tracking
│   ├── LoginHistory.groovy            # IP address, timestamp, device audit trail
│   └── PasswordPolicy.groovy          # Security rules (min length, expiration, complexity)
└── views/
    ├── auth/
    │   ├── login.gsp                  # Modern executive login screen with remember me & 2FA
    │   ├── setPassword.gsp            # Activation & password creation screen (from activation link)
    │   ├── verifyLoginOtp.gsp         # 2FA One-Time-Password entry screen
    │   └── forgotPassword.gsp         # Secure password recovery via OTP
    ├── user/
    │   ├── register.gsp               # Self-service registration with instant OTP verification
    │   ├── profile.gsp                # Profile view and management
    │   └── settings.gsp               # Security settings, 2FA toggles, and notification preferences
    └── layouts/
        └── main.gsp                   # Universal responsive layout shell with top header & sidebar
```

---

## 3. How to Start the E-Sevai Project in a New Folder

1. Create a new directory for E-Sevai:
   ```bash
   mkdir D:\Projects\esevai
   cd D:\Projects\esevai
   ```
2. Initialize Git or pull this branch into your new repository:
   ```bash
   git init
   git remote add template https://github.com/sathyatech-git/lendersystem.git
   git pull template auth-template
   ```
3. Copy the files from `auth-module-kit` directly into your `grails-app/` source folders.
4. Run your new application:
   ```bash
   .\gradlew.bat bootRun
   ```

The login, registration, password activation, OTP, and role-based security will immediately function out of the box!
