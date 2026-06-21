<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Iready.Login1" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>I-Ready — Login</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" />
    <style>
        :root {
            --student-bg-a: #052e1c;
            --student-bg-b: #0a5c38;
            --student-accent: #1aaa72;
            --student-accent-dark: #14855a;
            --student-glow: rgba(26,170,114,0.25);

            --guidance-bg-a: #0c1a3a;
            --guidance-bg-b: #1a3a6e;
            --guidance-accent: #3b82f6;
            --guidance-accent-dark: #2563eb;
            --guidance-glow: rgba(59,130,246,0.25);

            --admin-bg-a: #1e1b4b;
            --admin-bg-b: #312e81;
            --admin-accent: #818cf8;
            --admin-accent-dark: #6366f1;
            --admin-glow: rgba(129,140,248,0.25);

            --bg-a: var(--student-bg-a);
            --bg-b: var(--student-bg-b);
            --accent: var(--student-accent);
            --accent-dark: var(--student-accent-dark);
            --glow: var(--student-glow);
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Sora', sans-serif;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
            background: linear-gradient(135deg, var(--bg-a) 0%, var(--bg-b) 100%);
            transition: background 0.6s ease;
            overflow: hidden;
        }

        /* Animated background orbs */
        body::before, body::after {
            content: '';
            position: fixed;
            border-radius: 50%;
            filter: blur(80px);
            opacity: 0.15;
            pointer-events: none;
            transition: background 0.6s ease;
        }
        body::before {
            width: 500px; height: 500px;
            background: var(--accent);
            top: -150px; right: -150px;
            animation: drift1 8s ease-in-out infinite alternate;
        }
        body::after {
            width: 400px; height: 400px;
            background: var(--accent);
            bottom: -100px; left: -100px;
            animation: drift2 10s ease-in-out infinite alternate;
        }

        @keyframes drift1 { to { transform: translate(-60px, 80px); } }
        @keyframes drift2 { to { transform: translate(60px, -60px); } }

        .card-wrapper {
            width: 100%;
            max-width: 460px;
            position: relative;
            z-index: 1;
        }

        /* Role Switcher Tabs */
        .role-tabs {
            display: flex;
            background: rgba(255,255,255,0.08);
            backdrop-filter: blur(12px);
            border-radius: 20px 20px 0 0;
            border: 1px solid rgba(255,255,255,0.12);
            border-bottom: none;
            overflow: hidden;
        }

        .role-tab {
            flex: 1;
            padding: 14px 8px;
            background: none;
            border: none;
            color: rgba(255,255,255,0.5);
            font-family: 'Sora', sans-serif;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 5px;
            letter-spacing: 0.04em;
            text-transform: uppercase;
            position: relative;
        }

        .role-tab i { font-size: 16px; transition: all 0.3s; }

        .role-tab::after {
            content: '';
            position: absolute;
            bottom: 0; left: 20%; right: 20%;
            height: 2px;
            background: var(--accent);
            border-radius: 2px 2px 0 0;
            opacity: 0;
            transition: opacity 0.3s;
        }

        .role-tab.active {
            color: #fff;
            background: rgba(255,255,255,0.1);
        }
        .role-tab.active::after { opacity: 1; }
        .role-tab.active i { color: var(--accent); }
        .role-tab:not(.active):hover { color: rgba(255,255,255,0.75); background: rgba(255,255,255,0.05); }

        /* Login Card */
        .login-card {
            background: rgba(255,255,255,0.97);
            backdrop-filter: blur(20px);
            border-radius: 0 0 28px 28px;
            box-shadow: 0 32px 64px -12px rgba(0,0,0,0.4), 0 0 0 1px rgba(255,255,255,0.1);
            padding: 36px 36px 32px;
            position: relative;
            overflow: hidden;
        }

        .login-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 3px;
            background: linear-gradient(90deg, var(--accent), var(--accent-dark));
            transition: background 0.6s ease;
        }

        /* Logo */
        .logo {
            text-align: center;
            margin-bottom: 28px;
        }

        .logo-icon {
            width: 112px;
            height: 112px;
           
            border-radius: 16px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 12px;
            box-shadow: 0 8px 24px var(--glow);
            transition: all 0.4s ease;
        }

        /* Remove the old SVG rule and add a rule for the new image */
        .logo-icon img {
    width: 200%;
    height: 200%;
    object-fit: cover;    /* or "contain" if you prefer to keep all edges visible */
}

        .logo h1 {
            font-size: 24px;
            font-weight: 700;
            color: #111827;
            letter-spacing: -0.03em;
        }

        .logo-role {
            font-size: 12px;
            color: var(--accent);
            font-weight: 600;
            letter-spacing: 0.08em;
            text-transform: uppercase;
            margin-top: 4px;
            font-family: 'JetBrains Mono', monospace;
            transition: color 0.4s;
        }

        /* Form panels */
        .form-panel { display: none; animation: fadeIn 0.35s ease; }
        .form-panel.active { display: block; }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(8px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        /* Error */
        .error-msg {
            background: #fef2f2;
            border-left: 3px solid #dc2626;
            padding: 10px 14px;
            border-radius: 10px;
            margin-bottom: 18px;
            color: #b91c1c;
            font-size: 13px;
            display: none;
            gap: 8px;
            align-items: flex-start;
        }
        .error-msg.show { display: flex; }

        /* Input groups */
        .input-group { margin-bottom: 18px; }

        .input-group label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            color: #374151;
            margin-bottom: 6px;
            letter-spacing: 0.02em;
            text-transform: uppercase;
        }

        .input-wrapper { position: relative; }

        .input-wrapper i.field-icon {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: #9ca3af;
            font-size: 14px;
            pointer-events: none;
            transition: color 0.2s;
        }

        .input-wrapper input {
            width: 100%;
            padding: 12px 44px 12px 42px;
            font-size: 14px;
            font-family: 'Sora', sans-serif;
            border: 1.5px solid #e5e7eb;
            border-radius: 12px;
            outline: none;
            background: #fafafa;
            color: #111827;
            transition: all 0.2s;
        }

        .input-wrapper input:focus {
            border-color: var(--accent);
            background: #fff;
            box-shadow: 0 0 0 3px var(--glow);
        }
        .input-wrapper input:focus + .field-icon,
        .input-wrapper:focus-within i.field-icon { color: var(--accent); }

        .password-toggle {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            cursor: pointer;
            color: #9ca3af;
            font-size: 16px;
            padding: 2px 4px;
            transition: color 0.2s;
        }
        .password-toggle:hover { color: var(--accent); }

        /* Remember me */
        .checkbox-row {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 22px;
        }
        .checkbox-row input[type="checkbox"] {
            width: 16px;
            height: 16px;
            accent-color: var(--accent);
            cursor: pointer;
        }
        .checkbox-row label {
            font-size: 13px;
            color: #6b7280;
            cursor: pointer;
        }

        /* Submit button */
        .btn-login {
            width: 100%;
            padding: 13px;
            background: linear-gradient(135deg, var(--accent) 0%, var(--accent-dark) 100%);
            color: #fff;
            border: none;
            border-radius: 12px;
            font-size: 15px;
            font-weight: 700;
            font-family: 'Sora', sans-serif;
            cursor: pointer;
            transition: all 0.25s;
            letter-spacing: 0.01em;
            box-shadow: 0 4px 16px var(--glow);
        }
        .btn-login:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 24px var(--glow);
            filter: brightness(1.05);
        }
        .btn-login:active { transform: translateY(0); }

        /* Footer links */
        .card-footer {
            text-align: center;
            margin-top: 20px;
            font-size: 13px;
            color: #6b7280;
        }
        .card-footer a {
            color: var(--accent);
            text-decoration: none;
            font-weight: 600;
            transition: color 0.2s;
        }
        .card-footer a:hover { text-decoration: underline; }

        /* Divider */
        .divider {
            display: flex;
            align-items: center;
            gap: 10px;
            margin: 4px 0 18px;
            color: #d1d5db;
            font-size: 11px;
        }
        .divider::before, .divider::after {
            content: '';
            flex: 1;
            height: 1px;
            background: #e5e7eb;
        }

        @media (max-width: 520px) {
            .login-card { padding: 28px 20px 24px; }
            .role-tab span { display: none; }
            .role-tab { padding: 14px; }
        }
    </style>
