package com.gmsV1

import grails.converters.JSON

class AuthController {

    AuthService authService
    PermissionService permissionService
    UserService userService
    EmailService emailService

    def login() {
        if (session.loggedInUser) {
            redirect(controller: 'grievance', action: 'create')
            return
        }
        render(view: '/auth/login')
    }

    def authenticate() {
        String identifier = params.identifier ?: params.username
        String password = params.password
        String ipAddress = request.remoteAddr
        String userAgent = request.getHeader('User-Agent')

        Map result = authService.authenticate(identifier, password, ipAddress, userAgent)

        if (result.success) {
            User user = result.user

            // Check if OTP is required:
            // 1. If flagged in database (e.g. from inactivity session timeout)
            // 2. If login request directly originated from an inactivity timeout (fromInactivity == 'true' or timeoutUid matches)
            // 3. If Two-Factor Authentication (2FA) is enabled in User Settings
            boolean isTimeout = (params.fromInactivity == 'true') || (params.timeoutUid && (params.timeoutUid as String) == (user.id as String))
            boolean requiresOtp = (user.requireOtpOnLogin == true) || isTimeout || (user.twoFactorEnabled == true)

            if (requiresOtp) {
                String otp = String.format('%06d', new Random().nextInt(900000) + 100000)
                User.withTransaction {
                    User u = User.get(user.id)
                    if (u) {
                        u.requireOtpOnLogin = true
                        u.loginOtp = otp
                        u.loginOtpExpiry = new Date(System.currentTimeMillis() + 10 * 60 * 1000)
                        u.save(flush: true)
                    }
                }

                session.pendingOtpUserId = user.id

                if (user.email) {
                    try {
                        emailService.sendOtpEmail(user.email, otp)
                    } catch (Exception ignored) {}
                }

                String reasonMsg = (user.twoFactorEnabled == true) ? "Two-Factor Authentication: Enter the 6-digit OTP code sent to verify identity. (Demo OTP: ${otp})" : "Session timeout security check: Enter the 6-digit OTP code sent to verify identity. (Demo OTP: ${otp})"
                flash.message = reasonMsg
                redirect(action: 'verifyLoginOtp')
                return
            }

            completeLogin(user)
        } else {
            flash.error = result.message
            redirect(action: 'login')
        }
    }

    def verifyLoginOtp() {
        Long userId = session.pendingOtpUserId as Long
        if (!userId) {
            redirect(action: 'login')
            return
        }
        User user = User.get(userId)
        if (!user) {
            redirect(action: 'login')
            return
        }
        render(view: '/auth/verifyLoginOtp', model: [user: user])
    }

    def processLoginOtp() {
        Long userId = session.pendingOtpUserId as Long
        if (!userId) {
            flash.error = 'Login session expired. Please log in again.'
            redirect(action: 'login')
            return
        }

        User user = User.get(userId)
        if (!user) {
            flash.error = 'User account not found.'
            redirect(action: 'login')
            return
        }

        String enteredOtp = params.otp?.trim()
        if (!enteredOtp) {
            flash.error = 'Please enter the 6-digit OTP code.'
            redirect(action: 'verifyLoginOtp')
            return
        }

        if (user.loginOtpExpiry && user.loginOtpExpiry.before(new Date())) {
            flash.error = 'The OTP code has expired. Please log in again to generate a new verification code.'
            redirect(action: 'login')
            return
        }

        if (user.loginOtp != enteredOtp) {
            flash.error = 'Invalid OTP code. Please check and enter the correct 6-digit code.'
            redirect(action: 'verifyLoginOtp')
            return
        }

        // OTP Verified successfully! Clear the inactivity OTP mandate
        User.withTransaction {
            User u = User.get(user.id)
            if (u) {
                u.requireOtpOnLogin = false
                u.loginOtp = null
                u.loginOtpExpiry = null
                u.save(flush: true)
            }
        }

        session.pendingOtpUserId = null
        completeLogin(user)
    }

