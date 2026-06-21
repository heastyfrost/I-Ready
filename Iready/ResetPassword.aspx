<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ResetPassword.aspx.cs" Inherits="Iready.ResetPassword" %>



<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>I-Ready – Reset Password</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;500;600;700;800&family=DM+Sans:ital,wght@0,300;0,400;0,500;1,300&display=swap" rel="stylesheet" />
    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            --g900: #031a0f;
            --g800: #052e1c;
            --g700: #0a5c38;
            --g500: #14855a;
            --g400: #1aaa72;
            --g300: #35c98e;
            --g100: #d1f5e5;
            --g50:  #edfaf4;
            --ink:  #0d1a13;
            --ink60: rgba(13,26,19,.6);
            --ink30: rgba(13,26,19,.3);
            --ink10: rgba(13,26,19,.08);
            --white: #ffffff;
            --red: #e53e3e;
            --red-bg: #fff5f5;
        }

        html { height: 100%; }

        body {
            font-family: 'DM Sans', sans-serif;
            min-height: 100vh;
            background: var(--g800);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
            position: relative;
            overflow: hidden;
        }

        body::before {
            content: '';
            position: fixed; inset: 0;
            background:
                radial-gradient(ellipse 80% 60% at 20% 110%, rgba(26,170,114,0.25) 0%, transparent 60%),
                radial-gradient(ellipse 60% 50% at 90% -10%, rgba(53,201,142,0.15) 0%, transparent 55%);
            pointer-events: none;
        }

        body::after {
            content: '';
            position: fixed; inset: 0;
            background-image:
                linear-gradient(rgba(26,170,114,0.04) 1px, transparent 1px),
                linear-gradient(90deg, rgba(26,170,114,0.04) 1px, transparent 1px);
            background-size: 48px 48px;
            pointer-events: none;
            animation: gridDrift 20s linear infinite;
        }

        @keyframes gridDrift {
            0%   { background-position: 0 0; }
            100% { background-position: 48px 48px; }
        }

        /* ── Card ── */
        .card {
            position: relative; z-index: 10;
            width: 100%; max-width: 480px;
            background: rgba(255,255,255,0.97);
            border-radius: 28px;
            overflow: hidden;
            box-shadow: 0 32px 80px rgba(0,0,0,0.35), 0 0 0 1px rgba(26,170,114,0.15);
            animation: cardIn 0.55s cubic-bezier(0.34,1.30,0.64,1) both;
        }

        @keyframes cardIn {
            from { opacity: 0; transform: translateY(28px) scale(0.96); }
            to   { opacity: 1; transform: translateY(0) scale(1); }
        }

        /* Card header */
        .card-header {
            background: linear-gradient(135deg, var(--g800) 0%, var(--g700) 100%);
            padding: 36px 36px 28px;
            position: relative; overflow: hidden;
        }

        .card-header::before {
            content: '';
            position: absolute; right: -30px; top: -30px;
            width: 160px; height: 160px; border-radius: 50%;
            background: rgba(26,170,114,0.12); pointer-events: none;
        }

        .card-header::after {
            content: '';
            position: absolute; right: 20px; bottom: -50px;
            width: 100px; height: 100px; border-radius: 50%;
            background: rgba(53,201,142,0.08); pointer-events: none;
        }

        .logo-mark {
            width: 52px; height: 52px; border-radius: 16px;
            background: rgba(255,255,255,0.12);
            border: 1px solid rgba(255,255,255,0.18);
            display: flex; align-items: center; justify-content: center;
            margin-bottom: 20px;
        }

        .logo-mark svg { width: 26px; height: 26px; color: var(--g300); }

        .card-header h1 {
            font-family: 'Sora', sans-serif;
            font-size: 26px; font-weight: 800;
            color: #fff; line-height: 1.15;
            margin-bottom: 8px; letter-spacing: -0.02em;
        }

        .card-header p {
            font-size: 14px; color: rgba(255,255,255,0.55);
            font-weight: 300; line-height: 1.5;
        }

        /* Progress dots */
        .steps {
            display: flex; gap: 6px; margin-top: 24px;
        }

        .step-dot {
            height: 4px; border-radius: 4px;
            background: rgba(255,255,255,0.2);
            transition: all 0.4s ease; flex: 1;
        }

        .step-dot.active { background: var(--g300); }

        /* Card body */
        .card-body { padding: 32px 36px 36px; }

        /* Invalid token state */
        .invalid-token {
            text-align: center; padding: 20px 0;
        }

        .invalid-icon {
            width: 64px; height: 64px; border-radius: 50%;
            background: var(--red-bg); margin: 0 auto 16px;
            display: flex; align-items: center; justify-content: center;
        }

        .invalid-icon svg { width: 28px; height: 28px; color: var(--red); }
        .invalid-token h3 { font-family: 'Sora', sans-serif; font-size: 18px; font-weight: 700; color: var(--ink); margin-bottom: 8px; }
        .invalid-token p  { font-size: 14px; color: var(--ink60); margin-bottom: 24px; line-height: 1.5; }

        /* Success state */
        .success-state {
            text-align: center; padding: 20px 0; display: none;
        }

        .success-icon {
            width: 72px; height: 72px; border-radius: 50%;
            background: var(--g50); margin: 0 auto 20px;
            display: flex; align-items: center; justify-content: center;
            animation: popIn 0.4s cubic-bezier(0.34,1.56,.64,1);
        }

        @keyframes popIn {
            from { transform: scale(0); opacity: 0; }
            to   { transform: scale(1); opacity: 1; }
        }

        .success-icon svg { width: 32px; height: 32px; color: var(--g400); }
        .success-state h3 { font-family: 'Sora', sans-serif; font-size: 22px; font-weight: 800; color: var(--ink); margin-bottom: 8px; letter-spacing: -0.02em; }
        .success-state p  { font-size: 14px; color: var(--ink60); margin-bottom: 28px; line-height: 1.5; }

        /* Fields */
        .field { margin-bottom: 20px; }

        .field label {
            display: block; font-size: 12px; font-weight: 700;
            letter-spacing: 0.06em; text-transform: uppercase;
            color: var(--ink60); margin-bottom: 8px;
        }

        .input-wrap { position: relative; display: flex; align-items: center; }

        .input-wrap .ico {
            position: absolute; left: 14px; color: var(--ink30);
            display: flex; align-items: center; pointer-events: none;
            transition: color 0.2s;
        }

        .input-wrap .ico svg { width: 16px; height: 16px; }

        .input-wrap input {
            width: 100%; padding: 13px 44px 13px 42px;
            border: 1.5px solid var(--ink10); border-radius: 14px;
            font-family: 'DM Sans', sans-serif;
            font-size: 15px; color: var(--ink);
            background: #f8faf9; transition: all 0.2s; outline: none;
        }

        .input-wrap input::placeholder { color: var(--ink30); font-weight: 300; }

        .input-wrap input:focus {
            border-color: var(--g400); background: #fff;
            box-shadow: 0 0 0 4px rgba(26,170,114,0.1);
        }

        .input-wrap:focus-within .ico { color: var(--g400); }

        .input-wrap.is-error input { border-color: var(--red); background: var(--red-bg); }
        .input-wrap.is-valid input  { border-color: var(--g400); }

        /* Eye toggle */
        .eye-btn {
            position: absolute; right: 12px;
            background: none; border: none; cursor: pointer;
            color: var(--ink30); display: flex; align-items: center;
            padding: 4px; border-radius: 6px; transition: color 0.2s;
        }

        .eye-btn:hover { color: var(--g400); }
        .eye-btn svg { width: 16px; height: 16px; }

        .field-err {
            font-size: 11px; color: var(--red);
            margin-top: 5px; display: none; font-weight: 500;
        }

        /* Strength meter */
        .strength-track {
            height: 3px; border-radius: 3px;
            background: var(--ink10); margin-top: 8px; overflow: hidden;
        }

        .strength-fill {
            height: 100%; width: 0%; border-radius: 3px;
            transition: width 0.3s, background 0.3s;
        }

        .strength-hint { font-size: 11px; color: var(--ink30); margin-top: 4px; }

        /* Requirements checklist */
        .req-list {
            margin: 12px 0 20px;
            display: grid; grid-template-columns: 1fr 1fr; gap: 6px;
        }

        .req-item {
            display: flex; align-items: center; gap: 6px;
            font-size: 12px; color: var(--ink30);
            transition: color 0.2s;
        }

        .req-item.met { color: var(--g500); }

        .req-dot {
            width: 14px; height: 14px; border-radius: 50%;
            border: 1.5px solid currentColor;
            display: flex; align-items: center; justify-content: center;
            flex-shrink: 0; transition: all 0.2s;
        }

        .req-item.met .req-dot {
            background: var(--g400); border-color: var(--g400);
        }

        .req-dot svg { width: 8px; height: 8px; color: #fff; display: none; }
        .req-item.met .req-dot svg { display: block; }

        /* Messages */
        .msg {
            display: none; padding: 12px 16px; border-radius: 12px;
            font-size: 13px; font-weight: 500; margin-bottom: 18px;
            line-height: 1.4; animation: msgIn 0.2s ease;
        }

        @keyframes msgIn {
            from { opacity: 0; transform: translateY(-6px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        .msg.error   { background: var(--red-bg); color: var(--red);   border-left: 3px solid var(--red); }
        .msg.success { background: var(--g50);    color: var(--g700);  border-left: 3px solid var(--g400); }

        /* Button */
        .btn-primary {
            width: 100%; padding: 14px 20px;
            background: var(--g400); color: #fff; border: none;
            border-radius: 14px;
            font-family: 'Sora', sans-serif;
            font-size: 15px; font-weight: 700; cursor: pointer;
            display: flex; align-items: center; justify-content: center; gap: 8px;
            transition: all 0.22s; letter-spacing: -0.01em;
            position: relative; overflow: hidden;
        }

        .btn-primary::before {
            content: '';
            position: absolute; inset: 0;
            background: linear-gradient(135deg, rgba(255,255,255,0.1) 0%, transparent 60%);
        }

        .btn-primary:hover:not(:disabled) {
            background: var(--g500); transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(26,170,114,0.35);
        }

        .btn-primary:disabled { opacity: 0.6; cursor: not-allowed; transform: none; }
        .btn-primary svg { width: 16px; height: 16px; }

        .back-link {
            display: flex; align-items: center; justify-content: center;
            gap: 6px; margin-top: 20px; color: var(--ink30);
            text-decoration: none; font-size: 13px; transition: color 0.2s;
        }

        .back-link:hover { color: var(--g500); }
        .back-link svg { width: 14px; height: 14px; }

        @media (max-width: 520px) {
            .card-header, .card-body { padding-left: 24px; padding-right: 24px; }
            .req-list { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<form id="form1" runat="server">
    <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true" />

    <div class="card">
        <div class="card-header">
            <div class="logo-mark">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                    <path d="M12 2L2 7l10 5 10-5-10-5z"/>
                    <path d="M2 17l10 5 10-5"/>
                    <path d="M2 12l10 5 10-5"/>
                </svg>
            </div>
            <h1>Set new<br>password</h1>
            <p>Choose a strong password to secure your account.</p>
            <div class="steps">
                <div class="step-dot active"></div>
                <div class="step-dot active"></div>
                <div class="step-dot active" id="step3dot"></div>
            </div>
        </div>

        <div class="card-body">

            <!-- Invalid / expired token state (shown server-side) -->
            <div id="invalidPanel" runat="server" visible="false" class="invalid-token">
                <div class="invalid-icon">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <circle cx="12" cy="12" r="10"/>
                        <path d="M12 8v4M12 16h.01"/>
                    </svg>
                </div>
                <h3>Link expired</h3>
                <p>This password reset link is invalid or has expired. Reset links are only valid for 15 minutes.</p>
                <a href="ForgotPassword.aspx" class="btn-primary" style="text-decoration:none; display:flex; align-items:center; justify-content:center; gap:8px;">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" style="width:16px;height:16px">
                        <path d="M19 12H5M12 5l-7 7 7 7"/>
                    </svg>
                    Request a new link
                </a>
            </div>

            <!-- Reset form (shown when token is valid) -->
            <div id="resetForm" runat="server" visible="false">

                <div id="errorMsg" class="msg error"></div>

                <div class="field">
                    <label>New Password</label>
                    <div class="input-wrap" id="wrapPwd">
                        <span class="ico">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="11" width="18" height="11" rx="2"/>
                                <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                            </svg>
                        </span>
                        <input type="password" id="txtNewPassword" placeholder="Min. 8 characters" autocomplete="new-password" />
                        <button type="button" class="eye-btn" id="toggleNew">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                                <circle cx="12" cy="12" r="3"/>
                            </svg>
                        </button>
                    </div>
                    <div class="strength-track"><div class="strength-fill" id="strengthFill"></div></div>
                    <div class="strength-hint" id="strengthHint"></div>
                    <div class="field-err" id="errNew">Password must be at least 8 characters</div>
                </div>

                <!-- Requirements checklist -->
                <div class="req-list">
                    <div class="req-item" id="req8"><div class="req-dot"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="M20 6L9 17l-5-5"/></svg></div>8+ characters</div>
                    <div class="req-item" id="reqUpper"><div class="req-dot"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="M20 6L9 17l-5-5"/></svg></div>Uppercase letter</div>
                    <div class="req-item" id="reqNum"><div class="req-dot"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="M20 6L9 17l-5-5"/></svg></div>Number</div>
                    <div class="req-item" id="reqSpecial"><div class="req-dot"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><path d="M20 6L9 17l-5-5"/></svg></div>Special character</div>
                </div>

                <div class="field">
                    <label>Confirm New Password</label>
                    <div class="input-wrap" id="wrapConfirm">
                        <span class="ico">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="11" width="18" height="11" rx="2"/>
                                <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                            </svg>
                        </span>
                        <input type="password" id="txtConfirmPassword" placeholder="Re-enter password" autocomplete="new-password" />
                        <button type="button" class="eye-btn" id="toggleConfirm">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                                <circle cx="12" cy="12" r="3"/>
                            </svg>
                        </button>
                    </div>
                    <div class="field-err" id="errConfirm">Passwords do not match</div>
                </div>

       <asp:HiddenField ID="hfToken" runat="server" />

                <button type="button" class="btn-primary" id="btnReset" onclick="submitReset()">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <rect x="3" y="11" width="18" height="11" rx="2"/>
                        <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                    </svg>
                    Reset Password
                </button>
            </div>

            <!-- Success state (shown after reset) -->
            <div class="success-state" id="successState">
                <div class="success-icon">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/>
                        <path d="M22 4L12 14.01l-3-3"/>
                    </svg>
                </div>
                <h3>Password reset!</h3>
                <p>Your password has been updated successfully. You can now log in with your new password.</p>
                <a href="Login.aspx" class="btn-primary" style="text-decoration:none;">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" style="width:16px;height:16px">
                        <path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/>
                        <polyline points="10 17 15 12 10 7"/>
                        <line x1="15" y1="12" x2="3" y2="12"/>
                    </svg>
                    Go to Login
                </a>
            </div>

            <a href="ForgotPassword.aspx" class="back-link" id="backLink">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M19 12H5M12 5l-7 7 7 7"/>
                </svg>
                Back to forgot password
            </a>
        </div>
    </div>
</form>

<script>
    // ── Eye toggles ───────────────────────────────────────────────────────────
    function setupEye(btnId, inputId) {
        document.getElementById(btnId).addEventListener('click', function () {
            var inp = document.getElementById(inputId);
            var type = inp.type === 'password' ? 'text' : 'password';
            inp.type = type;
            this.querySelector('svg').innerHTML = type === 'text'
                ? '<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"/><line x1="1" y1="1" x2="23" y2="23"/>'
                : '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>';
        });
    }
    setupEye('toggleNew', 'txtNewPassword');
    setupEye('toggleConfirm', 'txtConfirmPassword');

    // ── Strength meter ────────────────────────────────────────────────────────
    var fill = document.getElementById('strengthFill');
    var hint = document.getElementById('strengthHint');

    function updateStrength(v) {
        var score = 0;
        if (v.length >= 8) score++;
        if (v.length >= 12) score++;
        if (/[A-Z]/.test(v)) score++;
        if (/[0-9]/.test(v)) score++;
        if (/[^A-Za-z0-9]/.test(v)) score++;

        var pct = Math.min(100, (score / 5) * 100);
        fill.style.width = pct + '%';

        if (!v) { fill.style.width = '0'; hint.textContent = ''; return; }
        if (pct < 30) { fill.style.background = '#ef4444'; hint.textContent = 'Weak'; hint.style.color = '#ef4444'; }
        else if (pct < 60) { fill.style.background = '#f59e0b'; hint.textContent = 'Fair'; hint.style.color = '#d97706'; }
        else if (pct < 90) { fill.style.background = '#1aaa72'; hint.textContent = 'Good'; hint.style.color = '#14855a'; }
        else { fill.style.background = '#0a5c38'; hint.textContent = 'Strong password!'; hint.style.color = '#0a5c38'; }

        // Requirements
        toggle('req8', v.length >= 8);
        toggle('reqUpper', /[A-Z]/.test(v));
        toggle('reqNum', /[0-9]/.test(v));
        toggle('reqSpecial', /[^A-Za-z0-9]/.test(v));
    }

    function toggle(id, met) {
        document.getElementById(id).classList.toggle('met', met);
    }

    document.getElementById('txtNewPassword').addEventListener('input', function () {
        updateStrength(this.value);
        validatePwd();
        if (document.getElementById('txtConfirmPassword').value)
            validateConfirm();
    });

    document.getElementById('txtConfirmPassword').addEventListener('input', validateConfirm);

    // ── Validation ────────────────────────────────────────────────────────────
    function setFieldState(wrapId, errId, valid) {
        var wrap = document.getElementById(wrapId);
        var err = document.getElementById(errId);
        wrap.classList.toggle('is-error', !valid);
        wrap.classList.toggle('is-valid', valid);
        err.style.display = valid ? 'none' : 'block';
    }

    function validatePwd() {
        var v = document.getElementById('txtNewPassword').value;
        var ok = v.length >= 8;
        setFieldState('wrapPwd', 'errNew', ok);
        return ok;
    }

    function validateConfirm() {
        var p = document.getElementById('txtNewPassword').value;
        var c = document.getElementById('txtConfirmPassword').value;
        var ok = c.length > 0 && c === p;
        setFieldState('wrapConfirm', 'errConfirm', ok);
        return ok;
    }

    // ── Submit ────────────────────────────────────────────────────────────────
    function showError(msg) {
        var el = document.getElementById('errorMsg');
        el.textContent = msg;
        el.style.display = 'block';
        clearTimeout(el._t);
        el._t = setTimeout(function () { el.style.display = 'none'; }, 5000);
    }

    function submitReset() {
        var pwdOk = validatePwd();
        var confirmOk = validateConfirm();
        if (!pwdOk || !confirmOk) return;

        var token = document.getElementById('<%= hfToken.ClientID %>').value;
        var password = document.getElementById('txtNewPassword').value;

        var btn = document.getElementById('btnReset');
        btn.disabled = false;
        btn.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg> Reset Password';

        PageMethods.ResetPasswords(token, password, function (result) {
            btn.disabled = false;
            btn.textContent = 'Reset Password';

            if (result === 'success') {
                // Hide the form, show success state
                document.getElementById('resetForm').style.display = 'none';
                document.getElementById('successState').style.display = 'block';
                document.getElementById('backLink').style.display = 'none';
                // Also update the step indicator
                document.getElementById('step3dot').style.background = '#35c98e';
            } else {
                showError(result || 'Something went wrong. Please try again.');
            }
        }, function (err) {
            btn.disabled = false;
            btn.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg> Reset Password';
            showError('Connection error. Please try again. ' + (err.get_message ? err.get_message() : ''));
        });
    }
</script>
</body>
</html>
