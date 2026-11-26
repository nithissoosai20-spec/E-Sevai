package com.gmsV1

import grails.gorm.transactions.Transactional
import org.springframework.beans.factory.annotation.Value

@Transactional
class EmailService {

    @Value('${mail.host:smtp.gmail.com}')
    String mailHost

    @Value('${mail.port:587}')
    int mailPort

    @Value('${mail.username:}')
    String mailUsername

    @Value('${mail.password:}')
    String mailPassword

    @Value('${mail.from:noreply@moneylendergms.com}')
    String mailFrom

    /**
     * Sends a 6-digit verification OTP to the recipient's email address.
     * Logs prominently to the server console for immediate development & testing visibility.
     */
    boolean sendOtpEmail(String recipientEmail, String otpCode) {
        String subject = "Your Verification Code - Money Lender Management System"
        
        // Print to server console for instant testing
        println "\n" + "=" * 70
        println "[EMAIL OTP SERVICE] Verification Code Dispatch"
        println "Recipient : ${recipientEmail}"
        println "OTP Code  : >>> ${otpCode} <<<"
        println "Expires   : In 10 minutes"
        println "Timestamp : ${new Date()}"
        println "=" * 70 + "\n"

        // If SMTP credentials are configured, send the real email via standard Java socket/SMTP
        if (mailUsername && mailPassword && mailHost) {
            String targetEmail = recipientEmail
            // Prevent bounce on dummy/seed domains by routing to the developer's verified mailbox
            if (recipientEmail?.endsWith('@example.com') || recipientEmail?.endsWith('@apex.com') || recipientEmail?.endsWith('@balajifinance.com') || recipientEmail?.endsWith('@test.com')) {
                targetEmail = mailUsername
                log.info("Redirecting dummy recipient [${recipientEmail}] to active developer mailbox [${mailUsername}]")
            }
            try {
                sendSmtpEmail(targetEmail, subject, buildOtpHtml(recipientEmail, otpCode))
                log.info("Real email successfully dispatched to ${targetEmail} via ${mailHost}")
                return true
            } catch (Exception e) {
                log.warn("SMTP delivery attempt failed (${e.message}). Console OTP logged successfully.")
                return true
            }
        }

        return true
    }

    /**
     * Sends account confirmation link with a secure token to set account password.
     */
    boolean sendPasswordSetupEmail(String recipientEmail, String setupUrl) {
        String subject = "Set Your Password & Activate Your Account - Money Lender Management System"

        // Print prominently to server console for instant testing & development
        println "\n" + "=" * 70
        println "[EMAIL ACTIVATION SERVICE] Set Password Confirmation Link"
        println "Recipient  : ${recipientEmail}"
        println "Setup URL  : >>> ${setupUrl} <<<"
        println "Expires    : In 24 hours"
        println "Timestamp  : ${new Date()}"
        println "=" * 70 + "\n"

        if (mailUsername && mailPassword && mailHost) {
            String targetEmail = recipientEmail
            if (recipientEmail?.endsWith('@example.com') || recipientEmail?.endsWith('@apex.com') || recipientEmail?.endsWith('@balajifinance.com') || recipientEmail?.endsWith('@test.com')) {
                targetEmail = mailUsername
                log.info("Redirecting dummy recipient [${recipientEmail}] to active developer mailbox [${mailUsername}]")
            }
            try {
                sendSmtpEmail(targetEmail, subject, buildSetupPasswordHtml(recipientEmail, setupUrl))
                log.info("Password setup link email dispatched to ${targetEmail}")
                return true
            } catch (Exception e) {
                log.warn("SMTP delivery attempt failed (${e.message}). Console link logged successfully.")
                return true
            }
        }
        return true
    }

    private void sendSmtpEmail(String to, String subject, String htmlBody) {
        String cleanPassword = (mailPassword ?: '').replaceAll('\\s', '')
        Properties props = new Properties()
        props.put("mail.smtp.auth", "true")
        props.put("mail.smtp.starttls.enable", "true")
        props.put("mail.smtp.starttls.required", "true")
        props.put("mail.smtp.ssl.protocols", "TLSv1.2 TLSv1.3")
        props.put("mail.smtp.host", mailHost ?: 'smtp.gmail.com')
        props.put("mail.smtp.port", String.valueOf(mailPort ?: 587))
        
        jakarta.mail.Session session = jakarta.mail.Session.getInstance(props, new jakarta.mail.Authenticator() {
            @Override
            protected jakarta.mail.PasswordAuthentication getPasswordAuthentication() {
                return new jakarta.mail.PasswordAuthentication(mailUsername, cleanPassword)
            }
        })

        jakarta.mail.Message message = new jakarta.mail.internet.MimeMessage(session)
        message.setFrom(new jakarta.mail.internet.InternetAddress(mailUsername, "Money Lender Management System"))
        message.setRecipients(jakarta.mail.Message.RecipientType.TO, jakarta.mail.internet.InternetAddress.parse(to))
        message.setSubject(subject)
        message.setContent(htmlBody, "text/html; charset=utf-8")

        jakarta.mail.Transport.send(message)
    }

