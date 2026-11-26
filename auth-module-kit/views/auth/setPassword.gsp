<!doctype html>
<html>
<head>
    <meta name="layout" content="main"/>
    <title>Set Password | Money Lender Management System</title>
    <style>
        .setpass-wrap {
            max-width: 480px;
            margin: 60px auto;
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(15, 23, 42, 0.08);
            border: 1px solid #e2e8f0;
            padding: 40px;
        }
        .pass-header {
            text-align: center;
            margin-bottom: 28px;
        }
        .pass-header .icon-badge {
            width: 56px;
            height: 56px;
            background: #f0f7ff;
            color: #0284c7;
            border-radius: 14px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 26px;
            margin-bottom: 14px;
        }
        .pass-header h2 {
            font-size: 22px;
            font-weight: 700;
            color: #0f172a;
            margin: 0 0 6px 0;
        }
        .pass-header p {
            font-size: 13.5px;
            color: #64748b;
            margin: 0;
        }
        .input-group-custom {
            position: relative;
            margin-bottom: 20px;
        }
        .input-group-custom i.icon-prefix {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 16px;
        }
        .input-group-custom i.icon-toggle {
            position: absolute;
            right: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 17px;
            cursor: pointer;
        }
        .input-group-custom input {
            width: 100%;
            height: 48px;
            padding: 10px 42px 10px 42px;
            border: 1.5px solid #cbd5e1;
            border-radius: 10px;
            font-size: 14.5px;
            color: #0f172a;
            outline: none;
            transition: all 0.2s;
            box-sizing: border-box;
        }
        .input-group-custom input:focus {
            border-color: #0284c7;
            box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.15);
        }
        .btn-submit {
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
        .btn-submit:hover {
            background: #0369a1;
        }
        .verified-badge {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 10px 14px;
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 24px;
            font-size: 13px;
            color: #334155;
        }
    </style>
</head>
<body>

<div class="setpass-wrap">
    <div class="pass-header">
        <div class="icon-badge">
            <i class="bi bi-shield-lock"></i>
        </div>
        <h2>Create Your Password</h2>
        <p>Set a secure password to activate your GMS account.</p>
    </div>

    <div class="verified-badge">
        <i class="bi bi-check-circle-fill" style="color: #16a34a; font-size: 16px;"></i>
        <div>
            <div style="font-size: 11px; color: #64748b; font-weight: 600; text-transform: uppercase;">Verified Account</div>
            <strong>${user?.email ?: user?.username}</strong>
        </div>
    </div>

    <g:if test="${flash.error}">
        <div style="padding: 10px 14px; background: #fef2f2; border: 1px solid #fecaca; border-radius: 8px; color: #991b1b; font-size: 13px; margin-bottom: 20px;">
            <i class="bi bi-exclamation-circle"></i> ${flash.error}
        </div>
    </g:if>

    <g:form controller="auth" action="saveNewPassword" method="POST">
        <input type="hidden" name="token" value="${token}"/>

        <div class="input-group-custom">
            <i class="bi bi-lock icon-prefix"></i>
            <input type="password" id="newPass" name="password" placeholder="New Password (min 8 chars) *" minlength="8" required/>
            <i class="bi bi-eye icon-toggle" id="togglePass1" onclick="togglePass('newPass', 'togglePass1')"></i>
        </div>

        <div class="input-group-custom">
            <i class="bi bi-lock-fill icon-prefix"></i>
            <input type="password" id="confirmPass" name="confirmPassword" placeholder="Confirm Password *" minlength="8" required/>
            <i class="bi bi-eye icon-toggle" id="togglePass2" onclick="togglePass('confirmPass', 'togglePass2')"></i>
        </div>

        <div style="font-size: 12px; color: #64748b; margin-bottom: 24px;">
            <i class="bi bi-info-circle"></i> Password must contain at least 8 characters.
        </div>

        <button type="submit" class="btn-submit">
            <span>Set Password &amp; Continue</span>
            <i class="bi bi-arrow-right"></i>
        </button>
    </g:form>
</div>

<script>
    function togglePass(inputId, iconId) {
        var input = document.getElementById(inputId);
        var icon = document.getElementById(iconId);
        if (input.type === 'password') {
            input.type = 'text';
            icon.className = 'bi bi-eye-slash icon-toggle';
        } else {
            input.type = 'password';
            icon.className = 'bi bi-eye icon-toggle';
        }
    }
</script>

</body>
</html>
