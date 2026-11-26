package com.gmsV1

class User implements Serializable {

    static auditable = true

    static mapping = {
        table 'app_user'
        bankAccountsJson type: 'text'
    }

    String username
    String passwordHash
    String fullName
    String email
    String mobile
    String status = 'ACTIVE'
    String userType = 'LENDER' // 'LENDER', 'BORROWER', 'BOTH', 'ADMIN'
    Boolean isProfileCompleted = false
    String activationToken
    Date activationTokenExpiry
    Date dob
    String gender
    String address
    String city
    String state
    String pincode
    String panNumber
    String aadhaarNumber
    String drivingLicenseNumber
    String panDocPath
    String aadhaarDocPath
    String drivingLicenseDocPath
    String gstNumber
    String gstDocPath
    String licenseDocPath
    String occupation
    BigDecimal monthlyIncome
    BigDecimal annualIncome
    String maritalStatus
    String addressLine1
    String addressLine2
    String district
    String department
    String photoPath
    String location
    String bankAccountHolderName
    String bankName
    String bankAccountNumber
    String bankIfsc
    String bankBranch
    String bankAccountType
    String bankMobileNumber
    String bankAccountsJson
    Boolean isBankVerified = false
    String upiApp
    String upiMobile
    String upiId
    String country = 'India'

    // Workplace, Referral & Geo-Location Details
    String locationType = 'HOUSE' // 'HOUSE' or 'OFFICE'
    Double latitude
    Double longitude
    String officeName
    String officeAddress
    String officePhone
    String referralName
    String referralMobile
    String referralRelation
    String referralAddress
    Double referralLatitude
    Double referralLongitude

    // Preferences & Localization
    String preferredLanguage = 'en'
    String timezone = 'Asia/Kolkata'

    // Security Settings
    Boolean twoFactorEnabled = false
    String twoFactorMethod = 'EMAIL' // 'EMAIL' or 'MOBILE'
    Boolean alertNewLogin = true
    Boolean alertLocationChange = true
    Boolean alertPasswordChange = true
    Boolean requireOtpOnLogin = false
    String loginOtp
    Date loginOtpExpiry

    // Notification Preferences
    Boolean notifEmailGrievance = true
    Boolean notifEmailSubmissions = true
    Boolean notifEmailSecurity = true
    Boolean notifEmailAnnouncements = true
    Boolean notifEmailReports = true
    Boolean notifSmsGrievance = true
    Boolean notifSmsAlerts = true
    Boolean notifSmsReminders = true
    Boolean notifSmsRepayments = true
    Boolean notifSmsAnnouncements = false

    // Dashboard & Theme Preferences
    String dashboardLayout = 'CARD' // 'CARD', 'LIST', 'COMPACT'
    String themePreference = 'DARK' // 'DARK', 'LIGHT'

    Integer failedLoginAttempts = 0
    Date lastLogin
    Date lockedUntil
    Date dateCreated
    Date lastUpdated

    static belongsTo = [company: LenderCompany]
    static hasMany = [roles: Role, permissions: UserPermission]

    // Spring Security Core compatibility methods
    Set<Role> getAuthorities() {
        UserRole.findAllByUser(this)*.role as Set<Role>
    }

    boolean isEnabled() {
        status == 'ACTIVE'
    }

    boolean isAccountExpired() {
        false
    }

    boolean isAccountLocked() {
        status == 'LOCKED'
    }

    boolean isPasswordExpired() {
        false
    }

    boolean isAdmin() {
        if (username == 'admin') return true
        if (id) {
            try {
                return User.withTransaction {
                    User u = User.get(id)
                    u?.roles?.any { it.name == 'SYSTEM_ADMIN' || it.authority == 'ROLE_ADMIN' } ?: false
                }
            } catch (Exception ignored) {
                return false
            }
        }
        return false
    }

    static constraints = {
        username blank:false, unique:true
        passwordHash nullable:true
        fullName nullable:true
        email nullable:true, email:true
        mobile nullable:true
        status inList:['ACTIVE','LOCKED','DISABLED','PENDING']
        userType inList:['LENDER','BORROWER','BOTH','ADMIN'], nullable:true
        isProfileCompleted nullable:true
        activationToken nullable:true
        activationTokenExpiry nullable:true
        dob nullable:true
        gender nullable:true
        address nullable:true
        city nullable:true
        state nullable:true
        pincode nullable:true
        panNumber nullable:true
        aadhaarNumber nullable:true
        drivingLicenseNumber nullable:true
        panDocPath nullable:true
        aadhaarDocPath nullable:true
        drivingLicenseDocPath nullable:true
        gstNumber nullable:true
        gstDocPath nullable:true
        licenseDocPath nullable:true
        occupation nullable:true
        monthlyIncome nullable:true
        annualIncome nullable:true
        maritalStatus nullable:true
        country nullable:true
        locationType nullable:true
        latitude nullable:true
        longitude nullable:true
        officeName nullable:true
        officeAddress nullable:true, maxSize: 1000
        officePhone nullable:true
        referralName nullable:true
        referralMobile nullable:true
        referralRelation nullable:true
        referralAddress nullable:true, maxSize: 1000
        referralLatitude nullable:true
        referralLongitude nullable:true
        addressLine1 nullable:true
        addressLine2 nullable:true
        district nullable:true
        department nullable:true
        photoPath nullable:true
        location nullable:true
        bankAccountHolderName nullable:true
        bankName nullable:true
        bankAccountNumber nullable:true
        bankIfsc nullable:true
        bankBranch nullable:true
        bankAccountType nullable:true
        bankMobileNumber nullable:true
        bankAccountsJson nullable:true, maxSize: 100000
        isBankVerified nullable:true
        upiApp nullable:true
        upiMobile nullable:true
        upiId nullable:true
        preferredLanguage nullable:true
        timezone nullable:true
        twoFactorEnabled nullable:true
        twoFactorMethod nullable:true
        alertNewLogin nullable:true
        alertLocationChange nullable:true
        alertPasswordChange nullable:true
        notifEmailGrievance nullable:true
        notifEmailSubmissions nullable:true
        notifEmailSecurity nullable:true
        notifEmailAnnouncements nullable:true
        notifEmailReports nullable:true
        notifSmsGrievance nullable:true
        notifSmsAlerts nullable:true
        notifSmsReminders nullable:true
        notifSmsRepayments nullable:true
        notifSmsAnnouncements nullable:true
        dashboardLayout nullable:true
        themePreference nullable:true
        lockedUntil nullable:true
        failedLoginAttempts nullable:true
        company nullable:true
        lastLogin nullable: true
        requireOtpOnLogin nullable: true
        loginOtp nullable: true
        loginOtpExpiry nullable: true
    }
}
