<!doctype html>
<html>
<head>
    <meta name="layout" content="main"/>
    <title>Account Settings | Money Lender Management System</title>
    <style>
        html body .app-main-canvas {
            overflow-y: hidden !important;
            overflow-x: hidden !important;
        }

        .settings-page-wrapper {
            height: 100%;
            max-height: 100%;
            width: 100%;
            max-width: 1680px;
            margin: 0 auto;
            padding: 6px 16px 8px;
            box-sizing: border-box;
            display: flex;
            flex-direction: column;
            gap: 6px;
            overflow: hidden;
        }

        .settings-header-bar {
            flex-shrink: 0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
        }

        .settings-title-group {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .subpage-back-arrow-btn {
            width: 34px;
            height: 34px;
            border-radius: 8px;
            background: #0c1e38;
            border: 1px solid #16325c;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            color: #cbd5e1;
            text-decoration: none;
            font-size: 16px;
            transition: all 0.2s ease;
            flex-shrink: 0;
        }

        .subpage-back-arrow-btn:hover {
            background: rgba(37, 99, 235, 0.2);
            border-color: #2563eb;
            color: #ffffff;
        }

        .settings-title-icon {
            width: 36px;
            height: 36px;
            border-radius: 10px;
            background: rgba(37, 99, 235, 0.15);
            border: 1px solid rgba(37, 99, 235, 0.35);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            color: #38bdf8;
            font-size: 19px;
            flex-shrink: 0;
        }

        /* Segmented Tabs Switcher */
        .settings-tabs-nav {
            display: inline-flex;
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 9px;
            padding: 3px;
            gap: 4px;
        }

        .settings-tab-btn {
            background: transparent;
            border: none;
            color: #94a3b8;
            padding: 6px 16px;
            border-radius: 7px;
            font-size: 12.5px;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s ease;
            text-decoration: none;
        }

        .settings-tab-btn:hover {
            color: #ffffff;
        }

        .settings-tab-btn.active {
            background: #2563eb;
            color: #ffffff;
            box-shadow: 0 2px 8px rgba(37, 99, 235, 0.4);
        }

        .settings-breadcrumb {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            background: #0c1e38;
            border: 1px solid #16325c;
            padding: 5px 12px;
            border-radius: 7px;
            font-size: 12px;
            color: #94a3b8;
        }

        .settings-breadcrumb a {
            color: #38bdf8;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .settings-breadcrumb span.active {
            color: #ffffff;
            font-weight: 600;
        }

        /* Tab Content Containers */
        .tab-content-panel {
            display: flex;
            flex-direction: column;
            gap: 6px;
            width: 100%;
            flex: 1;
            min-height: 0;
            overflow: hidden;
            padding-right: 0;
        }

        /* Settings Cards */
        .settings-card {
            background: #0c1e38;
            border: 1px solid #16325c;
            border-radius: 10px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
            padding: 8px 14px;
            box-sizing: border-box;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .settings-card.card-flex {
            /* Natural content height */
        }

        .settings-card-header {
            flex-shrink: 0;
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 2px;
            padding-bottom: 4px;
            border-bottom: 1px solid #16325c;
        }

        .settings-card-header i {
            color: #38bdf8;
            font-size: 14px;
        }

        .settings-card-title {
            font-size: 13px;
            font-weight: 700;
            color: #ffffff;
            line-height: 1.2;
        }

        .settings-card-sub {
            font-size: 10.5px;
            color: #94a3b8;
            margin-left: 6px;
        }

        /* Two-Column Grid Row */
        .settings-2col-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 8px;
            align-content: start;
        }

        /* Form Field Rows */
        .settings-field-row {
            display: grid;
            grid-template-columns: 110px 1fr;
            align-items: center;
            gap: 8px;
        }

        .settings-field-row label {
            font-size: 11px;
            font-weight: 600;
            color: #cbd5e1;
            white-space: nowrap;
        }

        .settings-field-row label span.req {
            color: #f87171;
            margin-left: 2px;
        }

        .settings-field-row input,
        .settings-field-row select {
            width: 100%;
            height: 27px;
            background: #071324 !important;
            border: 1px solid #16325c !important;
            border-radius: 5px;
            color: #ffffff !important;
            padding: 0 8px;
            font-size: 11.5px;
            outline: none;
            box-sizing: border-box;
            color-scheme: dark;
            transition: all 0.2s ease;
        }

        .settings-field-row input::placeholder {
            color: #64748b;
        }

        .settings-field-row input:focus,
        .settings-field-row select:focus {
            border-color: #2563eb !important;
            background: #091a33 !important;
            box-shadow: 0 0 0 2px rgba(37, 99, 235, 0.25);
        }

        .settings-field-row select option {
            background: #0c1e38 !important;
            color: #ffffff !important;
        }

        .input-upload-group {
            display: flex;
            align-items: center;
            gap: 6px;
            width: 100%;
        }

        .input-upload-group input {
            flex: 1;
            min-width: 0;
            height: 38px;
            background: #071324 !important;
            border: 1px solid #16325c !important;
            border-radius: 7px;
            color: #ffffff !important;
            padding: 0 12px;
            font-size: 12.5px;
            outline: none;
            box-sizing: border-box;
            color-scheme: dark;
            transition: all 0.2s ease;
        }

        .input-upload-group input::placeholder {
            color: #64748b;
        }

        .input-upload-group input:focus {
            border-color: #2563eb !important;
            background: #091a33 !important;
            box-shadow: 0 0 0 2px rgba(37, 99, 235, 0.25);
        }

        .input-eye-wrap {
            position: relative;
            width: 100%;
        }

        .input-eye-wrap input {
            width: 100%;
            height: 27px;
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 5px;
            color: #ffffff;
            padding: 0 28px 0 8px;
            font-size: 11.5px;
            outline: none;
            box-sizing: border-box;
            color-scheme: dark;
            transition: all 0.2s ease;
        }

        .input-eye-wrap input:focus {
            border-color: #2563eb;
            background: #091a33;
            box-shadow: 0 0 0 2px rgba(37, 99, 235, 0.25);
        }

        .input-eye-wrap .eye-toggle-btn {
            position: absolute;
            right: 6px;
            top: 50%;
            transform: translateY(-50%);
            background: transparent;
            border: none;
            color: #94a3b8;
            cursor: pointer;
            font-size: 12px;
            padding: 0;
        }

        .input-eye-wrap .eye-toggle-btn:hover {
            color: #38bdf8;
        }

        /* Policy Alert Box */
        .password-policy-box {
            background: rgba(37, 99, 235, 0.1);
            border: 1px solid rgba(37, 99, 235, 0.25);
            border-radius: 5px;
            padding: 3px 8px;
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 10.5px;
            color: #93c5fd;
            margin-top: 2px;
        }

        /* Switch Toggle */
        .switch-toggle-wrap {
            display: flex;
            align-items: center;
            gap: 10px;
            cursor: pointer;
        }

        .switch-toggle {
            position: relative;
            width: 38px;
            height: 20px;
            display: inline-block;
        }

        .switch-toggle input {
            opacity: 0;
            width: 0;
            height: 0;
        }

        .switch-slider {
            position: absolute;
            cursor: pointer;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background-color: #1e3a5f;
            border: 1px solid #16325c;
            transition: 0.25s;
            border-radius: 20px;
        }

        .switch-slider:before {
            position: absolute;
            content: "";
            height: 14px;
            width: 14px;
            left: 2px;
            bottom: 2px;
            background-color: #ffffff;
            transition: 0.25s;
            border-radius: 50%;
        }

        .switch-toggle input:checked + .switch-slider {
            background-color: #2563eb;
            border-color: #2563eb;
        }

        .switch-toggle input:checked + .switch-slider:before {
            transform: translateX(18px);
        }

        /* Active Sessions Table */
        .sessions-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 11px;
            text-align: left;
        }

        .sessions-table th {
            color: #94a3b8;
            font-weight: 600;
            padding: 4px 8px;
            border-bottom: 1px solid #16325c;
            font-size: 10.5px;
        }

        .sessions-table td {
            color: #cbd5e1;
            padding: 4px 8px;
            border-bottom: 1px solid rgba(22, 50, 92, 0.4);
            vertical-align: middle;
        }

        .sessions-table tr:last-child td {
            border-bottom: none;
        }

        /* Action Bar */
        .settings-action-bar {
            flex-shrink: 0;
            background: #0c1e38;
            border: 1px solid #16325c;
            border-radius: 8px;
            padding: 5px 14px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 8px;
            box-sizing: border-box;
        }

        .btn-action-primary {
            background: linear-gradient(135deg, #1d4ed8 0%, #2563eb 100%);
            color: #ffffff;
            border: none;
            padding: 4px 16px;
            height: 27px;
            border-radius: 5px;
            font-size: 11.5px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            box-shadow: 0 2px 8px rgba(37, 99, 235, 0.35);
            transition: all 0.2s ease;
        }

        .btn-action-primary:hover {
            background: linear-gradient(135deg, #1e40af 0%, #1d4ed8 100%);
            transform: translateY(-1px);
        }

        .btn-action-danger {
            background: rgba(239, 68, 68, 0.1);
            color: #f87171;
            border: 1px solid rgba(239, 68, 68, 0.4);
            padding: 4px 14px;
            height: 27px;
            border-radius: 5px;
            font-size: 11px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s ease;
        }

        .btn-action-danger:hover {
            background: #ef4444;
            color: #ffffff;
        }

        /* Interactive Choice Cards (Dashboard Layout & Theme) */
        .choice-cards-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 8px;
        }

        .choice-card-item {
            border: 1px solid #16325c;
            background: #071324;
            border-radius: 6px;
            padding: 6px 10px;
            min-height: 48px;
            box-sizing: border-box;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s ease;
            position: relative;
        }

        .choice-card-item:hover {
            border-color: #2563eb;
            background: #091a33;
            transform: translateY(-1px);
        }

        .choice-card-item.selected {
            border-color: #38bdf8;
            background: rgba(37, 99, 235, 0.18);
            box-shadow: 0 0 0 1.5px #2563eb;
        }

        .choice-card-item input[type="radio"] {
            margin-top: 0;
            accent-color: #2563eb;
            cursor: pointer;
            flex-shrink: 0;
            width: 14px;
            height: 14px;
        }

        /* Notification Checkbox Rows */
        .notif-checkbox-list {
            display: flex;
            flex-direction: column;
            gap: 3px;
        }

        .notif-checkbox-item {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 11px;
            color: #cbd5e1;
            cursor: pointer;
            padding: 3px 8px;
            border-radius: 5px;
            background: rgba(7, 19, 36, 0.45);
            border: 1px solid rgba(22, 50, 92, 0.55);
            transition: all 0.15s ease;
        }

        .notif-checkbox-item:hover {
            border-color: rgba(56, 189, 248, 0.4);
            background: rgba(12, 30, 56, 0.7);
            color: #ffffff;
        }

        .notif-checkbox-item input[type="checkbox"] {
            width: 14px;
            height: 14px;
            accent-color: #2563eb;
            cursor: pointer;
            flex-shrink: 0;
        }

        .doc-upload-btn {
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 7px;
            padding: 0 14px;
            height: 38px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            color: #38bdf8;
            font-size: 11.5px;
            font-weight: 600;
            cursor: pointer;
            flex-shrink: 0;
            transition: all 0.2s ease;
            box-sizing: border-box;
            white-space: nowrap;
        }

        .doc-upload-btn:hover {
            background: rgba(37, 99, 235, 0.25);
            border-color: #2563eb;
            color: #ffffff;
        }

        .doc-status-display {
            font-size: 10.5px;
            line-height: 1.2;
            margin-top: 2px;
        }

        .doc-badge-success {
            color: #34d399;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .doc-badge-pending {
            color: #38bdf8;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .doc-link {
            color: #60a5fa;
            text-decoration: underline;
            margin-left: 2px;
        }
    </style>
</head>
<body>

<div class="settings-page-wrapper">

    <!-- Top Header Bar with Segmented Tabs -->
    <div class="settings-header-bar">
        <div class="settings-title-group">
            <a href="${createLink(uri: '/dashboard')}" class="subpage-back-arrow-btn" title="Back to Dashboard">
                <i class="bi bi-arrow-left"></i>
            </a>
            <span class="settings-title-icon">
                <i class="bi bi-gear-fill"></i>
            </span>
            <div>
                <h1 style="font-size: 20px; font-weight: 700; color: #ffffff; margin: 0; line-height: 1.2;">Account Settings</h1>
                <p style="font-size: 12px; color: #94a3b8; margin: 2px 0 0;">Manage your account security, login activity and access preferences.</p>
            </div>
        </div>

        <!-- Center Tabs Navigation -->
        <div class="settings-tabs-nav">
            <a href="javascript:void(0)" onclick="switchSettingsTab('security')" class="settings-tab-btn ${activeTab != 'preferences' ? 'active' : ''}" id="tabBtnSecurity">
                <i class="bi bi-shield-lock-fill"></i> Security & Access
            </a>
            <a href="javascript:void(0)" onclick="switchSettingsTab('preferences')" class="settings-tab-btn ${activeTab == 'preferences' ? 'active' : ''}" id="tabBtnPreferences">
                <i class="bi bi-sliders"></i> Preferences & Display
            </a>
        </div>

        <div class="settings-breadcrumb">
            <a href="${createLink(uri: '/')}"><i class="bi bi-house-door-fill"></i></a>
            <span>&gt;</span>
            <span class="active">Settings</span>
        </div>
    </div>

    <!-- ========================================================================= -->
    <!-- TAB 1: SECURITY & ACCESS (Matches Image 1) -->
    <!-- ========================================================================= -->
    <div class="tab-content-panel" id="panelSecurity" style="${activeTab != 'preferences' && activeTab != 'business' ? 'display: flex;' : 'display: none;'}">

        <!-- Row 1: Change Password & Two-Factor Authentication -->
        <div class="settings-2col-row">

            <!-- Card 1: Change Password -->
            <div class="settings-card card-flex">
                <div class="settings-card-header">
                    <i class="bi bi-key-fill"></i>
                    <span class="settings-card-title">Change Password</span>
                    <span class="settings-card-sub">Update password to keep account secure</span>
                </div>

                <form action="${createLink(controller: 'user', action: 'changePassword')}" method="POST" style="display: flex; flex-direction: column; gap: 6px;">
                    <div style="display: flex; flex-direction: column; gap: 5px;">
                        <div class="settings-field-row">
                            <label>Current Password <span class="req">*</span></label>
                            <div class="input-eye-wrap">
                                <input type="password" name="currentPassword" id="currPwdInput" placeholder="Enter current password" required/>
                                <button type="button" class="eye-toggle-btn" onclick="togglePwdVisibility('currPwdInput', this)">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                        </div>

                        <div class="settings-field-row">
                            <label>New Password <span class="req">*</span></label>
                            <div class="input-eye-wrap">
                                <input type="password" name="newPassword" id="newPwdInput" placeholder="Enter new password" required/>
                                <button type="button" class="eye-toggle-btn" onclick="togglePwdVisibility('newPwdInput', this)">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                        </div>

                        <div class="settings-field-row">
                            <label>Confirm Password <span class="req">*</span></label>
                            <div class="input-eye-wrap">
                                <input type="password" name="confirmPassword" id="confPwdInput" placeholder="Confirm new password" required/>
                                <button type="button" class="eye-toggle-btn" onclick="togglePwdVisibility('confPwdInput', this)">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                        </div>
                    </div>

                    <div style="display: flex; align-items: center; justify-content: space-between; margin-top: 2px;">
                        <div class="password-policy-box" style="margin-top: 0; flex: 1; margin-right: 8px;">
                            <i class="bi bi-info-circle-fill" style="color: #38bdf8;"></i>
                            <span>Min 8 chars, uppercase, lowercase, number &amp; symbol.</span>
                        </div>
                        <button type="submit" class="btn-action-primary" style="flex-shrink: 0;">
                            <i class="bi bi-shield-lock"></i> Update Password
                        </button>
                    </div>
                </form>
            </div>

            <!-- Card 2: Two-Factor Authentication (2FA) -->
            <div class="settings-card card-flex">
                <div class="settings-card-header">
                    <i class="bi bi-shield-check"></i>
                    <span class="settings-card-title">Two-Factor Authentication (2FA)</span>
                    <span class="settings-card-sub">Add extra security layer</span>
                </div>

                <form action="${createLink(controller: 'user', action: 'saveSecuritySettings')}" method="POST" id="form2FA" style="display: flex; flex-direction: column; gap: 6px;">
                    <div style="display: flex; align-items: center; gap: 14px; flex: 1;">
                        <!-- Vector Graphic Illustration -->
                        <div style="width: 50px; height: 60px; border-radius: 8px; background: rgba(37, 99, 235, 0.12); border: 1px solid rgba(37, 99, 235, 0.3); display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                            <svg width="34" height="44" viewBox="0 0 55 70" fill="none">
                                <rect x="5" y="2" width="45" height="66" rx="8" stroke="#38bdf8" stroke-width="2.5" fill="#071324"/>
                                <rect x="22" y="6" width="11" height="2.5" rx="1.2" fill="#38bdf8"/>
                                <path d="M27.5 20 C22 22 17 26 17 34 C17 44 27.5 50 27.5 50 C27.5 50 38 44 38 34 C38 26 33 22 27.5 20 Z" fill="#2563eb" fill-opacity="0.25" stroke="#38bdf8" stroke-width="2"/>
                                <path d="M24 35 L27 38 L32 31" stroke="#34d399" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>
                                <circle cx="27.5" cy="59" r="2.5" fill="#38bdf8"/>
                            </svg>
                        </div>

                        <!-- 2FA Controls -->
                        <div style="flex: 1; display: flex; flex-direction: column; gap: 6px;">
                            <div style="display: flex; align-items: center; justify-content: space-between;">
                                <div>
                                    <h4 style="font-size: 12.5px; font-weight: 700; color: #ffffff; margin: 0;">Enable Two-Factor Authentication</h4>
                                    <p style="font-size: 10.5px; color: #94a3b8; margin: 2px 0 0;">Receive One-Time Password (OTP) during login.</p>
                                </div>
                                <label class="switch-toggle">
                                    <input type="checkbox" name="twoFactorEnabled" ${user?.twoFactorEnabled ? 'checked' : ''} onchange="document.getElementById('form2FA').submit();"/>
                                    <span class="switch-slider"></span>
                                </label>
                            </div>

                            <div style="border-top: 1px solid #16325c; padding-top: 6px; margin-top: 2px;">
                                <div style="font-size: 10.5px; font-weight: 600; color: #cbd5e1; margin-bottom: 4px;">OTP Delivery Method:</div>
                                <div style="display: flex; align-items: center; gap: 14px; font-size: 11px; color: #cbd5e1;">
                                    <label style="display: flex; align-items: center; gap: 5px; cursor: pointer;">
                                        <input type="radio" name="twoFactorMethod" value="EMAIL" ${user?.twoFactorMethod != 'MOBILE' ? 'checked' : ''} onchange="document.getElementById('form2FA').submit();"/>
                                        <span>Email (${user?.email ?: 'admin@gms.in'})</span>
                                    </label>
                                    <label style="display: flex; align-items: center; gap: 5px; cursor: pointer;">
                                        <input type="radio" name="twoFactorMethod" value="MOBILE" ${user?.twoFactorMethod == 'MOBILE' ? 'checked' : ''} onchange="document.getElementById('form2FA').submit();"/>
                                        <span>Mobile (${user?.mobile ? '+91 ' + user.mobile : '+91 98765 43210'})</span>
                                    </label>
                                </div>
                            </div>
                        </div>
                    </div>
                </form>
            </div>

        </div>

        <!-- Row 2: Active Sessions & Login Alerts -->
        <div class="settings-2col-row">

            <!-- Card 3: Active Sessions -->
            <div class="settings-card card-flex">
                <div class="settings-card-header">
                    <i class="bi bi-display"></i>
                    <span class="settings-card-title">Active Sessions</span>
                    <span class="settings-card-sub">Devices currently logged into this account</span>
                </div>

                <div style="display: flex; flex-direction: column;">
                    <table class="sessions-table">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Device / Browser</th>
                                <th>Location (IP)</th>
                                <th>Last Active</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td>1</td>
                                <td><i class="bi bi-laptop" style="color: #38bdf8; margin-right: 4px;"></i> Windows • Chrome <span style="font-size: 9.5px; color: #38bdf8;">(This Device)</span></td>
                                <td>Chennai, IN <span style="font-size: 10px; color: #94a3b8;">(${request.remoteAddr ?: '103.122.45.67'})</span></td>
                                <td>Today, Active</td>
                                <td><span style="background: rgba(16, 185, 129, 0.15); color: #34d399; padding: 2px 7px; border-radius: 999px; font-size: 10.5px; font-weight: 700;">Active</span></td>
                                <td>—</td>
                            </tr>
                            <tr>
                                <td>2</td>
                                <td><i class="bi bi-phone" style="color: #60a5fa; margin-right: 4px;"></i> Android • Chrome</td>
                                <td>Coimbatore, IN <span style="font-size: 10px; color: #94a3b8;">(223.178.32.10)</span></td>
                                <td>${new java.text.SimpleDateFormat('dd MMM yyyy, hh:mm a').format(new Date(System.currentTimeMillis() - 7200000))}</td>
                                <td><span style="background: rgba(16, 185, 129, 0.15); color: #34d399; padding: 2px 7px; border-radius: 999px; font-size: 10.5px; font-weight: 700;">Active</span></td>
                                <td>
                                    <a href="${createLink(uri: '/logout')}" class="btn-action-danger" style="padding: 2px 8px; font-size: 10.5px; text-decoration: none;">
                                        <i class="bi bi-box-arrow-right"></i> Sign Out
                                    </a>
                                </td>
                            </tr>
                            <tr>
                                <td>3</td>
                                <td><i class="bi bi-laptop" style="color: #94a3b8; margin-right: 4px;"></i> Windows • Edge</td>
                                <td>Bangalore, IN <span style="font-size: 10px; color: #94a3b8;">(49.206.18.44)</span></td>
                                <td>${new java.text.SimpleDateFormat('dd MMM yyyy, hh:mm a').format(new Date(System.currentTimeMillis() - 86400000))}</td>
                                <td><span style="background: rgba(148, 163, 184, 0.15); color: #94a3b8; padding: 2px 7px; border-radius: 999px; font-size: 10.5px; font-weight: 700;">Expired</span></td>
                                <td>—</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Card 4: Login Alerts -->
            <div class="settings-card card-flex">
                <div class="settings-card-header">
                    <i class="bi bi-envelope-exclamation-fill"></i>
                    <span class="settings-card-title">Login Alerts</span>
                    <span class="settings-card-sub">Notifications for important account activities</span>
                </div>

                <form action="${createLink(controller: 'user', action: 'saveSecuritySettings')}" method="POST" id="formLoginAlerts" style="display: flex; flex-direction: column; gap: 4px;">
                    <!-- Alert 1 -->
                    <div style="display: flex; align-items: center; justify-content: space-between; padding: 4px 0; border-bottom: 1px solid rgba(22, 50, 92, 0.4);">
                        <div style="display: flex; align-items: center; gap: 8px;">
                            <i class="bi bi-bell-fill" style="color: #38bdf8; font-size: 14px;"></i>
                            <div>
                                <h5 style="font-size: 12px; font-weight: 700; color: #ffffff; margin: 0;">New Login Alert</h5>
                                <p style="font-size: 10.5px; color: #94a3b8; margin: 1px 0 0;">Notify me when accessed from a new device.</p>
                            </div>
                        </div>
                        <label class="switch-toggle">
                            <input type="checkbox" name="alertNewLogin" ${user?.alertNewLogin != false ? 'checked' : ''} onchange="document.getElementById('formLoginAlerts').submit();"/>
                            <span class="switch-slider"></span>
                        </label>
                    </div>

                    <!-- Alert 2 -->
                    <div style="display: flex; align-items: center; justify-content: space-between; padding: 4px 0; border-bottom: 1px solid rgba(22, 50, 92, 0.4);">
                        <div style="display: flex; align-items: center; gap: 8px;">
                            <i class="bi bi-geo-alt-fill" style="color: #38bdf8; font-size: 14px;"></i>
                            <div>
                                <h5 style="font-size: 12px; font-weight: 700; color: #ffffff; margin: 0;">Location Change Alert</h5>
                                <p style="font-size: 10.5px; color: #94a3b8; margin: 1px 0 0;">Notify me on logins from different cities or IPs.</p>
                            </div>
                        </div>
                        <label class="switch-toggle">
                            <input type="checkbox" name="alertLocationChange" ${user?.alertLocationChange != false ? 'checked' : ''} onchange="document.getElementById('formLoginAlerts').submit();"/>
                            <span class="switch-slider"></span>
                        </label>
                    </div>

                    <!-- Alert 3 -->
                    <div style="display: flex; align-items: center; justify-content: space-between; padding: 4px 0;">
                        <div style="display: flex; align-items: center; gap: 8px;">
                            <i class="bi bi-key-fill" style="color: #38bdf8; font-size: 14px;"></i>
                            <div>
                                <h5 style="font-size: 12px; font-weight: 700; color: #ffffff; margin: 0;">Password Change Alert</h5>
                                <p style="font-size: 10.5px; color: #94a3b8; margin: 1px 0 0;">Notify me immediately when password changes.</p>
                            </div>
                        </div>
                        <label class="switch-toggle">
                            <input type="checkbox" name="alertPasswordChange" ${user?.alertPasswordChange != false ? 'checked' : ''} onchange="document.getElementById('formLoginAlerts').submit();"/>
                            <span class="switch-slider"></span>
                        </label>
                    </div>
                </form>
            </div>

        </div>

        <!-- Row 3: Account Deactivation Footer Card -->
        <div class="settings-action-bar" style="border: 1px solid rgba(239, 68, 68, 0.35); background: rgba(239, 68, 68, 0.05); padding: 5px 14px;">
            <div style="display: flex; align-items: center; gap: 8px;">
                <i class="bi bi-person-x-fill" style="color: #f87171; font-size: 16px;"></i>
                <div>
                    <h5 style="font-size: 12px; font-weight: 700; color: #ffffff; margin: 0;">Account Deactivation</h5>
                    <p style="font-size: 10.5px; color: #94a3b8; margin: 1px 0 0;">Temporarily disable your account. You can reactivate it later by contacting the administrator.</p>
                </div>
            </div>

            <form action="${createLink(controller: 'user', action: 'deactivateAccount')}" method="POST" onsubmit="return confirm('Are you sure you want to deactivate your account? You will be logged out immediately.');">
                <button type="submit" class="btn-action-danger">
                    <i class="bi bi-power"></i> Deactivate Account
                </button>
            </form>
        </div>

    </div>

    <!-- ========================================================================= -->
    <!-- TAB 2: PREFERENCES & DISPLAY (Matches Image 2) -->
    <!-- ========================================================================= -->
    <div class="tab-content-panel" id="panelPreferences" style="${activeTab == 'preferences' ? 'display: flex;' : 'display: none;'}">

        <form action="${createLink(controller: 'user', action: 'savePreferences')}" method="POST" id="preferencesForm" style="display: flex; flex-direction: column; gap: 6px;">

            <!-- Row 1: Email Notifications & SMS Notifications -->
            <div class="settings-2col-row">

                <!-- Card 1: Email Notifications -->
                <div class="settings-card card-flex">
                    <div class="settings-card-header">
                        <i class="bi bi-envelope-fill"></i>
                        <span class="settings-card-title">Email Notifications</span>
                        <span class="settings-card-sub">Choose which email updates you receive</span>
                    </div>

                    <div style="flex: 1; display: flex; align-items: center; gap: 12px;">
                        <div class="notif-checkbox-list" style="flex: 1;">
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifEmailGrievance" ${user?.notifEmailGrievance != false ? 'checked' : ''}/>
                                <span>Grievance status updates</span>
                            </label>
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifEmailSubmissions" ${user?.notifEmailSubmissions != false ? 'checked' : ''}/>
                                <span>New grievance submissions</span>
                            </label>
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifEmailSecurity" ${user?.notifEmailSecurity != false ? 'checked' : ''}/>
                                <span>Account and security alerts</span>
                            </label>
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifEmailAnnouncements" ${user?.notifEmailAnnouncements != false ? 'checked' : ''}/>
                                <span>System announcements and maintenance</span>
                            </label>
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifEmailReports" ${user?.notifEmailReports != false ? 'checked' : ''}/>
                                <span>Reports and periodic summaries</span>
                            </label>
                        </div>

                        <!-- Mail Illustration -->
                        <div style="width: 50px; height: 60px; border-radius: 8px; background: rgba(37, 99, 235, 0.12); border: 1px solid rgba(37, 99, 235, 0.3); display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                            <svg width="34" height="34" viewBox="0 0 60 60" fill="none">
                                <rect x="5" y="15" width="50" height="35" rx="6" stroke="#38bdf8" stroke-width="2.5" fill="#071324"/>
                                <path d="M6 17 L30 33 L54 17" stroke="#38bdf8" stroke-width="2.5"/>
                                <circle cx="44" cy="18" r="9" fill="#2563eb" stroke="#071324" stroke-width="2"/>
                                <path d="M44 14 C42.5 14 41.5 15 41.5 16.5 C41.5 19 40 19.5 40 20.5 L48 20.5 C48 19.5 46.5 19 46.5 16.5 C46.5 15 45.5 14 44 14 Z" fill="#ffffff"/>
                                <circle cx="44" cy="22" r="1" fill="#ffffff"/>
                            </svg>
                        </div>
                    </div>
                </div>

                <!-- Card 2: SMS Notifications -->
                <div class="settings-card card-flex">
                    <div class="settings-card-header">
                        <i class="bi bi-chat-dots-fill"></i>
                        <span class="settings-card-title">SMS Notifications</span>
                        <span class="settings-card-sub">Choose SMS alerts for your mobile</span>
                    </div>

                    <div style="flex: 1; display: flex; align-items: center; gap: 12px;">
                        <div class="notif-checkbox-list" style="flex: 1;">
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifSmsGrievance" ${user?.notifSmsGrievance != false ? 'checked' : ''}/>
                                <span>Grievance status updates</span>
                            </label>
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifSmsAlerts" ${user?.notifSmsAlerts != false ? 'checked' : ''}/>
                                <span>Important alerts (verification, login)</span>
                            </label>
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifSmsReminders" ${user?.notifSmsReminders != false ? 'checked' : ''}/>
                                <span>Reminders and due actions</span>
                            </label>
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifSmsRepayments" ${user?.notifSmsRepayments != false ? 'checked' : ''}/>
                                <span>Repayment schedules &amp; overdue notices</span>
                            </label>
                            <label class="notif-checkbox-item">
                                <input type="checkbox" name="notifSmsAnnouncements" ${user?.notifSmsAnnouncements ? 'checked' : ''}/>
                                <span>System announcements</span>
                            </label>
                        </div>

                        <!-- SMS Phone Illustration -->
                        <div style="width: 50px; height: 60px; border-radius: 8px; background: rgba(37, 99, 235, 0.12); border: 1px solid rgba(37, 99, 235, 0.3); display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                            <svg width="32" height="42" viewBox="0 0 55 70" fill="none">
                                <rect x="8" y="5" width="40" height="60" rx="8" stroke="#38bdf8" stroke-width="2.5" fill="#071324"/>
                                <rect x="23" y="9" width="10" height="2.5" rx="1.2" fill="#38bdf8"/>
                                <rect x="13" y="18" width="30" height="28" rx="6" fill="#2563eb" fill-opacity="0.2" stroke="#38bdf8" stroke-width="1.5"/>
                                <text x="28" y="36" fill="#38bdf8" font-size="11" font-weight="bold" text-anchor="middle" font-family="sans-serif">SMS</text>
                                <circle cx="28" cy="57" r="2.5" fill="#38bdf8"/>
                            </svg>
                        </div>
                    </div>
                </div>

            </div>

            <!-- Row 2: Dashboard Layout & Theme Selection -->
            <div class="settings-2col-row">

                <!-- Card 3: Dashboard Layout -->
                <div class="settings-card card-flex">
                    <div class="settings-card-header">
                        <i class="bi bi-grid-fill"></i>
                        <span class="settings-card-title">Dashboard Layout</span>
                        <span class="settings-card-sub">Choose statistics layout</span>
                    </div>

                    <div style="flex: 1; display: flex; align-items: center;">
                        <div class="choice-cards-grid" style="width: 100%;">
                            <!-- Card View -->
                            <label class="choice-card-item ${user?.dashboardLayout == 'CARD' || !user?.dashboardLayout ? 'selected' : ''}" onclick="selectChoiceCard(this)">
                                <input type="radio" name="dashboardLayout" value="CARD" ${user?.dashboardLayout == 'CARD' || !user?.dashboardLayout ? 'checked' : ''}/>
                                <div style="flex: 1;">
                                    <div style="font-size: 11.5px; font-weight: 700; color: #ffffff; display: flex; align-items: center; gap: 5px;">
                                        <i class="bi bi-grid-fill" style="color: #38bdf8; font-size: 13px;"></i> Card View
                                    </div>
                                    <div style="font-size: 10px; color: #94a3b8; margin-top: 1px; line-height: 1.25;">Visual statistics &amp; charts</div>
                                </div>
                            </label>

                            <!-- List View -->
                            <label class="choice-card-item ${user?.dashboardLayout == 'LIST' ? 'selected' : ''}" onclick="selectChoiceCard(this)">
                                <input type="radio" name="dashboardLayout" value="LIST" ${user?.dashboardLayout == 'LIST' ? 'checked' : ''}/>
                                <div style="flex: 1;">
                                    <div style="font-size: 11.5px; font-weight: 700; color: #ffffff; display: flex; align-items: center; gap: 5px;">
                                        <i class="bi bi-list-task" style="color: #38bdf8; font-size: 13px;"></i> List View
                                    </div>
                                    <div style="font-size: 10px; color: #94a3b8; margin-top: 1px; line-height: 1.25;">Tabular list with actions</div>
                                </div>
                            </label>

                            <!-- Compact View -->
                            <label class="choice-card-item ${user?.dashboardLayout == 'COMPACT' ? 'selected' : ''}" onclick="selectChoiceCard(this)">
                                <input type="radio" name="dashboardLayout" value="COMPACT" ${user?.dashboardLayout == 'COMPACT' ? 'checked' : ''}/>
                                <div style="flex: 1;">
                                    <div style="font-size: 11.5px; font-weight: 700; color: #ffffff; display: flex; align-items: center; gap: 5px;">
                                        <i class="bi bi-layout-three-columns" style="color: #38bdf8; font-size: 13px;"></i> Compact
                                    </div>
                                    <div style="font-size: 10px; color: #94a3b8; margin-top: 1px; line-height: 1.25;">High-density quick links</div>
                                </div>
                            </label>
                        </div>
                    </div>
                </div>

                <!-- Card 4: Theme Selection -->
                <div class="settings-card card-flex">
                    <div class="settings-card-header">
                        <i class="bi bi-palette-fill"></i>
                        <span class="settings-card-title">Theme Selection</span>
                        <span class="settings-card-sub">Application color theme</span>
                    </div>

                    <div style="flex: 1; display: flex; align-items: center; justify-content: space-between; gap: 12px;">
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px; flex: 1;">
                            <!-- Light Theme -->
                            <label class="choice-card-item ${user?.themePreference == 'LIGHT' ? 'selected' : ''}" onclick="selectThemeCard(this, 'LIGHT')">
                                <input type="radio" name="themePreference" value="LIGHT" ${user?.themePreference == 'LIGHT' ? 'checked' : ''}/>
                                <div style="flex: 1;">
                                    <div style="font-size: 11.5px; font-weight: 700; color: #ffffff; display: flex; align-items: center; gap: 5px;">
                                        <i class="bi bi-sun-fill" style="color: #f59e0b; font-size: 13px;"></i> Light
                                    </div>
                                    <div style="font-size: 10px; color: #94a3b8; margin-top: 1px; line-height: 1.25;">Daylight styling</div>
                                </div>
                            </label>

                            <!-- Dark Theme -->
                            <label class="choice-card-item ${user?.themePreference != 'LIGHT' ? 'selected' : ''}" onclick="selectThemeCard(this, 'DARK')">
                                <input type="radio" name="themePreference" value="DARK" ${user?.themePreference != 'LIGHT' ? 'checked' : ''}/>
                                <div style="flex: 1;">
                                    <div style="font-size: 11.5px; font-weight: 700; color: #ffffff; display: flex; align-items: center; gap: 5px;">
                                        <i class="bi bi-moon-stars-fill" style="color: #38bdf8; font-size: 13px;"></i> Dark
                                    </div>
                                    <div style="font-size: 10px; color: #94a3b8; margin-top: 1px; line-height: 1.25;">Midnight blue</div>
                                </div>
                            </label>
                        </div>

                        <!-- Browser Window Theme Graphic -->
                        <div style="width: 50px; height: 50px; border-radius: 8px; background: rgba(37, 99, 235, 0.12); border: 1px solid rgba(37, 99, 235, 0.3); display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                            <svg width="40" height="34" viewBox="0 0 65 55" fill="none">
                                <rect x="2" y="2" width="61" height="51" rx="6" stroke="#38bdf8" stroke-width="2" fill="#071324"/>
                                <rect x="2" y="2" width="61" height="12" rx="6" fill="#0c1e38"/>
                                <circle cx="8" cy="8" r="2" fill="#f87171"/>
                                <circle cx="14" cy="8" r="2" fill="#fbbf24"/>
                                <circle cx="20" cy="8" r="2" fill="#34d399"/>
                                <rect x="8" y="20" width="16" height="26" rx="3" fill="#2563eb" fill-opacity="0.3"/>
                                <rect x="28" y="20" width="30" height="6" rx="2" fill="#38bdf8" fill-opacity="0.5"/>
                                <rect x="28" y="30" width="30" height="6" rx="2" fill="#94a3b8" fill-opacity="0.3"/>
                                <rect x="28" y="40" width="20" height="6" rx="2" fill="#94a3b8" fill-opacity="0.3"/>
                            </svg>
                        </div>
                    </div>
                </div>

            </div>

            <!-- Row 3: Action Footer Bar -->
            <div class="settings-action-bar" style="padding: 5px 14px; margin-top: 2px;">
                <div style="display: flex; align-items: center; gap: 8px; color: #94a3b8; font-size: 11.5px;">
                    <i class="bi bi-info-circle-fill" style="color: #38bdf8; font-size: 13px;"></i>
                    <span>Your preferences will be applied across the application immediately upon saving.</span>
                </div>

                <div style="display: flex; align-items: center; gap: 8px;">
                    <button type="reset" class="btn-action-danger" style="background: transparent; color: #94a3b8; border-color: #16325c;">
                        <i class="bi bi-arrow-counterclockwise"></i> Reset
                    </button>
                    <button type="submit" class="btn-action-primary">
                        <i class="bi bi-floppy-fill"></i> Save Preferences
                    </button>
                </div>
            </div>

        </form>

    </div>

</div>

<script>
    function switchSettingsTab(tabName) {
        var panelSec = document.getElementById('panelSecurity');
        var panelPref = document.getElementById('panelPreferences');
        var btnSec = document.getElementById('tabBtnSecurity');
        var btnPref = document.getElementById('tabBtnPreferences');

        if (panelSec) panelSec.style.display = 'none';
        if (panelPref) panelPref.style.display = 'none';

        if (btnSec) btnSec.classList.remove('active');
        if (btnPref) btnPref.classList.remove('active');

        if (tabName === 'preferences') {
            if (panelPref) panelPref.style.display = 'flex';
            if (btnPref) btnPref.classList.add('active');
        } else {
            if (panelSec) panelSec.style.display = 'flex';
            if (btnSec) btnSec.classList.add('active');
        }
    }

    function togglePwdVisibility(inputId, btn) {
        var input = document.getElementById(inputId);
        var icon = btn.querySelector('i');
        if (input.type === 'password') {
            input.type = 'text';
            icon.className = 'bi bi-eye-slash';
        } else {
            input.type = 'password';
            icon.className = 'bi bi-eye';
        }
    }

    function selectChoiceCard(label) {
        var parent = label.parentElement;
        var cards = parent.querySelectorAll('.choice-card-item');
        cards.forEach(function(c) { c.classList.remove('selected'); });
        label.classList.add('selected');
        var radio = label.querySelector('input[type="radio"]');
        if (radio) {
            radio.checked = true;
            if (radio.name === 'dashboardLayout') {
                localStorage.setItem('gms_dashboard_layout', radio.value);
            }
        }
    }

    function selectThemeCard(label, themeMode) {
        selectChoiceCard(label);
        // Instant visual theme feedback
        if (themeMode === 'LIGHT') {
            document.documentElement.setAttribute('data-theme', 'light');
            localStorage.setItem('gms_theme', 'light');
        } else {
            document.documentElement.setAttribute('data-theme', 'dark');
            localStorage.setItem('gms_theme', 'dark');
        }
    }

    function updateDocBadge(input, badgeId) {
        var badge = document.getElementById(badgeId);
        if (input.files && input.files[0]) {
            var file = input.files[0];
            var sizeKb = Math.round(file.size / 1024);
            if (badge) {
                badge.innerHTML = '<span class="doc-badge-pending"><i class="bi bi-file-earmark-arrow-up-fill"></i> Selected: ' + file.name + ' (' + sizeKb + ' KB)</span>';
            }
        }
    }

    function onConstitutionChange(val) {
        var partnerInput = document.getElementById('partnerDetailsInput');
        if (partnerInput) {
            if (val === 'PARTNERSHIP' || val === 'LLP') {
                partnerInput.placeholder = 'Enter Partner Person / Firm Name(s) and partnership details';
            } else {
                partnerInput.placeholder = 'Associated Company / Person Details (Optional)';
            }
        }
    }
</script>

</body>
</html>
