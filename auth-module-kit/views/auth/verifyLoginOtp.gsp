<!doctype html>
<html>
<head>
    <meta name="layout" content="main"/>
    <title>Security Verification | Money Lender Management System</title>
    <style>
        .otp-input-wrap {
            position: relative;
            margin: 16px 0 18px 0;
        }
        .otp-large-input {
            width: 100%;
            height: 48px;
            background: #071324;
            border: 2px solid #2563eb;
            border-radius: 10px;
            color: #ffffff;
            font-size: 22px;
            font-weight: 700;
            letter-spacing: 12px;
            text-align: center;
            outline: none;
            box-sizing: border-box;
            transition: all 0.2s ease;
            box-shadow: 0 0 16px rgba(37, 99, 235, 0.25);
        }
        .otp-large-input:focus {
            border-color: #38bdf8;
            box-shadow: 0 0 20px rgba(56, 189, 248, 0.4);
        }
        .security-badge-strip {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: rgba(37, 99, 235, 0.15);
            border: 1px solid rgba(37, 99, 235, 0.35);
            color: #60a5fa;
            padding: 4px 12px;
            border-radius: 999px;
            font-size: 11.5px;
            font-weight: 600;
            margin-bottom: 12px;
        }
    </style>
</head>
<body>

<div class="login-viewport-wrap">
    <div class="login-card-compact">
        <div style="display: flex; justify-content: flex-start; margin-bottom: 12px;">
            <a href="${createLink(controller: 'auth', action: 'login')}" class="subpage-back-btn" style="padding: 6px 14px; font-size: 12.5px;">
                <i class="bi bi-arrow-left"></i> Back to Login
            </a>
        </div>

        <div style="display: flex; justify-content: center; margin-bottom: 12px;">
            <img src="${resource(dir: 'images', file: 'app-logo.png')}" alt="Logo" style="height: 64px; width: 64px; object-fit: contain; background: transparent; padding: 0;"/>
        </div>

        <div style="text-align: center;">
            <div class="security-badge-strip">
                <i class="bi bi-shield-lock-fill"></i> Inactivity Timeout Verification
            </div>
            <h1 style="font-size: 20px; font-weight: 700; color: #ffffff; margin: 0 0 4px 0;">Verify Identity</h1>
            <p class="subtitle" style="font-size: 12.5px; color: #94a3b8; margin: 0 0 16px 0;">
                Your session timed out after 5 minutes of inactivity.<br/>
                Enter the 6-digit OTP sent to <strong style="color: #cbd5e1;">${user?.email ?: user?.mobile ?: user?.username}</strong>.
            </p>
        </div>

        <g:if test="${flash.message}">
            <div style="background: rgba(37, 99, 235, 0.15); border: 1px solid rgba(37, 99, 235, 0.35); border-radius: 8px; padding: 10px 14px; color: #93c5fd; font-size: 12px; margin-bottom: 14px; text-align: left; line-height: 1.4;">
                <i class="bi bi-info-circle-fill" style="color: #38bdf8;"></i> ${flash.message}
            </div>
        </g:if>
        <g:if test="${flash.error}">
            <div style="background: rgba(239, 68, 68, 0.15); border: 1px solid rgba(239, 68, 68, 0.35); border-radius: 8px; padding: 10px 14px; color: #fca5a5; font-size: 12px; margin-bottom: 14px; text-align: left; line-height: 1.4;">
                <i class="bi bi-exclamation-triangle-fill" style="color: #f87171;"></i> ${flash.error}
            </div>
        </g:if>

        <g:form controller="auth" action="processLoginOtp" method="POST">
            <div class="otp-input-wrap">
                <input type="text" name="otp" id="otpInputField" class="otp-large-input" maxlength="6" pattern="[0-9]{6}" placeholder="······" required autofocus autocomplete="one-time-code"/>
            </div>

            <button type="submit" class="btn-login-submit" style="width: 100%; margin-top: 6px;">
                <i class="bi bi-check-circle-fill"></i> Verify &amp; Continue &rarr;
            </button>

            <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 14px; font-size: 12px;">
                <a href="${createLink(controller: 'auth', action: 'resendLoginOtp')}" style="color: #38bdf8; text-decoration: none; font-weight: 600;">
                    <i class="bi bi-arrow-clockwise"></i> Resend Code
                </a>
                <a href="${createLink(controller: 'auth', action: 'login')}" style="color: #94a3b8; text-decoration: none;">
                    Cancel &amp; Exit
                </a>
            </div>
        </g:form>
    </div>
</div>

<script>
document.addEventListener('DOMContentLoaded', function() {
    var inp = document.getElementById('otpInputField');
    if (inp) {
        inp.focus();
        // Allow only digits
        inp.addEventListener('input', function() {
            this.value = this.value.replace(/[^0-9]/g, '');
        });
    }
});
</script>

</body>
</html>
