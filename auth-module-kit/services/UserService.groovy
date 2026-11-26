package com.gmsV1

import grails.gorm.transactions.Transactional
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
import java.security.MessageDigest
import java.security.SecureRandom
import java.util.Base64

@Transactional
class UserService {

    PermissionService permissionService

    /**
     * Registers a new money lender account with personal info and company/profile details.
     * Matches the registration screen requirements (Image 2).
     */
    Map registerLender(Map data) {
        String fullName = data.fullName?.trim()
        String email = data.email?.trim()?.toLowerCase()
        String mobile = data.mobile?.trim()
        String password = data.password?.toString()
        String confirmPassword = data.confirmPassword?.toString()

        String companyName = data.companyName?.trim()
        String registrationNumber = data.registrationNumber?.trim()
        String businessAddress = data.businessAddress?.trim()
        String remarks = data.remarks?.trim()

        // Validation
        if (!fullName || !email || !mobile || !password) {
            return [success: false, message: 'Please fill in all required basic information fields.']
        }

        if (password.length() < 8) {
            return [success: false, message: 'Password must contain at least 8 characters.']
        }

        if (password != confirmPassword) {
            return [success: false, message: 'Password and Confirm Password do not match.']
        }

        if (User.findByUsername(email) || User.findByEmail(email)) {
            return [success: false, message: 'An account with this Email ID already exists.']
        }

        if (mobile && User.findByMobile(mobile)) {
            return [success: false, message: 'An account with this Mobile Number already exists.']
        }

        // 1. Create Lender Profile / Company (Optional during initial quick registration)
        LenderCompany company = null
        if (companyName) {
            company = new LenderCompany(
                companyName: companyName,
                registrationNumber: registrationNumber ?: null,
                address: businessAddress ?: null,
                contactName: fullName,
                email: email,
                mobile: mobile,
                remarks: remarks ?: null,
                status: 'ACTIVE'
            )
            company.save(flush: true, failOnError: true)
        }

        // 2. Create User
        User user = new User(
            username: email,
            passwordHash: hashPassword(password),
            fullName: fullName,
            email: email,
            mobile: mobile,
            status: 'ACTIVE',
            company: company,
            failedLoginAttempts: 0
        )

        // 3. Assign Role (LENDER)
        Role lenderRole = Role.findByName('LENDER')
        if (!lenderRole) {
            lenderRole = new Role(name: 'LENDER', description: 'Registered Money Lender').save(flush: true)
        }

        if (!user.validate()) {
            return [success: false, message: user.errors.allErrors.collect { messageFor(it) }.join(' ')]
        }
        user.save(flush: true, failOnError: true)
        user.addToRoles(lenderRole)
        user.save(flush: true, failOnError: true)
        UserRole.create(user, lenderRole, true)

        // Seed baseline permissions for the newly registered lender
        permissionService?.seedDefaultPermissions(user, false)

        return [
            success: true,
            message: 'Registration successful! You can now login with your credentials.',
            user: user
        ]
    }

    Map createUser(Map data) {
        String username = data.username?.trim()
        String password = data.password?.toString()
        String fullName = data.fullName?.trim()
        String email = data.email?.trim()
        String mobile = data.mobile?.trim()

        if (!username || !password || !fullName) {
            return [success: false, message: 'Username, password and full name are required.']
        }

        if (password.length() < 8) {
            return [success: false, message: 'Password must contain at least 8 characters.']
        }

        if (User.findByUsername(username)) {
            return [success: false, message: 'Username already exists.']
        }

        User user = new User(
            username: username,
            passwordHash: hashPassword(password),
            fullName: fullName,
            email: email ?: null,
            mobile: mobile ?: null,
            status: 'ACTIVE',
            failedLoginAttempts: 0
        )

        if (data.companyId) {
            LenderCompany company = LenderCompany.get(data.companyId as Long)
            if (!company) {
                return [success: false, message: 'Selected company was not found.']
            }
            user.company = company
        }

        if (!user.validate()) {
            return [success: false, message: user.errors.allErrors.collect { messageFor(it) }.join(' ')]
        }

        user.save(flush: true, failOnError: true)

        // Seed baseline permissions for the created user
        permissionService?.seedDefaultPermissions(user, false)

        return [success: true, message: 'User created successfully.', userId: user.id]
    }

