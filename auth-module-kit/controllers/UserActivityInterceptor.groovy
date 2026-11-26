package com.gmsV1

class UserActivityInterceptor {

    PermissionService permissionService

    int order = HIGHEST_PRECEDENCE + 100

    UserActivityInterceptor() {
        matchAll()
            .excludes(uri: '/assets/**')
            .excludes(uri: '/**/favicon.ico')
            .excludes(uri: '/**/js/**')
            .excludes(uri: '/**/css/**')
            .excludes(uri: '/**/images/**')
            .excludes(uri: '/**/webjars/**')
    }

    boolean before() {
        // Enforce 5-minute inactivity session timeout on authenticated routes
        User loggedUser = session.loggedInUser as User
        if (loggedUser) {
            // Auto-heal session role flags if missing on existing session
            if (session.isAdmin == null || session.isLender == null || session.isBorrower == null || session.userType == null) {
                boolean admin = loggedUser.username == 'admin' || (loggedUser.id ? User.get(loggedUser.id)?.isAdmin() : false)
                String uType = loggedUser.userType
                if (!uType && loggedUser.id) {
                    uType = User.get(loggedUser.id)?.userType
                }
                boolean isBorrower = !admin && (uType == 'BORROWER')
                boolean isLender = !admin && !isBorrower
                String determinedType = admin ? 'ADMIN' : (isLender ? 'LENDER' : 'BORROWER')
                session.isAdmin = admin
                session.isLender = isLender
                session.isBorrower = isBorrower
                session.userType = determinedType
            }

            if (loggedUser.isProfileCompleted == true) {
                session.profileIncomplete = false
            }

            String uri = request.forwardURI ?: request.requestURI ?: ''
            // Do not timeout during logout or auth processing
            if (!uri.startsWith('/logout') && !uri.startsWith('/auth/inactivityLogout') && !uri.startsWith('/inactivity-logout') && !uri.startsWith('/verify-otp') && !uri.startsWith('/auth')) {
                Long lastActive = session.lastActiveTime as Long
                long now = System.currentTimeMillis()
                if (lastActive != null && (now - lastActive > 5 * 60 * 1000)) {
                    if (loggedUser.id) {
                        try {
                            User.withTransaction {
                                User u = User.get(loggedUser.id)
                                if (u) {
                                    u.requireOtpOnLogin = true
                                    u.save(flush: true)
                                }
                            }
                        } catch (Exception ex) {
                            log.error("Failed to set requireOtpOnLogin for user ${loggedUser.id}: ${ex.message}")
                        }
                    }
                    session.loggedInUser = null
                    session.profileIncomplete = false
                    session.lastActiveTime = null
                    session.invalidate()
                    flash.error = 'You were automatically logged out due to 5 minutes of inactivity. For security, OTP verification is required on your next login.'
                    redirect(controller: 'auth', action: 'login', params: [timeout: 'inactivity', uid: loggedUser.id, user: loggedUser.username])
                    return false
                }
                session.lastActiveTime = now
            }
        }

        return checkRoutePermission()
    }

