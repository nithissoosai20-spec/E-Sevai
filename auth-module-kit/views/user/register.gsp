<!doctype html>
<html>
<head>
    <meta name="layout" content="main"/>
    <title>Quick Registration | Money Lender Management System</title>
    <style>
        .reg-card-wrap {
            max-width: 960px;
            margin: 40px auto;
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(15, 23, 42, 0.08);
            border: 1px solid #e2e8f0;
            display: flex;
            overflow: hidden;
            min-height: 540px;
        }
        .reg-sidebar {
            width: 38%;
            background: linear-gradient(145deg, #0f172a 0%, #1e293b 100%);
            color: #ffffff;
            padding: 40px 32px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .reg-sidebar h3 {
            color: #ffffff;
            font-size: 22px;
            font-weight: 700;
            margin-bottom: 12px;
        }
        .reg-sidebar p {
            color: #94a3b8;
            font-size: 13.5px;
            line-height: 1.6;
        }
        .reg-feature {
            display: flex;
            align-items: flex-start;
            gap: 14px;
            margin-top: 24px;
        }
        .reg-feature i {
            font-size: 20px;
            color: #38bdf8;
            background: rgba(56, 189, 248, 0.12);
            padding: 8px;
            border-radius: 8px;
        }
        .reg-feature h5 {
            color: #f1f5f9;
            font-size: 14px;
            margin: 0 0 4px 0;
            font-weight: 600;
        }
        .reg-feature span {
            color: #94a3b8;
            font-size: 12.5px;
            line-height: 1.4;
            display: block;
        }
        .reg-main {
            width: 62%;
            padding: 44px 40px;
            background: #ffffff;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        .reg-title {
            font-size: 24px;
            font-weight: 700;
            color: #0f172a;
            margin-bottom: 6px;
        }
        .reg-subtitle {
            font-size: 13.5px;
            color: #64748b;
            margin-bottom: 28px;
        }
        .input-box {
            position: relative;
            margin-bottom: 20px;
        }
        .input-box i {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 16px;
        }
        .input-box input {
            width: 100%;
            height: 48px;
            padding: 10px 14px 10px 42px;
            border: 1.5px solid #cbd5e1;
            border-radius: 10px;
            font-size: 14.5px;
            color: #0f172a;
            outline: none;
            transition: all 0.2s ease;
            box-sizing: border-box;
        }
        .input-box input:focus {
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.15);
        }
        .btn-action {
            width: 100%;
            height: 48px;
            background: #0284c7;
            color: #ffffff;
            border: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: background 0.2s;
        }
        .btn-action:hover {
            background: #0369a1;
        }
        .btn-action:disabled {
            background: #94a3b8;
            cursor: not-allowed;
        }
        .otp-input {
            letter-spacing: 12px;
            font-size: 26px !important;
            font-weight: 800;
            text-align: center;
            padding-left: 20px !important;
            font-family: monospace;
            color: #0284c7 !important;
            background: #f8fafc;
        }
        .alert-msg {
            padding: 12px 16px;
            border-radius: 8px;
            font-size: 13.5px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .alert-error {
            background: #fef2f2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }
        .alert-success {
            background: #f0fdf4;
            color: #166534;
            border: 1px solid #bbf7d0;
        }
        .step-panel {
            display: none;
        }
        .step-panel.active {
            display: block;
        }
    </style>
</head>
<body>

<div class="reg-card-wrap">
    <!-- Left Info Sidebar -->
    <div class="reg-sidebar">
        <div>
            <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 20px;">
                <img src="${resource(dir: 'images', file: 'app-logo.png')}" alt="Logo" style="height: 48px; width: 48px; object-fit: contain; background: transparent; padding: 0;"/>
                <span style="font-weight: 700; font-size: 16px; letter-spacing: 0.5px;">GMS PORTAL</span>
            </div>
            <h3>Join the Network</h3>
            <p>A unified digital platform connecting money lenders and borrowers with transparency, verified identities, and automated grievance resolution.</p>

            <div class="reg-feature">
                <i class="bi bi-shield-check"></i>
                <div>
                    <h5>Verified Accounts</h5>
                    <span>Every user is authenticated via dual-channel OTP before access.</span>
                </div>
            </div>

            <div class="reg-feature">
                <i class="bi bi-person-badge"></i>
                <div>
                    <h5>Custom Role Access</h5>
                    <span>Tailored workflows for Lenders, Borrowers, or Dual-role entities.</span>
                </div>
            </div>

            <div class="reg-feature">
                <i class="bi bi-clock-history"></i>
                <div>
                    <h5>Instant Activation</h5>
                    <span>Verify your contacts and get your password setup link immediately.</span>
                </div>
            </div>
        </div>

        <div style="font-size: 12px; color: #64748b; margin-top: 24px;">
            &copy; <g:formatDate format="yyyy" date="${new Date()}"/> Money Lender Management System.
        </div>
    </div>

    <!-- Right Form Section -->
    <div class="reg-main">
        <div style="margin-bottom: 12px;">
            <a href="${createLink(uri: '/')}" style="color: #64748b; font-size: 13px; text-decoration: none; font-weight: 500;">
                <i class="bi bi-arrow-left"></i> Back to Home
            </a>
        </div>

        <!-- Alert messages -->
        <div id="alertBox" class="alert-msg alert-error" style="display: none;">
            <i class="bi bi-exclamation-circle-fill"></i>
            <span id="alertText"></span>
        </div>

        <!-- Step 1: Minimal Details (Email & Phone Number) -->
        <div id="step1" class="step-panel active">
            <h2 class="reg-title">Create an Account</h2>
            <p class="reg-subtitle">Enter both your Phone Number and Email ID. A 6-digit verification code will be dispatched to your email.</p>

            <form id="step1Form" onsubmit="handleSendOtp(event)">
                <div class="input-box">
                    <i class="bi bi-envelope"></i>
                    <input type="email" id="emailInput" placeholder="Email Address *" required autocomplete="email"/>
                </div>

                <div class="input-box">
                    <i class="bi bi-telephone"></i>
                    <input type="tel" id="mobileInput" placeholder="10-Digit Mobile Number *" maxlength="10" pattern="[0-9]{10}" required autocomplete="tel"/>
                </div>

                <button type="submit" id="btnSendOtp" class="btn-action">
                    <span>Send Verification Code</span>
                    <i class="bi bi-arrow-right"></i>
                </button>
            </form>

            <div style="margin-top: 24px; text-align: center; font-size: 13.5px; color: #64748b;">
                Already have an account? 
                <a href="${createLink(controller: 'auth', action: 'login')}" style="color: #0284c7; font-weight: 600; text-decoration: none;">Log In</a>
            </div>
        </div>

        <!-- Step 2: OTP Verification -->
        <div id="step2" class="step-panel">
            <h2 class="reg-title">Enter Verification Code</h2>
            <p class="reg-subtitle">We have sent a 6-digit code to <strong id="displayEmail"></strong>.</p>

            <form id="step2Form" onsubmit="handleVerifyOtp(event)">
                <div class="input-box">
                    <input type="text" id="otpInput" class="otp-input" placeholder="······" maxlength="6" pattern="[0-9]{6}" required autocomplete="one-time-code"/>
                </div>

                <button type="submit" id="btnVerifyOtp" class="btn-action">
                    <span>Verify Code &amp; Continue</span>
                    <i class="bi bi-check-circle"></i>
                </button>
            </form>

            <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 20px; font-size: 13px;">
                <a href="javascript:void(0)" onclick="goBackToStep1()" style="color: #64748b; text-decoration: none;">
                    <i class="bi bi-arrow-left"></i> Change Phone/Email
                </a>
                <a href="javascript:void(0)" onclick="resendOtp()" id="resendLink" style="color: #0284c7; font-weight: 600; text-decoration: none;">
                    Resend Code
                </a>
            </div>
        </div>

        <!-- Step 3: Confirmation & Set Password Link Dispatched -->
        <div id="step3" class="step-panel" style="text-align: center; padding: 20px 0;">
            <div style="width: 64px; height: 64px; background: #dcfce7; color: #16a34a; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 32px; margin: 0 auto 16px;">
                <i class="bi bi-check2"></i>
            </div>
            <h2 class="reg-title" style="color: #166534;">Verification Successful!</h2>
            <p class="reg-subtitle" style="margin-bottom: 24px; font-size: 14px; line-height: 1.6;">
                We have dispatched your secure account activation link to your email:<br/>
                <strong id="confirmedEmail" style="color: #0284c7; font-size: 15px;"></strong>.<br/><br/>
                Please open your email inbox and click the link to set your password, or click the button below.
            </p>

            <div style="margin: 20px 0;">
                <a id="btnProceedSetPassword" href="#" class="btn-action" style="display: inline-flex; align-items: center; justify-content: center; gap: 8px; text-decoration: none; max-width: 300px; margin: 0 auto;">
                    <span>Set Password Now</span>
                    <i class="bi bi-arrow-right"></i>
                </a>
            </div>

            <div style="font-size: 13px; color: #64748b; margin-top: 24px;">
                Did not receive the email? Check your spam folder or 
                <a href="javascript:void(0)" onclick="goBackToStep1()" style="color: #0284c7; font-weight: 600;">try again</a>.
            </div>
        </div>
    </div>
</div>

<script>
    var currentEmail = '';
    var currentMobile = '';
    var sendOtpUrl = '${createLink(controller: "user", action: "sendOtp")}';
    var verifyOtpUrl = '${createLink(controller: "user", action: "verifyOtpAndRegister")}';

    function showAlert(msg, isSuccess) {
        var box = document.getElementById('alertBox');
        var text = document.getElementById('alertText');
        text.innerText = msg;
        box.className = 'alert-msg ' + (isSuccess ? 'alert-success' : 'alert-error');
        box.querySelector('i').className = isSuccess ? 'bi bi-check-circle-fill' : 'bi bi-exclamation-circle-fill';
        box.style.display = 'flex';
    }

    function hideAlert() {
        document.getElementById('alertBox').style.display = 'none';
    }

    function switchStep(stepId) {
        hideAlert();
        document.querySelectorAll('.step-panel').forEach(function(p) {
            p.classList.remove('active');
        });
        document.getElementById(stepId).classList.add('active');
    }

    function handleSendOtp(e) {
        e.preventDefault();
        var email = document.getElementById('emailInput').value.trim();
        var mobile = document.getElementById('mobileInput').value.trim();

        if (!email || !mobile) {
            showAlert('Please enter both Email Address and 10-digit Mobile Number.', false);
            return;
        }

        if (!/^[0-9]{10}$/.test(mobile)) {
            showAlert('Please enter a valid 10-digit mobile number.', false);
            return;
        }

        var btn = document.getElementById('btnSendOtp');
        btn.disabled = true;
        btn.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Sending Code...';
        hideAlert();

        fetch(sendOtpUrl, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: 'email=' + encodeURIComponent(email) + '&mobile=' + encodeURIComponent(mobile)
        })
        .then(function(res) {
            return res.text().then(function(text) {
                try {
                    return JSON.parse(text);
                } catch(e) {
                    console.error('Non-JSON response:', text);
                    throw new Error('Server responded with unexpected format.');
                }
            });
        })
        .then(function(data) {
            btn.disabled = false;
            btn.innerHTML = '<span>Send Verification Code</span> <i class="bi bi-arrow-right"></i>';

            if (data.success) {
                currentEmail = email;
                currentMobile = mobile;
                document.getElementById('displayEmail').innerText = email;
                switchStep('step2');
                startResendCooldown(30);
                showAlert(data.message, true);
                setTimeout(function() {
                    document.getElementById('otpInput').focus();
                }, 300);
            } else {
                showAlert(data.message, false);
            }
        })
        .catch(function(err) {
            btn.disabled = false;
            btn.innerHTML = '<span>Send Verification Code</span> <i class="bi bi-arrow-right"></i>';
            console.error('sendOtp error:', err);
            showAlert('Unable to send code. Please make sure the server is running.', false);
        });
    }

    function handleVerifyOtp(e) {
        e.preventDefault();
        var otp = document.getElementById('otpInput').value.trim();
        if (otp.length !== 6) {
            showAlert('Please enter the complete 6-digit OTP code.', false);
            return;
        }

        var btn = document.getElementById('btnVerifyOtp');
        btn.disabled = true;
        btn.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Verifying...';
        hideAlert();

        fetch(verifyOtpUrl, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: 'email=' + encodeURIComponent(currentEmail) + '&mobile=' + encodeURIComponent(currentMobile) + '&otp=' + encodeURIComponent(otp)
        })
        .then(function(res) {
            return res.text().then(function(text) {
                try {
                    return JSON.parse(text);
                } catch(e) {
                    console.error('Non-JSON response:', text);
                    throw new Error('Server returned unexpected response.');
                }
            });
        })
        .then(function(data) {
            btn.disabled = false;
            btn.innerHTML = '<span>Verify Code &amp; Continue</span> <i class="bi bi-check-circle"></i>';

            if (data.success) {
                var emailEl = document.getElementById('confirmedEmail');
                if (emailEl) emailEl.innerText = currentEmail;

                var proceedBtn = document.getElementById('btnProceedSetPassword');
                if (proceedBtn && data.setupUrl) {
                    proceedBtn.href = data.setupUrl;
                }
                switchStep('step3');
            } else {
                showAlert(data.message, false);
            }
        })
        .catch(function(err) {
            btn.disabled = false;
            btn.innerHTML = '<span>Verify Code &amp; Continue</span> <i class="bi bi-check-circle"></i>';
            console.error('verifyOtp error:', err);
            showAlert('Verification error. Please try again or resend code.', false);
        });
    }

    var resendCooldownTimer = null;

    function startResendCooldown(seconds) {
        var link = document.getElementById('resendLink');
        if (!link) return;

        clearInterval(resendCooldownTimer);
        var remaining = seconds || 30;

        link.style.pointerEvents = 'none';
        link.style.opacity = '0.5';
        link.style.cursor = 'not-allowed';
        link.innerText = 'Resend Code in ' + remaining + 's';

        resendCooldownTimer = setInterval(function() {
            remaining--;
            if (remaining <= 0) {
                clearInterval(resendCooldownTimer);
                link.innerText = 'Resend Code';
                link.style.pointerEvents = 'auto';
                link.style.opacity = '1';
                link.style.cursor = 'pointer';
            } else {
                link.innerText = 'Resend Code in ' + remaining + 's';
            }
        }, 1000);
    }

    function resendOtp() {
        if (!currentEmail || !currentMobile) {
            switchStep('step1');
            return;
        }
        showAlert('Resending code to ' + currentEmail + '...', true);
        fetch(sendOtpUrl, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: 'email=' + encodeURIComponent(currentEmail) + '&mobile=' + encodeURIComponent(currentMobile)
        })
        .then(function(res) { return res.json(); })
        .then(function(data) {
            showAlert(data.message, data.success);
            if (data.success) {
                startResendCooldown(30);
            }
        })
        .catch(function(err) {
            console.error('resendOtp error:', err);
            showAlert('Unable to resend code. Please try again.', false);
        });
    }

    function goBackToStep1() {
        switchStep('step1');
    }
</script>

</body>
</html>