    Map updateUser(Long id, Map data) {
        User user = User.get(id)
        if (!user) {
            return [success: false, message: 'User not found.']
        }

        String username = data.username?.trim()
        String fullName = data.fullName?.trim()
        String email = data.email?.trim()
        String mobile = data.mobile?.trim()
        String password = data.password?.toString()

        if (!username || !fullName) {
            return [success: false, message: 'Username and full name are required.']
        }

        User duplicate = User.findByUsername(username)
        if (duplicate && duplicate.id != user.id) {
            return [success: false, message: 'Username already exists.']
        }

        if (password && password.length() < 8) {
            return [success: false, message: 'New password must contain at least 8 characters.']
        }

        user.username = username
        user.fullName = fullName
        user.email = email ?: null
        user.mobile = mobile ?: null

        if (password) {
            user.passwordHash = hashPassword(password)
        }

        if (data.companyId) {
            LenderCompany company = LenderCompany.get(data.companyId as Long)
            if (!company) {
                return [success: false, message: 'Selected company was not found.']
            }
            user.company = company
        } else {
            user.company = null
        }

        if (!user.validate()) {
            return [success: false, message: user.errors.allErrors.collect { messageFor(it) }.join(' ')]
        }

        user.save(flush: true, failOnError: true)
        return [success: true, message: 'User updated successfully.']
    }

    Map changeStatus(Long id, String newStatus) {
        User user = User.get(id)
        if (!user) {
            return [success: false, message: 'User not found.']
        }

        if (!(newStatus in ['ACTIVE', 'LOCKED', 'DISABLED'])) {
            return [success: false, message: 'Invalid user status.']
        }

        user.status = newStatus
        if (newStatus != 'LOCKED') {
            user.lockedUntil = null
            user.failedLoginAttempts = 0
        }

        if (!user.validate()) {
            return [success: false, message: 'Unable to update user status.']
        }

        user.save(flush: true, failOnError: true)
        return [success: true, message: "User status changed to ${newStatus}."]
    }

    String hashPassword(String password) {
        byte[] salt = new byte[16]
        new SecureRandom().nextBytes(salt)

        PBEKeySpec spec = new PBEKeySpec(
            password.toCharArray(), salt, 210000, 256
        )

        try {
            byte[] hash = SecretKeyFactory
                .getInstance('PBKDF2WithHmacSHA256')
                .generateSecret(spec)
                .getEncoded()

            return 'pbkdf2_sha256$210000$' +
                Base64.encoder.encodeToString(salt) + '$' +
                Base64.encoder.encodeToString(hash)
        } finally {
            spec.clearPassword()
        }
    }

    boolean verifyPassword(String rawPassword, String storedHash) {
        if (!rawPassword || !storedHash) return false

        String[] parts = storedHash.split('\\$')
        if (parts.length != 4 || parts[0] != 'pbkdf2_sha256') {
            // Fallback for plain text or legacy hashes if any
            return rawPassword == storedHash
        }

        int iterations = parts[1].toInteger()
        byte[] salt = Base64.decoder.decode(parts[2])
        byte[] expectedHash = Base64.decoder.decode(parts[3])

        PBEKeySpec spec = new PBEKeySpec(rawPassword.toCharArray(), salt, iterations, 256)
        try {
            byte[] actualHash = SecretKeyFactory
                .getInstance('PBKDF2WithHmacSHA256')
                .generateSecret(spec)
                .getEncoded()

            return MessageDigest.isEqual(expectedHash, actualHash)
        } finally {
            spec.clearPassword()
        }
    }

    private String messageFor(error) {
        error.defaultMessage ?: 'Please check the entered details.'
    }
}
