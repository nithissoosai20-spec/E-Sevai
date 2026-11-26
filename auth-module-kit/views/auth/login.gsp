<!doctype html>
<html>
<head>
    <meta name="layout" content="main"/>
    <title>Login | Money Lender Management System</title>
</head>
<body>

<div class="login-viewport-wrap">
    <div class="login-card-compact">
        <div style="display: flex; justify-content: flex-start; margin-bottom: 12px;">
            <a href="javascript:history.length > 1 ? history.back() : window.location.href='${createLink(uri: '/')}'" class="subpage-back-btn" style="padding: 6px 14px; font-size: 12.5px;">
                <i class="bi bi-arrow-left"></i> Go Back
            </a>
        </div>
        <div style="display: flex; justify-content: center; margin-bottom: 14px;">
            <img src="${resource(dir: 'images', file: 'app-logo.png')}" alt="Logo" style="height: 68px; width: 68px; object-fit: contain; background: transparent; padding: 0;"/>
        </div>
        <h1>Welcome Back</h1>
        <p class="subtitle">Login to your Money Lender account</p>

        <g:form controller="auth" action="authenticate" method="POST">
            <g:if test="${params.timeout == 'inactivity'}">
                <input type="hidden" name="fromInactivity" value="true"/>
                <input type="hidden" name="timeoutUid" value="${params.uid ?: ''}"/>
            </g:if>
            <div class="custom-input-group">
                <i class="bi bi-person input-icon"></i>
                <input type="text" name="identifier" value="${params.user ?: ''}" placeholder="Username / Email" required autofocus autocomplete="username"/>
            </div>

            <div class="custom-input-group">
                <i class="bi bi-lock input-icon"></i>
                <input type="password" id="loginPasswordField" name="password" placeholder="Password" required autocomplete="current-password"/>
                <i class="bi bi-eye input-toggle" id="loginToggleBtn" onclick="togglePassword('loginPasswordField', 'loginToggleBtn')"></i>
            </div>

            <div class="form-options-row">
                <label>
                    <input type="checkbox" name="rememberMe" value="true"/> Remember me
                </label>
                <g:link controller="auth" action="forgotPassword" style="color: #0076fe; text-decoration: none; font-weight: 600;">Forgot Password?</g:link>
            </div>

            <button type="submit" class="btn-login-submit">
                Login &nbsp;<i class="bi bi-arrow-right"></i>
            </button>

            <div class="card-bottom-link">
                Don't have an account? <g:link controller="user" action="register">Register</g:link>
            </div>
        </g:form>
    </div>
</div>

<script>
function togglePassword(inputId, iconId) {
    var field = document.getElementById(inputId);
    var icon = document.getElementById(iconId);
    if (field.type === 'password') {
        field.type = 'text';
        icon.classList.remove('bi-eye');
        icon.classList.add('bi-eye-slash');
    } else {
        field.type = 'password';
        icon.classList.remove('bi-eye-slash');
        icon.classList.add('bi-eye');
    }
}
</script>

</body>
</html>
