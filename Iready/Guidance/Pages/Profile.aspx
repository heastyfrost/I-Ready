<%@ Page Language="C#" MasterPageFile="~/Guidance/Master/GuidanceMaster.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="Iready.Guidance.Pages.Profile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    My Profile
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<style>
    @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap');

    :root {
        --bg: #f8fafc;
        --surface: #ffffff;
        --border: #e2e8f0;
        --border-focus: #4f46e5;
        --text: #0f172a;
        --muted: #64748b;
        --accent: #4f46e5;
        --accent-hover: #4338ca;
        --accent-lt: #eef2ff;
        --disabled-bg: #f1f5f9;
        --disabled-text: #94a3b8;
        --shadow-sm: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
        --shadow-md: 0 4px 6px -1px rgba(0, 0, 0, 0.05), 0 2px 4px -1px rgba(0, 0, 0, 0.02);
        --radius-lg: 16px;
        --radius-md: 10px;
        --radius-sm: 6px;
    }

    /* Base Layout Settings Context */
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    
    .profile-wrap {
        font-family: 'Inter', sans-serif;
        color: var(--text);
        background: var(--bg);
    }

    /* Header */
    .pg-hdr {
        margin-bottom: 28px;
    }
    .pg-hdr h1 {
        font-size: 1.75rem;
        font-weight: 700;
        letter-spacing: -.02em;
        color: var(--text);
    }
    .pg-hdr p {
        color: var(--muted);
        font-size: 0.925rem;
        margin-top: 4px;
    }

    /* Grid System */
    .profile-grid {
        display: grid;
        grid-template-columns: 1.6fr 1fr;
        gap: 28px;
        align-items: start;
    }

    /* Card Panels */
    .panel-card {
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius-lg);
        box-shadow: var(--shadow-md);
        padding: 32px;
    }

    .panel-section-title {
        font-size: 1.1rem;
        font-weight: 700;
        color: var(--text);
        letter-spacing: -.01em;
        margin-bottom: 20px;
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .panel-divider {
        border: 0;
        height: 1px;
        background: var(--border);
        margin: 32px 0;
    }

    /* Avatar Branding Block */
    .avatar-block {
        display: flex;
        align-items: center;
        gap: 20px;
        margin-bottom: 32px;
    }
    .avatar-badge {
        width: 72px;
        height: 72px;
        border-radius: 50%;
        background: linear-gradient(135deg, var(--accent), #6366f1);
        color: #ffffff;
        font-size: 26px;
        font-weight: 700;
        display: flex;
        align-items: center;
        justify-content: center;
        box-shadow: 0 4px 12px rgba(79, 70, 229, 0.2);
    }
    .avatar-meta .meta-name {
        font-size: 1.2rem;
        font-weight: 700;
        color: var(--text);
        letter-spacing: -.01em;
    }
    .avatar-meta .meta-role {
        font-size: 0.875rem;
        color: var(--muted);
        margin-top: 2px;
        font-weight: 500;
    }

    /* Forms */
    .form-row {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 20px;
        margin-bottom: 20px;
    }
    .form-group {
        margin-bottom: 20px;
        position: relative;
    }
    .form-group label {
        display: block;
        font-size: 0.75rem;
        font-weight: 700;
        color: var(--muted);
        margin-bottom: 8px;
        text-transform: uppercase;
        letter-spacing: .05em;
    }
    .form-control {
        width: 100%;
        height: 44px;
        padding: 0 16px;
        border: 1px solid var(--border);
        border-radius: var(--radius-md);
        font-family: inherit;
        font-size: 0.9rem;
        color: var(--text);
        background: var(--surface);
        outline: none;
        transition: all 0.2s cubic-bezier(0.16, 1, 0.3, 1);
    }
    .form-control:focus {
        border-color: var(--border-focus);
        box-shadow: 0 0 0 4px rgba(79, 70, 229, 0.1);
    }
    .form-control:disabled {
        background: var(--disabled-bg);
        color: var(--disabled-text);
        cursor: not-allowed;
        border-color: var(--border);
    }

    /* Password Structural Field */
    .password-container {
        position: relative;
        display: flex;
        align-items: center;
    }
    .password-container .form-control {
        padding-right: 48px;
    }
    .password-toggle {
        position: absolute;
        right: 4px;
        width: 40px;
        height: 36px;
        border: none;
        background: transparent;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        color: var(--muted);
        font-size: 1.15rem;
        border-radius: var(--radius-sm);
        transition: background 0.15s;
    }
    .password-toggle:hover {
        background: var(--disabled-bg);
        color: var(--text);
    }

    /* Interactive Buttons */
    .btn-primary {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        height: 44px;
        padding: 0 24px;
        border-radius: var(--radius-md);
        background: var(--accent);
        color: #ffffff;
        border: none;
        font-family: inherit;
        font-size: 0.9rem;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.15s ease;
        box-shadow: var(--shadow-sm);
    }
    .btn-primary:hover {
        background: var(--accent-hover);
        transform: translateY(-1px);
    }
    .btn-primary:active {
        transform: translateY(0);
    }

    .btn-outline {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        height: 38px;
        padding: 0 16px;
        border-radius: var(--radius-md);
        background: var(--surface);
        color: var(--text);
        border: 1px solid var(--border);
        font-family: inherit;
        font-size: 0.85rem;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.15s ease;
    }
    .btn-outline:hover {
        background: var(--disabled-bg);
        border-color: #cbd5e1;
    }

    /* Layout Controller Configurations */
    .config-setting-item {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 16px 0;
        border-bottom: 1px dashed var(--border);
    }
    .config-setting-item:last-of-type {
        border-bottom: none;
        margin-bottom: 12px;
    }
    .config-label-group .config-title {
        font-size: 0.9rem;
        font-weight: 600;
        color: var(--text);
    }
    .config-label-group .config-desc {
        font-size: 0.8rem;
        color: var(--muted);
        margin-top: 2px;
    }

    .interactive-control-row {
        display: flex;
        align-items: center;
        gap: 8px;
    }
    .display-metric-badge {
        font-family: 'JetBrains Mono', monospace;
        font-size: 0.85rem;
        font-weight: 600;
        color: var(--text);
        min-width: 56px;
        text-align: center;
        background: var(--disabled-bg);
        padding: 6px 8px;
        border-radius: var(--radius-sm);
    }

    /* Premium Modern Switch Toggle Slider Component */
    .switch {
        position: relative;
        display: inline-block;
        width: 44px;
        height: 24px;
    }
    .switch input { opacity: 0; width: 0; height: 0; }
    .slider {
        position: absolute;
        cursor: pointer;
        inset: 0;
        background-color: #cbd5e1;
        transition: .25s ease;
        border-radius: 24px;
    }
    .slider::before {
        position: absolute;
        content: "";
        height: 18px;
        width: 18px;
        left: 3px;
        bottom: 3px;
        background-color: white;
        transition: .25s cubic-bezier(0.16, 1, 0.3, 1);
        border-radius: 50%;
        box-shadow: var(--shadow-sm);
    }
    input:checked + .slider { background-color: var(--accent); }
    input:checked + .slider::before { transform: translateX(20px); }

    /* Toast Notifications Framework Override styles */
    #toastContainer {
        position: fixed;
        bottom: 24px;
        right: 24px;
        display: flex;
        flex-direction: column;
        gap: 10px;
        z-index: 9999;
    }
    .toast-popup {
        background: #0f172a;
        color: #ffffff;
        padding: 14px 20px;
        border-radius: var(--radius-md);
        font-size: 0.875rem;
        font-weight: 600;
        box-shadow: var(--shadow-lg);
        display: flex;
        align-items: center;
        gap: 10px;
        animation: toastFrameUp 0.2s ease-out forwards;
    }
    .toast-popup.toast-error { border-left: 4px solid #ef4444; }
    .toast-popup.toast-success { border-left: 4px solid #10b981; }
    .toast-popup.toast-info { border-left: 4px solid #3b82f6; }

    @keyframes toastFrameUp {
        from { transform: translateY(12px); opacity: 0; }
        to { transform: translateY(0); opacity: 1; }
    }

    /* Responsive Architecture Breakpoints */
    @media (max-width: 1024px) {
        .profile-grid { grid-template-columns: 1fr; gap: 24px; }
    }
    @media (max-width: 640px) {
        .panel-card { padding: 20px; }
        .form-row { grid-template-columns: 1fr; gap: 0; }
        .avatar-block { flex-direction: column; text-align: center; gap: 12px; }
        .config-setting-item { flex-direction: column; align-items: flex-start; gap: 12px; }
        .interactive-control-row { width: 100%; justify-content: space-between; }
        .btn-primary { width: 100%; }
    }
</style>

<div class="profile-wrap">
    <div id="toastContainer"></div>

    <div class="pg-hdr">
        <h1>My Profile</h1>
        <p>Your account information and layout preferences.</p>
    </div>

    <div class="profile-grid">
        <!-- Profile Info Card -->
        <div class="panel-card">
            <div class="avatar-block">
                <div class="avatar-badge">
                    <%: Session["UserInitial"] ?? "GC" %>
                </div>
                <div class="avatar-meta">
                    <div class="meta-name"><%: Session["FullName"] ?? "Guidance Counselor" %></div>
                    <div class="meta-role">Guidance Counselor</div>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="fullName">Full Name</label>
                    <input type="text" class="form-control" id="fullName" disabled />
                </div>
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" class="form-control" id="email" />
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="role">Role</label>
                    <input type="text" class="form-control" id="role" disabled />
                </div>
                <div class="form-group">
                    <label for="status">Account Status</label>
                    <input type="text" class="form-control" id="status" disabled />
                </div>
            </div>

            <div style="margin-top: 8px;">
                <button type="button" class="btn-primary" id="updateBtn">Update Profile</button>
            </div>

            <hr class="panel-divider" />

            <div class="panel-section-title">
                Security & Password
            </div>

            <div class="form-group">
                <label for="currentPwd">Current Password</label>
                <div class="password-container">
                    <input type="password" id="currentPwd" class="form-control" placeholder="••••••••" />
                    <button type="button" class="password-toggle" onclick="togglePwd('currentPwd', this)">👁</button>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="newPwd">New Password</label>
                    <div class="password-container">
                        <input type="password" id="newPwd" class="form-control" placeholder="••••••••" />
                        <button type="button" class="password-toggle" onclick="togglePwd('newPwd', this)">👁</button>
                    </div>
                </div>
                <div class="form-group">
                    <label for="confirmPwd">Confirm Password</label>
                    <div class="password-container">
                        <input type="password" id="confirmPwd" class="form-control" placeholder="••••••••" />
                        <button type="button" class="password-toggle" onclick="togglePwd('confirmPwd', this)">👁</button>
                    </div>
                </div>
            </div>

            <div style="margin-top: 12px;">
                <button type="button" class="btn-primary" id="changePwdBtn">Change Password</button>
            </div>
        </div>

        <!-- Layout Settings Card -->
        <div class="panel-card">
            <div class="panel-section-title">
                Layout Settings
            </div>

            <!-- Setting: Zoom Level -->
            <div class="config-setting-item">
                <div class="config-label-group">
                    <div class="config-title">Interface Scale</div>
                    <div class="config-desc">Adjust viewport layout zoom sizing.</div>
                </div>
                <div class="interactive-control-row">
                    <button type="button" id="zoomOut" class="btn-outline">—</button>
                    <span id="zoomValue" class="display-metric-badge">100%</span>
                    <button type="button" id="zoomIn" class="btn-outline">+</button>
                    <button type="button" id="zoomReset" class="btn-outline" style="padding: 0 10px;">Reset</button>
                </div>
            </div>

            <!-- Setting: Dark Mode -->
            <div class="config-setting-item">
                <div class="config-label-group">
                    <div class="config-title">Dark Mode Theme</div>
                    <div class="config-desc">Toggle clean low-light environment style.</div>
                </div>
                <div>
                    <label class="switch">
                        <input type="checkbox" id="darkModeToggle">
                        <span class="slider"></span>
                    </label>
                </div>
            </div>

            <!-- Setting: Font Size -->
            <div class="config-setting-item">
                <div class="config-label-group">
                    <div class="config-title">Typography Sizing</div>
                    <div class="config-desc">Set default configuration reading size.</div>
                </div>
                <div class="interactive-control-row">
                    <button type="button" id="fontSmall" class="btn-outline">A-</button>
                    <button type="button" id="fontMedium" class="btn-outline">A</button>
                    <button type="button" id="fontLarge" class="btn-outline">A+</button>
                    <span id="fontSizeValue" class="display-metric-badge" style="min-width: 70px;">Medium</span>
                </div>
            </div>

            <div style="margin-top: 24px;">
                <button type="button" id="resetSettings" class="btn-primary" style="width: 100%; background: #64748b;">Reset All to Default</button>
            </div>
        </div>
    </div>
</div>

<script>
    $(() => {
        loadProfile();
        $('#updateBtn').click(updateProfile);
        $('#changePwdBtn').click(changePassword);
        initLayoutSettings();
    });

    function loadProfile() {
        $.ajax({
            type: 'POST',
            url: 'Profile.aspx/GetProfile',
            contentType: 'application/json',
            success: function (r) {
                if (r.d) {
                    $('#fullName').val(r.d.fullName);
                    $('#email').val(r.d.email);
                    $('#role').val(r.d.role);
                    $('#status').val(r.d.status);
                }
            }
        });
    }

    function updateProfile() {
        var email = $('#email').val().trim();
        if (!email) { displayToast('Email configuration required', 'error'); return; }
        $.ajax({
            type: 'POST',
            url: 'Profile.aspx/UpdateProfile',
            data: JSON.stringify({ email: email }),
            contentType: 'application/json',
            success: function (r) {
                if (r.d.success) displayToast('Profile details updated successfully', 'success');
                else displayToast(r.d.error, 'error');
            }
        });
    }

    function changePassword() {
        var cur = $('#currentPwd').val(), newP = $('#newPwd').val(), con = $('#confirmPwd').val();
        if (!cur || !newP || !con) { displayToast('Please complete all security fields', 'error'); return; }
        if (newP !== con) { displayToast('New passwords fields do not match', 'error'); return; }
        if (newP.length < 6) { displayToast('Password requires minimum 6 characters', 'error'); return; }
        $.ajax({
            type: 'POST',
            url: 'Profile.aspx/ChangePassword',
            data: JSON.stringify({ currentPassword: cur, newPassword: newP }),
            contentType: 'application/json',
            success: function (r) {
                if (r.d.success) {
                    displayToast('Password security changed successfully', 'success');
                    $('#currentPwd,#newPwd,#confirmPwd').val('');
                } else displayToast(r.d.error, 'error');
            }
        });
    }

    function togglePwd(id, btn) {
        var f = $('#' + id);
        if (f.attr('type') === 'password') {
            f.attr('type', 'text');
            btn.textContent = '✕';
        } else {
            f.attr('type', 'password');
            btn.textContent = '👁';
        }
    }

    function displayToast(msg, type) {
        var container = $('#toastContainer');
        var toastClass = type === 'success' ? 'toast-success' : (type === 'error' ? 'toast-error' : 'toast-info');
        var pop = $('<div class="toast-popup ' + toastClass + '">' + msg + '</div>');
        container.append(pop);
        setTimeout(() => { pop.fadeOut(300, function () { $(this).remove(); }); }, 3500);
    }

    // Unified Layout Framework Settings Management
    function initLayoutSettings() {
        // Zoom Matrix Execution Block
        let currentZoom = 100, minZoom = 70, maxZoom = 150;
        let savedZoom = localStorage.getItem('guidanceZoom');
        if (savedZoom) {
            currentZoom = parseInt(savedZoom);
            document.body.style.zoom = currentZoom + '%';
            document.getElementById('zoomValue').textContent = currentZoom + '%';
        }
        document.getElementById('zoomIn')?.addEventListener('click', function () {
            if (currentZoom < maxZoom) {
                currentZoom += 10;
                document.body.style.zoom = currentZoom + '%';
                document.getElementById('zoomValue').textContent = currentZoom + '%';
                localStorage.setItem('guidanceZoom', currentZoom);
                displayToast('Scale set to ' + currentZoom + '%', 'info');
            }
        });
        document.getElementById('zoomOut')?.addEventListener('click', function () {
            if (currentZoom > minZoom) {
                currentZoom -= 10;
                document.body.style.zoom = currentZoom + '%';
                document.getElementById('zoomValue').textContent = currentZoom + '%';
                localStorage.setItem('guidanceZoom', currentZoom);
                displayToast('Scale set to ' + currentZoom + '%', 'info');
            }
        });
        document.getElementById('zoomReset')?.addEventListener('click', function () {
            currentZoom = 100;
            document.body.style.zoom = '100%';
            document.getElementById('zoomValue').textContent = '100%';
            localStorage.setItem('guidanceZoom', 100);
            displayToast('Scale reset to 100%', 'info');
        });

        // Dark Theme Switch Framework Pipeline
        let darkModeToggle = document.getElementById('darkModeToggle');
        if (localStorage.getItem('guidanceDarkMode') === 'enabled') {
            document.body.classList.add('dark-mode');
            if (darkModeToggle) darkModeToggle.checked = true;
        }
        darkModeToggle?.addEventListener('change', function () {
            if (this.checked) {
                document.body.classList.add('dark-mode');
                localStorage.setItem('guidanceDarkMode', 'enabled');
                displayToast('Dark theme styling enabled', 'info');
            } else {
                document.body.classList.remove('dark-mode');
                localStorage.setItem('guidanceDarkMode', 'disabled');
                displayToast('Standard workspace layout activated', 'info');
            }
        });

        // Typography Component Execution Block
        function updateFontSize(size) {
            let sizes = { small: '13px', medium: '15px', large: '18px' };
            document.body.style.fontSize = sizes[size];
            let span = document.getElementById('fontSizeValue');
            if (span) span.textContent = size.charAt(0).toUpperCase() + size.slice(1);
            localStorage.setItem('guidanceFontSize', size);
        }
        let savedFont = localStorage.getItem('guidanceFontSize');
        if (savedFont) updateFontSize(savedFont);
        document.getElementById('fontSmall')?.addEventListener('click', function () { updateFontSize('small'); displayToast('Typography configured: Small', 'info'); });
        document.getElementById('fontMedium')?.addEventListener('click', function () { updateFontSize('medium'); displayToast('Typography configured: Medium', 'info'); });
        document.getElementById('fontLarge')?.addEventListener('click', function () { updateFontSize('large'); displayToast('Typography configured: Large', 'info'); });

        // Total Interface Reset Trigger Block
        document.getElementById('resetSettings')?.addEventListener('click', function () {
            currentZoom = 100;
            document.body.style.zoom = '100%';
            document.getElementById('zoomValue').textContent = '100%';
            localStorage.setItem('guidanceZoom', 100);
            if (document.body.classList.contains('dark-mode')) {
                document.body.classList.remove('dark-mode');
                if (darkModeToggle) darkModeToggle.checked = false;
                localStorage.setItem('guidanceDarkMode', 'disabled');
            }
            updateFontSize('medium');
            displayToast('All configuration adjustments reset to systems standard defaults', 'success');
        });
    }
</script>
</asp:Content>