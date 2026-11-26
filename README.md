# E-Sevai Portal

Integrated Application Flow – User Onboarding, Job Orders & Master Configuration.

## Architecture & Modules

### 1. User Registration & Approval (Auth Module Kit)
- **Self-Service Registration**: Registration with mobile & email OTP validation.
- **Account Activation**: Direct activation link (Email / SMS / WhatsApp) and password creation.
- **Role-Based Security**: RBAC with permission checks for 4 distinct portal roles:
  - **User / Job Seeker**: Browse, apply, and track jobs.
  - **E-Sevai Maiyam / Partner**: Create and manage job orders.
  - **Admin**: Approval, auditing, and master configuration.
  - **Third Party / Employer**: Job details provision and tax mapping.

### 2. Job Orders & Master Configuration (Upcoming)
- **Master Configuration**: Bank details master, Job name master, Party details, GST/Tax master.
- **Job Mapping & Execution**: Third-party mapping, job orders, payment processing, tracking, and closure.

---

## Standalone Auth Module Kit

The authentication and onboarding module is located in [`auth-module-kit/`](auth-module-kit/README.md) containing:
- **Controllers**: `AuthController.groovy`, `UserController.groovy`, `UserActivityInterceptor.groovy`
- **Domain Entities**: `User.groovy`, `Role.groovy`, `UserRole.groovy`, `ActiveSession.groovy`, `LoginHistory.groovy`, `PasswordPolicy.groovy`
- **Services**: `UserService.groovy`, `AuthService.groovy`, `EmailService.groovy`, `PermissionService.groovy`
- **Views**: Complete GSP suite for Login, Registration, OTP Verification, Password Set, Profile, and Settings.