    def resendLoginOtp() {
        Long userId = session.pendingOtpUserId as Long
        if (!userId) {
            flash.error = 'Session expired. Please log in again.'
            redirect(action: 'login')
            return
        }
        User user = User.get(userId)
        if (!user) {
            flash.error = 'User account not found.'
            redirect(action: 'login')
            return
        }

        String otp = String.format('%06d', new Random().nextInt(900000) + 100000)
        User.withTransaction {
            User u = User.get(user.id)
            if (u) {
                u.loginOtp = otp
                u.loginOtpExpiry = new Date(System.currentTimeMillis() + 10 * 60 * 1000)
                u.save(flush: true)
            }
        }

        if (user.email) {
            try {
                emailService.sendOtpEmail(user.email, otp)
            } catch (Exception ignored) {}
        }

        flash.message = "A new 6-digit OTP code has been dispatched. (Demo OTP: ${otp})"
        redirect(action: 'verifyLoginOtp')
    }

    private void completeLogin(User user) {
        session.loggedInUser = user
        boolean admin = user.username == 'admin' || user.isAdmin() || user.roles?.any { it.name == 'SYSTEM_ADMIN' || it.authority == 'ROLE_ADMIN' }
        boolean isLender = !admin && (user.userType == 'LENDER' || user.company != null || user.roles?.any { it.name == 'LENDER' || it.authority == 'ROLE_LENDER' })
        boolean isBorrower = !admin && !isLender && (user.userType == 'BORROWER' || user.roles?.any { it.name == 'BORROWER' || it.authority == 'ROLE_BORROWER' })
        if (!admin && !isBorrower) {
            isLender = true
        }

        String determinedType = admin ? 'ADMIN' : (isLender ? 'LENDER' : 'BORROWER')
        session.isAdmin = admin
        session.isLender = isLender
        session.isBorrower = isBorrower
        session.userType = determinedType
        session.permissions = permissionService.getPermissionMap(user)
        session.lastActiveTime = System.currentTimeMillis()

        // Sync userType in database if missing
        if (!user.userType || user.userType != determinedType) {
            try {
                User.withTransaction {
                    User u = User.get(user.id)
                    if (u) {
                        u.userType = determinedType
                        u.save(flush: true)
                        user.userType = determinedType
                    }
                }
            } catch (Exception ignored) {}
        }

        // Check if profile is complete (Borrower needs only name/mobile; Lender needs firm/registration)
        if (!admin) {
            boolean complete = false
            if (isLender) {
                complete = (user.isProfileCompleted == true) || (user.company?.companyName && user.company?.registrationNumber)
            } else {
                complete = (user.isProfileCompleted == true) || (user.fullName && user.mobile)
            }
            session.profileIncomplete = !complete
        } else {
            session.profileIncomplete = false
        }

        flash.message = "Welcome back, ${user.fullName ?: user.email}!"
        redirect(controller: 'home', action: 'dashboard')
    }

    def setPassword() {
        String token = params.token?.trim()
        if (!token) {
            flash.error = 'Invalid activation link. Please register or request a new link.'
            redirect(action: 'login')
            return
        }

        User user = User.findByActivationToken(token)
        if (!user) {
            flash.error = 'The activation link is invalid or has already been used. Please log in.'
            redirect(action: 'login')
            return
        }

        if (user.activationTokenExpiry && user.activationTokenExpiry.before(new Date())) {
            flash.error = 'The activation link has expired. Please register again.'
            redirect(controller: 'user', action: 'register')
            return
        }

        render(view: '/auth/setPassword', model: [user: user, token: token])
    }

    def saveNewPassword() {
        String token = params.token?.trim()
        String password = params.password?.toString()
        String confirmPassword = params.confirmPassword?.toString()

        if (!token) {
            flash.error = 'Invalid session token. Please try again.'
            redirect(action: 'login')
            return
        }

        User user = User.findByActivationToken(token)
        if (!user) {
            flash.error = 'Invalid or expired activation link.'
            redirect(action: 'login')
            return
        }

        if (!password || password.length() < 8) {
            flash.error = 'Password must be at least 8 characters long.'
            render(view: '/auth/setPassword', model: [user: user, token: token])
            return
        }

        if (password != confirmPassword) {
            flash.error = 'Password and Confirm Password do not match.'
            render(view: '/auth/setPassword', model: [user: user, token: token])
            return
        }

        User.withTransaction {
            user.passwordHash = userService.hashPassword(password)
            user.status = 'ACTIVE'
            user.activationToken = null
            user.activationTokenExpiry = null
            user.save(flush: true, failOnError: true)
        }

        // Log the user in directly so they land on dashboard
        session.loggedInUser = user
        session.isAdmin = user.isAdmin()
        session.permissions = permissionService.getPermissionMap(user)
        session.profileIncomplete = !(user.isProfileCompleted == true)

        flash.message = 'Password successfully created! Welcome to GMS.'
        redirect(uri: '/dashboard')
    }

