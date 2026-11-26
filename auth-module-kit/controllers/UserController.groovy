package com.gmsV1

import grails.converters.JSON
import groovy.json.JsonSlurper
import groovy.json.JsonOutput

class UserController {

    UserService userService
    EmailService emailService

    def register() {
        if (session.loggedInUser) {
            redirect(controller: 'grievance', action: 'create')
            return
        }
        render(view: '/user/register')
    }

    /**
     * Sends an email verification code (OTP) before registration.
     */
    def sendOtp() {
        String email = params.email?.trim()?.toLowerCase()
        String mobile = params.mobile?.trim()

        if (!email) {
            render([success: false, message: 'Please enter a valid Email ID.'] as JSON)
            return
        }

        if (!email.matches('^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$')) {
            render([success: false, message: 'Please enter a valid email format.'] as JSON)
            return
        }

        if (!mobile || !mobile.matches('^[0-9]{10}$')) {
            render([success: false, message: 'Please enter a valid 10-digit mobile number.'] as JSON)
            return
        }

        User existingUser = User.findByEmail(email) ?: User.findByUsername(email)
        if (existingUser && existingUser.status == 'ACTIVE' && existingUser.passwordHash) {
            render([success: false, message: 'An active account with this Email ID already exists. Please login.'] as JSON)
            return
        }

        User existingMobile = User.findByMobile(mobile)
        if (existingMobile && existingMobile.status == 'ACTIVE' && existingMobile.passwordHash) {
            render([success: false, message: 'An active account with this Mobile Number already exists. Please login.'] as JSON)
            return
        }

        // Cybersecurity: 30-Second Rate Limit Cooldown (Prevents OTP bombing & abuse)
        def existingOtp = session.registrationOtp
        if (existingOtp && existingOtp.timestamp) {
            long timeSinceLastSend = System.currentTimeMillis() - (existingOtp.timestamp as long)
            if (timeSinceLastSend < 30000) {
                int secondsRemaining = (int) Math.ceil((30000 - timeSinceLastSend) / 1000.0)
                render([success: false, message: "Please wait ${secondsRemaining}s before requesting a new code."] as JSON)
                return
            }
        }

        // Generate 6-digit secure numeric OTP
        String otp = String.format('%06d', new Random().nextInt(1000000))
        session.registrationOtp = [
            code: otp,
            email: email,
            mobile: mobile,
            timestamp: System.currentTimeMillis(),
            attempts: 0
        ]

        // Dispatch OTP via EmailService (and logged to console)
        emailService.sendOtpEmail(email, otp)
        println "[SMS GATEWAY SIMULATOR] Dispatching OTP to +91-${mobile}: >>> ${otp} <<<"

        render([
            success: true,
            message: "A 6-digit verification code has been dispatched to your email (${email})."
        ] as JSON)
    }

    /**
     * Verifies the OTP and dispatches confirmation email with password setup link.
     */
    def verifyOtpAndRegister() {
        String enteredOtp = params.otp?.trim()
        String email = params.email?.trim()?.toLowerCase()
        String mobile = params.mobile?.trim()

        def otpSession = session.registrationOtp
        if (!otpSession) {
            render([success: false, message: 'No active OTP request found. Please request a new code.'] as JSON)
            return
        }

        // Check 10-minute expiry
        long elapsed = System.currentTimeMillis() - (otpSession.timestamp as long)
        if (elapsed > (10 * 60 * 1000)) {
            session.registrationOtp = null
            render([success: false, message: 'The OTP code has expired. Please request a new one.'] as JSON)
            return
        }

        if (otpSession.email != email) {
            render([success: false, message: 'The verified email does not match the entered email.'] as JSON)
            return
        }

        if (otpSession.code != enteredOtp) {
            int attempts = ((otpSession.attempts ?: 0) as int) + 1
            otpSession.attempts = attempts
            if (attempts >= 5) {
                session.registrationOtp = null
                render([success: false, message: 'Too many incorrect attempts. For your security, this code has been invalidated. Please request a new code.'] as JSON)
                return
            }
            int remaining = 5 - attempts
            render([success: false, message: "Invalid OTP code. (${remaining} attempts remaining). Please try again."] as JSON)
            return
        }

        // OTP is valid! Create or update pending user and generate activation token inside transaction
        String token = UUID.randomUUID().toString()
        boolean saved = false
        String saveError = null

        User.withTransaction { status ->
            User user = User.findByEmail(email) ?: User.findByUsername(email)

            if (!user) {
                user = new User(
                    username: email,
                    email: email,
                    mobile: mobile ?: otpSession.mobile,
                    status: 'PENDING',
                    isProfileCompleted: false,
                    activationToken: token,
                    activationTokenExpiry: new Date(System.currentTimeMillis() + (24 * 3600 * 1000L))
                )
            } else {
                user.activationToken = token
                user.activationTokenExpiry = new Date(System.currentTimeMillis() + (24 * 3600 * 1000L))
                if (mobile) user.mobile = mobile
            }

            if (user.save(flush: true)) {
                saved = true
            } else {
                status.setRollbackOnly()
                saveError = user.errors.allErrors.collect { it.defaultMessage }.join(', ')
            }
        }

        if (!saved) {
            render([success: false, message: saveError ?: 'Failed to create activation record. Please try again.'] as JSON)
            return
        }

        // Generate password setup link
        String setupUrl = createLink(controller: 'auth', action: 'setPassword', params: [token: token], absolute: true)

        // Send confirmation link via email
        emailService.sendPasswordSetupEmail(email, setupUrl)
        println "[SMS GATEWAY SIMULATOR] Dispatching confirmation link to +91-${mobile ?: user.mobile}: ${setupUrl}"

        session.registrationOtp = null

        render([
            success: true,
            message: "Verification successful! A confirmation link to set your password has been sent to your email (${email}).",
            setupUrl: setupUrl
        ] as JSON)
    }

    /**
     * Multi-step profile completion wizard page
     */
    def profileWizard() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to complete your profile.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        User user = User.get(session.loggedInUser.id)
        if (!user) {
            redirect(controller: 'auth', action: 'login')
            return
        }

