<!doctype html>
<html>
<head>
    <meta name="layout" content="main"/>
    <title>Profile | Money Lender Management System</title>
    <!-- Leaflet CSS & JS for Interactive Map Pinning -->
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY=" crossorigin=""/>
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""></script>
    <style>
        html body .app-main-canvas {
            overflow-y: hidden !important;
            overflow-x: hidden !important;
        }

        .profile-page-wrapper {
            width: 100%;
            max-width: 1680px;
            margin: 0 auto;
            padding: 4px 18px 6px;
            box-sizing: border-box;
            display: flex;
            flex-direction: column;
            gap: 6px;
            overflow: hidden;
        }

        /* Profile Segmented Tabs Navigation */
        .profile-tabs-nav {
            display: inline-flex;
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 9px;
            padding: 3px;
            gap: 4px;
        }

        .profile-tab-btn {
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

        .profile-tab-btn:hover {
            color: #ffffff;
        }

        .profile-tab-btn.active {
            background: #2563eb;
            color: #ffffff;
            box-shadow: 0 2px 8px rgba(37, 99, 235, 0.4);
        }

        .profile-header-bar {
            flex-shrink: 0;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
        }

        .profile-title-group {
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

        .profile-title-icon {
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

        .profile-breadcrumb {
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

        .profile-breadcrumb a {
            color: #38bdf8;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .profile-breadcrumb span.active {
            color: #ffffff;
            font-weight: 600;
        }

        /* 2-Column Wide Layout - Moved up for balanced view with Save button */
        .profile-grid-container {
            display: flex;
            flex-direction: row;
            gap: 12px;
            align-items: stretch;
            width: 100%;
            min-height: 0;
            overflow: hidden;
            margin-top: 0;
        }

        /* Left Summary Card */
        .profile-summary-card {
            width: 245px;
            flex-shrink: 0;
            background: #0c1e38;
            border: 1px solid #16325c;
            border-radius: 12px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.35);
            padding: 12px 14px;
            display: flex;
            flex-direction: column;
            align-items: center;
            text-align: center;
            box-sizing: border-box;
            justify-content: space-between;
        }

        .avatar-wrapper {
            position: relative;
            width: 68px;
            height: 68px;
            margin-bottom: 6px;
        }

        .avatar-img-box {
            width: 68px;
            height: 68px;
            border-radius: 50%;
            background: linear-gradient(135deg, #1e3a5f 0%, #0f274a 100%);
            border: 3px solid #2563eb;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            box-shadow: 0 4px 16px rgba(0,0,0,0.4);
        }

        .avatar-img-box img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .avatar-camera-btn {
            position: absolute;
            bottom: 0;
            right: 0;
            width: 22px;
            height: 22px;
            border-radius: 50%;
            background: #2563eb;
            border: 2px solid #0c1e38;
            color: #ffffff;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 11px;
            cursor: pointer;
            box-shadow: 0 2px 8px rgba(0,0,0,0.4);
            transition: transform 0.2s, background 0.2s;
        }

        .avatar-camera-btn:hover {
            background: #1d4ed8;
            transform: scale(1.08);
        }

        .summary-user-name {
            font-size: 16px;
            font-weight: 700;
            color: #ffffff;
            margin: 0 0 4px 0;
            line-height: 1.2;
        }

        .summary-role-badge {
            background: rgba(37, 99, 235, 0.18);
            color: #60a5fa;
            border: 1px solid rgba(37, 99, 235, 0.4);
            padding: 3px 12px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            margin-bottom: 12px;
        }

        .summary-info-list {
            width: 100%;
            border-top: 1px solid #16325c;
            padding-top: 14px;
            display: flex;
            flex-direction: column;
            gap: 12px;
            text-align: left;
        }

        .summary-info-item {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 12px;
            color: #cbd5e1;
            overflow: hidden;
        }

        .summary-info-item i {
            color: #38bdf8;
            font-size: 14px;
            width: 16px;
            text-align: center;
            flex-shrink: 0;
        }

        .summary-info-item span {
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        /* Right Form Columns */
        .profile-form-area {
            flex: 1;
            min-width: 0;
            min-height: 0;
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }

        #profileForm {
            display: flex;
            flex-direction: column;
            gap: 6px;
            min-height: 0;
        }

        .profile-card {
            background: #0c1e38;
            border: 1px solid #16325c;
            border-radius: 9px;
            box-shadow: 0 6px 24px rgba(0, 0, 0, 0.3);
            padding: 9px 14px;
            box-sizing: border-box;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .profile-card-header {
            flex-shrink: 0;
            display: flex;
            align-items: center;
            gap: 7px;
            font-size: 12.5px;
            font-weight: 700;
            color: #ffffff;
            margin-bottom: 1px;
            padding-bottom: 4px;
            border-bottom: 1px solid #16325c;
        }

        .profile-card-header i {
            color: #38bdf8;
            font-size: 13.5px;
        }

        .form-grid-2col {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 7px 16px;
            align-content: start;
        }

        .form-grid-1col {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        /* Horizontal row: label on left, input on right */
        .form-field-row {
            display: grid;
            grid-template-columns: 110px 1fr;
            align-items: center;
            gap: 8px;
        }

        .form-field-row label {
            font-size: 11.5px;
            font-weight: 600;
            color: #cbd5e1;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .form-field-row label span.req {
            color: #f87171;
            margin-left: 2px;
        }

        .form-field-row input,
        .form-field-row select {
            width: 100%;
            height: 29px;
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 5px;
            color: #ffffff;
            padding: 0 9px;
            font-size: 11.5px;
            outline: none;
            box-sizing: border-box;
            transition: all 0.2s ease;
        }

        .form-field-row input:focus,
        .form-field-row select:focus {
            border-color: #2563eb;
            background: #091a33;
            box-shadow: 0 0 0 2px rgba(37, 99, 235, 0.25);
        }

        .form-field-row input[readonly] {
            background: rgba(255, 255, 255, 0.04);
            color: #94a3b8;
            cursor: not-allowed;
            border-color: #16325c;
        }

        .phone-group-wrap {
            display: flex;
            gap: 5px;
            align-items: center;
            width: 100%;
        }

        .phone-prefix-badge {
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 5px;
            padding: 0 7px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            color: #94a3b8;
            font-size: 11.5px;
            font-weight: 600;
            flex-shrink: 0;
            height: 29px;
            box-sizing: border-box;
        }

        /* Two sub-cards row */
        .sub-cards-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
        }

        .sub-cards-row .profile-card {
            box-sizing: border-box;
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        /* Action Footer */
        .profile-action-bar {
            background: #0c1e38;
            border: 1px solid #16325c;
            border-radius: 7px;
            padding: 5px 12px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 6px;
            box-sizing: border-box;
            margin-top: 3px;
        }

        .btn-save-profile {
            background: linear-gradient(135deg, #1d4ed8 0%, #2563eb 100%);
            color: #ffffff;
            border: none;
            padding: 5px 16px;
            border-radius: 6px;
            font-size: 11.5px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            box-shadow: 0 2px 8px rgba(37, 99, 235, 0.35);
            transition: all 0.2s ease;
        }

        .btn-save-profile:hover {
            background: linear-gradient(135deg, #1e40af 0%, #1d4ed8 100%);
            transform: translateY(-1px);
        }

        .pincode-status-badge {
            position: absolute;
            right: 8px;
            font-size: 11px;
            pointer-events: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            transition: all 0.2s ease;
        }

        .pincode-status-badge.verified {
            color: #34d399;
        }

        .pincode-status-badge.loading {
            color: #38bdf8;
        }

        .pincode-status-badge.error {
            color: #f87171;
        }

        @keyframes spin { 100% { transform: rotate(360deg); } }
        .spin { animation: spin 1s linear infinite; display: inline-block; }

        .live-clock-card {
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 6px;
            padding: 5px 10px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 6px;
        }

        .localization-sync-hint {
            background: rgba(37, 99, 235, 0.08);
            border: 1px dashed rgba(37, 99, 235, 0.35);
            border-radius: 6px;
            padding: 5px 10px;
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 10.5px;
            color: #94a3b8;
            line-height: 1.25;
        }

        /* Details & Geo-Location Panel in Profile */
        .details-panel-wrapper {
            display: flex;
            flex-direction: column;
            gap: 6px;
            width: 100%;
            overflow: hidden;
            box-sizing: border-box;
        }

        .details-panel-wrapper form {
            display: flex;
            flex-direction: column;
            gap: 6px;
            height: 100%;
        }

        .geo-subtabs-nav {
            display: flex;
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 7px;
            padding: 3px;
            gap: 4px;
            margin-bottom: 8px;
        }

        .geo-subtab-btn {
            flex: 1;
            background: transparent;
            border: none;
            color: #94a3b8;
            padding: 5px 8px;
            border-radius: 5px;
            font-size: 11.5px;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            transition: all 0.2s ease;
            white-space: nowrap;
        }

        .geo-subtab-btn:hover {
            color: #ffffff;
            background: rgba(255, 255, 255, 0.05);
        }

        .geo-subtab-btn.active {
            background: #2563eb;
            color: #ffffff;
            box-shadow: 0 2px 6px rgba(37, 99, 235, 0.35);
        }

        .map-layer-switcher {
            display: inline-flex;
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 6px;
            padding: 2px;
            gap: 2px;
        }

        .btn-layer-pill {
            background: transparent;
            border: none;
            color: #94a3b8;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 10.5px;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            transition: all 0.15s ease;
        }

        .btn-layer-pill:hover {
            color: #ffffff;
        }

        .btn-layer-pill.active {
            background: #38bdf8;
            color: #0c1e38;
            font-weight: 700;
        }

        .quick-locate-search-wrap {
            display: flex;
            align-items: center;
            gap: 6px;
            background: #071324;
            border: 1px solid #16325c;
            border-radius: 6px;
            padding: 2px 8px;
            flex: 1;
            max-width: 380px;
            transition: border-color 0.2s;
        }
        .quick-locate-search-wrap:focus-within {
            border-color: #38bdf8;
            box-shadow: 0 0 0 2px rgba(56, 189, 248, 0.2);
        }
        .quick-locate-input {
            background: transparent;
            border: none;
            outline: none;
            color: #ffffff;
            font-size: 11px;
            width: 100%;
        }
        .quick-locate-btn {
            background: #2563eb;
            color: #ffffff;
            border: none;
            border-radius: 4px;
            font-size: 10.5px;
            font-weight: 700;
            padding: 2px 8px;
            cursor: pointer;
            white-space: nowrap;
            transition: background 0.15s;
        }
        .quick-locate-btn:hover {
            background: #1d4ed8;
        }

        /* 100% Dark Theme Matching for Geo Location Inputs - Zero White Backgrounds */
        .details-panel-wrapper input[type="text"],
        .details-panel-wrapper input[type="number"],
        .details-panel-wrapper input[type="tel"],
        .details-panel-wrapper select,
        .details-panel-wrapper textarea,
        .form-input-custom {
            width: 100% !important;
            height: 32px !important;
            background: #071324 !important;
            border: 1px solid #16325c !important;
            border-radius: 6px !important;
            color: #ffffff !important;
            padding: 0 10px !important;
            font-size: 12px !important;
            outline: none !important;
            box-sizing: border-box !important;
            transition: all 0.2s ease !important;
        }

        .details-panel-wrapper input[type="text"]:focus,
        .details-panel-wrapper input[type="number"]:focus,
        .details-panel-wrapper input[type="tel"]:focus,
        .details-panel-wrapper select:focus,
        .details-panel-wrapper textarea:focus,
        .form-input-custom:focus {
            border-color: #38bdf8 !important;
            background: #091a33 !important;
            box-shadow: 0 0 0 2px rgba(56, 189, 248, 0.25) !important;
        }

        .details-panel-wrapper textarea,
        textarea.form-input-custom {
            height: 54px !important;
            padding: 6px 10px !important;
            line-height: 1.4 !important;
            font-family: inherit !important;
            resize: none !important;
        }

        .details-panel-wrapper select,
        select.form-input-custom {
            cursor: pointer !important;
            background-color: #071324 !important;
            color: #ffffff !important;
        }
        .details-panel-wrapper select option,
        select.form-input-custom option {
            background: #071324 !important;
            color: #ffffff !important;
        }

        .form-group-custom {
            display: flex;
            flex-direction: column;
            gap: 3px;
            margin-bottom: 7px;
        }

        .form-label-custom {
            font-size: 11px;
            color: #94a3b8;
            font-weight: 600;
        }

        .location-type-label.active {
            border-color: #38bdf8 !important;
            background: rgba(56, 189, 248, 0.12) !important;
        }

        .leaflet-container {
            font-family: inherit;
            border-radius: 8px;
        }

        .leaflet-popup-content-wrapper {
            background: #0c1e38;
            color: #ffffff;
            border: 1px solid #16325c;
            border-radius: 8px;
            box-shadow: 0 4px 14px rgba(0,0,0,0.4);
        }

        .leaflet-popup-tip {
            background: #0c1e38;
        }

        /* Business Details Panel in Profile - Moved up for balanced view with Save button */
        .business-panel-wrapper {
            display: flex;
            flex-direction: column;
            gap: 6px;
            width: 100%;
            overflow: hidden;
            margin-top: 0;
        }

        .business-panel-wrapper form {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }

        .business-2col-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
        }

        .business-2col-row .profile-card {
            box-sizing: border-box;
            display: flex;
            flex-direction: column;
            gap: 6px;
            padding: 10px 14px;
        }

        .business-2col-row .form-grid-1col {
            gap: 7px;
        }

        .input-upload-group {
            display: flex;
            gap: 5px;
            align-items: center;
        }

        .input-upload-group input[type="text"] {
            flex: 1;
        }

        .doc-upload-btn {
            background: #0f274a;
            border: 1px solid #2563eb;
            color: #38bdf8;
            padding: 0 8px;
            border-radius: 5px;
            font-size: 11px;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            height: 29px;
            box-sizing: border-box;
            white-space: nowrap;
            transition: all 0.2s ease;
        }

        .doc-upload-btn:hover {
            background: #1e3a5f;
            color: #ffffff;
            border-color: #38bdf8;
        }

        .doc-status-display {
            margin-top: 3px;
            font-size: 10.5px;
        }

        .doc-badge-success {
            background: rgba(16, 185, 129, 0.15);
            border: 1px solid rgba(16, 185, 129, 0.35);
            color: #34d399;
            padding: 1px 6px;
            border-radius: 4px;
            font-size: 10px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .doc-link {
            color: #38bdf8;
            text-decoration: underline;
            margin-left: 2px;
        }
        .doc-link:hover {
            color: #ffffff;
        }

        @media (max-width: 1024px) {
            .profile-page-wrapper {
                height: auto;
                overflow: auto;
            }
            .profile-grid-container {
                flex-direction: column;
            }
            .profile-summary-card {
                width: 100%;
            }
            .sub-cards-row {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>

<div class="profile-page-wrapper">

    <!-- Top Navigation & Breadcrumbs Header -->
    <div class="profile-header-bar">
        <div class="profile-title-group">
            <a href="${createLink(uri: '/dashboard')}" class="subpage-back-arrow-btn" title="Back to Dashboard">
                <i class="bi bi-arrow-left"></i>
            </a>
            <span class="profile-title-icon">
                <i class="bi bi-person-circle"></i>
            </span>
            <div>
                <h1 style="font-size: 20px; font-weight: 700; color: #ffffff; margin: 0; line-height: 1.2;">Profile</h1>
                <p style="font-size: 12.5px; color: #94a3b8; margin: 3px 0 0;">View and update your personal information.</p>
            </div>
        </div>

        <!-- Center Tabs Navigation -->
        <div class="profile-tabs-nav">
            <a href="javascript:void(0)" onclick="switchProfileTab('personal')" class="profile-tab-btn ${activeTab != 'business' && activeTab != 'details' ? 'active' : ''}" id="tabBtnPersonal">
                <i class="bi bi-person-fill"></i> Personal Profile
            </a>
            <g:if test="${(session.isAdmin || session.isLender || user?.userType == 'LENDER' || user?.isAdmin()) && !session.isBorrower && user?.userType != 'BORROWER'}">
                <a href="javascript:void(0)" onclick="switchProfileTab('business')" class="profile-tab-btn ${activeTab == 'business' ? 'active' : ''}" id="tabBtnBusiness">
                    <i class="bi bi-briefcase-fill"></i> Business Details
                </a>
            </g:if>
            <a href="javascript:void(0)" onclick="switchProfileTab('details')" class="profile-tab-btn ${activeTab == 'details' ? 'active' : ''}" id="tabBtnDetails">
                <i class="bi bi-geo-alt-fill"></i> Geo Location
            </a>
        </div>

        <div class="profile-breadcrumb">
            <a href="${createLink(uri: '/')}"><i class="bi bi-house-door-fill"></i></a>
            <span>&gt;</span>
            <span>My Account</span>
            <span>&gt;</span>
            <span class="active">Profile</span>
        </div>
    </div>

    <!-- Main Profile Content Grid (Tab 1: Personal Profile) -->
    <div class="profile-grid-container" id="panelPersonal" style="${activeTab != 'business' && activeTab != 'details' ? 'display: flex;' : 'display: none;'}">

        <!-- Left Column: User Summary Card -->
        <aside class="profile-summary-card">
            <div style="display: flex; flex-direction: column; align-items: center; width: 100%;">
                <div class="avatar-wrapper">
                    <div class="avatar-img-box" id="avatarPreviewContainer">
                        <g:if test="${user?.photoPath}">
                            <img src="${resource(dir: 'images/avatars', file: user.photoPath)}" alt="Avatar" id="avatarImgPreview"/>
                        </g:if>
                        <g:else>
                            <i class="bi bi-person-fill" id="avatarIconFallback" style="font-size: 48px; color: #94a3b8;"></i>
                            <img src="" alt="Avatar" id="avatarImgPreview" style="display: none;"/>
                        </g:else>
                    </div>
                    <label for="profilePhotoInput" class="avatar-camera-btn" title="Change Profile Photo">
                        <i class="bi bi-camera-fill"></i>
                    </label>
                </div>

                <h3 class="summary-user-name">${user?.fullName ?: session.loggedInUser?.fullName ?: session.loggedInUser?.username}</h3>
                
                <div class="summary-role-badge">
                    <i class="bi bi-shield-check"></i>
                    <g:if test="${user?.isAdmin() || session.isAdmin}">
                        Administrator
                    </g:if>
                    <g:elseif test="${user?.userType == 'LENDER'}">
                        Money Lender
                    </g:elseif>
                    <g:else>
                        ${user?.userType ?: 'System User'}
                    </g:else>
                </div>
            </div>

            <div class="summary-info-list">
                <div class="summary-info-item" title="${user?.email}">
                    <i class="bi bi-envelope"></i>
                    <span>${user?.email ?: 'No email on record'}</span>
                </div>
                <div class="summary-info-item">
                    <i class="bi bi-telephone"></i>
                    <span>${user?.mobile ? '+91 ' + user.mobile : 'No phone linked'}</span>
                </div>
                <div class="summary-info-item">
                    <i class="bi bi-calendar3"></i>
                    <span>Joined: ${user?.dateCreated ? new java.text.SimpleDateFormat('dd MMM yyyy').format(user.dateCreated) : 'Recent'}</span>
                </div>
            </div>
        </aside>

        <!-- Right Column: Multi-Card Form Area -->
        <div class="profile-form-area">
            <form action="${createLink(controller: 'user', action: 'updateProfile')}" method="POST" enctype="multipart/form-data" id="profileForm">
                <input type="file" id="profilePhotoInput" name="profilePhoto" accept="image/*" style="display:none;" onchange="previewAvatar(this)"/>

                <!-- 1. Personal Information Card -->
                <div class="profile-card">
                    <div class="profile-card-header">
                        <i class="bi bi-person-fill"></i>
                        <span>Personal Information</span>
                    </div>

                    <div class="form-grid-2col">
                        <!-- Full Name -->
                        <div class="form-field-row">
                            <label>Full Name <span class="req">*</span></label>
                            <input type="text" name="fullName" value="${user?.fullName ?: ''}" placeholder="Enter full name" required/>
                        </div>

                        <!-- Gender -->
                        <div class="form-field-row">
                            <label>Gender</label>
                            <select name="gender">
                                <option value="">Select Gender</option>
                                <option value="Male" ${user?.gender == 'Male' ? 'selected' : ''}>Male</option>
                                <option value="Female" ${user?.gender == 'Female' ? 'selected' : ''}>Female</option>
                                <option value="Other" ${user?.gender == 'Other' ? 'selected' : ''}>Other</option>
                            </select>
                        </div>

                        <!-- Email ID -->
                        <div class="form-field-row">
                            <label>Email ID <span class="req">*</span></label>
                            <input type="email" name="email" value="${user?.email ?: ''}" placeholder="Enter email address" required/>
                        </div>

                        <!-- Marital Status -->
                        <div class="form-field-row">
                            <label>Marital Status</label>
                            <select name="maritalStatus">
                                <option value="">Select Status</option>
                                <option value="Single" ${user?.maritalStatus == 'Single' ? 'selected' : ''}>Single</option>
                                <option value="Married" ${user?.maritalStatus == 'Married' ? 'selected' : ''}>Married</option>
                                <option value="Divorced" ${user?.maritalStatus == 'Divorced' ? 'selected' : ''}>Divorced</option>
                                <option value="Widowed" ${user?.maritalStatus == 'Widowed' ? 'selected' : ''}>Widowed</option>
                            </select>
                        </div>

                        <!-- Mobile Number -->
                        <div class="form-field-row">
                            <label>Mobile Number <span class="req">*</span></label>
                            <div class="phone-group-wrap">
                                <span class="phone-prefix-badge" id="phonePrefixBadge">+91 <i class="bi bi-chevron-down" style="font-size: 9px; margin-left: 3px;"></i></span>
                                <input type="tel" name="mobile" id="userMobileInput" value="${user?.mobile ?: ''}" maxlength="12" placeholder="98765 43210" required/>
                            </div>
                        </div>

                        <!-- Date of Birth -->
                        <div class="form-field-row">
                            <label>Date of Birth</label>
                            <input type="date" name="dob" value="${user?.dob ? new java.text.SimpleDateFormat('yyyy-MM-dd').format(user.dob) : ''}"/>
                        </div>
                    </div>
                </div>

                <!-- 2-Card Row: Address Details & Role / Account Details -->
                <div class="sub-cards-row">

                    <!-- 2. Address Details Card -->
                    <div class="profile-card">
                        <div class="profile-card-header">
                            <i class="bi bi-geo-alt-fill"></i>
                            <span>Address Details</span>
                        </div>

                        <div class="form-grid-1col">
                            <!-- Country Selector -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>Country <span class="req">*</span></label>
                                <select name="country" id="addressCountry" onchange="onCountryChange(this.value)" required>
                                    <option value="India" ${user?.country == 'India' || !user?.country ? 'selected' : ''}>India (IN)</option>
                                    <option value="United States" ${user?.country == 'United States' ? 'selected' : ''}>United States (US)</option>
                                    <option value="United Kingdom" ${user?.country == 'United Kingdom' ? 'selected' : ''}>United Kingdom (UK)</option>
                                    <option value="Canada" ${user?.country == 'Canada' ? 'selected' : ''}>Canada (CA)</option>
                                    <option value="Australia" ${user?.country == 'Australia' ? 'selected' : ''}>Australia (AU)</option>
                                    <option value="Singapore" ${user?.country == 'Singapore' ? 'selected' : ''}>Singapore (SG)</option>
                                    <option value="United Arab Emirates" ${user?.country == 'United Arab Emirates' ? 'selected' : ''}>United Arab Emirates (UAE)</option>
                                    <option value="Germany" ${user?.country == 'Germany' ? 'selected' : ''}>Germany (DE)</option>
                                    <option value="France" ${user?.country == 'France' ? 'selected' : ''}>France (FR)</option>
                                    <option value="Other" ${user?.country == 'Other' ? 'selected' : ''}>Other International</option>
                                </select>
                            </div>

                            <!-- Door / Flat No. (Renamed from Address Line 1) -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label><span id="lblDoorFlat">Door / Flat No.</span> <span class="req">*</span></label>
                                <input type="text" name="doorFlatNo" id="doorFlatNo" value="${user?.addressLine1 ?: ''}" placeholder="Door / Flat / Plot No." required/>
                            </div>

                            <!-- Street or Building No. (Renamed from Address Line 2) -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label><span id="lblStreet">Street or Building</span></label>
                                <input type="text" name="streetBuildingNo" id="streetBuildingNo" value="${user?.addressLine2 ?: ''}" placeholder="Street, Building, Area or Landmark"/>
                            </div>

                            <!-- Pincode (with real-time lookup & indicator) & Location / Area -->
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px;">
                                <div class="form-field-row" style="grid-template-columns: 75px 1fr;">
                                    <label><span id="lblPincode">PIN Code</span> <span class="req">*</span></label>
                                    <div style="position: relative; width: 100%; display: flex; align-items: center;">
                                        <input type="text" name="pincode" id="addressPincode" value="${user?.pincode ?: ''}" maxlength="10" placeholder="624303" oninput="onPincodeInput(this.value)" autocomplete="postal-code" required style="padding-right: 28px;"/>
                                        <span id="pincodeStatusBadge" class="pincode-status-badge"></span>
                                    </div>
                                </div>
                                <div class="form-field-row" style="grid-template-columns: 65px 1fr;">
                                    <label><span id="lblLocation">Location</span></label>
                                    <input type="text" name="location" id="addressLocation" value="${user?.location ?: ''}" placeholder="Area / Locality / Landmark"/>
                                </div>
                            </div>

                            <!-- City / Town, District & State (3 columns) -->
                            <div style="display: grid; grid-template-columns: 1.1fr 1fr 1fr; gap: 6px;">
                                <div class="form-field-row" style="grid-template-columns: 65px 1fr;">
                                    <label><span id="lblCity">City/Town</span> <span class="req">*</span></label>
                                    <input type="text" name="city" id="addressCity" value="${user?.city ?: ''}" placeholder="City / Town" required/>
                                </div>
                                <div class="form-field-row" style="grid-template-columns: 50px 1fr;">
                                    <label><span id="lblDistrict">District</span> <span class="req">*</span></label>
                                    <input type="text" name="district" id="addressDistrict" value="${user?.district ?: user?.city ?: ''}" placeholder="District" required/>
                                </div>
                                <div class="form-field-row" style="grid-template-columns: 40px 1fr;">
                                    <label><span id="lblState">State</span> <span class="req">*</span></label>
                                    <input type="text" name="state" id="addressState" value="${user?.state ?: ''}" placeholder="State" required/>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- 3. Regional & Localization Card (Extracted from 2nd page / settings) -->
                    <div class="profile-card">
                        <div class="profile-card-header">
                            <i class="bi bi-translate"></i>
                            <span>Regional & Localization</span>
                        </div>

                        <div class="form-grid-1col">
                            <!-- Preferred Language -->
                            <div class="form-field-row" style="grid-template-columns: 105px 1fr;">
                                <label>Language <span class="req">*</span></label>
                                <select name="preferredLanguage" id="preferredLanguageSelect" onchange="onLanguageSelectChange(this.value)">
                                    <option value="en" ${user?.preferredLanguage == 'en' || !user?.preferredLanguage ? 'selected' : ''}>English (EN)</option>
                                    <option value="hi" ${user?.preferredLanguage == 'hi' ? 'selected' : ''}>Hindi (हिन्दी)</option>
                                    <option value="ta" ${user?.preferredLanguage == 'ta' ? 'selected' : ''}>Tamil (தமிழ்)</option>
                                </select>
                            </div>

                            <!-- Timezone -->
                            <div class="form-field-row" style="grid-template-columns: 105px 1fr;">
                                <label>Timezone <span class="req">*</span></label>
                                <select name="timezone" id="userTimezoneSelect" onchange="onTimezoneSelectChange(this.value)">
                                    <option value="Asia/Kolkata" ${user?.timezone == 'Asia/Kolkata' || !user?.timezone ? 'selected' : ''}>Asia/Kolkata (IST) GMT+05:30</option>
                                    <option value="UTC" ${user?.timezone == 'UTC' ? 'selected' : ''}>UTC GMT+00:00</option>
                                    <option value="America/New_York" ${user?.timezone == 'America/New_York' ? 'selected' : ''}>America/New_York (EST) GMT-05:00</option>
                                    <option value="Europe/London" ${user?.timezone == 'Europe/London' ? 'selected' : ''}>Europe/London (BST) GMT+01:00</option>
                                    <option value="Asia/Dubai" ${user?.timezone == 'Asia/Dubai' ? 'selected' : ''}>Asia/Dubai (GST) GMT+04:00</option>
                                    <option value="Asia/Singapore" ${user?.timezone == 'Asia/Singapore' ? 'selected' : ''}>Asia/Singapore (SGT) GMT+08:00</option>
                                    <option value="Australia/Sydney" ${user?.timezone == 'Australia/Sydney' ? 'selected' : ''}>Australia/Sydney (AEST) GMT+10:00</option>
                                </select>
                            </div>

                            <!-- Active Timezone Live Clock Display -->
                            <div class="live-clock-card">
                                <div style="display: flex; align-items: center; gap: 8px;">
                                    <i class="bi bi-clock-fill" style="color: #38bdf8; font-size: 18px;"></i>
                                    <div>
                                        <div style="font-size: 10px; color: #94a3b8; text-transform: uppercase; letter-spacing: 0.5px;">Active Regional Time</div>
                                        <div id="liveClockDisplay" style="font-size: 14px; font-weight: 700; color: #ffffff; font-family: monospace; letter-spacing: 0.5px;">--:--:--</div>
                                    </div>
                                </div>
                                <div style="text-align: right;">
                                    <div id="liveDateDisplay" style="font-size: 11px; color: #cbd5e1; font-weight: 600;">--</div>
                                    <span id="liveTzBadge" style="font-size: 9.5px; background: rgba(56, 189, 248, 0.15); color: #38bdf8; border: 1px solid rgba(56, 189, 248, 0.3); padding: 1px 6px; border-radius: 4px;">IST (GMT+05:30)</span>
                                </div>
                            </div>

                            <!-- System Sync Hint -->
                            <div class="localization-sync-hint">
                                <i class="bi bi-broadcast-pin" style="color: #38bdf8; font-size: 16px; flex-shrink: 0;"></i>
                                <span>Language translations and timezone formatting synchronize automatically across grievance filings, borrower tracking, loan statements, and audit logs.</span>
                            </div>
                        </div>
                    </div>

                </div>

                <!-- Mandatory Note & Save Changes Button Bar -->
                <div class="profile-action-bar">
                    <div style="display: flex; align-items: center; gap: 8px; color: #94a3b8; font-size: 12px;">
                        <i class="bi bi-info-circle-fill" style="color: #38bdf8; font-size: 14px;"></i>
                        <span>Note: Fields marked with <span style="color: #f87171; font-weight: 700;">*</span> are mandatory.</span>
                    </div>

                    <button type="submit" class="btn-save-profile">
                        <i class="bi bi-floppy-fill"></i> Save Changes
                    </button>
                </div>

            </form>
        </div>

    </div>

    <!-- ========================================================================= -->
    <!-- TAB 2: BUSINESS DETAILS (Lender Only) -->
    <!-- ========================================================================= -->
    <g:if test="${(session.isAdmin || session.isLender || user?.userType == 'LENDER' || user?.isAdmin()) && !session.isBorrower && user?.userType != 'BORROWER'}">
        <div class="business-panel-wrapper" id="panelBusiness" style="${activeTab == 'business' ? 'display: flex;' : 'display: none;'}">

            <form action="${createLink(controller: 'user', action: 'saveBusinessDetails')}" method="POST" enctype="multipart/form-data" style="display: flex; flex-direction: column; gap: 10px;">

                <!-- Top Lender Identity Strip -->
                <div style="background: rgba(12, 30, 56, 0.85); border: 1px solid #16325c; border-radius: 8px; padding: 5px 12px; display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 6px; flex-shrink: 0;">
                    <div style="display: flex; align-items: center; gap: 8px;">
                        <i class="bi bi-person-badge-fill" style="color: #38bdf8; font-size: 14px;"></i>
                        <span style="font-size: 11px; color: #94a3b8;">Lending Entity:</span>
                        <span style="font-size: 12px; font-weight: 700; color: #ffffff;">${user?.company?.companyName ?: user?.fullName ?: user?.username}</span>
                        <span style="font-size: 10px; background: rgba(37, 99, 235, 0.2); color: #60a5fa; border: 1px solid rgba(37, 99, 235, 0.4); padding: 1px 6px; border-radius: 4px; font-weight: 600;">
                            <i class="bi bi-shield-check"></i> ${user?.isAdmin() ? 'Administrator' : 'Registered Money Lender'}
                        </span>
                    </div>
                    <div style="display: flex; align-items: center; gap: 10px;">
                        <span style="font-size: 10.5px; color: #94a3b8;">User ID: <strong style="color: #cbd5e1; font-family: monospace;">USR${String.format('%03d', user?.id ?: 1)}</strong></span>
                        <span style="display: inline-flex; align-items: center; gap: 4px; background: rgba(16, 185, 129, 0.15); color: #34d399; border: 1px solid rgba(16, 185, 129, 0.35); padding: 1px 6px; border-radius: 999px; font-size: 10px; font-weight: 700;">
                            <i class="bi bi-check-circle-fill"></i> ${user?.status ?: 'ACTIVE'}
                        </span>
                    </div>
                </div>

                <!-- 2-Column Row for Business & KYC Cards -->
                <div class="business-2col-row">

                    <!-- Card 1: Business & Licensing Information -->
                    <div class="profile-card">
                        <div class="profile-card-header">
                            <i class="bi bi-building"></i>
                            <span>Business &amp; Licensing Information</span>
                        </div>

                        <div class="form-grid-1col" style="gap: 4px;">
                            <!-- Business / Entity Name -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>Business Name <span class="req">*</span></label>
                                <input type="text" name="companyName" value="${user?.company?.companyName ?: ''}" placeholder="e.g. Sri Lakshmi Finance" required/>
                            </div>

                            <!-- Constitution / Entity Type -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>Constitution <span class="req">*</span></label>
                                <select name="constitutionType" id="constitutionTypeSelect" onchange="onConstitutionChange(this.value)" required>
                                    <option value="PROPRIETORSHIP" ${user?.company?.constitutionType == 'PROPRIETORSHIP' || !user?.company?.constitutionType ? 'selected' : ''}>Sole Proprietorship</option>
                                    <option value="PARTNERSHIP" ${user?.company?.constitutionType == 'PARTNERSHIP' ? 'selected' : ''}>Partnership Firm</option>
                                    <option value="LLP" ${user?.company?.constitutionType == 'LLP' ? 'selected' : ''}>LLP</option>
                                    <option value="PRIVATE_LIMITED" ${user?.company?.constitutionType == 'PRIVATE_LIMITED' ? 'selected' : ''}>Private Limited (Pvt Ltd)</option>
                                    <option value="PUBLIC_LIMITED" ${user?.company?.constitutionType == 'PUBLIC_LIMITED' ? 'selected' : ''}>Public Limited (Ltd)</option>
                                    <option value="ONE_PERSON_COMPANY" ${user?.company?.constitutionType == 'ONE_PERSON_COMPANY' ? 'selected' : ''}>One Person Company (OPC)</option>
                                </select>
                            </div>

                            <!-- Partnership / Associate Details -->
                            <div class="form-field-row" id="partnerDetailsRow" style="grid-template-columns: 110px 1fr;">
                                <label>Partner Details</label>
                                <input type="text" name="partnerDetails" id="partnerDetailsInput" value="${user?.company?.partnerDetails ?: ''}" placeholder="Partner name(s) / firm"/>
                            </div>

                            <!-- Money Lending License Number + Upload -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>License Number</label>
                                <div>
                                    <div class="input-upload-group">
                                        <input type="text" name="licenseNumber" value="${user?.company?.registrationNumber ?: ''}" placeholder="e.g. TN/LND/DGL/2026/0481"/>
                                        <label class="doc-upload-btn" title="Upload License Document (PDF / Image)">
                                            <i class="bi bi-cloud-arrow-up-fill"></i>
                                            <span>Upload</span>
                                            <input type="file" name="licenseDoc" accept=".pdf,.jpg,.jpeg,.png" style="display: none;" onchange="updateDocBadge(this, 'licenseBadge')"/>
                                        </label>
                                    </div>
                                    <div id="licenseBadge" class="doc-status-display">
                                        <g:if test="${user?.licenseDocPath || user?.company?.licenseDocPath}">
                                            <span class="doc-badge-success"><i class="bi bi-file-earmark-check-fill"></i> Attached (<a href="${resource(dir: 'documents/business', file: user?.licenseDocPath ?: user?.company?.licenseDocPath)}" target="_blank" class="doc-link">View File</a>)</span>
                                        </g:if>
                                    </div>
                                </div>
                            </div>

                            <!-- License Issuing Authority: State vs Central Gov -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>Authority</label>
                                <select name="licenseAuthority">
                                    <option value="STATE_GOV" ${user?.company?.licenseAuthority == 'STATE_GOV' || !user?.company?.licenseAuthority ? 'selected' : ''}>State Gov (State Money Lenders Act)</option>
                                    <option value="CENTRAL_GOV" ${user?.company?.licenseAuthority == 'CENTRAL_GOV' ? 'selected' : ''}>Central Gov (RBI / MCA)</option>
                                </select>
                            </div>

                            <!-- GST Identification Number + Upload -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>GST Number</label>
                                <div>
                                    <div class="input-upload-group">
                                        <input type="text" name="gstNumber" value="${user?.gstNumber ?: user?.company?.gstNumber ?: ''}" maxlength="15" placeholder="e.g. 33AAAAA0000A1Z5" style="text-transform: uppercase;"/>
                                        <label class="doc-upload-btn" title="Upload GST Certificate (PDF / Image)">
                                            <i class="bi bi-cloud-arrow-up-fill"></i>
                                            <span>Upload</span>
                                            <input type="file" name="gstDoc" accept=".pdf,.jpg,.jpeg,.png" style="display: none;" onchange="updateDocBadge(this, 'gstBadge')"/>
                                        </label>
                                    </div>
                                    <div id="gstBadge" class="doc-status-display">
                                        <g:if test="${user?.gstDocPath || user?.company?.gstDocPath}">
                                            <span class="doc-badge-success"><i class="bi bi-file-earmark-check-fill"></i> Attached (<a href="${resource(dir: 'documents/business', file: user?.gstDocPath ?: user?.company?.gstDocPath)}" target="_blank" class="doc-link">View File</a>)</span>
                                        </g:if>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Card 2: Statutory KYC & Identity Proofs (Lender Only) -->
                    <div class="profile-card">
                        <div class="profile-card-header">
                            <i class="bi bi-shield-lock-fill"></i>
                            <span>Statutory KYC &amp; Identity Proofs</span>
                        </div>

                        <div class="form-grid-1col" style="gap: 4px;">
                            <!-- PAN Card ID + Upload (Mandatory) -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>PAN Number <span class="req">*</span></label>
                                <div>
                                    <div class="input-upload-group">
                                        <input type="text" name="panNumber" id="panNumberInput" value="${user?.panNumber ?: user?.company?.panNumber ?: ''}" maxlength="10" placeholder="e.g. ABCDE1234F" pattern="[A-Z]{5}[0-9]{4}[A-Z]{1}" style="text-transform: uppercase;" required/>
                                        <label class="doc-upload-btn" title="Upload PAN Card (PDF / Image)">
                                            <i class="bi bi-cloud-arrow-up-fill"></i>
                                            <span>Upload</span>
                                            <input type="file" name="panDoc" accept=".pdf,.jpg,.jpeg,.png" style="display: none;" onchange="updateDocBadge(this, 'panBadge')"/>
                                        </label>
                                    </div>
                                    <div id="panBadge" class="doc-status-display">
                                        <g:if test="${user?.panDocPath || user?.company?.panDocPath}">
                                            <span class="doc-badge-success"><i class="bi bi-file-earmark-check-fill"></i> Attached (<a href="${resource(dir: 'documents/business', file: user?.panDocPath ?: user?.company?.panDocPath)}" target="_blank" class="doc-link">View File</a>)</span>
                                        </g:if>
                                    </div>
                                </div>
                            </div>

                            <!-- Aadhaar Card UID + Upload (Mandatory) -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>Aadhaar <span class="req">*</span></label>
                                <div>
                                    <div class="input-upload-group">
                                        <input type="text" name="aadhaarNumber" id="aadhaarNumberInput" value="${user?.aadhaarNumber ?: user?.company?.aadhaarNumber ?: ''}" maxlength="14" placeholder="e.g. 1234 5678 9012" required/>
                                        <label class="doc-upload-btn" title="Upload Aadhaar Card (PDF / Image)">
                                            <i class="bi bi-cloud-arrow-up-fill"></i>
                                            <span>Upload</span>
                                            <input type="file" name="aadhaarDoc" accept=".pdf,.jpg,.jpeg,.png" style="display: none;" onchange="updateDocBadge(this, 'aadhaarBadge')"/>
                                        </label>
                                    </div>
                                    <div id="aadhaarBadge" class="doc-status-display">
                                        <g:if test="${user?.aadhaarDocPath || user?.company?.aadhaarDocPath}">
                                            <span class="doc-badge-success"><i class="bi bi-file-earmark-check-fill"></i> Attached (<a href="${resource(dir: 'documents/business', file: user?.aadhaarDocPath ?: user?.company?.aadhaarDocPath)}" target="_blank" class="doc-link">View File</a>)</span>
                                        </g:if>
                                    </div>
                                </div>
                            </div>

                            <!-- Driving License Number + Upload (Optional) -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>Driving License</label>
                                <div>
                                    <div class="input-upload-group">
                                        <input type="text" name="drivingLicenseNumber" value="${user?.drivingLicenseNumber ?: user?.company?.drivingLicenseNumber ?: ''}" maxlength="20" placeholder="e.g. TN-57-2020-0012345" style="text-transform: uppercase;"/>
                                        <label class="doc-upload-btn" title="Upload Driving License (PDF / Image)">
                                            <i class="bi bi-cloud-arrow-up-fill"></i>
                                            <span>Upload</span>
                                            <input type="file" name="drivingLicenseDoc" accept=".pdf,.jpg,.jpeg,.png" style="display: none;" onchange="updateDocBadge(this, 'dlBadge')"/>
                                        </label>
                                    </div>
                                    <div id="dlBadge" class="doc-status-display">
                                        <g:if test="${user?.drivingLicenseDocPath || user?.company?.drivingLicenseDocPath}">
                                            <span class="doc-badge-success"><i class="bi bi-file-earmark-check-fill"></i> Attached (<a href="${resource(dir: 'documents/business', file: user?.drivingLicenseDocPath ?: user?.company?.drivingLicenseDocPath)}" target="_blank" class="doc-link">View File</a>)</span>
                                        </g:if>
                                    </div>
                                </div>
                            </div>

                            <!-- Authorized Contact Person -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>Contact Person</label>
                                <input type="text" name="contactName" value="${user?.company?.contactName ?: user?.fullName ?: ''}" placeholder="Primary authorized signatory"/>
                            </div>

                            <!-- Business Remarks / Operational Jurisdiction -->
                            <div class="form-field-row" style="grid-template-columns: 110px 1fr;">
                                <label>Remarks</label>
                                <input type="text" name="remarks" value="${user?.company?.remarks ?: ''}" placeholder="e.g. Operations across Dindigul"/>
                            </div>
                        </div>
                    </div>

                </div>

                <!-- Action Footer Bar -->
                <div class="profile-action-bar">
                    <div style="display: flex; align-items: center; gap: 8px; color: #94a3b8; font-size: 11.5px;">
                        <i class="bi bi-shield-check" style="color: #38bdf8; font-size: 13px;"></i>
                        <span>PAN &amp; Aadhaar are mandatory. Uploaded credentials are encrypted.</span>
                    </div>

                    <button type="submit" class="btn-save-profile">
                        <i class="bi bi-floppy-fill"></i> Save Business Details
                    </button>
                </div>

            </form>

        </div>
    </g:if>
    <g:else>
        <!-- Unauthorized Placeholder for Non-Lenders -->
        <div class="business-panel-wrapper" id="panelBusiness" style="display: none; align-items: center; justify-content: center; text-align: center; padding: 40px;">
            <div style="background: #0c1e38; border: 1px solid #16325c; border-radius: 12px; padding: 30px; max-width: 480px;">
                <i class="bi bi-lock-fill" style="font-size: 36px; color: #f87171; margin-bottom: 12px; display: inline-block;"></i>
                <h3 style="color: #ffffff; font-size: 16px; margin: 0 0 6px 0;">Restricted Access</h3>
                <p style="color: #94a3b8; font-size: 12.5px; margin: 0;">Business Details and compliance documentation are only accessible to registered Money Lender accounts.</p>
            </div>
        </div>
    </g:else>

    <!-- ========================================================================= -->
    <!-- TAB 3: GEO LOCATION (Workplace, Residence, Referral & Exact Map Pin) -->
    <!-- ========================================================================= -->
    <div class="details-panel-wrapper" id="panelDetails" style="${activeTab == 'details' ? 'display: flex;' : 'display: none;'}">

        <form action="${createLink(controller: 'user', action: 'saveWorkLocationDetails')}" method="POST" id="formWorkLocationDetails">

            <!-- Top Header & Verification Status Strip with Quick Auto-Locate Bar -->
            <div style="background: rgba(12, 30, 56, 0.85); border: 1px solid #16325c; border-radius: 8px; padding: 5px 12px; display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px; flex-shrink: 0;">
                <div style="display: flex; align-items: center; gap: 8px;">
                    <i class="bi bi-geo-alt-fill" style="color: #38bdf8; font-size: 15px;"></i>
                    <span style="font-size: 11.5px; color: #94a3b8;">Physical Profile:</span>
                    <span style="font-size: 12.5px; font-weight: 700; color: #ffffff;">Geo Location &amp; Verification</span>
                </div>

                <!-- Quick Address Auto-Locate Bar -->
                <div class="quick-locate-search-wrap">
                    <i class="bi bi-search" style="color: #64748b; font-size: 11px;"></i>
                    <input type="text" id="quickAddressSearch" class="quick-locate-input" placeholder="Type city or area to auto-locate pin..." oninput="debounceAutoLocate(this.value)" onkeydown="if(event.key==='Enter'){event.preventDefault();searchAndLocate(this.value);}"/>
                    <button type="button" class="quick-locate-btn" onclick="searchAndLocate(document.getElementById('quickAddressSearch').value)">
                        <i class="bi bi-cursor-fill"></i> Locate
                    </button>
                </div>

                <!-- Pinned Status Badge -->
                <div style="display: flex; align-items: center; gap: 8px;">
                    <g:if test="${user?.latitude && user?.longitude}">
                        <span style="display: inline-flex; align-items: center; gap: 4px; background: rgba(16, 185, 129, 0.15); color: #34d399; border: 1px solid rgba(16, 185, 129, 0.35); padding: 2px 8px; border-radius: 999px; font-size: 10.5px; font-weight: 700;">
                            <i class="bi bi-pin-map-fill"></i> Pinned (<g:formatNumber number="${user.latitude}" format="#0.0000"/>, <g:formatNumber number="${user.longitude}" format="#0.0000"/>)
                        </span>
                    </g:if>
                    <g:else>
                        <span style="display: inline-flex; align-items: center; gap: 4px; background: rgba(245, 158, 11, 0.15); color: #fbbf24; border: 1px solid rgba(245, 158, 11, 0.35); padding: 2px 8px; border-radius: 999px; font-size: 10.5px; font-weight: 700;">
                            <i class="bi bi-exclamation-triangle-fill"></i> Location Not Pinned
                        </span>
                    </g:else>
                </div>
            </div>

            <!-- 2-Column Responsive Row -->
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px; align-items: stretch;">

                <!-- LEFT COLUMN: Sub-Tabbed Location Category Details -->
                <div class="profile-card" style="margin-bottom: 0; display: flex; flex-direction: column; justify-content: space-between; padding: 10px 14px;">
                    <div>
                        <!-- Sub-Tabs Navigation Strip -->
                        <div class="geo-subtabs-nav">
                            <button type="button" class="geo-subtab-btn ${user?.locationType != 'OFFICE' ? 'active' : ''}" id="btnSubTabHouse" onclick="switchGeoSubTab('house')">
                                <i class="bi bi-house-door-fill"></i> House / Residence
                            </button>
                            <button type="button" class="geo-subtab-btn ${user?.locationType == 'OFFICE' ? 'active' : ''}" id="btnSubTabOffice" onclick="switchGeoSubTab('office')">
                                <i class="bi bi-briefcase-fill"></i> Office / Workplace
                            </button>
                            <button type="button" class="geo-subtab-btn" id="btnSubTabReferral" onclick="switchGeoSubTab('referral')">
                                <i class="bi bi-people-fill"></i> Referral Person
                            </button>
                        </div>

                        <!-- Hidden form field holding the active locationType -->
                        <input type="hidden" name="locationType" id="hiddenLocationType" value="${user?.locationType == 'OFFICE' ? 'OFFICE' : 'HOUSE'}"/>

                        <!-- SUB-TAB 1: HOUSE / RESIDENCE PANE -->
                        <div id="subTabHousePane" style="${user?.locationType != 'OFFICE' ? 'display: block;' : 'display: none;'}">
                            <div class="form-grid-2col" style="margin-bottom: 7px;">
                                <div class="form-group-custom">
                                    <label class="form-label-custom">House / Door No &amp; Street</label>
                                    <input type="text" name="address" id="houseAddressInput" class="form-input-custom" value="${user?.address ?: ''}" placeholder="e.g. 14/2, Gandhi Nagar 2nd Street" oninput="debounceAutoLocate(this.value)"/>
                                </div>
                                <div class="form-group-custom">
                                    <label class="form-label-custom">City / Town / Taluk</label>
                                    <input type="text" name="city" id="houseCityInput" class="form-input-custom" value="${user?.city ?: ''}" placeholder="e.g. Dindigul / Chennai / Madurai" oninput="debounceAutoLocate(this.value)"/>
                                </div>
                            </div>

                            <div class="form-grid-2col" style="margin-bottom: 7px;">
                                <div class="form-group-custom">
                                    <label class="form-label-custom">State</label>
                                    <input type="text" name="state" class="form-input-custom" value="${user?.state ?: 'Tamil Nadu'}" placeholder="Tamil Nadu"/>
                                </div>
                                <div class="form-group-custom">
                                    <label class="form-label-custom">Postal Pincode</label>
                                    <input type="text" name="pincode" id="housePincodeInput" maxlength="10" class="form-input-custom" value="${user?.pincode ?: ''}" placeholder="e.g. 624001" oninput="onGeoPincodeInput(this.value)"/>
                                </div>
                            </div>

                            <div style="background: rgba(37, 99, 235, 0.08); border: 1px solid rgba(59, 130, 246, 0.22); border-radius: 6px; padding: 6px 10px; font-size: 10.5px; color: #94a3b8; display: flex; align-items: center; gap: 7px;">
                                <i class="bi bi-info-circle-fill" style="color: #38bdf8; font-size: 13px; flex-shrink: 0;"></i>
                                <span>Typing your 6-digit Pincode, town, or address auto-locates your exact postal delivery area on the map. Drag the pin to set your exact entrance doorway.</span>
                            </div>
                        </div>

                        <!-- SUB-TAB 2: OFFICE / WORKPLACE PANE -->
                        <div id="subTabOfficePane" style="${user?.locationType == 'OFFICE' ? 'display: block;' : 'display: none;'}">
                            <div class="form-grid-2col" style="margin-bottom: 7px;">
                                <div class="form-group-custom">
                                    <label class="form-label-custom">Company / Office / Shop Name</label>
                                    <input type="text" name="officeName" class="form-input-custom" value="${user?.officeName ?: ''}" placeholder="e.g. Acme Tech Solutions / Sri Balaji Textiles"/>
                                </div>
                                <div class="form-group-custom">
                                    <label class="form-label-custom">Office Phone / Landline</label>
                                    <input type="text" name="officePhone" class="form-input-custom" value="${user?.officePhone ?: ''}" placeholder="e.g. 0451-242345 or +91 9845012345"/>
                                </div>
                            </div>

                            <div class="form-group-custom" style="margin-bottom: 7px;">
                                <label class="form-label-custom">Full Workplace / Office Address</label>
                                <textarea name="officeAddress" id="officeAddressInput" class="form-input-custom" rows="2" style="resize: none;" placeholder="Building name, street, commercial complex, landmark, city, pincode" oninput="debounceAutoLocate(this.value)">${user?.officeAddress ?: ''}</textarea>
                            </div>

                            <div style="background: rgba(56, 189, 248, 0.08); border: 1px solid rgba(56, 189, 248, 0.22); border-radius: 6px; padding: 6px 10px; font-size: 10.5px; color: #94a3b8; display: flex; align-items: center; gap: 7px;">
                                <i class="bi bi-building-check" style="color: #38bdf8; font-size: 13px; flex-shrink: 0;"></i>
                                <span>Commercial workplace location enables borrowers to navigate directly to your branch and facilitates peer lender verification.</span>
                            </div>
                        </div>

                        <!-- SUB-TAB 3: REFERRAL PERSON PANE -->
                        <div id="subTabReferralPane" style="display: none;">
                            <div class="form-grid-2col" style="margin-bottom: 7px;">
                                <div class="form-group-custom">
                                    <label class="form-label-custom">Referral Full Name</label>
                                    <input type="text" name="referralName" class="form-input-custom" value="${user?.referralName ?: ''}" placeholder="e.g. K. Sundarraj"/>
                                </div>
                                <div class="form-group-custom">
                                    <label class="form-label-custom">Referral Mobile Number</label>
                                    <input type="tel" name="referralMobile" class="form-input-custom" value="${user?.referralMobile ?: ''}" placeholder="e.g. 9840123456"/>
                                </div>
                            </div>

                            <div class="form-grid-2col" style="margin-bottom: 7px;">
                                <div class="form-group-custom">
                                    <label class="form-label-custom">Relationship with User</label>
                                    <select name="referralRelation" class="form-input-custom">
                                        <option value="">-- Select Relationship --</option>
                                        <option value="Friend" ${user?.referralRelation == 'Friend' ? 'selected' : ''}>Friend</option>
                                        <option value="Relative / Family" ${user?.referralRelation == 'Relative / Family' ? 'selected' : ''}>Relative / Family</option>
                                        <option value="Business Associate" ${user?.referralRelation == 'Business Associate' ? 'selected' : ''}>Business Associate</option>
                                        <option value="Colleague / Co-Worker" ${user?.referralRelation == 'Colleague / Co-Worker' ? 'selected' : ''}>Colleague / Co-Worker</option>
                                        <option value="Guarantor / Surety" ${user?.referralRelation == 'Guarantor / Surety' ? 'selected' : ''}>Guarantor / Surety</option>
                                        <option value="Lending Agent / Broker" ${user?.referralRelation == 'Lending Agent / Broker' ? 'selected' : ''}>Lending Agent / Broker</option>
                                        <option value="Other" ${user?.referralRelation == 'Other' ? 'selected' : ''}>Other</option>
                                    </select>
                                </div>
                                <div class="form-group-custom">
                                    <label class="form-label-custom">Referral Area / Town</label>
                                    <input type="text" name="referralAddress" class="form-input-custom" value="${user?.referralAddress ?: ''}" placeholder="Referral address / village / town" oninput="debounceAutoLocate(this.value)"/>
                                </div>
                            </div>

                            <div class="form-grid-2col" style="margin-bottom: 0;">
                                <div class="form-group-custom">
                                    <label class="form-label-custom">Referral Lat</label>
                                    <input type="text" name="referralLatitude" id="refLatInput" class="form-input-custom" value="${user?.referralLatitude ?: ''}" placeholder="e.g. 10.3673"/>
                                </div>
                                <div class="form-group-custom">
                                    <label class="form-label-custom">Referral Lng</label>
                                    <input type="text" name="referralLongitude" id="refLngInput" class="form-input-custom" value="${user?.referralLongitude ?: ''}" placeholder="e.g. 77.9803"/>
                                </div>
                            </div>
                        </div>

                    </div>

                    <div style="font-size: 10px; color: #64748b; border-top: 1px solid rgba(255,255,255,0.06); padding-top: 5px; margin-top: 6px;">
                        <i class="bi bi-shield-lock-fill" style="color: #34d399;"></i> Physical location is encrypted and shared only during verified lending transactions.
                    </div>
                </div>

                <!-- RIGHT COLUMN: Interactive Leaflet Map with Satellite Toggle & Coordinates -->
                <div class="profile-card" style="margin-bottom: 0; display: flex; flex-direction: column; justify-content: space-between; padding: 10px 14px;">
                    <div>
                        <!-- Map Header with Satellite Switcher and GPS button -->
                        <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 6px; flex-wrap: wrap; gap: 6px;">
                            <div class="profile-section-title" style="margin-bottom: 0; font-size: 12.5px;">
                                <i class="bi bi-geo-fill" style="color: #38bdf8;"></i> Exact Geo-Location Map Pin
                            </div>

                            <div style="display: flex; align-items: center; gap: 6px;">
                                <!-- Street / Satellite Toggle -->
                                <div class="map-layer-switcher">
                                    <button type="button" class="btn-layer-pill active" id="btnMapStreet" onclick="setMapBaseLayer('street')">
                                        <i class="bi bi-map"></i> Street
                                    </button>
                                    <button type="button" class="btn-layer-pill" id="btnMapSatellite" onclick="setMapBaseLayer('satellite')">
                                        <i class="bi bi-globe-americas"></i> Satellite
                                    </button>
                                </div>

                                <!-- Current Location Button -->
                                <button type="button" class="btn-gps-detect" onclick="detectUserLocation()" style="background: rgba(56, 189, 248, 0.15); border: 1px solid #38bdf8; color: #38bdf8; font-size: 10.5px; font-weight: 600; padding: 3px 8px; border-radius: 5px; cursor: pointer; display: inline-flex; align-items: center; gap: 4px;">
                                    <i class="bi bi-crosshair"></i> Current Location
                                </button>
                            </div>
                        </div>

                        <!-- Latitude & Longitude Inputs Row -->
                        <div class="form-grid-2col" style="margin-bottom: 6px;">
                            <div class="form-group-custom">
                                <label class="form-label-custom">Latitude</label>
                                <input type="number" step="any" name="latitude" id="geoLatitude" class="form-input-custom" value="${user?.latitude ?: ''}" placeholder="e.g. 10.367312" oninput="onCoordManualInput()"/>
                            </div>
                            <div class="form-group-custom">
                                <label class="form-label-custom">Longitude</label>
                                <input type="number" step="any" name="longitude" id="geoLongitude" class="form-input-custom" value="${user?.longitude ?: ''}" placeholder="e.g. 77.980291" oninput="onCoordManualInput()"/>
                            </div>
                        </div>

                        <!-- Map Canvas Container (240px height - comfortably utilizes space without outer scrolling) -->
                        <div id="detailsMapContainer" style="width: 100%; height: 240px; border-radius: 8px; border: 1px solid #16325c; background: #081426; position: relative; z-index: 1;">
                        </div>
                    </div>

                    <!-- External Google Maps Link & Helper Strip -->
                    <div style="display: flex; align-items: center; justify-content: space-between; margin-top: 6px; flex-wrap: wrap; gap: 6px;">
                        <span style="font-size: 10.5px; color: #64748b;" id="mapPinStatusText">
                            <i class="bi bi-info-circle"></i> Drag pin or click map to reposition
                        </span>
                        <a href="${user?.latitude && user?.longitude ? 'https://www.google.com/maps?q=' + user.latitude + ',' + user.longitude : 'javascript:void(0)'}" id="googleMapsExternalLink" onclick="openGoogleMapsDirections(event)" target="_blank" style="font-size: 10.5px; color: #38bdf8; text-decoration: none; display: inline-flex; align-items: center; gap: 4px; font-weight: 600;">
                            <i class="bi bi-box-arrow-up-right"></i> Open in Google Maps
                        </a>
                    </div>
                </div>

            </div>

            <!-- Bottom Action Bar - Full Width, Prominently Visible Button -->
            <div class="profile-action-bar" style="margin-top: 4px; padding: 7px 16px; background: #0c1e38; border: 1px solid #16325c; border-radius: 8px; display: flex; align-items: center; justify-content: space-between; flex-shrink: 0; box-sizing: border-box;">
                <div style="display: flex; align-items: center; gap: 8px; color: #94a3b8; font-size: 11.5px;">
                    <i class="bi bi-shield-check" style="color: #38bdf8; font-size: 14px;"></i>
                    <span>Pinning your coordinates enables lenders to conduct physical visits and lets borrowers navigate to lender desks.</span>
                </div>

                <button type="submit" class="btn-save-profile" style="background: linear-gradient(135deg, #10b981 0%, #059669 100%); color: #ffffff; border: none; padding: 7px 22px; border-radius: 6px; font-size: 12px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 6px; box-shadow: 0 2px 10px rgba(16, 185, 129, 0.4); white-space: nowrap;">
                    <i class="bi bi-floppy-fill"></i> Save Geo Location Details
                </button>
            </div>

        </form>

    </div>

</div>

<script>
    // Comprehensive offline / built-in database for instant zero-latency resolution
    var PINCODE_OFFLINE_DB = {
        // Tamil Nadu (Headquarters, Districts & Towns)
        "600001": { city: "Chennai GPO", district: "Chennai", state: "Tamil Nadu", country: "India" },
        "600002": { city: "Anna Salai", district: "Chennai", state: "Tamil Nadu", country: "India" },
        "600028": { city: "Raja Annamalaipuram", district: "Chennai", state: "Tamil Nadu", country: "India" },
        "600034": { city: "Nungambakkam", district: "Chennai", state: "Tamil Nadu", country: "India" },
        "600040": { city: "Anna Nagar", district: "Chennai", state: "Tamil Nadu", country: "India" },
        "600096": { city: "Perungudi", district: "Chennai", state: "Tamil Nadu", country: "India" },
        "600100": { city: "Medavakkam", district: "Chennai", state: "Tamil Nadu", country: "India" },
        "600113": { city: "Taramani", district: "Chennai", state: "Tamil Nadu", country: "India" },
        "624001": { city: "Dindigul HO", district: "Dindigul", state: "Tamil Nadu", country: "India" },
        "624002": { city: "Begambur", district: "Dindigul", state: "Tamil Nadu", country: "India" },
        "624003": { city: "Dindigul Collectorate", district: "Dindigul", state: "Tamil Nadu", country: "India" },
        "624005": { city: "Nagal Nagar", district: "Dindigul", state: "Tamil Nadu", country: "India" },
        "624303": { city: "Vakkampatty", district: "Dindigul", state: "Tamil Nadu", country: "India" },
        "624202": { city: "Nilakottai", district: "Dindigul", state: "Tamil Nadu", country: "India" },
        "624619": { city: "Oddanchatram", district: "Dindigul", state: "Tamil Nadu", country: "India" },
        "624801": { city: "Palani", district: "Dindigul", state: "Tamil Nadu", country: "India" },
        "624802": { city: "Palani Adivaram", district: "Dindigul", state: "Tamil Nadu", country: "India" },
        "625001": { city: "Madurai HO", district: "Madurai", state: "Tamil Nadu", country: "India" },
        "625020": { city: "KK Nagar", district: "Madurai", state: "Tamil Nadu", country: "India" },
        "641001": { city: "Coimbatore HO", district: "Coimbatore", state: "Tamil Nadu", country: "India" },
        "641018": { city: "Ramanathapuram", district: "Coimbatore", state: "Tamil Nadu", country: "India" },
        "641035": { city: "Saravanampatti", district: "Coimbatore", state: "Tamil Nadu", country: "India" },
        "620001": { city: "Tiruchirappalli HO", district: "Tiruchirappalli", state: "Tamil Nadu", country: "India" },
        "636001": { city: "Salem HO", district: "Salem", state: "Tamil Nadu", country: "India" },
        "638001": { city: "Erode HO", district: "Erode", state: "Tamil Nadu", country: "India" },
        "627001": { city: "Tirunelveli HO", district: "Tirunelveli", state: "Tamil Nadu", country: "India" },
        "628001": { city: "Thoothukudi HO", district: "Thoothukudi", state: "Tamil Nadu", country: "India" },
        "629001": { city: "Nagercoil HO", district: "Kanyakumari", state: "Tamil Nadu", country: "India" },
        "632001": { city: "Vellore HO", district: "Vellore", state: "Tamil Nadu", country: "India" },
        "635001": { city: "Krishnagiri HO", district: "Krishnagiri", state: "Tamil Nadu", country: "India" },
        "635109": { city: "Hosur", district: "Krishnagiri", state: "Tamil Nadu", country: "India" },
        // Karnataka
        "560001": { city: "Bengaluru GPO", district: "Bengaluru Urban", state: "Karnataka", country: "India" },
        "560034": { city: "Koramangala", district: "Bengaluru Urban", state: "Karnataka", country: "India" },
        "560038": { city: "Indiranagar", district: "Bengaluru Urban", state: "Karnataka", country: "India" },
        "560066": { city: "Whitefield", district: "Bengaluru Urban", state: "Karnataka", country: "India" },
        "560100": { city: "Electronic City", district: "Bengaluru Urban", state: "Karnataka", country: "India" },
        "570001": { city: "Mysuru HO", district: "Mysuru", state: "Karnataka", country: "India" },
        "575001": { city: "Mangaluru HO", district: "Dakshina Kannada", state: "Karnataka", country: "India" },
        // Telangana & Andhra Pradesh
        "500001": { city: "Hyderabad GPO", district: "Hyderabad", state: "Telangana", country: "India" },
        "500081": { city: "HITEC City / Madhapur", district: "Hyderabad", state: "Telangana", country: "India" },
        "520001": { city: "Vijayawada HO", district: "Krishna", state: "Andhra Pradesh", country: "India" },
        "530001": { city: "Visakhapatnam HO", district: "Visakhapatnam", state: "Andhra Pradesh", country: "India" },
        // Kerala
        "682001": { city: "Kochi HO", district: "Ernakulam", state: "Kerala", country: "India" },
        "695001": { city: "Thiruvananthapuram GPO", district: "Thiruvananthapuram", state: "Kerala", country: "India" },
        // Maharashtra
        "400001": { city: "Mumbai GPO", district: "Mumbai", state: "Maharashtra", country: "India" },
        "400051": { city: "Bandra Kurla Complex", district: "Mumbai Suburban", state: "Maharashtra", country: "India" },
        "411001": { city: "Pune HO", district: "Pune", state: "Maharashtra", country: "India" },
        // Delhi NCR
        "110001": { city: "New Delhi GPO / Connaught Place", district: "Central Delhi", state: "Delhi", country: "India" },
        "122001": { city: "Gurugram HO", district: "Gurugram", state: "Haryana", country: "India" },
        "201301": { city: "Noida Sector 1", district: "Gautam Buddha Nagar", state: "Uttar Pradesh", country: "India" },
        // West Bengal, Gujarat, Rajasthan
        "700001": { city: "Kolkata GPO", district: "Kolkata", state: "West Bengal", country: "India" },
        "380001": { city: "Ahmedabad GPO", district: "Ahmedabad", state: "Gujarat", country: "India" },
        "302001": { city: "Jaipur GPO", district: "Jaipur", state: "Rajasthan", country: "India" },
        // International Built-in Postcodes
        "10001": { city: "New York", district: "New York County", state: "New York", country: "United States" },
        "90210": { city: "Beverly Hills", district: "Los Angeles County", state: "California", country: "United States" },
        "94102": { city: "San Francisco", district: "San Francisco County", state: "California", country: "United States" },
        "SW1A1AA": { city: "London", district: "Westminster", state: "Greater London", country: "United Kingdom" },
        "M5V2T6": { city: "Toronto", district: "Ontario", state: "Ontario", country: "Canada" },
        "018989": { city: "Marina Bay", district: "Central", state: "Singapore", country: "Singapore" },
        "00000": { city: "Dubai", district: "Dubai", state: "Dubai", country: "United Arab Emirates" }
    };

    // Regional 3-Digit Prefix Fallback for India
    var PINCODE_PREFIX_DB = {
        "600": { city: "Chennai", district: "Chennai", state: "Tamil Nadu" },
        "620": { city: "Tiruchirappalli", district: "Tiruchirappalli", state: "Tamil Nadu" },
        "624": { city: "Dindigul", district: "Dindigul", state: "Tamil Nadu" },
        "625": { city: "Madurai", district: "Madurai", state: "Tamil Nadu" },
        "641": { city: "Coimbatore", district: "Coimbatore", state: "Tamil Nadu" },
        "627": { city: "Tirunelveli", district: "Tirunelveli", state: "Tamil Nadu" },
        "636": { city: "Salem", district: "Salem", state: "Tamil Nadu" },
        "638": { city: "Erode", district: "Erode", state: "Tamil Nadu" },
        "632": { city: "Vellore", district: "Vellore", state: "Tamil Nadu" },
        "560": { city: "Bengaluru", district: "Bengaluru Urban", state: "Karnataka" },
        "500": { city: "Hyderabad", district: "Hyderabad", state: "Telangana" },
        "682": { city: "Kochi", district: "Ernakulam", state: "Kerala" },
        "400": { city: "Mumbai", district: "Mumbai", state: "Maharashtra" },
        "411": { city: "Pune", district: "Pune", state: "Maharashtra" },
        "110": { city: "New Delhi", district: "New Delhi", state: "Delhi" },
        "700": { city: "Kolkata", district: "Kolkata", state: "West Bengal" },
        "380": { city: "Ahmedabad", district: "Ahmedabad", state: "Gujarat" }
    };

    var pincodeDebounceTimer = null;
    var activePincodeController = null;

    function applyAddressData(data, sourceLabel) {
        var cityInput = document.getElementById('addressCity');
        var districtInput = document.getElementById('addressDistrict');
        var stateInput = document.getElementById('addressState');
        var locInput = document.getElementById('addressLocation');
        var badge = document.getElementById('pincodeStatusBadge');

        if (data.city && cityInput) cityInput.value = data.city;
        if (data.district && districtInput) districtInput.value = data.district;
        if (data.state && stateInput) stateInput.value = data.state;
        if (data.location && locInput && (!locInput.value || locInput.value === '')) locInput.value = data.location;

        if (badge) {
            badge.className = 'pincode-status-badge verified';
            badge.innerHTML = '<i class="bi bi-check-circle-fill"></i>';
            badge.title = 'Location matched: ' + (data.city ? data.city + ', ' : '') + data.state + ' (' + sourceLabel + ')';
        }
    }

    function onPincodeInput(val) {
        clearTimeout(pincodeDebounceTimer);
        if (activePincodeController) {
            activePincodeController.abort();
        }

        val = (val || '').trim();
        var country = document.getElementById('addressCountry').value || 'India';
        var badge = document.getElementById('pincodeStatusBadge');

        if (!val) {
            if (badge) {
                badge.className = 'pincode-status-badge';
                badge.innerHTML = '';
            }
            return;
        }

        var normalizedVal = val.replace(/\s+/g, '').toUpperCase();

        // 1. Instant check in Built-in Offline Database
        var directHit = PINCODE_OFFLINE_DB[normalizedVal];
        if (directHit && (!directHit.country || directHit.country.toLowerCase() === country.toLowerCase())) {
            applyAddressData(directHit, 'Inbuilt Data');
            return;
        }

        // 2. India 6-digit PIN Real-time lookup
        if (country === 'India' && /^\d{6}$/.test(normalizedVal)) {
            // Apply prefix estimation immediately while network resolves
            var prefix = normalizedVal.substring(0, 3);
            if (PINCODE_PREFIX_DB[prefix]) {
                applyAddressData(PINCODE_PREFIX_DB[prefix], 'Postal Prefix');
            }

            if (badge) {
                badge.className = 'pincode-status-badge loading';
                badge.innerHTML = '<i class="bi bi-arrow-repeat spin"></i>';
                badge.title = 'Querying live postal database...';
            }

            pincodeDebounceTimer = setTimeout(function() {
                activePincodeController = new AbortController();
                fetch('https://api.postalpincode.in/pincode/' + normalizedVal, { signal: activePincodeController.signal })
                    .then(function(res) { return res.json(); })
                    .then(function(data) {
                        if (data && data[0] && data[0].Status === 'Success' && data[0].PostOffice && data[0].PostOffice.length > 0) {
                            var po = data[0].PostOffice[0];
                            var locInput = document.getElementById('addressLocation');
                            if (locInput && (!locInput.value || locInput.value === '')) {
                                locInput.value = po.Name;
                            }
                            applyAddressData({
                                city: po.Name,
                                district: po.District,
                                state: po.State
                            }, 'Live Post Office Record');
                        }
                    })
                    .catch(function(err) {
                        // Silent fallback - retain prefix match if network offline
                    });
            }, 300);
        } else if (country !== 'India' && normalizedVal.length >= 3) {
            // International postal lookup via Zippopotam
            var countryCodes = {
                'United States': 'us',
                'United Kingdom': 'gb',
                'Canada': 'ca',
                'Germany': 'de',
                'France': 'fr',
                'Australia': 'au'
            };
            var cc = countryCodes[country];
            if (cc) {
                if (badge) {
                    badge.className = 'pincode-status-badge loading';
                    badge.innerHTML = '<i class="bi bi-arrow-repeat spin"></i>';
                }
                pincodeDebounceTimer = setTimeout(function() {
                    activePincodeController = new AbortController();
                    fetch('https://api.zippopotam.us/' + cc + '/' + encodeURIComponent(normalizedVal), { signal: activePincodeController.signal })
                        .then(function(res) { return res.json(); })
                        .then(function(data) {
                            if (data && data.places && data.places.length > 0) {
                                var place = data.places[0];
                                applyAddressData({
                                    city: place['place name'] || '',
                                    state: place['state'] || '',
                                    district: place['state abbreviation'] || place['state'] || ''
                                }, 'Global Postal API');
                            }
                        })
                        .catch(function(err) {});
                }, 400);
            }
        }
    }

    function onCountryChange(country) {
        var lblPincode = document.getElementById('lblPincode');
        var lblState = document.getElementById('lblState');
        var lblDistrict = document.getElementById('lblDistrict');
        var phonePrefix = document.getElementById('phonePrefixBadge');
        var pincodeInput = document.getElementById('addressPincode');

        if (country === 'India') {
            if (lblPincode) lblPincode.innerText = 'PIN Code';
            if (lblState) lblState.innerText = 'State';
            if (lblDistrict) lblDistrict.innerText = 'District';
            if (phonePrefix) phonePrefix.innerHTML = '+91 <i class="bi bi-chevron-down" style="font-size: 9px; margin-left: 3px;"></i>';
            if (pincodeInput) {
                pincodeInput.placeholder = '624303';
                pincodeInput.maxLength = 6;
            }
        } else if (country === 'United States') {
            if (lblPincode) lblPincode.innerText = 'ZIP Code';
            if (lblState) lblState.innerText = 'State';
            if (lblDistrict) lblDistrict.innerText = 'County';
            if (phonePrefix) phonePrefix.innerHTML = '+1 <i class="bi bi-chevron-down" style="font-size: 9px; margin-left: 3px;"></i>';
            if (pincodeInput) {
                pincodeInput.placeholder = '10001';
                pincodeInput.maxLength = 10;
            }
        } else if (country === 'United Kingdom') {
            if (lblPincode) lblPincode.innerText = 'Postal Code';
            if (lblState) lblState.innerText = 'Region / County';
            if (lblDistrict) lblDistrict.innerText = 'Borough / District';
            if (phonePrefix) phonePrefix.innerHTML = '+44 <i class="bi bi-chevron-down" style="font-size: 9px; margin-left: 3px;"></i>';
            if (pincodeInput) {
                pincodeInput.placeholder = 'SW1A 1AA';
                pincodeInput.maxLength = 10;
            }
        } else if (country === 'Canada') {
            if (lblPincode) lblPincode.innerText = 'Postal Code';
            if (lblState) lblState.innerText = 'Province';
            if (lblDistrict) lblDistrict.innerText = 'Municipality';
            if (phonePrefix) phonePrefix.innerHTML = '+1 <i class="bi bi-chevron-down" style="font-size: 9px; margin-left: 3px;"></i>';
            if (pincodeInput) {
                pincodeInput.placeholder = 'M5V 2T6';
                pincodeInput.maxLength = 10;
            }
        } else if (country === 'Singapore') {
            if (lblPincode) lblPincode.innerText = 'Postal Code';
            if (lblState) lblState.innerText = 'Region';
            if (lblDistrict) lblDistrict.innerText = 'Sector';
            if (phonePrefix) phonePrefix.innerHTML = '+65 <i class="bi bi-chevron-down" style="font-size: 9px; margin-left: 3px;"></i>';
            if (pincodeInput) {
                pincodeInput.placeholder = '018989';
                pincodeInput.maxLength = 8;
            }
        } else if (country === 'United Arab Emirates') {
            if (lblPincode) lblPincode.innerText = 'Makani / Postal';
            if (lblState) lblState.innerText = 'Emirate';
            if (lblDistrict) lblDistrict.innerText = 'District';
            if (phonePrefix) phonePrefix.innerHTML = '+971 <i class="bi bi-chevron-down" style="font-size: 9px; margin-left: 3px;"></i>';
            if (pincodeInput) {
                pincodeInput.placeholder = '00000';
                pincodeInput.maxLength = 10;
            }
        } else {
            if (lblPincode) lblPincode.innerText = 'Postal Code';
            if (lblState) lblState.innerText = 'State / Province';
            if (lblDistrict) lblDistrict.innerText = 'District / Region';
            if (phonePrefix) phonePrefix.innerHTML = '+ <i class="bi bi-chevron-down" style="font-size: 9px; margin-left: 3px;"></i>';
            if (pincodeInput) {
                pincodeInput.placeholder = 'Postal Code';
                pincodeInput.maxLength = 12;
            }
        }

        if (pincodeInput && pincodeInput.value) {
            onPincodeInput(pincodeInput.value);
        }
    }

    function onLanguageSelectChange(lang) {
        localStorage.setItem('gms_locale', lang);
        if (window.applyApplicationLanguage) {
            window.applyApplicationLanguage(lang);
        }
    }

    function onTimezoneSelectChange(tz) {
        localStorage.setItem('gms_timezone', tz);
        updateLiveClock();
    }

    function updateLiveClock() {
        var tzSelect = document.getElementById('userTimezoneSelect');
        var tz = tzSelect ? tzSelect.value : 'Asia/Kolkata';
        try {
            var now = new Date();
            var timeStr = now.toLocaleTimeString('en-US', { timeZone: tz, hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: true });
            var dateStr = now.toLocaleDateString('en-US', { timeZone: tz, weekday: 'short', day: 'numeric', month: 'short', year: 'numeric' });
            
            var clockEl = document.getElementById('liveClockDisplay');
            var dateEl = document.getElementById('liveDateDisplay');
            var badgeEl = document.getElementById('liveTzBadge');

            if (clockEl) clockEl.innerText = timeStr;
            if (dateEl) dateEl.innerText = dateStr;
            if (badgeEl) {
                var tzLabel = tz.split('/')[1]?.replace('_', ' ') || tz;
                badgeEl.innerText = tzLabel;
            }
        } catch (e) {}
    }

    setInterval(updateLiveClock, 1000);
    updateLiveClock();

    function switchProfileTab(tabName) {
        var panelPersonal = document.getElementById('panelPersonal');
        var panelBiz = document.getElementById('panelBusiness');
        var panelDetails = document.getElementById('panelDetails');
        var btnPersonal = document.getElementById('tabBtnPersonal');
        var btnBiz = document.getElementById('tabBtnBusiness');
        var btnDetails = document.getElementById('tabBtnDetails');

        if (panelPersonal) panelPersonal.style.display = 'none';
        if (panelBiz) panelBiz.style.display = 'none';
        if (panelDetails) panelDetails.style.display = 'none';

        if (btnPersonal) btnPersonal.classList.remove('active');
        if (btnBiz) btnBiz.classList.remove('active');
        if (btnDetails) btnDetails.classList.remove('active');

        if (tabName === 'business') {
            if (panelBiz) panelBiz.style.display = 'flex';
            if (btnBiz) btnBiz.classList.add('active');
        } else if (tabName === 'details') {
            if (panelDetails) panelDetails.style.display = 'flex';
            if (btnDetails) btnDetails.classList.add('active');
            setTimeout(initDetailsMap, 150);
        } else {
            if (panelPersonal) panelPersonal.style.display = 'flex';
            if (btnPersonal) btnPersonal.classList.add('active');
        }
    }

    function switchGeoSubTab(subTabName) {
        var paneHouse = document.getElementById('subTabHousePane');
        var paneOffice = document.getElementById('subTabOfficePane');
        var paneReferral = document.getElementById('subTabReferralPane');
        var btnHouse = document.getElementById('btnSubTabHouse');
        var btnOffice = document.getElementById('btnSubTabOffice');
        var btnReferral = document.getElementById('btnSubTabReferral');
        var hiddenLocType = document.getElementById('hiddenLocationType');

        if (paneHouse) paneHouse.style.display = 'none';
        if (paneOffice) paneOffice.style.display = 'none';
        if (paneReferral) paneReferral.style.display = 'none';

        if (btnHouse) btnHouse.classList.remove('active');
        if (btnOffice) btnOffice.classList.remove('active');
        if (btnReferral) btnReferral.classList.remove('active');

        if (subTabName === 'office') {
            if (paneOffice) paneOffice.style.display = 'block';
            if (btnOffice) btnOffice.classList.add('active');
            if (hiddenLocType) hiddenLocType.value = 'OFFICE';
        } else if (subTabName === 'referral') {
            if (paneReferral) paneReferral.style.display = 'block';
            if (btnReferral) btnReferral.classList.add('active');
        } else {
            if (paneHouse) paneHouse.style.display = 'block';
            if (btnHouse) btnHouse.classList.add('active');
            if (hiddenLocType) hiddenLocType.value = 'HOUSE';
        }
    }

    var detailsMap = null;
    var detailsMarker = null;
    var streetLayer = null;
    var satelliteLayer = null;
    var currentMapLayer = 'street';

    function initDetailsMap() {
        var container = document.getElementById('detailsMapContainer');
        if (!container) return;

        if (detailsMap) {
            setTimeout(function() {
                detailsMap.invalidateSize();
            }, 200);
            return;
        }

        var latInput = document.getElementById('geoLatitude');
        var lngInput = document.getElementById('geoLongitude');

        var defaultLat = 10.3673; // Central TN fallback
        var defaultLng = 77.9803;
        var zoomLevel = 12;

        if (latInput && latInput.value && !isNaN(parseFloat(latInput.value))) {
            defaultLat = parseFloat(latInput.value);
            zoomLevel = 15;
        }
        if (lngInput && lngInput.value && !isNaN(parseFloat(lngInput.value))) {
            defaultLng = parseFloat(lngInput.value);
        }

        try {
            detailsMap = L.map('detailsMapContainer', {
                center: [defaultLat, defaultLng],
                zoom: zoomLevel
            });

            // Google Maps Roadmap (Full place names, cities, towns, streets, POIs like Google Maps)
            streetLayer = L.tileLayer('https://{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}', {
                maxZoom: 20,
                subdomains: ['mt0', 'mt1', 'mt2', 'mt3'],
                attribution: '&copy; Google Maps'
            });

            // Google Maps Satellite Hybrid (Satellite imagery WITH high-contrast place & street labels)
            satelliteLayer = L.tileLayer('https://{s}.google.com/vt/lyrs=y&x={x}&y={y}&z={z}', {
                maxZoom: 20,
                subdomains: ['mt0', 'mt1', 'mt2', 'mt3'],
                attribution: '&copy; Google Maps'
            });

            streetLayer.addTo(detailsMap);

            detailsMarker = L.marker([defaultLat, defaultLng], { draggable: true }).addTo(detailsMap);

            detailsMarker.on('dragend', function() {
                var pos = detailsMarker.getLatLng();
                updateLatLngFields(pos.lat, pos.lng);
            });

            detailsMap.on('click', function(e) {
                detailsMarker.setLatLng(e.latlng);
                updateLatLngFields(e.latlng.lat, e.latlng.lng);
            });

            if (latInput && latInput.value && lngInput && lngInput.value) {
                detailsMarker.bindPopup('<b>Registered Entrance</b><br>' + defaultLat.toFixed(5) + ', ' + defaultLng.toFixed(5)).openPopup();
                updateLatLngFields(defaultLat, defaultLng);
            }

            setTimeout(function() {
                detailsMap.invalidateSize();
            }, 250);
        } catch (e) {
            console.error('Error initializing Leaflet map:', e);
        }
    }

    function setMapBaseLayer(layerType) {
        if (!detailsMap || !streetLayer || !satelliteLayer) return;
        var btnStreet = document.getElementById('btnMapStreet');
        var btnSatellite = document.getElementById('btnMapSatellite');

        if (layerType === 'satellite') {
            if (detailsMap.hasLayer(streetLayer)) detailsMap.removeLayer(streetLayer);
            if (!detailsMap.hasLayer(satelliteLayer)) satelliteLayer.addTo(detailsMap);
            if (btnStreet) btnStreet.classList.remove('active');
            if (btnSatellite) btnSatellite.classList.add('active');
            currentMapLayer = 'satellite';
        } else {
            if (detailsMap.hasLayer(satelliteLayer)) detailsMap.removeLayer(satelliteLayer);
            if (!detailsMap.hasLayer(streetLayer)) streetLayer.addTo(detailsMap);
            if (btnSatellite) btnSatellite.classList.remove('active');
            if (btnStreet) btnStreet.classList.add('active');
            currentMapLayer = 'street';
        }
    }

    var autoLocateDebounceTimer = null;
    function debounceAutoLocate(query) {
        if (autoLocateDebounceTimer) clearTimeout(autoLocateDebounceTimer);
        if (!query || query.trim().length < 3) return;
        autoLocateDebounceTimer = setTimeout(function() {
            searchAndLocate(query);
        }, 700);
    }

    function onGeoPincodeInput(val) {
        if (!val) return;
        var cleanPin = val.replace(/\D/g, '');
        if (cleanPin.length === 6) {
            locateByPincode(cleanPin);
        } else {
            debounceAutoLocate(val);
        }
    }

    function locateByPincode(pin) {
        if (!pin) return;
        var cleanPin = pin.toString().replace(/\D/g, '');
        var statusEl = document.getElementById('mapPinStatusText');
        if (statusEl) {
            statusEl.innerHTML = '<span style="color: #38bdf8;"><i class="bi bi-arrow-repeat spin"></i> Locating Pincode ' + cleanPin + '...</span>';
        }

        // 1. Check Offline Database first for instantaneous, precise locality resolution
        if (typeof PINCODE_OFFLINE_DB !== 'undefined' && PINCODE_OFFLINE_DB[cleanPin]) {
            var loc = PINCODE_OFFLINE_DB[cleanPin];
            var cityInput = document.getElementById('houseCityInput');
            if (cityInput && (!cityInput.value || cityInput.value.trim() === '')) {
                cityInput.value = loc.city;
            }

            var preciseQuery = loc.city + ', ' + loc.district + ', ' + loc.state + ', India';
            fetch('https://nominatim.openstreetmap.org/search?format=json&q=' + encodeURIComponent(preciseQuery) + '&limit=1')
                .then(function(r) { return r.json(); })
                .then(function(d) {
                    if (d && d.length > 0) {
                        applyPrecisePincodeLocation(d[0], loc.city, loc.district, cleanPin);
                    } else {
                        fetch('https://nominatim.openstreetmap.org/search?format=json&q=' + encodeURIComponent(loc.district + ', ' + cleanPin + ', India') + '&limit=1')
                            .then(function(r2) { return r2.json(); })
                            .then(function(d2) {
                                if (d2 && d2.length > 0) {
                                    applyPrecisePincodeLocation(d2[0], loc.city, loc.district, cleanPin);
                                }
                            });
                    }
                })
                .catch(function(e) {
                    console.warn('Offline pincode Nominatim failed:', e);
                });
            return;
        }

        // 2. Query India Post API to get exact post office name and locality
        fetch('https://api.postalpincode.in/pincode/' + cleanPin)
            .then(function(res) { return res.json(); })
            .then(function(result) {
                if (result && result[0] && result[0].Status === 'Success' && result[0].PostOffice && result[0].PostOffice.length > 0) {
                    var po = result[0].PostOffice[0];
                    var poName = po.Name;
                    var district = po.District;
                    var state = po.State;

                    var cityInput = document.getElementById('houseCityInput');
                    if (cityInput && (!cityInput.value || cityInput.value.trim() === '')) {
                        cityInput.value = poName + ' / ' + district;
                    }

                    var query = poName + ', ' + district + ', ' + state + ', India';
                    fetch('https://nominatim.openstreetmap.org/search?format=json&q=' + encodeURIComponent(query) + '&limit=1')
                        .then(function(r) { return r.json(); })
                        .then(function(d) {
                            if (d && d.length > 0) {
                                applyPrecisePincodeLocation(d[0], poName, district, cleanPin);
                            } else {
                                fetch('https://nominatim.openstreetmap.org/search?postalcode=' + cleanPin + '&country=India&format=json&limit=1')
                                    .then(function(r2) { return r2.json(); })
                                    .then(function(d2) {
                                        if (d2 && d2.length > 0) {
                                            applyPrecisePincodeLocation(d2[0], poName, district, cleanPin);
                                        }
                                    });
                            }
                        });
                } else {
                    // 3. Direct Nominatim Postal code search
                    fetch('https://nominatim.openstreetmap.org/search?postalcode=' + cleanPin + '&country=India&format=json&limit=1')
                        .then(function(res2) { return res2.json(); })
                        .then(function(data2) {
                            if (data2 && data2.length > 0) {
                                applyPrecisePincodeLocation(data2[0], 'Area ' + cleanPin, '', cleanPin);
                            } else if (statusEl) {
                                statusEl.innerHTML = '<span style="color: #fbbf24;"><i class="bi bi-exclamation-triangle"></i> Pincode ' + cleanPin + ' not found. Try entering town or area name.</span>';
                            }
                        });
                }
            })
            .catch(function(err) {
                fetch('https://nominatim.openstreetmap.org/search?postalcode=' + cleanPin + '&country=India&format=json&limit=1')
                    .then(function(res3) { return res3.json(); })
                    .then(function(data3) {
                        if (data3 && data3.length > 0) {
                            applyPrecisePincodeLocation(data3[0], 'Area ' + cleanPin, '', cleanPin);
                        }
                    });
            });
    }

    function applyPrecisePincodeLocation(geoItem, placeName, district, pin) {
        var lat = parseFloat(geoItem.lat);
        var lon = parseFloat(geoItem.lon);
        if (isNaN(lat) || isNaN(lon)) return;

        updateLatLngFields(lat, lon);

        if (detailsMap && detailsMarker) {
            var newLatLng = new L.LatLng(lat, lon);
            detailsMarker.setLatLng(newLatLng);
            detailsMap.setView(newLatLng, 16);
            var title = placeName + (district ? ', ' + district : '') + ' (' + pin + ')';
            detailsMarker.bindPopup('<b><i class="bi bi-geo-alt-fill" style="color: #38bdf8;"></i> ' + title + '</b><br><small style="color: #34d399;">Pincode Area Located! Drag pin to your exact entrance</small>').openPopup();
        }

        var statusEl = document.getElementById('mapPinStatusText');
        if (statusEl) {
            statusEl.innerHTML = '<span style="color: #34d399;"><i class="bi bi-check-circle-fill"></i> Pincode <strong>' + pin + '</strong> located: ' + placeName + (district ? ', ' + district : '') + '</span>';
        }
    }

    function searchAndLocate(query) {
        if (!query || !query.trim()) return;
        var q = query.trim();

        // Check if query is a 6-digit Pincode
        if (/^\d{6}$/.test(q)) {
            locateByPincode(q);
            return;
        }

        var fullQuery = q;
        if (!q.toLowerCase().includes('tamil nadu') && !q.toLowerCase().includes('india')) {
            fullQuery = q + ', Tamil Nadu, India';
        }

        var statusEl = document.getElementById('mapPinStatusText');
        if (statusEl) {
            statusEl.innerHTML = '<span style="color: #38bdf8;"><i class="bi bi-arrow-repeat spin"></i> Auto-locating "' + q + '"...</span>';
        }

        fetch('https://nominatim.openstreetmap.org/search?format=json&q=' + encodeURIComponent(fullQuery) + '&limit=1')
            .then(function(res) { return res.json(); })
            .then(function(data) {
                if (data && data.length > 0) {
                    applyGeocodedLocation(data[0], q);
                } else {
                    fetch('https://nominatim.openstreetmap.org/search?format=json&q=' + encodeURIComponent(q) + '&limit=1')
                        .then(function(r) { return r.json(); })
                        .then(function(d) {
                            if (d && d.length > 0) {
                                applyGeocodedLocation(d[0], q);
                            } else if (statusEl) {
                                statusEl.innerHTML = '<span style="color: #fbbf24;"><i class="bi bi-exclamation-triangle"></i> Location not found. Try adding city name or use GPS.</span>';
                            }
                        });
                }
            })
            .catch(function(err) {
                console.warn('Geocoding search failed:', err);
            });
    }

    function applyGeocodedLocation(geoItem, queryLabel) {
        var lat = parseFloat(geoItem.lat);
        var lon = parseFloat(geoItem.lon);
        if (isNaN(lat) || isNaN(lon)) return;

        updateLatLngFields(lat, lon);

        if (detailsMap && detailsMarker) {
            var newLatLng = new L.LatLng(lat, lon);
            detailsMarker.setLatLng(newLatLng);
            detailsMap.setView(newLatLng, 16);
            var shortName = geoItem.display_name ? geoItem.display_name.split(',')[0] : queryLabel;
            detailsMarker.bindPopup('<b>' + shortName + '</b><br><small style="color: #38bdf8;">Near typed location &bull; Drag pin to fine-tune</small>').openPopup();
        }

        var statusEl = document.getElementById('mapPinStatusText');
        if (statusEl) {
            var shortTitle = geoItem.display_name ? geoItem.display_name.split(',')[0] : queryLabel;
            statusEl.innerHTML = '<span style="color: #34d399;"><i class="bi bi-check-circle-fill"></i> Pinned near: ' + shortTitle + '</span>';
        }
    }

    function updateLatLngFields(lat, lng) {
        var latInput = document.getElementById('geoLatitude');
        var lngInput = document.getElementById('geoLongitude');
        if (latInput) latInput.value = lat.toFixed(6);
        if (lngInput) lngInput.value = lng.toFixed(6);

        var statusEl = document.getElementById('mapPinStatusText');
        if (statusEl && !statusEl.innerText.includes('near:')) {
            statusEl.innerHTML = '<span style="color: #34d399;"><i class="bi bi-check-circle-fill"></i> Pinned at: ' + lat.toFixed(5) + ', ' + lng.toFixed(5) + '</span>';
        }

        var gMapsLink = document.getElementById('googleMapsExternalLink');
        if (gMapsLink) {
            gMapsLink.href = 'https://www.google.com/maps?q=' + lat + ',' + lng;
        }
    }

    function onCoordManualInput() {
        var latInput = document.getElementById('geoLatitude');
        var lngInput = document.getElementById('geoLongitude');
        if (!latInput || !lngInput) return;

        var lat = parseFloat(latInput.value);
        var lng = parseFloat(lngInput.value);

        if (!isNaN(lat) && !isNaN(lng) && lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180) {
            if (detailsMap && detailsMarker) {
                var newLatLng = new L.LatLng(lat, lng);
                detailsMarker.setLatLng(newLatLng);
                detailsMap.panTo(newLatLng);
            }
            var gMapsLink = document.getElementById('googleMapsExternalLink');
            if (gMapsLink) {
                gMapsLink.href = 'https://www.google.com/maps?q=' + lat + ',' + lng;
            }
        }
    }

    function detectUserLocation() {
        if (!navigator.geolocation) {
            alert('Geolocation is not supported by your browser.');
            return;
        }

        var statusEl = document.getElementById('mapPinStatusText');
        if (statusEl) {
            statusEl.innerHTML = '<span style="color: #38bdf8;"><i class="bi bi-arrow-repeat spin"></i> Querying device GPS coordinates...</span>';
        }

        navigator.geolocation.getCurrentPosition(
            function(pos) {
                var lat = pos.coords.latitude;
                var lng = pos.coords.longitude;
                updateLatLngFields(lat, lng);

                if (detailsMap && detailsMarker) {
                    var newLatLng = new L.LatLng(lat, lng);
                    detailsMarker.setLatLng(newLatLng);
                    detailsMap.setView(newLatLng, 16);
                    detailsMarker.bindPopup('<b>Current Device Location</b><br>' + lat.toFixed(5) + ', ' + lng.toFixed(5)).openPopup();
                }
            },
            function(err) {
                if (statusEl) {
                    statusEl.innerHTML = '<span style="color: #f87171;"><i class="bi bi-x-circle-fill"></i> GPS access denied or unavailable.</span>';
                }
                alert('GPS error: ' + (err.message || 'Permission denied'));
            },
            { enableHighAccuracy: true, timeout: 10000, maximumAge: 0 }
        );
    }

    function openGoogleMapsDirections(e) {
        var latInput = document.getElementById('geoLatitude');
        var lngInput = document.getElementById('geoLongitude');
        var lat = latInput ? latInput.value : '';
        var lng = lngInput ? lngInput.value : '';

        if (!lat || !lng) {
            if (e) e.preventDefault();
            alert('Please select or pin a location on the map first.');
            return false;
        }
    }

    function onLocationTypeChange(type) {
        switchGeoSubTab(type === 'OFFICE' ? 'office' : 'house');
    }

    function onConstitutionChange(val) {
        var partnerRow = document.getElementById('partnerDetailsRow');
        if (!partnerRow) return;
        if (val === 'PARTNERSHIP' || val === 'LLP') {
            partnerRow.style.display = 'grid';
        } else {
            partnerRow.style.display = 'none';
        }
    }

    function updateDocBadge(input, badgeId) {
        var badge = document.getElementById(badgeId);
        if (!badge) return;
        if (input.files && input.files[0]) {
            badge.innerHTML = '<span class="doc-badge-success"><i class="bi bi-check-circle-fill"></i> ' + input.files[0].name + ' (Ready to upload)</span>';
        }
    }

    // Trigger initial country & pincode check on load
    document.addEventListener('DOMContentLoaded', function() {
        var countryVal = document.getElementById('addressCountry')?.value;
        if (countryVal) onCountryChange(countryVal);

        var cType = document.getElementById('constitutionTypeSelect');
        if (cType) onConstitutionChange(cType.value);

        var urlParams = new URLSearchParams(window.location.search);
        var tabParam = urlParams.get('tab');
        if (tabParam === 'business') {
            switchProfileTab('business');
        } else if (tabParam === 'details' || '${activeTab}' === 'details') {
            switchProfileTab('details');
        }
    });

    function previewAvatar(input) {
        if (input.files && input.files[0]) {
            var reader = new FileReader();
            reader.onload = function(e) {
                var preview = document.getElementById('avatarImgPreview');
                var fallback = document.getElementById('avatarIconFallback');
                if (preview) {
                    preview.src = e.target.result;
                    preview.style.display = 'block';
                }
                if (fallback) {
                    fallback.style.display = 'none';
                }
            };
            reader.readAsDataURL(input.files[0]);
        }
    }
</script>
</body>
</html>
