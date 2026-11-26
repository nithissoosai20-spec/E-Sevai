<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <title><g:layoutTitle default="Money Lender | Management System"/></title>
    <asset:link rel="icon" href="favicon.ico" type="image/x-ico"/>
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"/>
    <asset:stylesheet src="application.css"/>

    <script>
        (function() {
            var savedTheme = localStorage.getItem('gms_theme') || '${session.themePreference == "LIGHT" || session.loggedInUser?.themePreference == "LIGHT" ? "light" : "dark"}';
            if (savedTheme === 'light') {
                document.documentElement.setAttribute('data-theme', 'light');
            } else {
                document.documentElement.setAttribute('data-theme', 'dark');
            }
            var sessionLang = '${session.preferredLanguage ?: (session.loggedInUser?.preferredLanguage ?: "")}';
            var localLang = localStorage.getItem('gms_locale');
            var activeLang = sessionLang || localLang || 'en';
            window.APP_LOCALE = activeLang;
            localStorage.setItem('gms_locale', activeLang);
            document.documentElement.setAttribute('lang', activeLang);

            var sessionTz = '${session.userTimezone ?: (session.loggedInUser?.timezone ?: "")}';
            var localTz = localStorage.getItem('gms_timezone');
            var activeTz = sessionTz || localTz || 'Asia/Kolkata';
            window.APP_TIMEZONE = activeTz;
            localStorage.setItem('gms_timezone', activeTz);
        })();
    </script>

    <style>
        :root {
            --dash-bg: #071324;
            --dash-surface: #0c1e38;
            --dash-surface-hover: #102749;
            --dash-border: #16325c;
            --dash-text: #f1f5f9;
            --dash-muted: #8ba2c4;
            --page-bg: #071324;
        }

        body {
            background-color: #071324 !important;
            color: #f1f5f9 !important;
        }

        /* Light Theme Dynamic Styles */
        html[data-theme="light"] {
            --dash-bg: #f8fafc;
            --dash-surface: #ffffff;
            --dash-surface-hover: #f1f5f9;
            --dash-border: #cbd5e1;
            --dash-text: #0f172a;
            --dash-muted: #64748b;
            --page-bg: #f8fafc;
        }

        html[data-theme="light"] body {
            background-color: #f8fafc !important;
            color: #0f172a !important;
        }

        html[data-theme="light"] .site-header {
            background: #ffffff !important;
            border-bottom: 1px solid #cbd5e1 !important;
        }

        html[data-theme="light"] .app-universal-sidebar {
            background: #ffffff !important;
            border-right: 1px solid #cbd5e1 !important;
        }

        html[data-theme="light"] .site-footer {
            background: #ffffff !important;
            border-top: 1px solid #cbd5e1 !important;
            color: #64748b !important;
        }

        html[data-theme="light"] .dash-nav-item a {
            color: #475569 !important;
        }

        html[data-theme="light"] .dash-nav-item a:hover,
        html[data-theme="light"] .dash-nav-item a.active {
            background: rgba(37, 99, 235, 0.1) !important;
            color: #2563eb !important;
        }

        html[data-theme="light"] .profile-card,
        html[data-theme="light"] .profile-summary-card,
        html[data-theme="light"] .settings-card,
        html[data-theme="light"] .bank-main-card,
        html[data-theme="light"] .profile-action-bar,
        html[data-theme="light"] .settings-action-bar {
            background: #ffffff !important;
            border-color: #cbd5e1 !important;
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.06) !important;
        }

        html[data-theme="light"] .summary-user-name,
        html[data-theme="light"] .settings-card-title,
        html[data-theme="light"] .profile-card-header span,
        html[data-theme="light"] .bank-card-header span,
        html[data-theme="light"] .verified-headline {
            color: #0f172a !important;
        }

        /* Executive Theme Custom Scrollbar (Cross-Browser Theme-Matched) */
        html {
            scrollbar-width: thin;
            scrollbar-color: #1e3a5f #071324;
        }

        ::-webkit-scrollbar {
            width: 8px;
            height: 8px;
        }

        ::-webkit-scrollbar-track {
            background: #071324 !important;
        }

        ::-webkit-scrollbar-thumb {
            background: #1e3a5f !important;
            border-radius: 6px;
            border: 2px solid #071324 !important;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: #2563eb !important;
        }

        ::-webkit-scrollbar-corner {
            background: #071324 !important;
        }

        * {
            scrollbar-width: thin;
            scrollbar-color: #1e3a5f #071324;
        }

        .site-header {
            background: #091a33 !important;
            border-bottom: 1px solid #16325c !important;
        }

        .main-nav a {
            color: #94a3b8 !important;
            transition: color 0.15s;
        }
        .main-nav a:hover, .main-nav a.active {
            color: #ffffff !important;
        }
        .main-nav a.active {
            border-bottom: 2.5px solid #2563eb !important;
            padding-bottom: 4px !important;
        }
        .main-nav a.active::after {
            display: none !important;
            content: none !important;
        }

        .site-footer {
            background: #091a33 !important;
            border-top: 1px solid #16325c !important;
            color: #94a3b8 !important;
        }
        .site-footer a {
            color: #94a3b8 !important;
        }
        .site-footer a:hover {
            color: #ffffff !important;
        }

        /* Floating Modern Auto-dismiss Notification Toast */
        .flash-container {
            position: fixed !important;
            top: 86px !important;
            right: 24px !important;
            z-index: 999999 !important;
            max-width: 480px !important;
            display: flex !important;
            flex-direction: column !important;
            gap: 10px !important;
            pointer-events: none !important;
        }
        .flash-alert {
            pointer-events: auto;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 14px;
            padding: 12px 18px;
            border-radius: 10px;
            font-size: 13.5px;
            font-weight: 600;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.45);
            animation: flashSlideIn 0.35s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }
        @keyframes flashSlideIn {
            from { opacity: 0; transform: translateY(-16px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .flash-success {
            background: #064e3b !important;
            border: 1px solid #10b981 !important;
            color: #ecfdf5 !important;
        }
        .flash-danger {
            background: #7f1d1d !important;
            border: 1px solid #ef4444 !important;
            color: #fef2f2 !important;
        }
        .flash-close-btn {
            background: transparent;
            border: none;
            color: inherit;
            font-size: 20px;
            line-height: 1;
            cursor: pointer;
            opacity: 0.8;
            padding: 0 4px;
        }
        .flash-close-btn:hover {
            opacity: 1;
        }

        /* Universal Back Button for Sub-pages */
        .subpage-back-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: rgba(255, 255, 255, 0.05);
            color: #94a3b8;
            border: 1px solid #16325c;
            padding: 6px 14px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.15s ease;
            margin-bottom: 16px;
        }
        .subpage-back-btn:hover {
            background: rgba(255, 255, 255, 0.1);
            color: #ffffff;
            border-color: #2563eb;
        }

        /* Top Header User Profile Dropdown (Strictly Vertical Stack) */
        .global-user-dropdown-wrap {
            position: relative;
        }
        .global-dropdown-menu {
            position: absolute;
            right: 0;
            top: calc(100% + 8px);
            background: #0c1e38 !important;
            border: 1px solid #16325c !important;
            border-radius: 12px !important;
            box-shadow: 0 12px 36px rgba(0, 0, 0, 0.6) !important;
            width: 230px !important;
            z-index: 99999 !important;
            overflow: hidden !important;
            padding: 6px 0 !important;
            display: none;
            flex-direction: column !important;
        }
        .global-dropdown-menu.show {
            display: flex !important;
            flex-direction: column !important;
        }
        .global-dd-item {
            display: flex !important;
            flex-direction: row !important;
            align-items: center !important;
            width: 100% !important;
            box-sizing: border-box !important;
            gap: 12px !important;
            padding: 10px 18px !important;
            font-size: 13.5px !important;
            color: #cbd5e1 !important;
            text-decoration: none !important;
            transition: background 0.15s, color 0.15s !important;
            white-space: nowrap !important;
            cursor: pointer !important;
        }
        .global-dd-item:hover {
            background: rgba(37, 99, 235, 0.2) !important;
            color: #ffffff !important;
        }
        .global-dd-item i {
            font-size: 16px !important;
            color: #38bdf8 !important;
            width: 20px !important;
            text-align: center !important;
            flex-shrink: 0 !important;
        }

        /* Sidebar Top Section & Toggle Button */
        .sidebar-top-section {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }
        .sidebar-toggle-header {
            display: flex;
            justify-content: flex-end;
            align-items: center;
            width: 100%;
            margin-bottom: 2px;
            padding: 0 2px;
            box-sizing: border-box;
        }
        .btn-sidebar-toggle {
            background: #0c1e38;
            border: 1px solid #16325c;
            color: #cbd5e1;
            border-radius: 6px;
            width: 28px;
            height: 28px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.2s ease;
            padding: 0;
        }
        .btn-sidebar-toggle i {
            font-size: 16px;
            line-height: 1;
        }
        .btn-sidebar-toggle:hover {
            background: rgba(37, 99, 235, 0.2);
            border-color: #2563eb;
            color: #ffffff;
        }

        /* Universal App Layout: Lock sidebar & container so they remain 100% STILL (No up/down movement) */
        .site-main.app-logged-in-main {
            overflow: hidden !important;
        }
        .app-universal-container {
            width: 100% !important;
            height: 100% !important;
            overflow: hidden !important;
        }
        .app-universal-sidebar {
            overflow: hidden !important;
            overflow-y: hidden !important;
            overscroll-behavior: contain !important;
            user-select: none;
            scrollbar-width: none !important;
            -ms-overflow-style: none !important;
        }
        .app-universal-sidebar::-webkit-scrollbar {
            display: none !important;
            width: 0 !important;
            height: 0 !important;
            background: transparent !important;
        }
        .app-main-canvas {
            flex: 1 !important;
            min-width: 0 !important;
            height: 100% !important;
            overflow-y: auto !important;
            overflow-x: hidden !important;
            overscroll-behavior-y: contain !important;
        }

        /* Responsive sidebar scaling for lower height screens (e.g. 768p displays) */
        @media (max-height: 750px) {
            .app-universal-sidebar {
                padding: 6px 6px !important;
            }
            .dash-nav-item a {
                padding: 5px 8px !important;
                font-size: 12px !important;
            }
            .sidebar-badge-box {
                padding: 4px 6px !important;
                margin-top: 4px !important;
            }
            .sidebar-badge-box h5 {
                font-size: 10.5px !important;
                margin: 2px 0 !important;
            }
            .sidebar-badge-box p {
                display: none !important;
            }
        }

        /* Collapsed Sidebar */
        .app-universal-sidebar.collapsed {
            width: 64px !important;
        }
        .app-universal-sidebar.collapsed .sidebar-toggle-header {
            justify-content: center !important;
            padding: 0 !important;
        }
        .app-universal-sidebar.collapsed .sidebar-text,
        .app-universal-sidebar.collapsed .sidebar-badge-box {
            display: none !important;
        }
        .app-universal-sidebar.collapsed .dash-nav-item a {
            justify-content: center !important;
            padding: 10px 0 !important;
        }
    </style>
    <g:layoutHead/>
</head>

<body>
<header class="site-header">
    <div class="nav-wrap">
        <a class="brand" href="${createLink(uri: session.loggedInUser ? '/dashboard' : '/')}" aria-label="Money Lender Management System home">
            <img src="${resource(dir: 'images', file: 'app-logo.png')}" alt="Logo" style="height: 52px; width: 52px; object-fit: contain; flex-shrink: 0; background: transparent; padding: 0;" />
            <div>
                <div class="brand-name">Money Lender</div>
                <div class="brand-sub">Management System</div>
                <span class="eyebrow">FAIR • TRANSPARENT • ACCOUNTABLE</span>
            </div>
        </a>

        <g:if test="${!session.loggedInUser}">
            <nav class="main-nav" aria-label="Main navigation">
                <a class="${request.forwardURI == '/' || request.forwardURI == '/home' || request.forwardURI.endsWith('/index') ? 'active' : ''}" href="${createLink(uri: '/')}">Home</a>
                <a class="${request.forwardURI == '/about' ? 'active' : ''}" href="${createLink(uri: '/about')}">About</a>
                <a class="${request.forwardURI == '/contact' ? 'active' : ''}" href="${createLink(uri: '/contact')}">Contact</a>
            </nav>
        </g:if>
        <g:else>
            <!-- Clean Header Center: No horizontal menu bar; reserved for announcements / ads -->
            <div class="header-ad-center-space" style="flex: 1; text-align: center; color: #64748b; font-size: 12px;"></div>
        </g:else>

        <div class="nav-actions">
            <g:if test="${!session.loggedInUser}">
                <a class="btn-nav-outline" href="${createLink(uri: '/login')}">
                    <i class="bi bi-person-fill"></i> Login
                </a>
                <a class="btn-nav-primary" href="${createLink(uri: '/register')}">
                    <i class="bi bi-card-checklist"></i> Register
                </a>
            </g:if>
            <g:else>
                <!-- Notification Bell Drawer Trigger -->
                <a href="javascript:void(0)" onclick="if(typeof openNotificationDrawer === 'function'){openNotificationDrawer();}else{window.location.href='${createLink(uri: '/dashboard')}';}" class="notif-bell-btn" title="View Notifications" style="position: relative; width: 36px; height: 36px; border-radius: 50%; background: #0c1e38; border: 1px solid #16325c; display: inline-flex; align-items: center; justify-content: center; color: #cbd5e1; font-size: 15px; margin-right: 8px; text-decoration: none;">
                    <i class="bi bi-bell"></i>
                </a>

                <!-- Global Topbar User Profile Dropdown -->
                <div class="global-user-dropdown-wrap">
                    <button type="button" class="global-user-btn" onclick="toggleGlobalUserDropdown(event)" style="background: #0c1e38; border: 1px solid #16325c; color: #ffffff; padding: 6px 14px; border-radius: 999px; display: inline-flex; align-items: center; gap: 8px; cursor: pointer; font-size: 13px; font-weight: 600;">
                        <span style="width: 26px; height: 26px; border-radius: 50%; background: linear-gradient(135deg, #1d4ed8, #2563eb); color: #fff; display: inline-flex; align-items: center; justify-content: center; font-size: 12px; font-weight: 700;">
                            ${session.loggedInUser.fullName ? session.loggedInUser.fullName.substring(0, 1).toUpperCase() : 'U'}
                        </span>
                        <span>${session.loggedInUser.fullName ?: session.loggedInUser.username}</span>
                        <i class="bi bi-chevron-down" style="font-size: 11px; color: #94a3b8; margin-left: 2px;"></i>
                    </button>

                    <!-- Proper Vertical One-by-One Dropdown Menu -->
                    <div class="global-dropdown-menu" id="globalUserMenu">
                        <div style="padding: 12px 18px; border-bottom: 1px solid #16325c; background: rgba(255,255,255,0.02);">
                            <div style="font-weight: 700; color: #ffffff; font-size: 14px; line-height: 1.2;">${session.loggedInUser.fullName ?: session.loggedInUser.username}</div>
                            <div style="font-size: 11.5px; color: #94a3b8; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; margin-top: 3px;">${session.loggedInUser.email}</div>
                        </div>
                        <a href="${createLink(controller: 'user', action: 'profile')}" class="global-dd-item">
                            <i class="bi bi-person"></i> <span>Profile</span>
                        </a>
                        <a href="${createLink(controller: 'user', action: 'bankDetails')}" class="global-dd-item">
                            <i class="bi bi-bank"></i> <span>Bank A/C Details</span>
                        </a>
                        <g:if test="${session.isAdmin || session.isLender || session.userType == 'LENDER' || (session.userType != 'BORROWER' && session.loggedInUser?.userType != 'BORROWER')}">
                            <a href="${createLink(controller: 'user', action: 'preferences')}" class="global-dd-item">
                                <i class="bi bi-sliders2"></i> <span>Lender Preferences</span>
                            </a>
                        </g:if>
                        <a href="${createLink(controller: 'user', action: 'settings')}" class="global-dd-item">
                            <i class="bi bi-gear"></i> <span>Settings</span>
                        </a>
                        <div style="height: 1px; background: #16325c; margin: 4px 0;"></div>
                        <a href="${createLink(uri: '/logout')}" class="global-dd-item" style="color: #f87171;">
                            <i class="bi bi-box-arrow-right" style="color: #f87171;"></i> <span>Logout</span>
                        </a>
                    </div>
                </div>
            </g:else>
        </div>
    </div>
</header>

<main class="site-main ${session.loggedInUser ? 'app-logged-in-main' : ''}">
    <g:if test="${!session.loggedInUser}">
        <g:if test="${flash.message || flash.error}">
            <div class="flash-container" id="globalFlashAlerts">
                <g:if test="${flash.message}">
                    <div class="flash-alert flash-success">
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i class="bi bi-check-circle-fill" style="color: #34d399; font-size: 16px;"></i>
                            <div><g:encodeAs codec="HTML">${flash.message}</g:encodeAs></div>
                        </div>
                        <button type="button" class="flash-close-btn" onclick="closeFlashAlert(this)" aria-label="Close">&times;</button>
                    </div>
                </g:if>
                <g:if test="${flash.error}">
                    <div class="flash-alert flash-danger">
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i class="bi bi-exclamation-triangle-fill" style="color: #f87171; font-size: 16px;"></i>
                            <div><g:encodeAs codec="HTML">${flash.error}</g:encodeAs></div>
                        </div>
                        <button type="button" class="flash-close-btn" onclick="closeFlashAlert(this)" aria-label="Close">&times;</button>
                    </div>
                </g:if>
            </div>
        </g:if>
        <g:layoutBody/>
    </g:if>
    <g:else>
        <div class="app-universal-container">
            <!-- Universal Left Sidebar Navigation (Logo removed because it's in top header!) -->
            <aside class="app-universal-sidebar" id="appUniversalSidebar">
                <div class="sidebar-top-section">
                    <!-- Sidebar Toggle Row (Moves to right corner when expanded, centered above Home when collapsed) -->
                    <div class="sidebar-toggle-header">
                        <button type="button" class="btn-sidebar-toggle" onclick="toggleUniversalSidebar()" title="Toggle Navigation Sidebar">
                            <i class="bi bi-list"></i>
                        </button>
                    </div>

                    <ul class="dash-nav-list">
                        <li class="dash-nav-item">
                            <a href="${createLink(uri: '/')}" class="${request.forwardURI == '/' ? 'active' : ''}">
                                <i class="bi bi-house-door"></i>
                                <span class="sidebar-text">Home</span>
                            </a>
                        </li>
                        <li class="dash-nav-item">
                            <a href="${createLink(uri: '/dashboard')}" class="${request.forwardURI == '/dashboard' || request.forwardURI == '/home/dashboard' ? 'active' : ''}">
                                <i class="bi bi-speedometer2"></i>
                                <span class="sidebar-text">Dashboard</span>
                            </a>
                        </li>
                        <g:if test="${!session.isBorrower && session.userType != 'BORROWER' && session.loggedInUser?.userType != 'BORROWER'}">
                            <li class="dash-nav-item">
                                <a href="${createLink(controller: 'grievance', action: 'searchDefaulter')}" class="${request.forwardURI.startsWith('/grievance/searchDefaulter') && params.mode != 'matching' ? 'active' : ''}">
                                    <i class="bi bi-search"></i>
                                    <span class="sidebar-text">Find Borrowers</span>
                                </a>
                            </li>
                        </g:if>
                        <g:if test="${session.isAdmin || (!session.isLender && session.userType != 'LENDER' && (session.isBorrower || session.userType == 'BORROWER' || session.loggedInUser?.userType == 'BORROWER'))}">
                            <li class="dash-nav-item">
                                <a href="${createLink(controller: 'grievance', action: 'searchLender')}" class="${request.forwardURI.startsWith('/grievance/searchLender') ? 'active' : ''}">
                                    <i class="bi bi-building"></i>
                                    <span class="sidebar-text">Find Lenders</span>
                                </a>
                            </li>
                        </g:if>
                        <g:if test="${!session.isBorrower && session.userType != 'BORROWER' && session.loggedInUser?.userType != 'BORROWER'}">
                            <li class="dash-nav-item">
                                <a href="${createLink(controller: 'grievance', action: 'create')}" class="${request.forwardURI.startsWith('/grievance/create') || request.forwardURI.startsWith('/grievance/register') ? 'active' : ''}">
                                    <i class="bi bi-file-earmark-plus"></i>
                                    <span class="sidebar-text">Grievance Register</span>
                                </a>
                            </li>
                            <li class="dash-nav-item">
                                <a href="${createLink(controller: 'grievance', action: 'list')}" class="${(request.forwardURI == '/grievance/list' || request.forwardURI == '/grievance') && !params.filter ? 'active' : ''}">
                                    <i class="bi bi-card-list"></i>
                                    <span class="sidebar-text">My Activities</span>
                                </a>
                            </li>
                        </g:if>
                        <li class="dash-nav-item">
                            <a href="${createLink(controller: 'grievance', action: 'myComplaints')}" class="${request.forwardURI.startsWith('/grievance/myComplaints') || request.forwardURI == '/my-complaints' ? 'active' : ''}">
                                <i class="bi bi-shield-exclamation"></i>
                                <span class="sidebar-text">My Complaints</span>
                            </a>
                        </li>
                        <li class="dash-nav-item">
                            <a href="${createLink(controller: 'user', action: 'requirements')}" class="${request.forwardURI.startsWith('/user/requirements') || request.forwardURI == '/my-requirements' ? 'active' : ''}">
                                <i class="bi bi-briefcase"></i>
                                <span class="sidebar-text">My Requirements</span>
                            </a>
                        </li>
                        <g:if test="${!session.isBorrower && session.userType != 'BORROWER' && session.loggedInUser?.userType != 'BORROWER'}">
                            <li class="dash-nav-item">
                                <a href="${createLink(controller: 'grievance', action: 'searchDefaulter', params: [mode: 'matching'])}" class="${params.mode == 'matching' ? 'active' : ''}">
                                    <i class="bi bi-people"></i>
                                    <span class="sidebar-text">Grievance Matching</span>
                                </a>
                            </li>
                        </g:if>
                        <li class="dash-nav-item">
                            <a href="${createLink(controller: 'payment', action: 'index')}" class="${request.forwardURI.startsWith('/payment') ? 'active' : ''}">
                                <i class="bi bi-credit-card"></i>
                                <span class="sidebar-text">Payment Details</span>
                            </a>
                        </li>
                        <g:if test="${session.isAdmin || session.loggedInUser?.username == 'admin' || session.permissions?.AUDIT_LOGS?.view}">
                            <li class="dash-nav-item">
                                <a href="${createLink(uri: '/audit')}" class="${request.forwardURI.startsWith('/audit') ? 'active' : ''}">
                                    <i class="bi bi-shield-lock"></i>
                                    <span class="sidebar-text">Audit Trail</span>
                                </a>
                            </li>
                        </g:if>
                        <g:if test="${session.isAdmin || session.loggedInUser?.username == 'admin' || session.permissions?.USER_PERMISSIONS?.view}">
                            <li class="dash-nav-item">
                                <a href="${createLink(controller: 'permission', action: 'index')}" class="${request.forwardURI.startsWith('/permission') ? 'active' : ''}">
                                    <i class="bi bi-sliders"></i>
                                    <span class="sidebar-text">User Management</span>
                                </a>
                            </li>
                        </g:if>
                    </ul>
                </div>

                <!-- Safe • Secure • Trusted Trust Badge -->
                <div class="sidebar-badge-box">
                    <i class="bi bi-shield-check"></i>
                    <h5>Safe • Secure • Trusted</h5>
                    <p>Your Partner in Responsible Lending</p>
                </div>
            </aside>

            <!-- Main Content Area (Unified Canvas) -->
            <div class="app-main-canvas">
                <g:if test="${flash.message || flash.error}">
                    <div class="flash-container" id="globalFlashAlerts" style="margin-top: 16px;">
                        <g:if test="${flash.message}">
                            <div class="flash-alert flash-success">
                                <div style="display: flex; align-items: center; gap: 10px;">
                                    <i class="bi bi-check-circle-fill" style="color: #34d399; font-size: 16px;"></i>
                                    <div><g:encodeAs codec="HTML">${flash.message}</g:encodeAs></div>
                                </div>
                                <button type="button" class="flash-close-btn" onclick="closeFlashAlert(this)" aria-label="Close">&times;</button>
                            </div>
                        </g:if>
                        <g:if test="${flash.error}">
                            <div class="flash-alert flash-danger">
                                <div style="display: flex; align-items: center; gap: 10px;">
                                    <i class="bi bi-exclamation-triangle-fill" style="color: #f87171; font-size: 16px;"></i>
                                    <div><g:encodeAs codec="HTML">${flash.error}</g:encodeAs></div>
                                </div>
                                <button type="button" class="flash-close-btn" onclick="closeFlashAlert(this)" aria-label="Close">&times;</button>
                            </div>
                        </g:if>
                    </div>
                </g:if>
                <g:layoutBody/>
            </div>
        </div>
    </g:else>
</main>

<footer class="site-footer">
    <div class="footer-inner">
        <div>© ${new java.text.SimpleDateFormat('yyyy').format(new Date())} Sathya Technologies. All rights reserved.</div>
        <div class="footer-links">
            <a href="${createLink(uri: '/')}">Home</a>
            <a href="${createLink(uri: '/about')}">About</a>
            <a href="${createLink(uri: '/contact')}">Contact</a>
        </div>
    </div>
</footer>

<asset:javascript src="application.js"/>
<script>
// Auto-dismiss Flash Alerts after 4 seconds
document.addEventListener('DOMContentLoaded', function() {
    var alerts = document.querySelectorAll('.flash-alert');
    if (alerts.length > 0) {
        setTimeout(function() {
            alerts.forEach(function(alert) {
                alert.style.transition = 'opacity 0.4s ease, transform 0.4s ease';
                alert.style.opacity = '0';
                alert.style.transform = 'translateY(-12px)';
                setTimeout(function() { alert.remove(); }, 400);
            });
        }, 4000);
    }
});

function closeFlashAlert(btn) {
    var alert = btn.closest('.flash-alert');
    if (alert) {
        alert.style.transition = 'opacity 0.25s ease, transform 0.25s ease';
        alert.style.opacity = '0';
        alert.style.transform = 'translateY(-12px)';
        setTimeout(function() { alert.remove(); }, 250);
    }
}

function toggleGlobalUserDropdown(event) {
    event.stopPropagation();
    var menu = document.getElementById('globalUserMenu');
    if (menu) {
        menu.classList.toggle('show');
    }
}

function toggleUniversalSidebar() {
    var sb = document.getElementById('appUniversalSidebar');
    if (sb) {
        sb.classList.toggle('collapsed');
    }
}

document.addEventListener('click', function(e) {
    var menu = document.getElementById('globalUserMenu');
    if (menu && menu.classList.contains('show')) {
        if (!e.target.closest('.global-user-dropdown-wrap')) {
            menu.classList.remove('show');
        }
    }
});

// Universal Internationalization Engine
var GMS_I18N = {
    ta: {
        "Money Lender": "பணம் கடன் வழங்குபவர்",
        "Management System": "மேலாண்மை அமைப்பு",
        "FAIR • TRANSPARENT • ACCOUNTABLE": "நேர்மையானது • வெளிப்படையானது • பொறுப்பானது",
        "Home": "முகப்பு",
        "Dashboard": "டாஷ்போர்டு",
        "Borrower Search": "கடன் வாங்குபவர் தேடல்",
        "Find Borrowers": "கடன் வாங்குபவர் தேடல்",
        "Lender Search": "கடன் வழங்குபவர் தேடல்",
        "Find Lenders": "கடன் வழங்குபவர் தேடல்",
        "Grievance Register": "குறை பதிவு",
        "My Activities": "எனது செயல்பாடுகள்",
        "My Complaints": "எனது புகார்கள்",
        "My Requirements": "எனது தேவைகள்",
        "Grievance Matching": "குறை பொருத்தம்",
        "Payment Details": "கட்டண விவரங்கள்",
        "Audit Trail": "தணிக்கை பதிவு",
        "User Permissions": "பயனர் அனுமதிகள்",
        "User Management": "பயனர் மேலாண்மை",
        "Safe • Secure • Trusted": "பாதுகாப்பானது • நம்பகமானது",
        "Your Partner in Responsible Lending": "பொறுப்பான கடனுக்கான உங்கள் பங்குதாரர்",
        "Profile": "சுயவிவரம்",
        "Settings": "அமைப்புகள்",
        "Account Settings": "கணக்கு அமைப்புகள்",
        "Bank Account Details": "வங்கி கணக்கு விவரங்கள்",
        "Bank Details": "வங்கி விவரங்கள்",
        "Logout": "வெளியேறு",
        "Preferences": "விருப்பங்கள்",
        "Lender Preferences": "கடன் வழங்குபவர் விருப்பங்கள்",
        "Back to Dashboard": "டாஷ்போர்டுக்கு திரும்பு",
        "My Account": "எனது கணக்கு",
        "View and update your personal information.": "உங்கள் தனிப்பட்ட தகவல்களைப் பார்த்து புதுப்பிக்கவும்.",
        "Personal Information": "தனிப்பட்ட தகவல்",
        "Full Name": "முழுப் பெயர்",
        "Gender": "பாலினம்",
        "Select Gender": "பாலினத்தைத் தேர்ந்தெடுக்கவும்",
        "Male": "ஆண்",
        "Female": "பெண்",
        "Other": "மற்றவை",
        "Email ID": "மின்னஞ்சல் முகவரி",
        "Marital Status": "திருமண நிலை",
        "Select Status": "நிலையைத் தேர்ந்தெடுக்கவும்",
        "Single": "திருமணமாகாதவர்",
        "Married": "திருமணமானவர்",
        "Divorced": "விவாகரத்து பெற்றவர்",
        "Widowed": "விதவை / விதவை",
        "Mobile Number": "கைபேசி எண்",
        "Occupation": "தொழில்",
        "Date of Birth": "பிறந்த தேதி",
        "Annual Income (₹)": "ஆண்டு வருமானம் (₹)",
        "Address Details": "முகவரி விவரங்கள்",
        "Address Line 1": "முகவரி வரி 1",
        "Address Line 2": "முகவரி வரி 2",
        "City / Town": "நகரம் / ஊர்",
        "District": "மாவட்டம்",
        "State": "மாநிலம்",
        "Select State": "மாநிலத்தைத் தேர்ந்தெடுக்கவும்",
        "PIN Code": "அஞ்சல் குறியீடு",
        "Role & Account Details": "பங்கு & கணக்கு விவரங்கள்",
        "Role": "பங்கு",
        "Department": "துறை",
        "User ID": "பயனர் ஐடி",
        "Account Status": "கணக்கு நிலை",
        "Language": "மொழி",
        "Timezone": "நேர மண்டலம்",
        "Save Changes": "மாற்றங்களைச் சேமி",
        "Note: Fields marked with * are mandatory.": "குறிப்பு: * குறியிடப்பட்ட புலங்கள் கட்டாயமாகும்.",
        "Joined:": "இணைந்தது:",
        "No phone linked": "தொலைபேசி இணைக்கப்படவில்லை",
        "No email on record": "மின்னஞ்சல் பதிவு செய்யப்படவில்லை",
        "Administrator": "நிர்வாகி",
        "Money Lender": "கடன் வழங்குபவர்",
        "Admin": "நிர்வாகி",
        "ACTIVE": "செயலில் உள்ளது",
        "Active": "செயலில் உள்ளது",
        "Security & Access": "பாதுகாப்பு & அணுகல்",
        "Preferences & Display": "விருப்பங்கள் & காட்சி",
        "Change Password": "கடவுச்சொல்லை மாற்றவும்",
        "Update your account password to keep it secure.": "பாதுகாப்பாக வைத்திருக்க உங்கள் கணக்கின் கடவுச்சொல்லைப் புதுப்பிக்கவும்.",
        "Current Password": "தற்போதைய கடவுச்சொல்",
        "New Password": "புதிய கடவுச்சொல்",
        "Confirm Password": "கடவுச்சொல்லை உறுதிப்படுத்தவும்",
        "Update Password": "கடவுச்சொல்லைப் புதுப்பிக்கவும்",
        "Password Policy:": "கடவுச்சொல் கொள்கை:",
        "Two-Factor Authentication (2FA)": "இரண்டு காரணி அங்கீகாரம் (2FA)",
        "Add an extra layer of security to your account.": "உங்கள் கணக்கிற்கு கூடுதல் பாதுகாப்பைச் சேர்க்கவும்.",
        "Enable Two-Factor Authentication": "இரண்டு காரணி அங்கீகாரத்தை இயக்கவும்",
        "Enable 2FA": "2FA இயக்கவும்",
        "OTP Delivery Method": "OTP அனுப்பும் முறை",
        "Active Sessions": "செயலில் உள்ள அமர்வுகள்",
        "Manage devices where your account is currently logged in.": "உங்கள் கணக்கு தற்போது உள்நுழைந்துள்ள சாதனங்களை நிர்வகிக்கவும்.",
        "Device / Browser": "சாதனம் / உலாவி",
        "Location (IP)": "இருப்பிடம் (IP)",
        "Last Active": "கடைசியாக செயலில் இருந்தது",
        "Sign Out": "வெளியேறு",
        "This Device": "இந்த சாதனம்",
        "Login Alerts": "உள்நுழைவு விழிப்பூட்டல்கள்",
        "Get notified about important account activities.": "முக்கியமான கணக்கு நடவடிக்கைகள் பற்றி அறிவிக்கப்படும்.",
        "New Login Alert": "புதிய உள்நுழைவு எச்சரிக்கை",
        "Location Change Alert": "இருப்பிட மாற்ற எச்சரிக்கை",
        "Password Change Alert": "கடவுச்சொல் மாற்ற எச்சரிக்கை",
        "Account Deactivation": "கணக்கு செயலிழப்பு",
        "Deactivate Account": "கணக்கை செயலிழக்கச் செய்",
        "Email Notifications": "மின்னஞ்சல் அறிவிப்புகள்",
        "SMS Notifications": "எஸ்எம்எஸ் அறிவிப்புகள்",
        "Dashboard Layout": "டாஷ்போர்டு தளவமைப்பு",
        "Card View": "அட்டை காட்சி",
        "List View": "பட்டியல் காட்சி",
        "Compact View": "சுருக்கமான காட்சி",
        "Theme Selection": "தீம் தேர்வு",
        "Light Theme": "வெளிச்ச தீம்",
        "Dark Theme": "இருண்ட தீம்",
        "Save Preferences": "விருப்பங்களைச் சேமி",
        "Reset": "மீட்டமை",
        "Bank Account Information": "வங்கி கணக்கு தகவல்",
        "Account Holder Name": "கணக்கு வைத்திருப்பவர் பெயர்",
        "Bank Name": "வங்கி பெயர்",
        "Branch Name": "கிளை பெயர்",
        "Account Number": "கணக்கு எண்",
        "IFSC Code": "IFSC குறியீடு",
        "Account Type": "கணக்கு வகை",
        "Savings Account": "சேமிப்பு கணக்கு",
        "Current Account": "நடப்பு கணக்கு",
        "Verification Status": "சரிபார்ப்பு நிலை",
        "Verified": "சரிபார்க்கப்பட்டது",
        "Bank Account Verified": "வங்கி கணக்கு சரிபார்க்கப்பட்டது",
        "Profile information successfully updated!": "சுயவிவர தகவல் வெற்றிகரமாக புதுப்பிக்கப்பட்டது!",
        "Bank account details successfully saved.": "வங்கி கணக்கு விவரங்கள் வெற்றிகரமாக சேமிக்கப்பட்டன.",
        "Preferences successfully updated and applied across application.": "விருப்பங்கள் வெற்றிகரமாக புதுப்பிக்கப்பட்டு பயன்பாடு முழுவதும் பயன்படுத்தப்பட்டன."
    },
    hi: {
        "Money Lender": "साहूकार",
        "Management System": "प्रबंधन प्रणाली",
        "FAIR • TRANSPARENT • ACCOUNTABLE": "निष्पक्ष • पारदर्शी • जवाबदेह",
        "Home": "होम",
        "Dashboard": "डैशबोर्ड",
        "Borrower Search": "उधारकर्ता खोज",
        "Find Borrowers": "उधारकर्ता खोज",
        "Lender Search": "ऋणदाता खोज",
        "Find Lenders": "ऋणदाता खोज",
        "Grievance Register": "शिकायत पंजीकरण",
        "My Activities": "मेरी गतिविधियाँ",
        "My Complaints": "मेरी शिकायतें",
        "My Requirements": "मेरी आवश्यकताएं",
        "Grievance Matching": "शिकायत मिलान",
        "Payment Details": "भुगतान विवरण",
        "Audit Trail": "ऑडिट ट्रेल",
        "User Permissions": "उपयोगकर्ता अनुमतियाँ",
        "User Management": "उपयोगकर्ता प्रबंधन",
        "Safe • Secure • Trusted": "सुरक्षित • विश्वसनीय",
        "Your Partner in Responsible Lending": "जिम्मेदार ऋण में आपका भागीदार",
        "Profile": "प्रोफ़ाइल",
        "Settings": "सेटिंग्स",
        "Account Settings": "खाता सेटिंग्स",
        "Bank Account Details": "बैंक खाता विवरण",
        "Bank Details": "बैंक विवरण",
        "Logout": "लॉग आउट",
        "Preferences": "प्राथमिकताएं",
        "Lender Preferences": "ऋणदाता प्राथमिकताएं",
        "Back to Dashboard": "डैशबोर्ड पर वापस जाएं",
        "My Account": "मेरा खाता",
        "View and update your personal information.": "अपनी व्यक्तिगत जानकारी देखें और अपडेट करें।",
        "Personal Information": "व्यक्तिगत जानकारी",
        "Full Name": "पूरा नाम",
        "Gender": "लिंग",
        "Select Gender": "लिंग चुनें",
        "Male": "पुरुष",
        "Female": "महिला",
        "Other": "अन्य",
        "Email ID": "ईमेल आईडी",
        "Marital Status": "वैवाहिक स्थिति",
        "Select Status": "स्थिति चुनें",
        "Single": "अविवाहित",
        "Married": "विवाहित",
        "Divorced": "तलाकशुदा",
        "Widowed": "विधवा / विधुर",
        "Mobile Number": "मोबाइल नंबर",
        "Occupation": "व्यवसाय",
        "Date of Birth": "जन्म तिथि",
        "Annual Income (₹)": "वार्षिक आय (₹)",
        "Address Details": "पते का विवरण",
        "Address Line 1": "पता पंक्ति 1",
        "Address Line 2": "पता पंक्ति 2",
        "City / Town": "शहर / कस्बा",
        "District": "जिला",
        "State": "राज्य",
        "Select State": "राज्य चुनें",
        "PIN Code": "पिन कोड",
        "Role & Account Details": "भूमिका और खाता विवरण",
        "Role": "भूमिका",
        "Department": "विभाग",
        "User ID": "यूज़र आईडी",
        "Account Status": "खाता स्थिति",
        "Language": "भाषा",
        "Timezone": "समय क्षेत्र",
        "Save Changes": "परिवर्तन सहेजें",
        "Note: Fields marked with * are mandatory.": "नोट: * चिह्नित फ़ील्ड अनिवार्य हैं।",
        "Joined:": "शामिल हुए:",
        "No phone linked": "कोई फ़ोन लिंक नहीं",
        "No email on record": "कोई ईमेल रिकॉर्ड में नहीं",
        "Administrator": "प्रशासक",
        "Money Lender": "साहूकार",
        "Admin": "प्रशासक",
        "ACTIVE": "सक्रिय",
        "Active": "सक्रिय",
        "Security & Access": "सुरक्षा और पहुंच",
        "Preferences & Display": "प्राथमिकताएं और प्रदर्शन",
        "Change Password": "पासवर्ड बदलें",
        "Update your account password to keep it secure.": "सुरक्षित रखने के लिए अपना खाता पासवर्ड अपडेट करें।",
        "Current Password": "वर्तमान पासवर्ड",
        "New Password": "नया पासवर्ड",
        "Confirm Password": "पासवर्ड की पुष्टि करें",
        "Update Password": "पासवर्ड अपडेट करें",
        "Password Policy:": "पासवर्ड नीति:",
        "Two-Factor Authentication (2FA)": "दो-कारक प्रमाणीकरण (2FA)",
        "Add an extra layer of security to your account.": "अपने खाते में सुरक्षा की एक अतिरिक्त परत जोड़ें।",
        "Enable Two-Factor Authentication": "दो-कारक प्रमाणीकरण सक्षम करें",
        "Enable 2FA": "2FA सक्षम करें",
        "OTP Delivery Method": "ओटीपी वितरण विधि",
        "Active Sessions": "सक्रिय सत्र",
        "Manage devices where your account is currently logged in.": "उन उपकरणों को प्रबंधित करें जहाँ आपका खाता वर्तमान में लॉग इन है।",
        "Device / Browser": "उपकरण / ब्राउज़र",
        "Location (IP)": "स्थान (आईपी)",
        "Last Active": "अंतिम सक्रिय",
        "Sign Out": "साइन आउट",
        "This Device": "यह उपकरण",
        "Login Alerts": "लॉगिन अलर्ट",
        "Get notified about important account activities.": "महत्वपूर्ण खाता गतिविधियों के बारे में सूचित रहें।",
        "New Login Alert": "नया लॉगिन अलर्ट",
        "Location Change Alert": "स्थान परिवर्तन अलर्ट",
        "Password Change Alert": "पासवर्ड परिवर्तन अलर्ट",
        "Account Deactivation": "खाता निष्क्रियता",
        "Deactivate Account": "खाता निष्क्रिय करें",
        "Email Notifications": "ईमेल सूचनाएं",
        "SMS Notifications": "एसएमएस सूचनाएं",
        "Dashboard Layout": "डैशबोर्ड लेआउट",
        "Card View": "कार्ड दृश्य",
        "List View": "सूची दृश्य",
        "Compact View": "कॉम्पैक्ट दृश्य",
        "Theme Selection": "थीम चयन",
        "Light Theme": "लाइट थीम",
        "Dark Theme": "डार्क थीम",
        "Save Preferences": "प्राथमिकताएं सहेजें",
        "Reset": "रीसेट",
        "Bank Account Information": "बैंक खाता जानकारी",
        "Account Holder Name": "खाता धारक का नाम",
        "Bank Name": "बैंक का नाम",
        "Branch Name": "शाखा का नाम",
        "Account Number": "खाता संख्या",
        "IFSC Code": "IFSC कोड",
        "Account Type": "खाता प्रकार",
        "Savings Account": "बचत खाता",
        "Current Account": "चालू खाता",
        "Verification Status": "सत्यापन स्थिति",
        "Verified": "सत्यापित",
        "Bank Account Verified": "बैंक खाता सत्यापित",
        "Profile information successfully updated!": "प्रोफ़ाइल जानकारी सफलतापूर्वक अपडेट की गई!",
        "Bank account details successfully saved.": "बैंक खाता विवरण सफलतापूर्वक सहेजे गए।",
        "Preferences successfully updated and applied across application.": "प्राथमिकताएं सफलतापूर्वक अपडेट की गईं और एप्लिकेशन पर लागू की गईं।"
    }
};

window.applyApplicationLanguage = function(lang) {
    if (!lang) lang = window.APP_LOCALE || 'en';
    if (lang === 'en') return;
    var dict = GMS_I18N[lang];
    if (!dict) return;

    var walker = document.createTreeWalker(
        document.body,
        NodeFilter.SHOW_TEXT,
        {
            acceptNode: function(node) {
                if (!node.nodeValue || !node.nodeValue.trim()) return NodeFilter.FILTER_REJECT;
                var parentTag = node.parentElement ? node.parentElement.tagName.toLowerCase() : '';
                if (parentTag === 'script' || parentTag === 'style' || parentTag === 'textarea' || parentTag === 'code') return NodeFilter.FILTER_REJECT;
                return NodeFilter.FILTER_ACCEPT;
            }
        }
    );

    var textNodes = [];
    while (walker.nextNode()) {
        textNodes.push(walker.currentNode);
    }

    textNodes.forEach(function(node) {
        var trimmed = node.nodeValue.trim();
        if (dict[trimmed]) {
            node.nodeValue = node.nodeValue.replace(trimmed, dict[trimmed]);
        }
    });

    document.querySelectorAll('input[placeholder]').forEach(function(el) {
        var ph = el.getAttribute('placeholder');
        if (ph && dict[ph.trim()]) {
            el.setAttribute('placeholder', dict[ph.trim()]);
        }
    });
};

document.addEventListener('DOMContentLoaded', function() {
    if (window.APP_LOCALE && window.APP_LOCALE !== 'en') {
        window.applyApplicationLanguage(window.APP_LOCALE);
    }
});
</script>

<g:if test="${session.loggedInUser}">
    <!-- 5-Minute Inactivity Session Monitor (Auto-logout with OTP requirement) -->
    <script>
    (function() {
        var INACTIVITY_TIMEOUT_MS = 5 * 60 * 1000; // 5 minutes
        var STORAGE_KEY = 'gms_last_user_activity';
        localStorage.setItem(STORAGE_KEY, Date.now().toString());

        function markUserActive() {
            localStorage.setItem(STORAGE_KEY, Date.now().toString());
        }

        var activityEvents = ['mousemove', 'mousedown', 'keydown', 'scroll', 'touchstart', 'click'];
        activityEvents.forEach(function(evt) {
            window.addEventListener(evt, markUserActive, { passive: true });
        });

        setInterval(function() {
            var lastActivity = parseInt(localStorage.getItem(STORAGE_KEY) || Date.now().toString(), 10);
            var inactiveDuration = Date.now() - lastActivity;
            if (inactiveDuration >= INACTIVITY_TIMEOUT_MS) {
                var logoutUrl = '${createLink(controller: "auth", action: "inactivityLogout")}?uid=' + encodeURIComponent('${session.loggedInUser?.id ?: ""}') + '&username=' + encodeURIComponent('${session.loggedInUser?.username ?: ""}');
                window.location.href = logoutUrl;
            }
        }, 5000);
    })();
    </script>
</g:if>
</body>
</html>