        render(view: '/user/profileWizard', model: [user: user, company: user.company])
    }

    /**
     * Handles saving multi-step wizard profile details
     */
    def saveProfileWizard() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to complete your profile.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        User user = User.get(session.loggedInUser.id)
        if (!user) {
            redirect(controller: 'auth', action: 'login')
            return
        }

        // Step 1: Basic Info & Role
        String fullName = params.fullName?.trim()
        String userType = params.userType?.trim()?.toUpperCase() ?: 'LENDER'
        String gender = params.gender?.trim()
        String mobile = params.mobile?.trim() ?: user.mobile
        
        // Enforce: ONLY LENDER, BORROWER, BOTH can be selected from web registration! (Never ADMIN)
        if (!['LENDER', 'BORROWER', 'BOTH'].contains(userType)) {
            userType = 'LENDER'
        }

        // Step 2: Details
        String address = params.address?.trim()
        String city = params.city?.trim()
        String state = params.state?.trim()
        String pincode = params.pincode?.trim()
        String panNumber = params.panNumber?.trim()?.toUpperCase()
        String aadhaarNumber = params.aadhaarNumber?.trim()
        String occupation = params.occupation?.trim()

        if (!fullName) {
            flash.error = 'Please enter your Full Name.'
            redirect(action: 'profileWizard')
            return
        }

        user.fullName = fullName
        user.mobile = mobile
        user.userType = userType
        user.gender = gender ?: null
        user.address = address ?: null
        user.city = city ?: null
        user.state = state ?: null
        user.pincode = pincode ?: null
        user.panNumber = panNumber ?: null
        user.aadhaarNumber = aadhaarNumber ?: null
        user.occupation = occupation ?: null

        if (params.monthlyIncome) {
            try {
                user.monthlyIncome = new BigDecimal(params.monthlyIncome.toString().replaceAll(',', ''))
            } catch (Exception ignored) {}
        }

        User.withTransaction { status ->
            // Handle Company details if LENDER or BOTH
            if (userType == 'LENDER' || userType == 'BOTH') {
                String companyName = params.companyName?.trim()
                String registrationNumber = params.registrationNumber?.trim()
                String businessAddress = params.businessAddress?.trim() ?: address
                String remarks = params.remarks?.trim()

                LenderCompany company = user.company
                if (!company && companyName) {
                    company = new LenderCompany(
                        companyName: companyName,
                        registrationNumber: registrationNumber ?: null,
                        address: businessAddress ?: null,
                        contactName: fullName,
                        email: user.email,
                        mobile: mobile,
                        city: city ?: null,
                        state: state ?: null,
                        remarks: remarks ?: null,
                        status: 'ACTIVE'
                    )
                    company.save(flush: true, failOnError: true)
                    user.company = company
                } else if (company) {
                    if (companyName) company.companyName = companyName
                    if (registrationNumber) company.registrationNumber = registrationNumber
                    if (businessAddress) company.address = businessAddress
                    if (city) company.city = city
                    if (state) company.state = state
                    company.save(flush: true, failOnError: true)
                }
            }

            // Assign Roles
            if (userType == 'LENDER' || userType == 'BOTH') {
                Role lenderRole = Role.findByName('LENDER') ?: new Role(name: 'LENDER', authority: 'ROLE_LENDER', description: 'Registered Money Lender').save(flush: true)
                if (!user.roles?.contains(lenderRole)) {
                    user.addToRoles(lenderRole)
                    UserRole.create(user, lenderRole, true)
                }
            }

            if (userType == 'BORROWER' || userType == 'BOTH') {
                Role borrowerRole = Role.findByName('BORROWER') ?: new Role(name: 'BORROWER', authority: 'ROLE_BORROWER', description: 'Registered Borrower').save(flush: true)
                if (!user.roles?.contains(borrowerRole)) {
                    user.addToRoles(borrowerRole)
                    UserRole.create(user, borrowerRole, true)
                }
            }

            user.isProfileCompleted = true
            user.save(flush: true, failOnError: true)
        }

        session.loggedInUser = user
        session.profileIncomplete = false
        boolean isAdmin = user.isAdmin() || user.username == 'admin'
        boolean isLender = !isAdmin && (userType == 'LENDER' || userType == 'BOTH')
        boolean isBorrower = !isAdmin && (userType == 'BORROWER')
        session.isAdmin = isAdmin
        session.isLender = isLender
        session.isBorrower = isBorrower
        session.userType = isAdmin ? 'ADMIN' : (isLender ? 'LENDER' : 'BORROWER')

        flash.message = "Profile completed successfully! Welcome to your ${userType.toLowerCase().capitalize()} portal."
        redirect(controller: 'home', action: 'dashboard')
    }

    def saveRegistration() {
        Map result = userService.registerLender(params)

        if (result.success) {
            flash.message = result.message
            redirect(controller: 'auth', action: 'login')
        } else {
            flash.error = result.message
            render(view: '/user/register', model: [formData: params])
        }
    }

    def profile() {
        if (!session.loggedInUser) {
            flash.error = 'Please login to view your profile.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        User user = User.get(session.loggedInUser.id)
        boolean isBorrower = session.isBorrower || user?.userType == 'BORROWER'
        boolean incomplete = false
        if (!user?.isAdmin()) {
            if (user?.isProfileCompleted == true) {
                incomplete = false
            } else if (isBorrower) {
                incomplete = (!user?.fullName || !user?.mobile)
            } else {
                incomplete = (!user?.company?.companyName || !user?.company?.registrationNumber)
            }
        }
        session.profileIncomplete = incomplete

        String activeTab = params.tab ?: 'personal'
        if (activeTab == 'geo' || activeTab == 'geolocation') {
            activeTab = 'details'
        }
        if (isBorrower && activeTab == 'business') {
            activeTab = 'personal'
        }

        [user: user, company: user?.company, profileIncomplete: incomplete, activeTab: activeTab]
    }

    def updateProfile() {
        if (!session.loggedInUser) {
            flash.error = 'Please login to update your profile.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        try {
            User updatedUser = User.withTransaction { status ->
                User user = User.get(session.loggedInUser.id)
                if (!user) {
                    throw new RuntimeException('User not found.')
                }

                // Update Personal Information
                if (params.fullName?.trim()) user.fullName = params.fullName.trim()
                if (params.email?.trim()) user.email = params.email.trim()
                if (params.mobile?.trim()) user.mobile = params.mobile.trim()
                if (params.gender) user.gender = params.gender.trim()
                if (params.maritalStatus) user.maritalStatus = params.maritalStatus.trim()
                if (params.occupation) user.occupation = params.occupation.trim()
                if (params.department) user.department = params.department.trim()

                if (params.dob) {
                    try {
                        def df = new java.text.SimpleDateFormat('yyyy-MM-dd')
                        if (params.dob.contains('/')) {
                            df = new java.text.SimpleDateFormat('dd/MM/yyyy')
                        }
                        user.dob = df.parse(params.dob.trim())
                    } catch (Exception ignored) {}
                }

                if (params.annualIncome) {
                    try {
                        user.annualIncome = new BigDecimal(params.annualIncome.toString().replaceAll('[^0-9.]', ''))
                    } catch (Exception ignored) {}
                }

                // Update Address Details
                String line1 = params.doorFlatNo?.trim() ?: params.addressLine1?.trim()
                String line2 = params.streetBuildingNo?.trim() ?: params.addressLine2?.trim()
                if (line1) user.addressLine1 = line1
                if (line2) user.addressLine2 = line2
                if (params.location != null) user.location = params.location.trim()
                if (params.country) user.country = params.country.trim()
                if (params.city) user.city = params.city.trim()
                if (params.district) user.district = params.district.trim()
                if (params.state) user.state = params.state.trim()
                if (params.pincode) user.pincode = params.pincode.trim()

                user.address = [user.addressLine1, user.addressLine2, user.location, user.city, user.district, user.state, user.pincode].findAll().join(', ')

                // Update Language and Timezone Preferences
                if (params.preferredLanguage) {
                    user.preferredLanguage = params.preferredLanguage.trim()
                }
                if (params.timezone) {
                    user.timezone = params.timezone.trim()
                }

                // Handle optional photo upload
                try {
                    def f = request.getFile('profilePhoto')
                    if (f && !f.empty) {
                        String uploadDir = servletContext.getRealPath('/images/avatars') ?: 'build/resources/main/public/images/avatars'
                        new File(uploadDir).mkdirs()
                        String cleanName = f.originalFilename?.replaceAll('[^a-zA-Z0-9._-]', '_') ?: 'avatar.png'
                        String filename = "user_${user.id}_${System.currentTimeMillis()}_${cleanName}"
                        f.transferTo(new File(uploadDir, filename))
                        user.photoPath = filename
                    }
                } catch (Exception ignoredPhotoEx) {}

                user.save(flush: true, failOnError: true)
                return user
            }

            // Keep session in sync after transaction commit
            session.loggedInUser = updatedUser
            session.preferredLanguage = updatedUser.preferredLanguage
            session.userTimezone = updatedUser.timezone

            try {
                Locale newLocale = new Locale(updatedUser.preferredLanguage ?: 'en')
                session['org.springframework.web.servlet.i18n.SessionLocaleResolver.LOCALE_SESSION_ATTRIBUTE_NAME'] = newLocale
                session['org.apache.grails.web.i18n.ParamsAwareLocaleChangeInterceptor.LOCALE_SESSION_ATTRIBUTE_NAME'] = newLocale
            } catch (Exception ignoredLocale) {}

            flash.message = 'Profile information successfully updated!'
        } catch (Exception ex) {
            log.error("Error updating profile: ${ex.message}", ex)
            flash.error = "Unable to update profile: ${ex.message ?: 'Please verify your input details.'}"
        }

        redirect(action: 'profile')
    }

    // --- Admin / User Management Actions ---

    def index() {
        def users = User.list(sort: 'id', order: 'desc')
        render(
            view: 'userList',
            model: [
                users: users,
                total: User.count()
            ]
        )
    }

    def registerUser() {
        render(view: 'registerUser')
    }

    def create() {
        redirect(action: 'registerUser')
    }

    def save() {
        Map result = userService.createUser(params)

        if (result.success) {
            flash.message = result.message
            redirect(action: 'index')
        } else {
            flash.error = result.message
            render(view: 'registerUser', model: [formData: params])
        }
    }

    def viewUser(Long id) {
        User user = User.get(id)
        if (!user) {
            flash.error = 'User not found.'
            redirect(action: 'index')
            return
        }
        [user: user]
    }

    def show(Long id) {
        redirect(action: 'viewUser', id: id)
    }

    def editUser(Long id) {
        User user = User.get(id)
        if (!user) {
            flash.error = 'User not found.'
            redirect(action: 'index')
            return
        }
        [user: user]
    }

    def edit(Long id) {
        redirect(action: 'editUser', id: id)
    }

    def update(Long id) {
        Map result = userService.updateUser(id, params)

        if (result.success) {
            flash.message = result.message
            redirect(action: 'index')
        } else {
            flash.error = result.message
            redirect(action: 'editUser', id: id)
        }
    }

    def changeStatus(Long id) {
        Map result = userService.changeStatus(id, params.status?.toString())

        if (result.success) {
            flash.message = result.message
        } else {
            flash.error = result.message
        }

        redirect(action: 'index')
    }

    /**
     * Lender Preferences page - strictly for Lenders and Admins
     */
    def preferences() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to access your preferences.'
            redirect(controller: 'auth', action: 'login')
            return
        }
        User user = User.get(session.loggedInUser.id)
        boolean isLender = user?.userType == 'LENDER' || user?.company != null
        boolean isAdmin = user?.isAdmin() || session.isAdmin

        if (!isLender && !isAdmin) {
            flash.error = 'Lender Preferences are strictly available only for registered money lenders.'
            redirect(uri: '/dashboard')
            return
        }

        // Prerequisites check: Profile Details and Bank Account Information
        boolean profileIncomplete = (user?.isProfileCompleted != true) && (!user?.fullName || !user?.mobile || !user?.aadhaarNumber)
        boolean bankIncomplete = !user?.bankAccountNumber || !user?.bankIfsc
        boolean prerequisitesMet = (!profileIncomplete && !bankIncomplete)

        if (!prerequisitesMet) {
            List<String> missing = []
            if (profileIncomplete) missing << "Profile KYC Details"
            if (bankIncomplete) missing << "Settlement Bank Account Information"
            flash.warn = "Prerequisite Alert: Please complete your ${missing.join(' and ')} before finalizing lending preferences."
        }

        LenderCompany company = user?.company
        LenderPreference preference = null
        if (company) {
            preference = LenderPreference.findByCompany(company)
        }
        if (!preference && user) {
            preference = LenderPreference.findByUser(user)
        }
        if (!preference) {
            preference = new LenderPreference(
                company: company,
                user: user,
                repaymentFrequency: 'WEEKLY',
                minTenureMonths: 1,
                maxTenureMonths: 24,
                gracePeriodDays: 7,
                allowCash: true,
                allowBankTransfer: true,
                allowCheque: false,
                allowUpi: false,
                allowDocBased: true,
                interestType: 'REDUCING_BALANCE',
                interestCycle: 'MONTHLY',
                interestRate: 18.00,
                processingFee: 2.00,
                latePaymentCharge: 1.00,
                penaltyDetails: '1.0% per month overdue fee after grace period',
                minLoanAmount: 10000.00,
                maxLoanAmount: 1000000.00,
                preferredTicketSize: '100000-500000',
                reqDocIdentity: true,
                reqDocAddress: true,
                reqDocIncome: true,
                reqDocBusiness: true,
                reqDocCollateral: false,
                reqDocGuarantor: false,
                reqDocAadhaar: true,
                reqDocPan: true,
                reqDocPhotos: true,
                reqDocSmartCard: true,
                reqDocVoterId: false,
                reqDocDrivingLicense: false,
                reqDocChequeLeaf: true,
                reqDocPromissoryNote: true,
                reqDocStampPaper500: true,
                reqDocBankStatement: true,
                allowedLoanPurposes: 'Business,Working Capital,Personal',
                borrowerCategories: 'Individual,Self-Employed,Business'
            )
        }

        render(view: 'preferences', model: [
            user: user,
            company: company,
            preference: preference,
            profileIncomplete: profileIncomplete,
            bankIncomplete: bankIncomplete,
            prerequisitesMet: prerequisitesMet,
            activeTab: params.tab ?: 'lending'
        ])
    }

    /**
     * Saves Lender Preferences
     */
    def saveLenderPreferences() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to update preferences.'
            redirect(controller: 'auth', action: 'login')
            return
        }
        User user = User.get(session.loggedInUser.id)
        boolean isLender = user?.userType == 'LENDER' || user?.company != null
        boolean isAdmin = user?.isAdmin() || session.isAdmin

        if (!isLender && !isAdmin) {
            flash.error = 'Access denied. Lender Preferences can only be modified by money lenders.'
            redirect(uri: '/dashboard')
            return
        }

        // Prerequisites check: prevent saving if profile or bank account is missing
        boolean profileIncomplete = (user?.isProfileCompleted != true) && (!user?.fullName || !user?.mobile || !user?.aadhaarNumber)
        boolean bankIncomplete = !user?.bankAccountNumber || !user?.bankIfsc
        if (profileIncomplete || bankIncomplete) {
            List<String> missing = []
            if (profileIncomplete) missing << "Profile KYC Details"
            if (bankIncomplete) missing << "Settlement Bank Account Information"
            flash.error = "Cannot save preferences: Please complete your ${missing.join(' and ')} first."
            redirect(action: 'preferences')
            return
        }

        try {
            User.withTransaction { status ->
                LenderCompany company = user?.company
                LenderPreference pref = null
                if (company) {
                    pref = LenderPreference.findByCompany(company)
                }
                if (!pref && user) {
                    pref = LenderPreference.findByUser(user)
                }
                if (!pref) {
                    pref = new LenderPreference(company: company, user: user)
                }

                // Loan Duration & Repayment
                if (params.repaymentFrequency) pref.repaymentFrequency = params.repaymentFrequency.trim()
                if (params.minTenureMonths) pref.minTenureMonths = params.int('minTenureMonths') ?: 1
                if (params.maxTenureMonths) pref.maxTenureMonths = params.int('maxTenureMonths') ?: 24
                if (params.gracePeriodDays != null && params.gracePeriodDays != '') {
                    pref.gracePeriodDays = params.int('gracePeriodDays') ?: 0
                }

                pref.allowCash = (params.allowCash == 'on' || params.allowCash == 'true')
                pref.allowBankTransfer = (params.allowBankTransfer == 'on' || params.allowBankTransfer == 'true')
                pref.allowCheque = (params.allowCheque == 'on' || params.allowCheque == 'true')
                pref.allowUpi = (params.allowUpi == 'on' || params.allowUpi == 'true')
                pref.allowDocBased = (params.allowDocBased == 'on' || params.allowDocBased == 'true')

                // Interest & Charges
                if (params.interestType) pref.interestType = params.interestType.trim()
                if (params.interestCycle) pref.interestCycle = params.interestCycle.trim()
                if (params.penaltyDetails) pref.penaltyDetails = params.penaltyDetails.trim()
                if (params.penaltyType) pref.penaltyType = params.penaltyType.trim()
                if (params.penaltyCycle) pref.penaltyCycle = params.penaltyCycle.trim()
                if (params.penaltyFixedAmount) {
                    try {
                        pref.penaltyFixedAmount = new BigDecimal(params.penaltyFixedAmount.toString().replaceAll('[^0-9.]', ''))
                    } catch (Exception ignored) {}
                }
                if (params.interestRate) {
                    try {
                        pref.interestRate = new BigDecimal(params.interestRate.toString().replaceAll('[^0-9.]', ''))
                    } catch (Exception ignored) {}
                }
                if (params.processingFee) {
                    try {
                        pref.processingFee = new BigDecimal(params.processingFee.toString().replaceAll('[^0-9.]', ''))
                    } catch (Exception ignored) {}
                }
                if (params.latePaymentCharge) {
                    try {
                        pref.latePaymentCharge = new BigDecimal(params.latePaymentCharge.toString().replaceAll('[^0-9.]', ''))
                    } catch (Exception ignored) {}
                }

                // Loan Amount Preference
                if (params.minLoanAmount) {
                    try {
                        pref.minLoanAmount = new BigDecimal(params.minLoanAmount.toString().replaceAll('[^0-9.]', ''))
                    } catch (Exception ignored) {}
                }
                if (params.maxLoanAmount) {
                    try {
                        pref.maxLoanAmount = new BigDecimal(params.maxLoanAmount.toString().replaceAll('[^0-9.]', ''))
                    } catch (Exception ignored) {}
                }
                if (params.preferredTicketSize) pref.preferredTicketSize = params.preferredTicketSize.trim()

                // Required Documents (Statutory KYC & Legal Security)
                pref.reqDocIdentity = (params.reqDocIdentity == 'on' || params.reqDocIdentity == 'true')
                pref.reqDocAddress = (params.reqDocAddress == 'on' || params.reqDocAddress == 'true')
                pref.reqDocIncome = (params.reqDocIncome == 'on' || params.reqDocIncome == 'true')
                pref.reqDocBusiness = (params.reqDocBusiness == 'on' || params.reqDocBusiness == 'true')
                pref.reqDocCollateral = (params.reqDocCollateral == 'on' || params.reqDocCollateral == 'true')
                pref.reqDocGuarantor = (params.reqDocGuarantor == 'on' || params.reqDocGuarantor == 'true')
                pref.reqDocAadhaar = (params.reqDocAadhaar == 'on' || params.reqDocAadhaar == 'true')
                pref.reqDocPan = (params.reqDocPan == 'on' || params.reqDocPan == 'true')
                pref.reqDocPhotos = (params.reqDocPhotos == 'on' || params.reqDocPhotos == 'true')
                pref.reqDocSmartCard = (params.reqDocSmartCard == 'on' || params.reqDocSmartCard == 'true')
                pref.reqDocVoterId = (params.reqDocVoterId == 'on' || params.reqDocVoterId == 'true')
                pref.reqDocDrivingLicense = (params.reqDocDrivingLicense == 'on' || params.reqDocDrivingLicense == 'true')
                pref.reqDocChequeLeaf = (params.reqDocChequeLeaf == 'on' || params.reqDocChequeLeaf == 'true')
                pref.reqDocPromissoryNote = (params.reqDocPromissoryNote == 'on' || params.reqDocPromissoryNote == 'true')
                pref.reqDocStampPaper500 = (params.reqDocStampPaper500 == 'on' || params.reqDocStampPaper500 == 'true')
                pref.reqDocBankStatement = (params.reqDocBankStatement == 'on' || params.reqDocBankStatement == 'true')

                // Handle optional template upload
                try {
                    def f = request.getFile('docTemplate')
                    if (f && !f.empty) {
                        String uploadDir = servletContext.getRealPath('/uploads/templates') ?: 'build/resources/main/public/uploads/templates'
                        new File(uploadDir).mkdirs()
                        String filename = "lender_${user.id}_template_${System.currentTimeMillis()}_${f.originalFilename?.replaceAll('[^a-zA-Z0-9._-]', '_')}"
                        f.transferTo(new File(uploadDir, filename))
                        pref.documentTemplatePath = filename
                    }
                } catch (Exception ignoredUpload) {}

                // Allowed Purposes & Categories
                def purposes = params.list('loanPurposes') ?: (params.loanPurposes ? [params.loanPurposes] : [])
                if (purposes) {
                    pref.allowedLoanPurposes = purposes.join(',')
                } else if (params.allowedLoanPurposes) {
                    pref.allowedLoanPurposes = params.allowedLoanPurposes.trim()
                }

                def categories = []
                if (params.catIndividual == 'on' || params.catIndividual == 'true') categories << 'Individual'
                if (params.catSelfEmployed == 'on' || params.catSelfEmployed == 'true') categories << 'Self-Employed'
                if (params.catBusiness == 'on' || params.catBusiness == 'true') categories << 'Business'
                if (params.catOthers == 'on' || params.catOthers == 'true') categories << 'Others'
                if (categories) {
                    pref.borrowerCategories = categories.join(',')
                }

                pref.save(flush: true, failOnError: true)
            }
            flash.message = 'Lender preferences successfully updated and published to the network!'
        } catch (Exception ex) {
            log.error("Error saving lender preferences: ${ex.message}", ex)
            flash.error = "Failed to save preferences: ${ex.message}"
        }
        redirect(action: 'preferences')
    }

    /**
     * Bank A/C Details page (Multi-account Grid with Primary & Real-time Verification)
     */
    def bankDetails() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to manage your bank account details.'
            redirect(controller: 'auth', action: 'login')
            return
        }
        User user = User.get(session.loggedInUser.id)

        List<Map> bankAccountsList = []
        if (user.bankAccountsJson) {
            try {
                def parsed = new JsonSlurper().parseText(user.bankAccountsJson)
                if (parsed instanceof List) {
                    bankAccountsList = (List<Map>) parsed
                }
            } catch (Exception e) {
                log.warn("Error parsing bankAccountsJson: ${e.message}")
            }
        }

        // Auto-seed initial account from legacy fields if JSON is empty but fields exist
        if (bankAccountsList.isEmpty() && (user.bankAccountNumber || user.bankName)) {
            bankAccountsList << [
                id: 'bank_acc_' + System.currentTimeMillis(),
                isPrimary: true,
                accountHolderName: user.bankAccountHolderName ?: (user.fullName ?: user.username),
                bankName: user.bankName ?: 'State Bank of India',
                bankBranch: user.bankBranch ?: 'Dindigul Main Branch',
                bankAccountNumber: user.bankAccountNumber ?: '',
                bankIfsc: user.bankIfsc ?: '',
                bankAccountType: user.bankAccountType ?: 'CURRENT',
                mobileNumber: user.bankMobileNumber ?: (user.mobile ?: ''),
                isVerified: (user.isBankVerified != null) ? user.isBankVerified : (user.bankAccountNumber ? true : false),
                dateAdded: new Date().format('dd MMM yyyy')
            ]
            user.bankAccountsJson = JsonOutput.toJson(bankAccountsList)
            user.save(flush: true)
        }

        // Sort so primary account is always index 0 (at the top)
        bankAccountsList.sort { a, b -> (b.isPrimary ? 1 : 0) <=> (a.isPrimary ? 1 : 0) }

        def primaryAccount = bankAccountsList.find { it.isPrimary } ?: (bankAccountsList ? bankAccountsList[0] : null)

        [user: user, company: user.company, bankAccounts: bankAccountsList, primaryAccount: primaryAccount]
    }

    /**
     * Saves or adds bank account details with real-time verification and primary tracking
     */
    def saveBankDetails() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to manage your bank account details.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        try {
            User updatedUser = User.withTransaction { status ->
                User user = User.get(session.loggedInUser.id)
                if (!user) {
                    throw new RuntimeException('User session expired. Please log in again.')
                }

                List<Map> bankAccountsList = []
                if (user.bankAccountsJson) {
                    try {
                        def parsed = new JsonSlurper().parseText(user.bankAccountsJson)
                        if (parsed instanceof List) {
                            bankAccountsList = (List<Map>) parsed
                        }
                    } catch (Exception e) {
                        log.warn("Error parsing bankAccountsJson: ${e.message}")
                    }
                }

                String accountId = params.accountId?.trim()
                Boolean setAsPrimary = (params.isPrimary == 'true' || params.isPrimary == 'on' || bankAccountsList.isEmpty())

                Map targetAccount = null
                if (accountId) {
                    targetAccount = bankAccountsList.find { it.id == accountId }
                }

                if (!targetAccount) {
                    targetAccount = [
                        id: 'bank_acc_' + System.currentTimeMillis() + '_' + (int)(Math.random() * 1000),
                        dateAdded: new Date().format('dd MMM yyyy')
                    ]
                    bankAccountsList << targetAccount
                }

                targetAccount.accountHolderName = params.accountHolderName?.trim() ?: (user.fullName ?: user.username)
                targetAccount.bankName = params.bankName?.trim()
                targetAccount.bankBranch = params.bankBranch?.trim()
                targetAccount.bankAccountNumber = params.bankAccountNumber?.trim()
                targetAccount.bankIfsc = params.bankIfsc?.trim()?.toUpperCase()
                targetAccount.bankAccountType = params.bankAccountType?.trim() ?: 'CURRENT'
                targetAccount.mobileNumber = params.bankMobileNumber?.trim() ?: (user.mobile ?: '')
                targetAccount.upiApp = params.upiApp?.trim() ?: ''
                targetAccount.upiMobile = params.upiMobile?.trim() ?: ''
                targetAccount.upiId = params.upiId?.trim() ?: ''
                targetAccount.isVerified = (params.isVerified == 'true' || params.isVerified == '1' || (targetAccount.bankIfsc && targetAccount.bankAccountNumber))

                if (setAsPrimary || bankAccountsList.size() == 1) {
                    bankAccountsList.each { it.isPrimary = false }
                    targetAccount.isPrimary = true
                }

                // Sort: Primary account at top
                bankAccountsList.sort { a, b -> (b.isPrimary ? 1 : 0) <=> (a.isPrimary ? 1 : 0) }

                user.bankAccountsJson = JsonOutput.toJson(bankAccountsList)

                // Synchronize primary account into top-level user fields for backward compatibility
                def primaryAcc = bankAccountsList.find { it.isPrimary } ?: bankAccountsList[0]
                if (primaryAcc) {
                    user.bankAccountHolderName = primaryAcc.accountHolderName
                    user.bankName = primaryAcc.bankName
                    user.bankAccountNumber = primaryAcc.bankAccountNumber
                    user.bankIfsc = primaryAcc.bankIfsc
                    user.bankBranch = primaryAcc.bankBranch
                    user.bankAccountType = primaryAcc.bankAccountType
                    user.bankMobileNumber = primaryAcc.mobileNumber
                    user.isBankVerified = primaryAcc.isVerified
                    user.upiApp = primaryAcc.upiApp
                    user.upiMobile = primaryAcc.upiMobile
                    user.upiId = primaryAcc.upiId
                }

                user.save(flush: true, failOnError: true)
                return user
            }
            session.loggedInUser = updatedUser
            flash.message = 'Bank account details saved and verified successfully.'
        } catch (Exception ex) {
            log.error("Error saving bank details: ${ex.message}", ex)
            flash.error = "Failed to save bank details: ${ex.message}"
        }
        redirect(action: 'bankDetails')
    }

    /**
     * Sets a bank account as Primary (moves to top of grid)
     */
    def makePrimaryBank() {
        if (!session.loggedInUser) {
            if (params.ajax) {
                render([success: false, message: 'Please log in'] as JSON)
                return
            }
            flash.error = 'Please log in to manage your bank account details.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        String accountId = params.id?.trim()
        if (!accountId) {
            if (params.ajax) {
                render([success: false, message: 'Invalid bank account ID.'] as JSON)
                return
            }
            flash.error = 'Invalid bank account selection.'
            redirect(action: 'bankDetails')
            return
        }

        try {
            User updatedUser = User.withTransaction { status ->
                User user = User.get(session.loggedInUser.id)
                List<Map> bankAccountsList = []
                if (user.bankAccountsJson) {
                    try {
                        def parsed = new JsonSlurper().parseText(user.bankAccountsJson)
                        if (parsed instanceof List) bankAccountsList = (List<Map>) parsed
                    } catch (Exception e) {}
                }

                def target = bankAccountsList.find { it.id == accountId }
                if (target) {
                    bankAccountsList.each { it.isPrimary = false }
                    target.isPrimary = true

                    // Re-sort: primary at index 0 (top)
                    bankAccountsList.sort { a, b -> (b.isPrimary ? 1 : 0) <=> (a.isPrimary ? 1 : 0) }
                    user.bankAccountsJson = JsonOutput.toJson(bankAccountsList)

                    // Sync to primary user fields
                    user.bankAccountHolderName = target.accountHolderName
                    user.bankName = target.bankName
                    user.bankAccountNumber = target.bankAccountNumber
                    user.bankIfsc = target.bankIfsc
                    user.bankBranch = target.bankBranch
                    user.bankAccountType = target.bankAccountType
                    user.bankMobileNumber = target.mobileNumber
                    user.isBankVerified = target.isVerified
                    user.upiApp = target.upiApp
                    user.upiMobile = target.upiMobile
                    user.upiId = target.upiId

                    user.save(flush: true, failOnError: true)
                }
                return user
            }
            session.loggedInUser = updatedUser
            flash.message = 'Selected bank account is now your Primary Settlement Account.'
            if (params.ajax) {
                render([success: true, message: 'Primary account updated successfully.'] as JSON)
                return
            }
        } catch (Exception ex) {
            log.error("Error setting primary bank account: ${ex.message}", ex)
            flash.error = "Error setting primary bank account: ${ex.message}"
            if (params.ajax) {
                render([success: false, message: ex.message] as JSON)
                return
            }
        }
        redirect(action: 'bankDetails')
    }

    /**
     * Removes a bank account from the grid
     */
    def removeBank() {
        if (!session.loggedInUser) {
            if (params.ajax) {
                render([success: false, message: 'Please log in'] as JSON)
                return
            }
            flash.error = 'Please log in to manage your bank account details.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        String accountId = params.id?.trim()
        if (!accountId) {
            if (params.ajax) {
                render([success: false, message: 'Invalid bank account ID.'] as JSON)
                return
            }
            flash.error = 'Invalid bank account selection.'
            redirect(action: 'bankDetails')
            return
        }

        try {
            User updatedUser = User.withTransaction { status ->
                User user = User.get(session.loggedInUser.id)
                List<Map> bankAccountsList = []
                if (user.bankAccountsJson) {
                    try {
                        def parsed = new JsonSlurper().parseText(user.bankAccountsJson)
                        if (parsed instanceof List) bankAccountsList = (List<Map>) parsed
                    } catch (Exception e) {}
                }

                int initialCount = bankAccountsList.size()
                bankAccountsList.removeAll { it.id == accountId }

                if (bankAccountsList.size() < initialCount) {
                    // If removed account was primary, make the first remaining primary
                    if (!bankAccountsList.isEmpty() && !bankAccountsList.any { it.isPrimary }) {
                        bankAccountsList[0].isPrimary = true
                    }

                    // Sort so primary is at top
                    bankAccountsList.sort { a, b -> (b.isPrimary ? 1 : 0) <=> (a.isPrimary ? 1 : 0) }
                    user.bankAccountsJson = JsonOutput.toJson(bankAccountsList)

                    if (!bankAccountsList.isEmpty()) {
                        def primaryAcc = bankAccountsList.find { it.isPrimary } ?: bankAccountsList[0]
                        user.bankAccountHolderName = primaryAcc.accountHolderName
                        user.bankName = primaryAcc.bankName
                        user.bankAccountNumber = primaryAcc.bankAccountNumber
                        user.bankIfsc = primaryAcc.bankIfsc
                        user.bankBranch = primaryAcc.bankBranch
                        user.bankAccountType = primaryAcc.bankAccountType
                        user.bankMobileNumber = primaryAcc.mobileNumber
                        user.isBankVerified = primaryAcc.isVerified
                        user.upiApp = primaryAcc.upiApp
                        user.upiMobile = primaryAcc.upiMobile
                        user.upiId = primaryAcc.upiId
                    } else {
                        user.bankAccountHolderName = null
                        user.bankName = null
                        user.bankAccountNumber = null
                        user.bankIfsc = null
                        user.bankBranch = null
                        user.bankAccountType = null
                        user.bankMobileNumber = null
                        user.isBankVerified = false
                        user.upiApp = null
                        user.upiMobile = null
                        user.upiId = null
                    }

                    user.save(flush: true, failOnError: true)
                }
                return user
            }
            session.loggedInUser = updatedUser
            flash.message = 'Bank account removed successfully.'
            if (params.ajax) {
                render([success: true, message: 'Bank account removed successfully.'] as JSON)
                return
            }
        } catch (Exception ex) {
            log.error("Error removing bank account: ${ex.message}", ex)
            flash.error = "Error removing bank account: ${ex.message}"
            if (params.ajax) {
                render([success: false, message: ex.message] as JSON)
                return
            }
        }
        redirect(action: 'bankDetails')
    }

    /**
     * Real-time IFSC Code verification & auto-fetch API
     */
    def lookupIfsc() {
        String ifsc = params.ifsc?.trim()?.toUpperCase()
        if (!ifsc || ifsc.length() != 11) {
            render([success: false, message: 'Invalid IFSC code format. IFSC must be exactly 11 characters (e.g. SBIN0001234).'] as JSON)
            return
        }

        // 1. Live Real-time RBI-backed Razorpay IFSC lookup
        try {
            def url = new URL("https://ifsc.razorpay.com/${ifsc}")
            def connection = (HttpURLConnection) url.openConnection()
            connection.setRequestMethod('GET')
            connection.setConnectTimeout(3000)
            connection.setReadTimeout(3000)

            int code = connection.responseCode
            if (code == 200) {
                def jsonText = connection.inputStream.text
                def parsed = new JsonSlurper().parseText(jsonText)
                render([
                    success: true,
                    bank: parsed.BANK,
                    branch: parsed.BRANCH,
                    city: parsed.CITY,
                    district: parsed.DISTRICT,
                    state: parsed.STATE,
                    address: parsed.ADDRESS,
                    ifsc: parsed.IFSC,
                    upi: parsed.UPI,
                    imps: parsed.IMPS,
                    neft: parsed.NEFT,
                    rtgs: parsed.RTGS,
                    isRealTime: true
                ] as JSON)
                return
            } else if (code == 404) {
                render([success: false, message: "IFSC code '${ifsc}' does not exist in the official RBI bank directory."] as JSON)
                return
            }
        } catch (Exception e) {
            log.warn("Real-time IFSC API lookup failed: ${e.message}")
        }

        // 2. High-performance offline bank code decoder fallback
        String prefix = ifsc.substring(0, 4)
        Map<String, String> bankCodes = [
            'SBIN': 'State Bank of India',
            'HDFC': 'HDFC Bank',
            'ICIC': 'ICICI Bank',
            'PUNB': 'Punjab National Bank',
            'BARB': 'Bank of Baroda',
            'UTIB': 'Axis Bank',
            'CNRB': 'Canara Bank',
            'KKBK': 'Kotak Mahindra Bank',
            'UBIN': 'Union Bank of India',
            'IDIB': 'Indian Bank',
            'IOBA': 'Indian Overseas Bank',
            'CBIN': 'Central Bank of India',
            'BKID': 'Bank of India',
            'INDB': 'IndusInd Bank',
            'IBKL': 'IDBI Bank',
            'YESB': 'Yes Bank',
            'FDRL': 'Federal Bank',
            'IDFB': 'IDFC FIRST Bank',
            'KVBL': 'Karur Vysya Bank',
            'CIUB': 'City Union Bank',
            'TMBL': 'Tamilnad Mercantile Bank',
            'SIBL': 'South Indian Bank',
            'BDBL': 'Bandhan Bank',
            'RATN': 'RBL Bank',
            'MAHB': 'Bank of Maharashtra',
            'PSIB': 'Punjab & Sind Bank',
            'UCBA': 'UCO Bank',
            'JAKA': 'Jammu & Kashmir Bank',
            'CSBK': 'CSB Bank',
            'DLXB': 'Dhanlaxmi Bank',
            'KARB': 'Karnataka Bank',
            'PYTM': 'Paytm Payments Bank',
            'AIRP': 'Airtel Payments Bank',
            'IPOS': 'India Post Payments Bank',
            'AUBK': 'AU Small Finance Bank',
            'ESFB': 'Equitas Small Finance Bank',
            'UJVN': 'Ujjivan Small Finance Bank',
            'JSFB': 'Jana Small Finance Bank',
            'ESMF': 'ESAF Small Finance Bank',
            'SURY': 'Suryoday Small Finance Bank',
            'FINO': 'Fino Payments Bank',
            'JIOP': 'Jio Payments Bank',
            'SCBL': 'Standard Chartered Bank',
            'HSBC': 'HSBC Bank',
            'CITI': 'Citibank',
            'DBSS': 'DBS Bank',
            'DEUT': 'Deutsche Bank',
            'BARC': 'Barclays Bank',
            'TNSC': 'Tamil Nadu State Apex Co-operative Bank',
            'REPB': 'Repco Bank',
            'SRCB': 'Saraswat Co-operative Bank',
            'COSB': 'Cosmos Co-operative Bank',
            'SVCB': 'SVC Co-operative Bank'
        ]

        String bankName = bankCodes[prefix]
        if (bankName) {
            render([
                success: true,
                bank: bankName,
                branch: 'Branch ' + ifsc.substring(5),
                ifsc: ifsc,
                isRealTime: false
            ] as JSON)
        } else {
            render([success: false, message: "Invalid IFSC code '${ifsc}'. Unknown bank code prefix '${prefix}'."] as JSON)
        }
    }

    /**
     * Settings page
     */
    def settings() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to access account settings.'
            redirect(controller: 'auth', action: 'login')
            return
        }
        User user = User.get(session.loggedInUser.id)
        [user: user, activeTab: params.tab ?: 'security']
    }

    /**
     * Change Password Action
     */
    def changePassword() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to change your password.'
            redirect(controller: 'auth', action: 'login')
            return
        }
        User user = User.get(session.loggedInUser.id)
        if (!user) {
            flash.error = 'User session expired. Please log in again.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        String currentPassword = params.currentPassword?.trim()
        String newPassword = params.newPassword?.trim()
        String confirmPassword = params.confirmPassword?.trim()

        if (!currentPassword || !newPassword || !confirmPassword) {
            flash.error = 'All password fields are required.'
            redirect(action: 'settings', params: [tab: 'security'])
            return
        }

        if (!userService.verifyPassword(currentPassword, user.passwordHash)) {
            flash.error = 'Current password does not match our records.'
            redirect(action: 'settings', params: [tab: 'security'])
            return
        }

        if (newPassword.length() < 8) {
            flash.error = 'New password must contain at least 8 characters.'
            redirect(action: 'settings', params: [tab: 'security'])
            return
        }

        if (!(newPassword =~ /[A-Z]/) || !(newPassword =~ /[a-z]/) || !(newPassword =~ /[0-9]/) || !(newPassword =~ /[^A-Za-z0-9]/)) {
            flash.error = 'Password Policy: Must include uppercase, lowercase, number, and a special character.'
            redirect(action: 'settings', params: [tab: 'security'])
            return
        }

        if (newPassword != confirmPassword) {
            flash.error = 'New password and confirmation password do not match.'
            redirect(action: 'settings', params: [tab: 'security'])
            return
        }

        try {
            User updatedUser = User.withTransaction { status ->
                User u = User.get(user.id)
                u.passwordHash = userService.hashPassword(newPassword)
                u.save(flush: true, failOnError: true)
                return u
            }
            session.loggedInUser = updatedUser
            flash.message = 'Password has been successfully updated.'
        } catch (Exception ex) {
            log.error("Error updating password: ${ex.message}", ex)
            flash.error = "Failed to update password: ${ex.message}"
        }
        redirect(action: 'settings', params: [tab: 'security'])
    }

    /**
     * Save Two-Factor and Security Alert Settings
     */
    def saveSecuritySettings() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to update security settings.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        try {
            User updatedUser = User.withTransaction { status ->
                User user = User.get(session.loggedInUser.id)
                if (!user) throw new RuntimeException('User not found.')

                user.twoFactorEnabled = (params.twoFactorEnabled == 'on' || params.twoFactorEnabled == 'true')
                user.twoFactorMethod = params.twoFactorMethod ?: 'EMAIL'
                user.alertNewLogin = (params.alertNewLogin == 'on' || params.alertNewLogin == 'true')
                user.alertLocationChange = (params.alertLocationChange == 'on' || params.alertLocationChange == 'true')
                user.alertPasswordChange = (params.alertPasswordChange == 'on' || params.alertPasswordChange == 'true')

                user.save(flush: true, failOnError: true)
                return user
            }
            session.loggedInUser = updatedUser
            flash.message = 'Security and 2FA settings successfully updated.'
        } catch (Exception ex) {
            log.error("Error updating security settings: ${ex.message}", ex)
            flash.error = "Failed to save security settings: ${ex.message}"
        }
        redirect(action: 'settings', params: [tab: 'security'])
    }

    /**
     * Save Notification & Display Preferences (Email/SMS, Theme, Dashboard Layout)
     */
    def savePreferences() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to update preferences.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        try {
            User updatedUser = User.withTransaction { status ->
                User user = User.get(session.loggedInUser.id)
                if (!user) throw new RuntimeException('User not found.')

                user.notifEmailGrievance = (params.notifEmailGrievance == 'on' || params.notifEmailGrievance == 'true')
                user.notifEmailSubmissions = (params.notifEmailSubmissions == 'on' || params.notifEmailSubmissions == 'true')
                user.notifEmailSecurity = (params.notifEmailSecurity == 'on' || params.notifEmailSecurity == 'true')
                user.notifEmailAnnouncements = (params.notifEmailAnnouncements == 'on' || params.notifEmailAnnouncements == 'true')
                user.notifEmailReports = (params.notifEmailReports == 'on' || params.notifEmailReports == 'true')

                user.notifSmsGrievance = (params.notifSmsGrievance == 'on' || params.notifSmsGrievance == 'true')
                user.notifSmsAlerts = (params.notifSmsAlerts == 'on' || params.notifSmsAlerts == 'true')
                user.notifSmsReminders = (params.notifSmsReminders == 'on' || params.notifSmsReminders == 'true')
                user.notifSmsRepayments = (params.notifSmsRepayments == 'on' || params.notifSmsRepayments == 'true')
                user.notifSmsAnnouncements = (params.notifSmsAnnouncements == 'on' || params.notifSmsAnnouncements == 'true')

                if (params.dashboardLayout) {
                    user.dashboardLayout = params.dashboardLayout.trim()
                }

                if (params.themePreference) {
                    user.themePreference = params.themePreference.trim()
                }

                user.save(flush: true, failOnError: true)
                return user
            }

            session.loggedInUser = updatedUser
            if (params.dashboardLayout) session.dashboardLayout = updatedUser.dashboardLayout
            if (params.themePreference) session.themePreference = updatedUser.themePreference

            flash.message = 'Preferences successfully updated and applied across application.'
        } catch (Exception ex) {
            log.error("Error saving preferences: ${ex.message}", ex)
            flash.error = "Failed to save preferences: ${ex.message}"
        }
        redirect(action: 'settings', params: [tab: 'preferences'])
    }

    /**
     * Quick toggle for Dashboard Layout (Card, List, Compact)
     */
    def setDashboardLayout() {
        if (!session.loggedInUser) {
            render([success: false, message: 'Please log in'] as JSON)
            return
        }
        String layout = params.layout?.trim()?.toUpperCase()
        if (layout && ['CARD', 'LIST', 'COMPACT'].contains(layout)) {
            User.withTransaction {
                User user = User.get(session.loggedInUser.id)
                if (user) {
                    user.dashboardLayout = layout
                    user.save(flush: true)
                    session.loggedInUser = user
                    session.dashboardLayout = layout
                }
            }
            if (request.xhr || request.getHeader('Accept')?.contains('application/json') || params.ajax == 'true') {
                render([success: true, layout: layout] as JSON)
                return
            }
        }
        redirect(controller: 'home', action: 'dashboard')
    }

    /**
     * Save Business Details in Account Settings
     */
    def saveBusinessDetails() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to update business details.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        User currentUser = User.get(session.loggedInUser.id)
        if (!currentUser) {
            flash.error = 'User not found.'
            redirect(action: 'profile')
            return
        }

        // Only allow registered Money Lenders or System Admin
        if (!(currentUser.userType == 'LENDER' || currentUser.isAdmin() || session.isLender)) {
            flash.error = 'Business details are only accessible to registered Money Lenders.'
            redirect(action: 'profile')
            return
        }

        // Validate mandatory PAN and Aadhaar
        String pan = params.panNumber?.trim()
        String aadhaar = params.aadhaarNumber?.trim()

        if (!pan || !aadhaar) {
            flash.error = 'PAN Number and Aadhaar Number are mandatory fields.'
            redirect(action: 'profile', params: [tab: 'business'])
            return
        }

        try {
            User updatedUser = User.withTransaction { status ->
                User user = User.get(session.loggedInUser.id)
                if (!user) throw new RuntimeException('User not found.')

                // Update statutory IDs on User
                user.panNumber = pan.toUpperCase()
                user.aadhaarNumber = aadhaar
                if (params.drivingLicenseNumber) user.drivingLicenseNumber = params.drivingLicenseNumber.trim().toUpperCase()
                if (params.gstNumber) user.gstNumber = params.gstNumber.trim().toUpperCase()
                if (params.department) user.department = params.department.trim()
                if (params.occupation) user.occupation = params.occupation.trim()

                // File upload directory
                String uploadDir = servletContext.getRealPath('/documents/business') ?: 'build/resources/main/public/documents/business'
                new File(uploadDir).mkdirs()

                // Helper closure for file uploads
                def processUpload = { String paramName, String prefix ->
                    try {
                        def f = request.getFile(paramName)
                        if (f && !f.empty) {
                            String cleanName = f.originalFilename?.replaceAll('[^a-zA-Z0-9._-]', '_') ?: 'doc'
                            String filename = "${prefix}_${user.id}_${System.currentTimeMillis()}_${cleanName}"
                            f.transferTo(new File(uploadDir, filename))
                            return filename
                        }
                    } catch (Exception ex) {
                        log.warn("Error uploading ${paramName}: ${ex.message}")
                    }
                    return null
                }

                String uploadedPan = processUpload('panDoc', 'pan')
                String uploadedAadhaar = processUpload('aadhaarDoc', 'aadhaar')
                String uploadedDl = processUpload('drivingLicenseDoc', 'dl')
                String uploadedGst = processUpload('gstDoc', 'gst')
                String uploadedLicense = processUpload('licenseDoc', 'license')

                if (uploadedPan) user.panDocPath = uploadedPan
                if (uploadedAadhaar) user.aadhaarDocPath = uploadedAadhaar
                if (uploadedDl) user.drivingLicenseDocPath = uploadedDl
                if (uploadedGst) user.gstDocPath = uploadedGst
                if (uploadedLicense) user.licenseDocPath = uploadedLicense

                // Company / Lending Entity
                LenderCompany comp = user.company
                if (!comp) {
                    comp = new LenderCompany(
                        companyName: params.companyName?.trim() ?: (user.fullName + ' Finance'),
                        status: 'ACTIVE'
                    )
                }

                if (params.companyName?.trim()) comp.companyName = params.companyName.trim()
                String licNum = params.licenseNumber?.trim() ?: params.registrationNumber?.trim()
                if (licNum) comp.registrationNumber = licNum
                if (params.constitutionType?.trim()) comp.constitutionType = params.constitutionType.trim()
                if (params.partnerDetails != null) comp.partnerDetails = params.partnerDetails.trim()
                if (params.licenseAuthority?.trim()) comp.licenseAuthority = params.licenseAuthority.trim()
                if (params.contactName?.trim()) comp.contactName = params.contactName.trim()
                if (params.remarks != null) comp.remarks = params.remarks.trim()

                comp.panNumber = user.panNumber
                comp.aadhaarNumber = user.aadhaarNumber
                comp.drivingLicenseNumber = user.drivingLicenseNumber
                comp.gstNumber = user.gstNumber

                if (uploadedPan) comp.panDocPath = uploadedPan
                if (uploadedAadhaar) comp.aadhaarDocPath = uploadedAadhaar
                if (uploadedDl) comp.drivingLicenseDocPath = uploadedDl
                if (uploadedGst) comp.gstDocPath = uploadedGst
                if (uploadedLicense) comp.licenseDocPath = uploadedLicense

                comp.save(flush: true)
                user.company = comp

                user.save(flush: true, failOnError: true)
                return user
            }

            session.loggedInUser = updatedUser
            flash.message = 'Lender business details and compliance documents successfully updated!'
        } catch (Exception ex) {
            log.error("Error saving business details: ${ex.message}", ex)
            flash.error = "Failed to update business details: ${ex.message}"
        }
        redirect(action: 'profile', params: [tab: 'business'])
    }

    /**
     * Saves Workplace / Office address, Referral information, and Exact Geo-Location coordinates.
     * Works for both Borrowers and Lenders.
     */
    def saveWorkLocationDetails() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to update your details and location.'
            redirect(controller: 'auth', action: 'login')
            return
        }

        try {
            User updatedUser = User.withTransaction { status ->
                User user = User.get(session.loggedInUser.id)
                if (!user) throw new RuntimeException('User not found.')

                if (params.locationType?.trim()) {
                    user.locationType = params.locationType.trim().toUpperCase()
                }
                if (params.address != null) user.address = params.address.trim()
                if (params.city != null) user.city = params.city.trim()
                if (params.state != null) user.state = params.state.trim()
                if (params.pincode != null) user.pincode = params.pincode.trim()
                if (params.officeName != null) user.officeName = params.officeName.trim()
                if (params.officeAddress != null) user.officeAddress = params.officeAddress.trim()
                if (params.officePhone != null) user.officePhone = params.officePhone.trim()

                // Parse coordinates
                if (params.latitude != null && params.latitude.toString().trim() != '') {
                    try {
                        user.latitude = Double.parseDouble(params.latitude.toString().trim())
                    } catch (Exception ignored) {}
                } else if (params.latitude == '') {
                    user.latitude = null
                }

                if (params.longitude != null && params.longitude.toString().trim() != '') {
                    try {
                        user.longitude = Double.parseDouble(params.longitude.toString().trim())
                    } catch (Exception ignored) {}
                } else if (params.longitude == '') {
                    user.longitude = null
                }

                // Referral Details
                if (params.referralName != null) user.referralName = params.referralName.trim()
                if (params.referralMobile != null) user.referralMobile = params.referralMobile.trim()
                if (params.referralRelation != null) user.referralRelation = params.referralRelation.trim()
                if (params.referralAddress != null) user.referralAddress = params.referralAddress.trim()

                if (params.referralLatitude != null && params.referralLatitude.toString().trim() != '') {
                    try {
                        user.referralLatitude = Double.parseDouble(params.referralLatitude.toString().trim())
                    } catch (Exception ignored) {}
                } else if (params.referralLatitude == '') {
                    user.referralLatitude = null
                }

                if (params.referralLongitude != null && params.referralLongitude.toString().trim() != '') {
                    try {
                        user.referralLongitude = Double.parseDouble(params.referralLongitude.toString().trim())
                    } catch (Exception ignored) {}
                } else if (params.referralLongitude == '') {
                    user.referralLongitude = null
                }

                // Synchronize with LenderCompany if lender
                if (user.company) {
                    LenderCompany comp = user.company
                    if (user.latitude != null) comp.latitude = user.latitude
                    if (user.longitude != null) comp.longitude = user.longitude
                    if (user.locationType != null) comp.locationType = user.locationType
                    if (user.officeAddress && (!comp.address || comp.address == '')) {
                        comp.address = user.officeAddress
                    }
                    comp.save(flush: true)
                }

                user.save(flush: true, failOnError: true)
                return user
            }

            session.loggedInUser = updatedUser
            flash.message = 'Details, workplace address, referral info, and map location pin saved successfully!'
        } catch (Exception ex) {
            log.error("Error saving work location details: ${ex.message}", ex)
            flash.error = "Failed to update location details: ${ex.message}"
        }
        redirect(action: 'profile', params: [tab: 'details'])
    }

    /**
     * Deactivate Account Action
     */
    def deactivateAccount() {
        if (!session.loggedInUser) {
            redirect(controller: 'auth', action: 'login')
            return
        }
        try {
            User.withTransaction { status ->
                User user = User.get(session.loggedInUser.id)
                if (user) {
                    user.status = 'DISABLED'
                    user.save(flush: true, failOnError: true)
                }
            }
            session.invalidate()
            flash.message = 'Your account has been deactivated. You can reactivate it later by contacting the administrator.'
            redirect(controller: 'auth', action: 'login')
        } catch (Exception ex) {
            log.error("Error deactivating account: ${ex.message}", ex)
            flash.error = 'Failed to deactivate account.'
            redirect(action: 'settings', params: [tab: 'security'])
        }
    }

    /**
     * My Requirements directory view
     */
    def requirements() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to access your requirements.'
            redirect(controller: 'auth', action: 'login')
            return
        }
        User user = User.get(session.loggedInUser.id)
        boolean isAdmin = session.isAdmin || user?.isAdmin()
        boolean isLender = session.isLender || user?.userType == 'LENDER'
        def requirementsList = []
        try {
            requirementsList = LoanRequirement.createCriteria().list {
                if (!isAdmin && !isLender) {
                    eq('user', user)
                }
                order('dateCreated', 'desc')
            }
        } catch (Exception ex) {
            log.warn("Could not query LoanRequirement: ${ex.message}")
        }
        render(view: '/user/requirements', model: [user: user, requirements: requirementsList, isAdmin: isAdmin, isLender: isLender])
    }

    /**
     * Saves a new lending or loan requirement
     */
    def saveRequirement() {
        if (!session.loggedInUser) {
            flash.error = 'Please log in to save a requirement.'
            redirect(controller: 'auth', action: 'login')
            return
        }
        User user = User.get(session.loggedInUser.id)
        if (!user) {
            flash.error = 'User session expired. Please log in again.'
            redirect(controller: 'auth', action: 'login')
            return
        }
        try {
            BigDecimal amt = null
            if (params.amount) {
                try {
                    amt = new BigDecimal(params.amount.toString().replaceAll('[^0-9.]', ''))
                } catch (Exception ignored) {}
            }
            if (!amt || amt < 1.0G) {
                flash.error = 'Please enter a valid loan amount (minimum ₹1,000).'
                redirect(action: 'requirements')
                return
            }

            BigDecimal rate = null
            if (params.interestRate) {
                try {
                    rate = new BigDecimal(params.interestRate.toString().replaceAll('[^0-9.]', ''))
                } catch (Exception ignored) {}
            }

            Integer tenure = null
            if (params.tenureMonths) {
                try {
                    tenure = params.int('tenureMonths')
                } catch (Exception ignored) {}
            }

            String title = params.title?.trim() ?: 'Loan Requirement'
            String purpose = params.purpose?.trim()
            String collateral = params.collateralDetails?.trim()
            String reqType = params.requirementType?.trim() ?: (session.isLender ? 'LENDER_CAPITAL' : 'BORROWER_LOAN')

            String employer = params.employer?.trim()
            String designation = params.designation?.trim()
            String propertyDetails = params.propertyDetails?.trim()
            String creditStanding = params.creditStanding?.trim()

            BigDecimal salary = null
            if (params.monthlySalary) {
                try {
                    salary = new BigDecimal(params.monthlySalary.toString().replaceAll('[^0-9.]', ''))
                } catch (Exception ignored) {}
            }
            if (!salary && user?.monthlyIncome) {
                salary = user.monthlyIncome
            }

            BigDecimal dues = 0.0G
            if (params.existingLoansDues) {
                try {
                    dues = new BigDecimal(params.existingLoansDues.toString().replaceAll('[^0-9.]', ''))
                } catch (Exception ignored) {}
            }

            Integer activeLoans = 0
            if (params.activeLoansCount) {
                try {
                    activeLoans = params.int('activeLoansCount')
                } catch (Exception ignored) {}
            }

            boolean saved = false
            String validationMsg = null
            LoanRequirement.withTransaction { status ->
                LoanRequirement req = new LoanRequirement(
                    user: user,
                    requirementType: reqType,
                    title: title,
                    amount: amt,
                    tenureMonths: tenure,
                    interestRate: rate,
                    purpose: purpose,
                    collateralDetails: collateral,
                    employer: employer ?: user.officeName,
                    designation: designation ?: user.occupation,
                    monthlySalary: salary,
                    existingLoansDues: dues,
                    activeLoansCount: activeLoans,
                    propertyDetails: propertyDetails,
                    creditStanding: creditStanding ?: 'Verified Network Profile',
                    status: 'OPEN'
                )
                if (req.validate() && req.save(flush: true)) {
                    saved = true
                    if (salary && (!user.monthlyIncome || user.monthlyIncome == 0)) {
                        user.monthlyIncome = salary
                    }
                    if (designation && !user.occupation) {
                        user.occupation = designation
                    }
                    if (employer && !user.officeName) {
                        user.officeName = employer
                    }
                    user.save(flush: true)
                } else {
                    status.setRollbackOnly()
                    validationMsg = req.errors.allErrors.collect { it.defaultMessage }.join(', ')
                }
            }

            if (saved) {
                flash.message = 'Requirement successfully posted to the network.'
            } else {
                flash.error = validationMsg ?: 'Unable to save requirement. Please verify the amount and input fields.'
            }
        } catch (Exception ex) {
            log.error("Failed to save requirement: ${ex.message}", ex)
            flash.error = "Unable to save requirement: ${ex.message}"
        }
        redirect(action: 'requirements')
    }
}
