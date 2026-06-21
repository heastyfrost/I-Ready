<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ForgotPassword.aspx.cs" Inherits="Iready.ForgotPassword" %>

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

        /* Decorative background */
        body::before {
            content: '';
            position: fixed;
            inset: 0;
            background:
                radial-gradient(ellipse 80% 60% at 20% 110%, rgba(26,170,114,0.25) 0%, transparent 60%),
                radial-gradient(ellipse 60% 50% at 90% -10%, rgba(53,201,142,0.15) 0%, transparent 55%),
                radial-gradient(ellipse 40% 40% at 50% 50%, rgba(5,46,28,0.8) 0%, transparent 100%);
            pointer-events: none;
        }

        /* Animated grid lines */
        body::after {
            content: '';
            position: fixed;
            inset: 0;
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

        /* ── Main card ── */
        .card {
            position: relative;
            z-index: 10;
            width: 100%;
            max-width: 480px;
            background: rgba(255,255,255,0.97);
            border-radius: 28px;
            padding: 0;
            overflow: hidden;
            box-shadow: 0 32px 80px rgba(0,0,0,0.35), 0 0 0 1px rgba(26,170,114,0.15);
            animation: cardIn 0.55s cubic-bezier(0.34,1.30,0.64,1) both;
        }

        @keyframes cardIn {
            from { opacity: 0; transform: translateY(28px) scale(0.96); }
            to   { opacity: 1; transform: translateY(0) scale(1); }
        }

        /* Card header strip */
        .card-header {
            background: linear-gradient(135deg, var(--g800) 0%, var(--g700) 100%);
            padding: 36px 36px 28px;
            position: relative;
            overflow: hidden;
        }

        .card-header::before {
            content: '';
            position: absolute;
            right: -30px; top: -30px;
            width: 160px; height: 160px;
            border-radius: 50%;
            background: rgba(26,170,114,0.12);
            pointer-events: none;
        }

        .card-header::after {
            content: '';
            position: absolute;
            right: 20px; bottom: -50px;
            width: 100px; height: 100px;
            border-radius: 50%;
            background: rgba(53,201,142,0.08);
            pointer-events: none;
        }

        .logo-mark {
            width: 52px; height: 52px;
            border-radius: 16px;
            background: rgba(255,255,255,0.12);
            border: 1px solid rgba(255,255,255,0.18);
            display: flex; align-items: center; justify-content: center;
            margin-bottom: 20px;
        }

        .logo-mark svg { width: 26px; height: 26px; color: var(--g300); }

        .card-header h1 {
            font-family: 'Sora', sans-serif;
            font-size: 26px;
            font-weight: 800;
            color: #fff;
            line-height: 1.15;
            margin-bottom: 8px;
            letter-spacing: -0.02em;
        }

        .card-header p {
            font-size: 14px;
            color: rgba(255,255,255,0.55);
            font-weight: 300;
            line-height: 1.5;
        }

        /* Steps indicator */
        .steps {
            display: flex;
            gap: 6px;
            margin-top: 24px;
        }

        .step-dot {
            height: 4px;
            border-radius: 4px;
            background: rgba(255,255,255,0.2);
            transition: all 0.4s ease;
            flex: 1;
        }

        .step-dot.active {
            background: var(--g300);
        }

        /* Card body */
        .card-body {
            padding: 32px 36px 36px;
        }

        /* Input groups */
        .field { margin-bottom: 20px; }

        .field label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            letter-spacing: 0.06em;
            text-transform: uppercase;
            color: var(--ink60);
            margin-bottom: 8px;
        }

        .input-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }

        .input-wrap .ico {
            position: absolute;
            left: 14px;
            color: var(--ink30);
            display: flex;
            align-items: center;
            pointer-events: none;
            transition: color 0.2s;
        }

        .input-wrap .ico svg { width: 16px; height: 16px; }

        .input-wrap input {
            width: 100%;
            padding: 13px 16px 13px 42px;
            border: 1.5px solid var(--ink10);
            border-radius: 14px;
            font-family: 'DM Sans', sans-serif;
            font-size: 15px;
            color: var(--ink);
            background: #f8faf9;
            transition: all 0.2s;
            outline: none;
        }

        .input-wrap input::placeholder { color: var(--ink30); font-weight: 300; }

        .input-wrap input:focus {
            border-color: var(--g400);
            background: #fff;
            box-shadow: 0 0 0 4px rgba(26,170,114,0.1);
        }

        .input-wrap input:focus + .ico,
        .input-wrap:focus-within .ico { color: var(--g400); }

        /* Primary button */
        .btn-primary {
            width: 100%;
            padding: 14px 20px;
            background: var(--g400);
            color: #fff;
            border: none;
            border-radius: 14px;
            font-family: 'Sora', sans-serif;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: all 0.22s;
            letter-spacing: -0.01em;
            position: relative;
            overflow: hidden;
        }

        .btn-primary::before {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(135deg, rgba(255,255,255,0.1) 0%, transparent 60%);
            border-radius: inherit;
        }

        .btn-primary:hover:not(:disabled) {
            background: var(--g500);
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(26,170,114,0.35);
        }

        .btn-primary:active:not(:disabled) { transform: translateY(0); }
        .btn-primary:disabled { opacity: 0.6; cursor: not-allowed; transform: none; }

        .btn-primary svg { width: 16px; height: 16px; flex-shrink: 0; }

        /* Secondary / ghost button */
        .btn-ghost {
            width: 100%;
            padding: 12px 20px;
            background: transparent;
            color: var(--ink60);
            border: 1.5px solid var(--ink10);
            border-radius: 14px;
            font-family: 'DM Sans', sans-serif;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: all 0.2s;
        }

        .btn-ghost:hover { border-color: var(--g300); color: var(--g500); background: var(--g50); }

        /* Messages */
        .msg {
            display: none;
            padding: 12px 16px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 500;
            margin-bottom: 18px;
            line-height: 1.4;
            animation: msgIn 0.2s ease;
        }

        @keyframes msgIn {
            from { opacity: 0; transform: translateY(-6px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        .msg.error   { background: var(--red-bg); color: var(--red); border-left: 3px solid var(--red); }
        .msg.success { background: var(--g50); color: var(--g700); border-left: 3px solid var(--g400); }

        /* Divider */
        .divider {
            display: flex;
            align-items: center;
            gap: 12px;
            margin: 24px 0 20px;
        }

        .divider::before, .divider::after {
            content: '';
            flex: 1;
            height: 1px;
            background: var(--ink10);
        }

        .divider span { font-size: 12px; color: var(--ink30); white-space: nowrap; }

        /* Back link */
        .back-link {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            margin-top: 20px;
            color: var(--ink30);
            text-decoration: none;
            font-size: 13px;
            transition: color 0.2s;
        }

        .back-link:hover { color: var(--g500); }
        .back-link svg { width: 14px; height: 14px; }

        /* Spinner */
        .spinner-wrap { display: none; justify-content: center; margin: 6px 0 16px; }
        .spinner {
            width: 24px; height: 24px;
            border: 2.5px solid var(--g100);
            border-top-color: var(--g400);
            border-radius: 50%;
            animation: spin 0.65s linear infinite;
        }
        @keyframes spin { to { transform: rotate(360deg); } }

        /* ── MODAL ── */
        .modal-overlay {
            display: none;
            position: fixed; inset: 0;
            background: rgba(3,26,15,0.75);
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
            z-index: 999;
            align-items: center;
            justify-content: center;
            padding: 24px;
        }

        .modal-overlay.show { display: flex; }

        .modal-card {
            background: #fff;
            border-radius: 28px;
            width: 100%;
            max-width: 460px;
            overflow: hidden;
            box-shadow: 0 40px 100px rgba(0,0,0,0.4);
            animation: modalIn 0.3s cubic-bezier(0.34,1.25,0.64,1) both;
        }

        @keyframes modalIn {
            from { opacity: 0; transform: scale(0.88) translateY(20px); }
            to   { opacity: 1; transform: scale(1) translateY(0); }
        }

        .modal-header {
            background: linear-gradient(135deg, var(--g800), var(--g700));
            padding: 28px 28px 24px;
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 16px;
        }

        .modal-header-text h3 {
            font-family: 'Sora', sans-serif;
            font-size: 20px;
            font-weight: 800;
            color: #fff;
            letter-spacing: -0.02em;
            margin-bottom: 4px;
        }

        .modal-header-text p { font-size: 13px; color: rgba(255,255,255,0.5); }

        .modal-close {
            width: 32px; height: 32px;
            border-radius: 10px;
            background: rgba(255,255,255,0.1);
            border: 1px solid rgba(255,255,255,0.15);
            color: rgba(255,255,255,0.7);
            cursor: pointer;
            display: flex; align-items: center; justify-content: center;
            transition: all 0.15s;
            flex-shrink: 0;
        }

        .modal-close:hover { background: rgba(255,255,255,0.18); color: #fff; }
        .modal-close svg { width: 14px; height: 14px; }

        .modal-body { padding: 28px; }

        /* Method selector tabs */
        .method-tabs {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            margin-bottom: 24px;
        }

        .method-tab {
            padding: 14px 12px;
            border: 1.5px solid var(--ink10);
            border-radius: 14px;
            background: #f8faf9;
            cursor: pointer;
            text-align: center;
            transition: all 0.2s;
            font-family: 'DM Sans', sans-serif;
        }

        .method-tab:hover { border-color: var(--g300); background: var(--g50); }

        .method-tab.selected {
            border-color: var(--g400);
            background: var(--g50);
            box-shadow: 0 0 0 3px rgba(26,170,114,0.12);
        }

        .method-tab .tab-icon {
            font-size: 24px;
            margin-bottom: 6px;
            display: block;
        }

        .method-tab .tab-label {
            font-size: 13px;
            font-weight: 600;
            color: var(--ink);
            display: block;
        }

        .method-tab .tab-sub {
            font-size: 11px;
            color: var(--ink30);
            display: block;
            margin-top: 2px;
        }

        /* Verify sections */
        .verify-section { display: none; }
        .verify-section.active { display: block; animation: fadeIn 0.25s ease; }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(8px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        /* OTP input row */
        .otp-actions {
            display: flex;
            gap: 10px;
            margin-bottom: 16px;
        }

        .otp-actions .field { flex: 1; margin-bottom: 0; }

        .btn-send-otp {
            padding: 13px 16px;
            background: var(--g50);
            border: 1.5px solid var(--g100);
            border-radius: 14px;
            color: var(--g500);
            font-family: 'DM Sans', sans-serif;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            white-space: nowrap;
            transition: all 0.2s;
            align-self: flex-end;
        }

        .btn-send-otp:hover:not(:disabled) { background: var(--g100); border-color: var(--g300); }
        .btn-send-otp:disabled { opacity: 0.5; cursor: not-allowed; }

        .hint {
            font-size: 12px;
            color: var(--ink30);
            margin-top: 6px;
            margin-bottom: 18px;
            line-height: 1.5;
        }

        /* Modal messages */
        .modal-msg {
            display: none;
            padding: 10px 14px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 500;
            margin-bottom: 16px;
            animation: msgIn 0.2s ease;
        }

        .modal-msg.error   { background: var(--red-bg); color: var(--red); border-left: 3px solid var(--red); }
        .modal-msg.success { background: var(--g50); color: var(--g700); border-left: 3px solid var(--g400); }

        /* Responsive */
        @media (max-width: 520px) {
            .card-header, .card-body { padding-left: 24px; padding-right: 24px; }
            .modal-header, .modal-body { padding-left: 20px; padding-right: 20px; }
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
            <h1>Forgot your<br>password?</h1>
            <p>Enter your email or school ID and we'll walk you through the reset process.</p>
            <div class="steps">
                <div class="step-dot active" id="step1dot"></div>
                <div class="step-dot" id="step2dot"></div>
                <div class="step-dot" id="step3dot"></div>
            </div>
        </div>

        <div class="card-body">
            <div id="errorPanel" class="msg error"></div>
            <div id="successPanel" class="msg success"></div>

            <div class="field">
                <label>Email or School ID</label>
                <div class="input-wrap">
                    <span class="ico">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <circle cx="12" cy="8" r="4"/><path d="M4 20c0-4 3.6-7 8-7s8 3 8 7"/>
                        </svg>
                    </span>
                    <input type="text" id="txtIdentifier" placeholder="you@school.edu.ph / 2021-0001" autocomplete="username" />
                </div>
            </div>

            <div class="spinner-wrap" id="findSpinner">
                <div class="spinner"></div>
            </div>

            <button type="button" class="btn-primary" id="btnFind" onclick="findAccount()">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                    <circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/>
                </svg>
                Find my account
            </button>

            <div class="divider"><span>or</span></div>

            <a href="Login.aspx" class="back-link">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M19 12H5M12 5l-7 7 7 7"/>
                </svg>
                Back to login
            </a>
        </div>
    </div>

    <!-- ── VERIFICATION MODAL ── -->
    <div id="verificationModal" class="modal-overlay">
        <div class="modal-card">
            <div class="modal-header">
                <div class="modal-header-text">
                    <h3>Verify your identity</h3>
                    <p>Choose a verification method to continue</p>
                </div>
                <button type="button" class="modal-close" onclick="closeModal()">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                        <path d="M18 6L6 18M6 6l12 12"/>
                    </svg>
                </button>
            </div>

            <div class="modal-body">
                <div id="modalError" class="modal-msg error"></div>
                <div id="modalSuccess" class="modal-msg success"></div>

                <div class="method-tabs">
                    <div class="method-tab" id="tabOtp" onclick="selectMethod('otp')">
                        <span class="tab-icon">📧</span>
                        <span class="tab-label">OTP via Email</span>
                        <span class="tab-sub">Code sent to your email</span>
                    </div>
                    <div class="method-tab" id="tabPersonal" onclick="selectMethod('personal')">
                        <span class="tab-icon">🔐</span>
                        <span class="tab-label">Personal Info</span>
                        <span class="tab-sub">Birthdate, phone or secret</span>
                    </div>
                </div>

                <!-- OTP Section -->
                <div id="otpSection" class="verify-section">
                    <div class="otp-actions">
                        <div class="field">
                            <label>6-digit code</label>
                            <div class="input-wrap">
                                <span class="ico">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                        <rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                                    </svg>
                                </span>
                                <input type="text" id="txtOtp" placeholder="123456" maxlength="6" autocomplete="one-time-code" />
                            </div>
                        </div>
                        <button type="button" class="btn-send-otp" id="btnSendOtp" onclick="sendOtp()">Send OTP</button>
                    </div>
                    <p class="hint">We'll send a 6-digit code to your registered email. It expires in 10 minutes.</p>
                    <button type="button" class="btn-primary" id="btnVerifyOtp" onclick="verifyOtp()">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><path d="M22 4L12 14.01l-3-3"/>
                        </svg>
                        Verify OTP
                    </button>
                </div>

                <!-- Personal Info Section -->
                <div id="personalSection" class="verify-section">
                    <div class="field">
                        <label>Verification answer</label>
                        <div class="input-wrap">
                            <span class="ico">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/>
                                </svg>
                            </span>
                            <input type="text" id="txtAnswer" placeholder="e.g. 2003-05-12 or your phone number" />
                        </div>
                    </div>
                    <p class="hint">Enter your security question answer, birthdate (YYYY-MM-DD), or registered phone number.</p>
                    <button type="button" class="btn-primary" id="btnVerifyPersonal" onclick="verifyPersonal()">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><path d="M22 4L12 14.01l-3-3"/>
                        </svg>
                        Verify &amp; Continue
                    </button>
                </div>

                <input type="hidden" id="hfUserId" />
            </div>
        </div>
    </div>
</form>

<script>
    // ── Helpers ──────────────────────────────────────────────────────────────

    function setStep(n) {
        ['step1dot', 'step2dot', 'step3dot'].forEach(function (id, i) {
            document.getElementById(id).classList.toggle('active', i < n);
        });
    }

    function showMainError(msg) {
        var el = document.getElementById('errorPanel');
        el.textContent = msg;
        el.style.display = 'block';
        document.getElementById('successPanel').style.display = 'none';
        clearTimeout(el._t);
        el._t = setTimeout(function () { el.style.display = 'none'; }, 5000);
    }

    function showMainSuccess(msg) {
        var el = document.getElementById('successPanel');
        el.textContent = msg;
        el.style.display = 'block';
        document.getElementById('errorPanel').style.display = 'none';
        clearTimeout(el._t);
        el._t = setTimeout(function () { el.style.display = 'none'; }, 5000);
    }

    function showModalError(msg) {
        var el = document.getElementById('modalError');
        el.textContent = msg;
        el.style.display = 'block';
        document.getElementById('modalSuccess').style.display = 'none';
        clearTimeout(el._t);
        el._t = setTimeout(function () { el.style.display = 'none'; }, 5000);
    }

    function showModalSuccess(msg) {
        var el = document.getElementById('modalSuccess');
        el.textContent = msg;
        el.style.display = 'block';
        document.getElementById('modalError').style.display = 'none';
        clearTimeout(el._t);
        el._t = setTimeout(function () { el.style.display = 'none'; }, 5000);
    }

    function setBtnLoading(btn, loading, label) {
        btn.disabled = loading;
        btn.textContent = loading ? 'Please wait…' : label;
    }

    // ── Find Account ─────────────────────────────────────────────────────────

    function findAccount() {
        var identifier = document.getElementById('txtIdentifier').value.trim();
        if (!identifier) { showMainError('Please enter your email or school ID.'); return; }

        var btn = document.getElementById('btnFind');
        btn.disabled = true;
        btn.textContent = 'Searching…';
        document.getElementById('findSpinner').style.display = 'flex';

        PageMethods.FindAccount(identifier, function (result) {
            document.getElementById('findSpinner').style.display = 'none';
            btn.disabled = false;
            btn.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" style="width:16px;height:16px"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg> Find my account';

            if (result === 'notfound') {
                showMainError('No account found with that email or school ID.');
            } else if (result.startsWith('error:')) {
                showMainError('Server error: ' + result.substring(6));
            } else {
                document.getElementById('hfUserId').value = result;
                setStep(2);
                openModal();
            }
        }, function (err) {
            document.getElementById('findSpinner').style.display = 'none';
            btn.disabled = false;
            btn.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" style="width:16px;height:16px"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg> Find my account';
            showMainError('Connection error. Please try again.');
        });
    }

    // ── OTP ──────────────────────────────────────────────────────────────────

    function sendOtp() {
        var userId = document.getElementById('hfUserId').value;
        if (!userId) { showModalError('Session lost. Please start over.'); return; }

        var btn = document.getElementById('btnSendOtp');
        btn.disabled = true;
        btn.textContent = 'Sending…';

        PageMethods.SendOtpEmail(parseInt(userId), function (result) {
            if (result === 'OK') {
                btn.textContent = '✓ Sent!';
                showModalSuccess('OTP sent to your registered email. Check your inbox.');
                setTimeout(function () { btn.textContent = 'Resend'; btn.disabled = false; }, 30000);
            } else {
                btn.textContent = 'Send OTP';
                btn.disabled = false;
                showModalError('Failed to send OTP: ' + result);
            }
        }, function (err) {
            btn.textContent = 'Send OTP';
            btn.disabled = false;
            showModalError('Connection error. Please try again.');
        });
    }

    function verifyOtp() {
        var otp = document.getElementById('txtOtp').value.trim();
        var userId = document.getElementById('hfUserId').value;

        if (!otp || otp.length !== 6) { showModalError('Please enter a valid 6-digit OTP.'); return; }
        if (!userId) { showModalError('Session lost. Please start over.'); return; }

        var btn = document.getElementById('btnVerifyOtp');
        btn.disabled = true;
        btn.textContent = 'Verifying…';

        PageMethods.VerifyOtp(parseInt(userId), otp, function (result) {
            btn.disabled = false;
            btn.textContent = 'Verify OTP';

            // Result is a 32-char GUID token on success, or an error message
            if (result && result.length === 32 && !/\s/.test(result) &&
                !result.startsWith('Invalid') && !result.startsWith('Error') && !result.startsWith('error')) {
                setStep(3);
                window.location.href = 'ResetPassword.aspx?token=' + result;
            } else {
                showModalError(result || 'Verification failed. Please try again.');
            }
        }, function (err) {
            btn.disabled = false;
            btn.textContent = 'Verify OTP';
            showModalError('Connection error. Please try again.');
        });
    }

    // ── Personal Info ─────────────────────────────────────────────────────────

    function verifyPersonal() {
        var answer = document.getElementById('txtAnswer').value.trim();
        var userId = document.getElementById('hfUserId').value;

        if (!answer) { showModalError('Please provide your verification answer.'); return; }
        if (!userId) { showModalError('Session lost. Please start over.'); return; }

        var btn = document.getElementById('btnVerifyPersonal');
        btn.disabled = true;
        btn.textContent = 'Verifying…';

        PageMethods.VerifyPersonal(parseInt(userId), answer, function (result) {
            btn.disabled = false;
            btn.textContent = 'Verify & Continue';

            if (result && result.length === 32 && !/\s/.test(result) &&
                !result.startsWith('Personal') && !result.startsWith('Error') && !result.startsWith('error')) {
                setStep(3);
                window.location.href = 'ResetPassword.aspx?token=' + result;
            } else {
                showModalError(result || 'Information does not match our records.');
            }
        }, function (err) {
            btn.disabled = false;
            btn.textContent = 'Verify & Continue';
            showModalError('Connection error. Please try again.');
        });
    }

    // ── Modal ─────────────────────────────────────────────────────────────────

    function openModal() { document.getElementById('verificationModal').classList.add('show'); }

    function closeModal() {
        document.getElementById('verificationModal').classList.remove('show');
        document.getElementById('otpSection').classList.remove('active');
        document.getElementById('personalSection').classList.remove('active');
        document.getElementById('tabOtp').classList.remove('selected');
        document.getElementById('tabPersonal').classList.remove('selected');
        document.getElementById('txtOtp').value = '';
        document.getElementById('txtAnswer').value = '';
        document.getElementById('modalError').style.display = 'none';
        document.getElementById('modalSuccess').style.display = 'none';
    }

    function selectMethod(method) {
        document.getElementById('otpSection').classList.remove('active');
        document.getElementById('personalSection').classList.remove('active');
        document.getElementById('tabOtp').classList.remove('selected');
        document.getElementById('tabPersonal').classList.remove('selected');

        if (method === 'otp') {
            document.getElementById('otpSection').classList.add('active');
            document.getElementById('tabOtp').classList.add('selected');
        } else {
            document.getElementById('personalSection').classList.add('active');
            document.getElementById('tabPersonal').classList.add('selected');
        }
    }

    // Close modal on backdrop click
    document.getElementById('verificationModal').addEventListener('click', function (e) {
        if (e.target === this) closeModal();
    });

    // Enter key on identifier field
    document.getElementById('txtIdentifier').addEventListener('keydown', function (e) {
        if (e.key === 'Enter') findAccount();
    });
</script>
</body>
</html>