</head>
<body>
    <div class="card-wrapper">
        <!-- Role Tabs -->
        <div class="role-tabs">
            <button class="role-tab active" data-role="student">
                <i class="fa-solid fa-graduation-cap"></i>
                <span>Student</span>
            </button>
            <button class="role-tab" data-role="guidance">
                <i class="fa-solid fa-user-tie"></i>
                <span>Guidance</span>
            </button>
            <button class="role-tab" data-role="admin">
                <i class="fa-solid fa-shield-halved"></i>
                <span>Admin</span>
            </button>
        </div>

        <!-- Login Card -->
        <div class="login-card">
            <div class="logo">
                <div class="logo-icon">
                    <!-- Replaced SVG with your image -->
                    <img src="Logo.png" />
                </div>
                <h1>I-Ready</h1>
                <div class="logo-role" id="roleLabel">Student Portal</div>
            </div>

            <form id="form1" runat="server">
                <!-- ── STUDENT PANEL (modified) ── -->
<div class="form-panel active" id="panel-student">
    <div id="studentErrorPanel" class="error-msg" runat="server" visible="false">
        <i class="fa-solid fa-circle-exclamation"></i>
        <asp:Literal ID="lblStudentError" runat="server" />
    </div>
    <div class="input-group">
        <label>Email or School ID</label>
        <div class="input-wrapper">
            <asp:TextBox ID="txtStudentUsername" runat="server" placeholder="email or 2021-0001" />
            <i class="field-icon fa-regular fa-envelope"></i>
        </div>
    </div>
    <div class="input-group">
        <label>Password</label>
        <div class="input-wrapper">
            <asp:TextBox ID="txtStudentPassword" runat="server" TextMode="Password" />
            <i class="field-icon fa-solid fa-lock"></i>
            <button type="button" class="password-toggle" data-target="txtStudentPassword">👁️</button>
        </div>
    </div>
    <!-- Forgot password link (new) -->
    <div style="text-align: right; margin-bottom: 12px;">
        <a href="ForgotPassword.aspx" style="color: var(--accent); font-size: 12px; text-decoration: none; font-weight: 500;">Forgot password?</a>
    </div>
    <div class="checkbox-row">
        <asp:CheckBox ID="chkRemember" runat="server" />
        <label for="<%= chkRemember.ClientID %>">Remember me</label>
    </div>
    <asp:Button ID="btnStudentLogin" runat="server" Text="Sign In" CssClass="btn-login" OnClick="btnStudentLogin_Click" />
    <div class="card-footer" style="margin-top:16px;">
        Don't have an account? <a href="Register.aspx">Register now</a>
    </div>