    private String buildOtpHtml(String email, String otp) {
        return """
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 24px; border: 1px solid #e2e8f0; border-radius: 12px; background: #ffffff;">
                <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 20px;">
                    <div style="width: 36px; height: 36px; background: #0076fe; color: white; border-radius: 8px; display: inline-flex; align-items: center; justify-content: center; font-size: 20px; font-weight: bold;">₹</div>
                    <div>
                        <h3 style="margin: 0; color: #0f172a; font-size: 16px;">Money Lender</h3>
                        <span style="font-size: 11px; color: #64748b;">Management System</span>
                    </div>
                </div>
                <h2 style="color: #0f172a; margin: 0 0 10px; font-size: 20px;">Email Verification</h2>
                <p style="color: #475569; font-size: 14px; line-height: 1.6;">Thank you for registering. Please enter the following 6-digit one-time password (OTP) to verify your email address and activate your account:</p>
                <div style="text-align: center; margin: 28px 0;">
                    <div style="display: inline-block; font-size: 32px; font-weight: 800; letter-spacing: 8px; color: #0076fe; background: #f0f7ff; border: 2px dashed #93c5fd; padding: 12px 28px; border-radius: 10px; font-family: monospace;">${otp}</div>
                </div>
                <p style="color: #64748b; font-size: 12.5px;">This OTP is valid for <strong>10 minutes</strong>. If you did not initiate this request, you can safely ignore this email.</p>
                <hr style="border: none; border-top: 1px solid #e2e8f0; margin: 24px 0 16px;"/>
                <div style="font-size: 11px; color: #94a3b8; text-align: center;">© ${new java.text.SimpleDateFormat('yyyy').format(new Date())} Sathya Technologies. All rights reserved.</div>
            </div>
        """
    }

    private String buildSetupPasswordHtml(String email, String setupUrl) {
        return """
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 24px; border: 1px solid #e2e8f0; border-radius: 12px; background: #ffffff;">
                <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 20px;">
                    <div style="width: 36px; height: 36px; background: #0076fe; color: white; border-radius: 8px; display: inline-flex; align-items: center; justify-content: center; font-size: 20px; font-weight: bold;">₹</div>
                    <div>
                        <h3 style="margin: 0; color: #0f172a; font-size: 16px;">Money Lender</h3>
                        <span style="font-size: 11px; color: #64748b;">Management System</span>
                    </div>
                </div>
                <h2 style="color: #0f172a; margin: 0 0 10px; font-size: 20px;">Account Verified! Set Your Password</h2>
                <p style="color: #475569; font-size: 14px; line-height: 1.6;">Your contact details have been successfully verified. Please click the button below to choose your password and access your dashboard:</p>
                <div style="text-align: center; margin: 30px 0;">
                    <a href="${setupUrl}" style="display: inline-block; background: #0076fe; color: #ffffff; text-decoration: none; font-size: 15px; font-weight: 700; padding: 14px 32px; border-radius: 8px; box-shadow: 0 4px 12px rgba(0, 118, 254, 0.3);">Set Password &amp; Activate Account &rarr;</a>
                </div>
                <p style="color: #64748b; font-size: 12.5px; line-height: 1.5;">Or copy and paste this link in your browser:<br/><a href="${setupUrl}" style="color: #0076fe; word-break: break-all;">${setupUrl}</a></p>
                <p style="color: #94a3b8; font-size: 12px;">This link is secure and valid for <strong>24 hours</strong>. If you did not create this account, please ignore this email.</p>
                <hr style="border: none; border-top: 1px solid #e2e8f0; margin: 24px 0 16px;"/>
                <div style="font-size: 11px; color: #94a3b8; text-align: center;">© ${new java.text.SimpleDateFormat('yyyy').format(new Date())} Sathya Technologies. All rights reserved.</div>
            </div>
        """
    }
}