    def forgotPassword() {
        render(view: '/auth/forgotPassword')
    }

    def sendResetOtp() {
        String identifier = params.identifier?.trim()
        if (!identifier) {
            render([success: false, message: 'Please enter your registered Email, Mobile, or Username.'] as JSON)
            return
        }

        User user = User.findByEmail(identifier) ?: (User.findByMobile(identifier) ?: User.findByUsername(identifier))
        if (!user) {
            render([success: false, message: 'No registered money lender account found with these details.'] as JSON)
            return
        }

        String otp = String.format('%06d', new Random().nextInt(1000000))
        session.passwordResetOtp = [
            userId: user.id,
            email: user.email ?: user.username,
            code: otp,
            timestamp: System.currentTimeMillis()
        ]

        if (user.email) {
            try {
                emailService.sendOtpEmail(user.email, otp)
            } catch (Exception ignored) {}
        }

        render([
            success: true,
            message: "A 6-digit OTP code has been dispatched.",
            target: user.email ?: user.mobile
        ] as JSON)
    }

    def resetPassword() {
        String enteredOtp = params.otp?.trim()
        String newPassword = params.newPassword?.toString()
        String confirmPassword = params.confirmPassword?.toString()

        def otpSession = session.passwordResetOtp
        if (!otpSession) {
            flash.error = 'No active password reset request found. Please request a new OTP.'
            redirect(action: 'forgotPassword')
            return
        }

        long elapsed = System.currentTimeMillis() - (otpSession.timestamp as long)
        if (elapsed > (10 * 60 * 1000)) {
            session.passwordResetOtp = null
            flash.error = 'The OTP code has expired. Please request a new one.'
            redirect(action: 'forgotPassword')
            return
        }

        if (otpSession.code != enteredOtp) {
            flash.error = 'Invalid OTP code. Please enter the correct 6-digit code.'
            redirect(action: 'forgotPassword')
            return
        }

        if (!newPassword || newPassword.length() < 8) {
            flash.error = 'Password must be at least 8 characters long.'
            redirect(action: 'forgotPassword')
            return
        }

        if (newPassword != confirmPassword) {
            flash.error = 'Password and Confirm Password do not match.'
            redirect(action: 'forgotPassword')
            return
        }

        User user = User.get(otpSession.userId)
        if (!user) {
            flash.error = 'User account not found.'
            redirect(action: 'login')
            return
        }

        User.withTransaction {
            User u = User.get(otpSession.userId)
            if (u) {
                u.passwordHash = userService.hashPassword(newPassword)
                u.save(flush: true)
            }
        }
        session.passwordResetOtp = null

        flash.message = 'Your password has been successfully reset. Please log in with your new password.'
        redirect(action: 'login')
    }

    def logout() {
        User user = session.loggedInUser as User
        if (user?.id) {
            User.withTransaction {
                User u = User.get(user.id)
                if (u && u.requireOtpOnLogin) {
                    u.requireOtpOnLogin = false
                    u.save(flush: true)
                }
            }
        }
        session.loggedInUser = null
        session.profileIncomplete = false
        session.invalidate()
        flash.message = 'You have been logged out successfully.'
        redirect(action: 'login')
    }

    def inactivityLogout() {
        Long userId = (session.loggedInUser as User)?.id
        if (!userId && params.uid && (params.uid as String).isNumber()) {
            userId = params.uid as Long
        }
        String username = params.username ?: params.user ?: (session.loggedInUser as User)?.username

        User targetUser = null
        if (userId) {
            targetUser = User.get(userId)
        } else if (username) {
            targetUser = User.findByUsername(username)
        }

        if (targetUser) {
            try {
                User.withTransaction {
                    User u = User.get(targetUser.id)
                    if (u) {
                        u.requireOtpOnLogin = true
                        u.save(flush: true)
                    }
                }
            } catch (Exception ex) {
                log.error("Failed to set requireOtpOnLogin for user ${targetUser.id}: ${ex.message}")
            }
        }
        session.loggedInUser = null
        session.profileIncomplete = false
        session.invalidate()
        flash.error = 'You were automatically logged out due to 5 minutes of inactivity. For your security, OTP verification is required on your next login.'
        redirect(action: 'login', params: [timeout: 'inactivity', uid: targetUser?.id, user: targetUser?.username ?: username])
    }
}