    private boolean checkRoutePermission() {
        String uri = request.forwardURI ?: request.requestURI ?: ''
        if (!uri || uri == '/' || uri.startsWith('/dashboard') || uri.startsWith('/login') || uri.startsWith('/logout') ||
            uri.startsWith('/register') || uri.startsWith('/home') || uri.startsWith('/about') ||
            uri.startsWith('/contact') || uri.startsWith('/forgot-password') || uri.startsWith('/auth') ||
            uri.startsWith('/set-password') || uri.startsWith('/inactivity-logout') || uri.startsWith('/verify-otp') ||
            uri.startsWith('/user/register') ||
            uri.startsWith('/user/sendOtp') || uri.startsWith('/user/verifyOtpAndRegister') ||
            uri.startsWith('/user/preferences') || uri.startsWith('/user/bankDetails') || uri.startsWith('/user/saveBankDetails') ||
            uri.startsWith('/user/makePrimaryBank') || uri.startsWith('/user/removeBank') || uri.startsWith('/user/lookupIfsc') || uri.startsWith('/user/settings') ||
            uri.startsWith('/user/requirements') || uri.startsWith('/user/saveRequirement') || uri.startsWith('/my-requirements') ||
            uri.startsWith('/assets') || uri.contains('/static') || uri.contains('/webjars')) {
            return true
        }

        // Allow public status tracking lookup
        if (uri.startsWith('/grievance/track')) {
            return true
        }

        User user = session.loggedInUser as User
        if (!user) {
            flash.error = 'Please log in to access this page.'
            redirect(controller: 'auth', action: 'login')
            return false
        }

        // Admins have unrestricted access
        if (session.isAdmin || user.username == 'admin' || user.isAdmin()) {
            return true
        }

        boolean isBorrowerUser = session.isBorrower || session.userType == 'BORROWER' || user.userType == 'BORROWER'
        boolean isLenderUser = !isBorrowerUser

        // Role-based route routing & restriction:
        // 1. Lenders cannot access Find Lenders (searchLender)
        if (isLenderUser && uri.startsWith('/grievance/searchLender')) {
            flash.error = 'Registered money lenders cannot use Find Lenders. Please use Find Borrowers.'
            redirect(controller: 'grievance', action: 'searchDefaulter')
            return false
        }

        // 2. Borrowers cannot access Find Borrowers (searchDefaulter) or Grievance Register (create) or Sensitive Admin
        if (isBorrowerUser) {
            if (uri.startsWith('/grievance/searchDefaulter')) {
                flash.error = 'Borrower verification is restricted to registered money lenders. Please use Find Lenders.'
                redirect(controller: 'grievance', action: 'searchLender')
                return false
            }
            if (uri.startsWith('/grievance/create') || uri.startsWith('/grievance/register')) {
                flash.error = 'Grievance filing is restricted to registered money lenders.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
            if ((uri.startsWith('/grievance/list') || uri == '/grievance') && !uri.startsWith('/grievance/myComplaints')) {
                flash.error = 'Grievance records directory is restricted to registered money lenders. Please use My Complaints.'
                redirect(controller: 'grievance', action: 'myComplaints')
                return false
            }
            if (uri.startsWith('/audit') || uri.startsWith('/permission')) {
                flash.error = 'Access restricted: You do not have permission to access system administration.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
        }

        // Profile Gatekeeper for regular users
        boolean profileIncomplete = (session.profileIncomplete == true)
        if (profileIncomplete && (uri.startsWith('/grievance') || uri.startsWith('/audit') || uri.startsWith('/permission')) && !uri.startsWith('/user/profile') && !uri.startsWith('/user/profileWizard')) {
            flash.error = 'Please complete your profile to unlock recording and searching activities.'
            redirect(controller: 'user', action: 'profileWizard')
            return false
        }

        // Dynamically refresh permissions map so Admin changes take effect in real-time
        Map<String, Map<String, Boolean>> perms = session.permissions ?: permissionService?.getPermissionMap(user)
        if (!perms) {
            return true
        }

        String method = request.method ?: 'GET'

        if (uri.startsWith('/audit')) {
            if (!perms.AUDIT_LOGS?.view) {
                flash.error = 'Access denied: You do not have permission to view the Audit Trail.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
        } else if (uri.startsWith('/permission')) {
            if (!perms.USER_PERMISSIONS?.view) {
                flash.error = 'Access denied: You do not have permission to manage User Permissions.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
        } else if (uri.startsWith('/grievance/searchDefaulter')) {
            if (!perms.DEFAULTER_SEARCH?.view) {
                flash.error = 'Access denied: You do not have permission to search the Defaulter Network.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
        } else if (uri.startsWith('/grievance/list') || (uri == '/grievance' && method == 'GET')) {
            if (!perms.GRIEVANCE_LIST?.view) {
                flash.error = 'Access denied: You do not have permission to view the Grievance Directory.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
        } else if (uri.startsWith('/grievance/show')) {
            if (!perms.GRIEVANCE_DOSSIER?.view) {
                flash.error = 'Access denied: You do not have permission to inspect Grievance Record Details.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
        } else if (uri.startsWith('/grievance/updateStatus')) {
            if (!perms.GRIEVANCE_DOSSIER?.edit) {
                flash.error = 'Access denied: You do not have permission to edit or verify record statuses.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
        } else if (uri.startsWith('/grievance/create') || uri.startsWith('/grievance/register')) {
            if (!perms.GRIEVANCE_CREATE?.view) {
                flash.error = 'Access denied: You do not have permission to open the Register.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
        } else if (uri == '/grievance' && method == 'POST') {
            if (!perms.GRIEVANCE_CREATE?.create) {
                flash.error = 'Access denied: You do not have permission to submit new records.'
                redirect(controller: 'home', action: 'dashboard')
                return false
            }
        }

        return true
    }

    boolean after() {
        trackUserActivity()
        true
    }

    private void trackUserActivity() {
        try {
            String uri = request.forwardURI ?: request.requestURI
            if (!uri || uri.startsWith('/assets') || uri.endsWith('.ico') || uri.endsWith('.css') || uri.endsWith('.js') || uri.endsWith('.png') || uri.endsWith('.jpg') || uri.endsWith('.svg')) {
                return
            }

            if (uri.contains('/static') || uri.contains('/webjars')) {
                return
            }

            // Exclude raw authentication endpoints and low-level internal routes
            if (uri.startsWith('/auth/authenticate') || uri.startsWith('/auth/login') || uri == '/login' || uri == '/logout') {
                return
            }

            String method = request.method ?: 'GET'
            User currentUser = session.loggedInUser as User

            String action = 'PAGE_VIEW'
            if (uri.startsWith('/grievance/searchDefaulter')) {
                action = 'DEFAULTER_SEARCH'
            } else if (uri.startsWith('/grievance/searchLender')) {
                action = 'LENDER_SEARCH'
            } else if (uri.startsWith('/grievance/show')) {
                action = 'VIEW_BORROWER'
            } else if (uri.startsWith('/grievance') && method == 'POST') {
                action = 'GRIEVANCE_SUBMIT'
            } else if (uri.startsWith('/user/saveBankDetails') && method == 'POST') {
                action = 'BANK_UPDATE'
            } else if (uri.startsWith('/user/saveProfile') && method == 'POST') {
                action = 'PROFILE_UPDATE'
            } else if (uri.startsWith('/permission') && method == 'POST') {
                action = 'PERMISSION_UPDATE'
            } else if (uri.startsWith('/audit')) {
                action = 'AUDIT_VIEW'
            }

            String details = describeActivity(uri, method, currentUser)
            String ip = request.remoteAddr ?: '127.0.0.1'

            AuditLog.withNewTransaction {
                User userToSave = currentUser?.id ? User.get(currentUser.id) : null
                new AuditLog(
                    user: userToSave,
                    action: action,
                    entityName: controllerName ?: 'Application',
                    uri: uri,
                    httpMethod: method,
                    details: details,
                    ipAddress: ip
                ).save(flush: true)
            }
        } catch (Exception ex) {
            log.warn("Activity tracking warning: ${ex.message}")
        }
    }

    private String describeActivity(String uri, String method, User user) {
        String actor = user ? (user.fullName ?: user.username) : 'Guest Visitor'

        if (uri == '/' || uri == '/home' || uri == '/home/index') {
            return "${actor} visited the Home landing page."
        }
        if (uri == '/dashboard' || uri == '/home/dashboard') {
            return "${actor} viewed the Executive Dashboard."
        }
        if (uri.startsWith('/login')) {
            return method == 'POST' ? "${actor} submitted login credentials." : "${actor} opened the Login page."
        }
        if (uri.startsWith('/logout')) {
            return "${actor} logged out of the application session."
        }
        if (uri.startsWith('/register')) {
            return "${actor} opened the Money Lender Registration screen."
        }
        if (uri.contains('/sendOtp')) {
            return "${actor} requested a 6-digit Email OTP verification code."
        }
        if (uri.contains('/verifyOtpAndRegister')) {
            return "${actor} submitted OTP verification and completed lender registration."
        }
        if (uri.startsWith('/grievance/searchDefaulter')) {
            return "${actor} searched the Peer Network Defaulter Directory."
        }
        if (uri.startsWith('/grievance/searchLender')) {
            return "${actor} searched the Registered Money Lenders Directory."
        }
        if (uri.startsWith('/grievance/list') || uri == '/grievance') {
            return "${actor} viewed the Borrower Records Directory."
        }
        if (uri.startsWith('/grievance/show')) {
            String gid = uri.tokenize('/').last()
            Grievance g = (gid && gid.isNumber()) ? Grievance.get(gid as Long) : null
            String borrowerName = g?.customer?.fullName ? " for ${g.customer.fullName}" : ""
            return "${actor} inspected borrower record details${borrowerName}."
        }
        if (uri.startsWith('/grievance/create') || uri.startsWith('/grievance/register')) {
            return "${actor} opened the Grievance Register form to report a borrower default."
        }
        if (uri.startsWith('/grievance') && method == 'POST') {
            return "${actor} submitted a borrower default record."
        }
        if (uri.startsWith('/user/bankDetails')) {
            return method == 'POST' ? "${actor} updated bank settlement account details." : "${actor} viewed bank settlement details."
        }
        if (uri.startsWith('/user/preferences')) {
            return "${actor} accessed user personal preferences."
        }
        if (uri.startsWith('/audit')) {
            return "${actor} inspected the System Audit Trail & Compliance logs."
        }
        if (uri.startsWith('/permission') && method == 'POST') {
            return "${actor} updated user access rights and module permissions."
        }
        if (uri.startsWith('/permission')) {
            return "${actor} opened the User Permissions Management console."
        }
        if (uri.startsWith('/user/profile')) {
            return "${actor} viewed account profile details."
        }
        if (uri.startsWith('/user/userList')) {
            return "${actor} viewed the Registered Money Lenders list."
        }

        return "${actor} accessed ${uri} [${method}]."
    }
}