</div>

                <!-- ── GUIDANCE PANEL ── -->
                <div class="form-panel" id="panel-guidance">
                    <div id="guidanceErrorPanel" class="error-msg" runat="server" visible="false">
                        <i class="fa-solid fa-circle-exclamation"></i>
                        <asp:Literal ID="lblGuidanceError" runat="server" />
                    </div>
                    <div class="input-group">
                        <label>Email</label>
                        <div class="input-wrapper">
                            <asp:TextBox ID="txtGuidanceEmail" runat="server" placeholder="guidance@spamast.edu.ph" />
                            <i class="field-icon fa-regular fa-envelope"></i>
                        </div>
                    </div>
                    <div class="input-group">
                        <label>Password</label>
                        <div class="input-wrapper">
                            <asp:TextBox ID="txtGuidancePassword" runat="server" TextMode="Password" />
                            <i class="field-icon fa-solid fa-lock"></i>
                            <button type="button" class="password-toggle" data-target="txtGuidancePassword">👁️</button>
                        </div>
                    </div>
                    <asp:Button ID="btnGuidanceLogin" runat="server" Text="Sign In" CssClass="btn-login" OnClick="btnGuidanceLogin_Click" />
                </div>

                <!-- ── ADMIN PANEL ── -->
                <div class="form-panel" id="panel-admin">
                    <div id="adminErrorPanel" class="error-msg" runat="server" visible="false">
                        <i class="fa-solid fa-circle-exclamation"></i>
                        <asp:Literal ID="lblAdminError" runat="server" />
                    </div>
                    <div class="input-group">
                        <label>Admin Email</label>
                        <div class="input-wrapper">
                            <asp:TextBox ID="txtAdminEmail" runat="server" placeholder="admin@iready.com" />
                            <i class="field-icon fa-regular fa-envelope"></i>
                        </div>
                    </div>
                    <div class="input-group">
                        <label>Password</label>
                        <div class="input-wrapper">
                            <asp:TextBox ID="txtAdminPassword" runat="server" TextMode="Password" />
                            <i class="field-icon fa-solid fa-lock"></i>
                            <button type="button" class="password-toggle" data-target="txtAdminPassword">👁️</button>
                        </div>
                    </div>
                    <asp:Button ID="btnAdminLogin" runat="server" Text="Sign In" CssClass="btn-login" OnClick="btnAdminLogin_Click" />
                </div>

                <!-- Hidden role field -->
                <input type="hidden" name="activeRole" id="activeRole" value="student" />
            </form>
        </div>
    </div>

    <script>
        const themes = {
            student:  { a: '#052e1c', b: '#0a5c38', accent: '#1aaa72', dark: '#14855a', glow: 'rgba(26,170,114,0.25)',  label: 'Student Portal' },
            guidance: { a: '#0c1a3a', b: '#1a3a6e', accent: '#3b82f6', dark: '#2563eb', glow: 'rgba(59,130,246,0.25)',  label: 'Guidance Counselor' },
            admin:    { a: '#1e1b4b', b: '#312e81', accent: '#818cf8', dark: '#6366f1', glow: 'rgba(129,140,248,0.25)', label: 'Administrator' }
        };

        let current = 'student';

        function setTheme(role) {
            const t = themes[role];
            const root = document.documentElement;
            root.style.setProperty('--bg-a',        t.a);
            root.style.setProperty('--bg-b',        t.b);
            root.style.setProperty('--accent',      t.accent);
            root.style.setProperty('--accent-dark', t.dark);
            root.style.setProperty('--glow',        t.glow);
            document.getElementById('roleLabel').textContent = t.label;
        }

        function switchRole(role) {
            if (role === current) return;
            current = role;

            // Tabs
            document.querySelectorAll('.role-tab').forEach(t => {
                t.classList.toggle('active', t.dataset.role === role);
            });

            // Panels
            document.querySelectorAll('.form-panel').forEach(p => {
                p.classList.toggle('active', p.id === 'panel-' + role);
            });

            // Theme
            setTheme(role);

            // Hidden field
            document.getElementById('activeRole').value = role;
        }

        // Tab click
        document.querySelectorAll('.role-tab').forEach(tab => {
            tab.addEventListener('click', () => switchRole(tab.dataset.role));
        });

        // Password toggles
        document.querySelectorAll('.password-toggle').forEach(btn => {
            btn.addEventListener('click', function () {
                const targetId = this.dataset.target;
                const input = document.getElementById('<%= Page.ClientID %>_' + targetId) ||
                    document.querySelector('[id$="' + targetId + '"]');
                if (!input) return;
                const isPassword = input.getAttribute('type') === 'password';
                input.setAttribute('type', isPassword ? 'text' : 'password');
                this.textContent = isPassword ? 'X' : '👁️';
            });
        });

        // Re-activate correct tab after postback (read from hidden field)
        window.addEventListener('DOMContentLoaded', function () {
            const saved = document.getElementById('activeRole').value || 'student';
            switchRole(saved);
        });
    </script>
</body>
</html>
