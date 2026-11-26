<!doctype html>
<html>
<head>
    <meta name="layout" content="main"/>
    <title>Forgot Password | Money Lender Management System</title>
    <style>
        .forgot-viewport-wrap {
            min-height: calc(100vh - var(--header-height) - var(--footer-height));
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
            background: #071324;
        }

        .forgot-card {
            background: #0c1e38;
            border-radius: 16px;
            box-shadow: 0 12px 35px rgba(0,0,0,0.45);
            padding: 36px 32px;
            max-width: 440px;
            width: 100%;
            border: 1px solid #16325c;
            text-align: center;
        }

        .forgot-card h1 {
            font-size: 22px;
            font-weight: 700;
            color: #ffffff;
            margin: 0 0 6px;
        }

        .forgot-card p.subtitle {
            font-size: 13.5px;
            color: #94a3b8;
            margin: 0 0 20px;
            line-height: 1.5;
        }

        .otp-step-panel {
            text-align: left;
        }

        .btn-otp-action {
            width: 100%;
            padding: 12px;
            background: linear-gradient(135deg, #1e40af 0%, #2563eb 100%);
            color: #ffffff;
            border: none;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            margin-top: 14px;
            transition: all 0.2s ease;
            box-shadow: 0 4px 14px rgba(37, 99, 235, 0.35);
        }

        .btn-otp-action:hover {
            background: linear-gradient(135deg, #1d4ed8 0%, #3b82f6 100%);
        }

        .alert-mini-box {
            padding: 10px 14px;
            border-radius: 8px;
            font-size: 13px;
            margin-bottom: 16px;
            display: none;
            text-align: left;
            line-height: 1.4;
        }
    </style>
</head>
<body>

<div class="forgot-viewport-wrap">
    <div class="forgot-card">

        <div style="display: flex; justify-content: flex-start; margin-bottom: 12px;">
            <g:link controller="auth" action="login" class="subpage-back-btn" style="padding: 6px 14px; font-size: 12.5px;">
                <i class="bi bi-arrow-left"></i> Back to Login
            </g:link>
        </div>

        <div style="display: flex; justify-content: center; margin-bottom: 14px;">
            <img src="${resource(dir: 'images', file: 'app-logo.png')}" alt="Logo" style="height: 68px; width: 68px; object-fit: contain; background: transparent; padding: 0;"/>
        </div>

        <h1>Reset Your Password</h1>
        <p class="subtitle">Enter your registered details below to receive a secure 6-digit OTP verification code.</p>

        <!-- Single clear alert banner -->
        <div id="forgotNoticeBox" class="alert-mini-box"></div>

        <!-- Step 1: Request OTP -->
        <div id="step1Panel" class="otp-step-panel">
            <div class="custom-input-group">
                <i class="bi bi-person input-icon"></i>
                <input type="text" id="resetIdentifier" placeholder="Email / Mobile / Username *" required/>
            </div>

            <button type="button" class="btn-otp-action" id="sendOtpBtn" onclick="sendPasswordOtp()">
                <i class="bi bi-send"></i> Send Verification OTP
            </button>
        </div>

        <!-- Step 2: Enter OTP & New Password -->
        <div id="step2Panel" class="otp-step-panel" style="display: none;">
            <form action="${createLink(controller: 'auth', action: 'resetPassword')}" method="POST">
                <div class="custom-input-group">
                    <i class="bi bi-shield-lock input-icon"></i>
                    <input type="text" name="otp" id="resetOtpField" placeholder="Enter 6-Digit OTP *" maxlength="6" required/>
                </div>

                <div class="custom-input-group">
                    <i class="bi bi-lock input-icon"></i>
                    <input type="password" name="newPassword" id="newPassField" placeholder="New Password (min 8 chars) *" minlength="8" required/>
                </div>

                <div class="custom-input-group">
                    <i class="bi bi-lock-fill input-icon"></i>
                    <input type="password" name="confirmPassword" id="confirmPassField" placeholder="Confirm New Password *" minlength="8" required/>
                </div>

                <button type="submit" class="btn-otp-action">
                    <i class="bi bi-check2-circle"></i> Update & Set Password
                </button>

                <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 14px; font-size: 12.5px;">
                    <a href="javascript:void(0)" onclick="backToStep1()" style="color: #94a3b8; text-decoration: none;">
                        <i class="bi bi-pencil-square"></i> Change identifier
                    </a>
                    <a href="javascript:void(0)" onclick="resendOtp()" style="color: #60a5fa; text-decoration: none; font-weight: 600;">
                        Resend OTP
                    </a>
                </div>
            </form>
        </div>

    </div>
</div>

<script>
function sendPasswordOtp() {
    var idField = document.getElementById('resetIdentifier');
    var val = idField.value.trim();
    var notice = document.getElementById('forgotNoticeBox');

    if (!val) {
        notice.style.display = 'block';
        notice.style.background = 'rgba(239, 68, 68, 0.15)';
        notice.style.color = '#f87171';
        notice.style.border = '1px solid rgba(239, 68, 68, 0.35)';
        notice.textContent = 'Please enter your registered Email, Mobile, or Username.';
        idField.focus();
        return;
    }

    var btn = document.getElementById('sendOtpBtn');
    btn.disabled = true;
    btn.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Sending OTP...';

    fetch('${createLink(controller: "auth", action: "sendResetOtp")}', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: 'identifier=' + encodeURIComponent(val)
    })
    .then(function(r) { return r.json(); })
    .then(function(data) {
        btn.disabled = false;
        btn.innerHTML = '<i class="bi bi-send"></i> Send Verification OTP';

        if (data.success) {
            document.getElementById('step1Panel').style.display = 'none';
            var step2 = document.getElementById('step2Panel');
            if (step2) step2.style.display = 'block';

            notice.style.display = 'block';
            notice.style.background = 'rgba(16, 185, 129, 0.15)';
            notice.style.color = '#34d399';
            notice.style.border = '1px solid rgba(16, 185, 129, 0.35)';
            notice.innerHTML = '<i class="bi bi-check-circle-fill"></i> A 6-digit OTP verification code has been dispatched to <strong>' + (data.target || 'your registered contact') + '</strong>.';
            var otpField = document.getElementById('resetOtpField');
            if (otpField) otpField.focus();
        } else {
            document.getElementById('step1Panel').style.display = 'block';
            notice.style.display = 'block';
            notice.style.background = 'rgba(239, 68, 68, 0.15)';
            notice.style.color = '#f87171';
            notice.style.border = '1px solid rgba(239, 68, 68, 0.35)';
            notice.textContent = data.message || 'Account not found. Please verify the detail entered.';
        }
    })
    .catch(function(err) {
        console.error("OTP send error:", err);
        btn.disabled = false;
        btn.innerHTML = '<i class="bi bi-send"></i> Send Verification OTP';
        document.getElementById('step1Panel').style.display = 'block';
        notice.style.display = 'block';
        notice.style.background = 'rgba(239, 68, 68, 0.15)';
        notice.style.color = '#f87171';
        notice.style.border = '1px solid rgba(239, 68, 68, 0.35)';
        notice.textContent = 'Error contacting server. Please make sure the server is running and try again.';
    });
}

function backToStep1() {
    document.getElementById('step2Panel').style.display = 'none';
    document.getElementById('step1Panel').style.display = 'block';
    document.getElementById('resetIdentifier').focus();
}

function resendOtp() {
    sendPasswordOtp();
}
</script>

</body>
</html>
