<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="Iready.Register" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>I-Ready — Student Registration</title>
    <link href="https://fonts.googleapis.com/css2?family=Sora:wght@300;400;500;600;700;800&family=DM+Sans:ital,opsz,wght@0,9..40,300;0,9..40,400;0,9..40,500;1,9..40,300&display=swap" rel="stylesheet" />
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
            --ink70: rgba(13,26,19,.7);
            --ink40: rgba(13,26,19,.4);
            --ink12: rgba(13,26,19,.12);
            --ink06: rgba(13,26,19,.06);
            --white: #ffffff;
            --red: #dc2626;
            --red-bg: #fef2f2;
            --amber: #d97706;
            --amber-bg: #fffbeb;
        }

        html { height: 100%; }

        body {
            font-family: 'DM Sans', sans-serif;
            min-height: 100vh;
            background: var(--g800);
            display: flex;
            align-items: flex-start;
            justify-content: center;
            padding: 32px 20px;
            position: relative;
            overflow-x: hidden;
        }

        /* Animated background */
        body::before {
            content: '';
            position: fixed; inset: 0;
            background:
                radial-gradient(ellipse 70% 55% at 15% 110%, rgba(26,170,114,0.22) 0%, transparent 55%),
                radial-gradient(ellipse 55% 45% at 92% -5%,  rgba(53,201,142,0.13) 0%, transparent 50%),
                radial-gradient(ellipse 45% 35% at 75% 85%,  rgba(10,92,56,0.4)   0%, transparent 60%);
            pointer-events: none;
            z-index: 0;
        }

        body::after {
            content: '';
            position: fixed; inset: 0;
            background-image:
                linear-gradient(rgba(26,170,114,0.035) 1px, transparent 1px),
                linear-gradient(90deg, rgba(26,170,114,0.035) 1px, transparent 1px);
            background-size: 44px 44px;
            pointer-events: none;
            z-index: 0;
            animation: gridMove 25s linear infinite;
        }

        @keyframes gridMove {
            0%   { background-position: 0 0; }
            100% { background-position: 44px 44px; }
        }

        /* ── Layout: two-panel on wide screens ── */
        .page-wrap {
            position: relative;
            z-index: 10;
            width: 100%;
            max-width: 960px;
            display: grid;
            grid-template-columns: 300px 1fr;
            gap: 0;
            border-radius: 28px;
            overflow: hidden;
            box-shadow: 0 40px 100px rgba(0,0,0,0.4), 0 0 0 1px rgba(26,170,114,0.15);
            animation: pageIn 0.55s cubic-bezier(0.34,1.20,0.64,1) both;
            min-height: 640px;
        }

        @keyframes pageIn {
            from { opacity: 0; transform: translateY(24px) scale(0.97); }
            to   { opacity: 1; transform: translateY(0) scale(1); }
        }

        /* ── Left panel (decorative) ── */
        .panel-left {
            background: linear-gradient(160deg, var(--g900) 0%, var(--g700) 100%);
            padding: 40px 32px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: relative;
            overflow: hidden;
        }

        .panel-left::before {
            content: '';
            position: absolute;
            right: -60px; top: -60px;
            width: 240px; height: 240px;
            border-radius: 50%;
            background: rgba(26,170,114,0.10);
            pointer-events: none;
        }

        .panel-left::after {
            content: '';
            position: absolute;
            left: -40px; bottom: -40px;
            width: 180px; height: 180px;
            border-radius: 50%;
            background: rgba(53,201,142,0.07);
            pointer-events: none;
        }

        .brand-wrap { position: relative; z-index: 1; }

        .brand-mark {
            width: 48px; height: 48px;
            border-radius: 14px;
            background: rgba(255,255,255,0.10);
            border: 1px solid rgba(255,255,255,0.15);
            display: flex; align-items: center; justify-content: center;
            margin-bottom: 20px;
        }

        .brand-mark svg { width: 24px; height: 24px; color: var(--g300); }

        .brand-wrap h2 {
            font-family: 'Sora', sans-serif;
            font-size: 28px; font-weight: 800;
            color: #fff; letter-spacing: -0.03em;
            line-height: 1.1; margin-bottom: 10px;
        }

        .brand-wrap p {
            font-size: 13px; color: rgba(255,255,255,0.45);
            line-height: 1.6; font-weight: 300;
        }

        .steps-list { position: relative; z-index: 1; margin-top: 32px; }

        .step-item {
            display: flex; align-items: flex-start; gap: 12px;
            margin-bottom: 20px; opacity: 0.5;
            transition: opacity 0.3s;
        }

        .step-item.done  { opacity: 1; }
        .step-item.active { opacity: 1; }

        .step-num {
            width: 26px; height: 26px; border-radius: 50%; flex-shrink: 0;
            background: rgba(255,255,255,0.08); border: 1px solid rgba(255,255,255,0.15);
            display: flex; align-items: center; justify-content: center;
            font-size: 11px; font-weight: 700; color: rgba(255,255,255,0.4);
            font-family: 'Sora', sans-serif;
        }

        .step-item.done  .step-num { background: var(--g400); border-color: var(--g400); color: #fff; }
        .step-item.active .step-num { background: rgba(26,170,114,0.2); border-color: var(--g300); color: var(--g300); }

        .step-txt strong { display: block; font-size: 13px; font-weight: 600; color: rgba(255,255,255,0.8); margin-bottom: 2px; }
        .step-txt span   { font-size: 11px; color: rgba(255,255,255,0.35); }

        .panel-left-foot {
            position: relative; z-index: 1;
            font-size: 12px; color: rgba(255,255,255,0.25);
        }

        /* ── Right panel (form) ── */
        .panel-right {
            background: rgba(255,255,255,0.98);
            padding: 40px 36px;
            overflow-y: auto;
        }

        .form-title {
            font-family: 'Sora', sans-serif;
            font-size: 22px; font-weight: 800;
            color: var(--ink); letter-spacing: -0.02em;
            margin-bottom: 6px;
        }

        .form-sub {
            font-size: 13px; color: var(--ink40);
            margin-bottom: 28px; font-weight: 300;
        }

        /* Error / success banners */
        .banner {
            padding: 12px 16px;
            border-radius: 12px;
            font-size: 13px; font-weight: 500;
            margin-bottom: 20px;
            display: flex; align-items: center; gap: 10px;
            animation: bannerIn 0.2s ease;
            line-height: 1.4;
        }

        @keyframes bannerIn {
            from { opacity: 0; transform: translateY(-6px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        .banner.error   { background: var(--red-bg);   color: var(--red);   border-left: 3px solid var(--red); }
        .banner.success { background: var(--g50);       color: var(--g700);  border-left: 3px solid var(--g400); }
        .banner svg { width: 16px; height: 16px; flex-shrink: 0; }

        /* Section dividers */
        .section-label {
            font-size: 10px; font-weight: 700;
            letter-spacing: 0.1em; text-transform: uppercase;
            color: var(--ink40); margin: 20px 0 14px;
            display: flex; align-items: center; gap: 10px;
        }

        .section-label::after {
            content: ''; flex: 1; height: 1px; background: var(--ink12);
        }

        /* Two-col row */
        .row2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }

        /* Field */
        .field { margin-bottom: 16px; }

        .field label {
            display: block;
            font-size: 11px; font-weight: 700;
            letter-spacing: 0.06em; text-transform: uppercase;
            color: var(--ink70); margin-bottom: 7px;
        }

        .input-wrap { position: relative; }

        .input-wrap .ico {
            position: absolute; left: 13px; top: 50%;
            transform: translateY(-50%);
            color: var(--ink40); pointer-events: none;
            display: flex; align-items: center;
            transition: color 0.2s;
        }

        .input-wrap .ico svg { width: 15px; height: 15px; }

        .input-wrap input,
        .input-wrap select {
            width: 100%;
            padding: 12px 14px 12px 40px;
            border: 1.5px solid var(--ink12);
            border-radius: 12px;
            font-family: 'DM Sans', sans-serif;
            font-size: 14px; color: var(--ink);
            background: #f9fbfa;
            outline: none;
            transition: all 0.2s;
            appearance: none;
        }

        .input-wrap input::placeholder { color: var(--ink40); font-weight: 300; }

        .input-wrap input:focus,
        .input-wrap select:focus {
            border-color: var(--g400);
            background: #fff;
            box-shadow: 0 0 0 4px rgba(26,170,114,0.10);
        }

        .input-wrap:focus-within .ico { color: var(--g400); }

        /* Select arrow */
        .input-wrap.is-select::after {
            content: '';
            position: absolute; right: 13px; top: 50%;
            transform: translateY(-50%);
            width: 0; height: 0;
            border-left: 4px solid transparent;
            border-right: 4px solid transparent;
            border-top: 5px solid var(--ink40);
            pointer-events: none;
        }

        /* Eye toggle */
        .eye-btn {
            position: absolute; right: 12px; top: 50%;
            transform: translateY(-50%);
            background: none; border: none; cursor: pointer;
            color: var(--ink40); display: flex; align-items: center;
            padding: 4px; transition: color 0.2s; border-radius: 6px;
        }

        .eye-btn:hover { color: var(--g400); }
        .eye-btn svg { width: 16px; height: 16px; }

        /* Password with eye needs extra right padding */
        .input-wrap.has-eye input { padding-right: 40px; }

        /* Validation states */
        .input-wrap.is-error input,
        .input-wrap.is-error select { border-color: var(--red); background: var(--red-bg); }

        .input-wrap.is-valid input,
        .input-wrap.is-valid select { border-color: var(--g400); }

        .field-err {
            font-size: 11px; color: var(--red);
            margin-top: 5px; display: none;
            font-weight: 500;
        }

        /* Password strength */
        .strength-track {
            height: 3px; border-radius: 3px;
            background: var(--ink12); margin-top: 8px; overflow: hidden;
        }

        .strength-fill {
            height: 100%; width: 0%;
            border-radius: 3px;
            transition: width 0.3s, background 0.3s;
        }

        .strength-hint { font-size: 11px; color: var(--ink40); margin-top: 4px; }

        /* Submit button */
        .btn-submit {
            width: 100%; padding: 14px 20px;
            background: var(--g400); color: #fff; border: none;
            border-radius: 14px;
            font-family: 'Sora', sans-serif;
            font-size: 15px; font-weight: 700;
            cursor: pointer; margin-top: 8px;
            display: flex; align-items: center; justify-content: center; gap: 8px;
            transition: all 0.22s; letter-spacing: -0.01em;
            position: relative; overflow: hidden;
        }

        .btn-submit::before {
            content: '';
            position: absolute; inset: 0;
            background: linear-gradient(135deg, rgba(255,255,255,0.1) 0%, transparent 60%);
        }

        .btn-submit:hover:not(:disabled) {
            background: var(--g500);
            transform: translateY(-2px);
            box-shadow: 0 10px 28px rgba(26,170,114,0.35);
        }

        .btn-submit:active:not(:disabled) { transform: translateY(0); }
        .btn-submit:disabled { opacity: 0.6; cursor: not-allowed; transform: none; }
        .btn-submit svg { width: 16px; height: 16px; }

        /* Login link */
        .login-cta {
            text-align: center; margin-top: 20px;
            font-size: 13px; color: var(--ink40);
        }

        .login-cta a { color: var(--g500); text-decoration: none; font-weight: 600; }
        .login-cta a:hover { color: var(--g400); }

        /* Responsive */
        @media (max-width: 720px) {
            .page-wrap { grid-template-columns: 1fr; max-width: 480px; }
            .panel-left { display: none; }
            .panel-right { padding: 32px 24px; border-radius: 28px; }
            .row2 { grid-template-columns: 1fr; gap: 0; }
        }
    </style>
</head>
<body>
<form id="form1" runat="server">

    <div class="page-wrap">

        <!-- ── Left decorative panel ── -->
        <div class="panel-left">
            <div class="brand-wrap">
                <div class="brand-mark">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
                        <path d="M12 2L2 7l10 5 10-5-10-5z"/>
                        <path d="M2 17l10 5 10-5"/>
                        <path d="M2 12l10 5 10-5"/>
                    </svg>
                </div>
                <h2>Join<br>I-Ready</h2>
                <p>Create your student account to access the guidance portal and track your academic journey.</p>
            </div>

            <div class="steps-list" id="stepsList">
                <div class="step-item active" id="s1">
                    <div class="step-num">1</div>
                    <div class="step-txt">
                        <strong>Personal Info</strong>
                        <span>Name, email, school ID</span>
                    </div>
                </div>
                <div class="step-item" id="s2">
                    <div class="step-num">2</div>
                    <div class="step-txt">
                        <strong>Academic Details</strong>
                        <span>Program and year level</span>
                    </div>
                </div>
                <div class="step-item" id="s3">
                    <div class="step-num">3</div>
                    <div class="step-txt">
                        <strong>Set Password</strong>
                        <span>Secure your account</span>
                    </div>
                </div>
            </div>

            <div class="panel-left-foot">
                © <%= DateTime.Now.Year %> I-Ready Guidance Portal
            </div>
        </div>

        <!-- ── Right form panel ── -->
        <div class="panel-right">
            <div class="form-title">Create account</div>
            <div class="form-sub">Fill in your details to get started</div>

            <!-- Server-side error banner -->
            <div id="errorPanel" runat="server" visible="false" class="banner error">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/>
                </svg>
                <asp:Literal ID="lblError" runat="server" />
            </div>

            <!-- Client-side error banner -->
            <div id="clientError" class="banner error" style="display:none;">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/>
                </svg>
                <span id="clientErrorText">Please fix the errors before submitting.</span>
            </div>

            <div class="section-label">Personal information</div>

            <!-- Full Name -->
            <div class="field">
                <label>Full Name *</label>
                <div class="input-wrap" id="wrapFullName">
                    <span class="ico">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <circle cx="12" cy="8" r="4"/><path d="M4 20c0-4 3.6-7 8-7s8 3 8 7"/>
                        </svg>
                    </span>
                    <asp:TextBox ID="txtFullName" runat="server" placeholder="Juan Dela Cruz" />
                </div>
                <div class="field-err" id="errFullName">Full name is required</div>
            </div>

            <!-- Email -->
            <div class="field">
                <label>Email Address *</label>
                <div class="input-wrap" id="wrapEmail">
                    <span class="ico">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="2" y="4" width="20" height="16" rx="2"/>
                            <path d="M2 7l10 7 10-7"/>
                        </svg>
                    </span>
                    <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" placeholder="you@spamast.edu.ph" />
                </div>
                <div class="field-err" id="errEmail">Enter a valid email address</div>
            </div>

            <!-- School ID -->
            <div class="field">
                <label>School ID *</label>
                <div class="input-wrap" id="wrapSchoolId">
                    <span class="ico">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="4" width="18" height="16" rx="2"/>
                            <path d="M8 2v4M16 2v4M3 10h18"/>
                            <path d="M8 14h2M14 14h2M8 18h2M14 18h2"/>
                        </svg>
                    </span>
                    <asp:TextBox ID="txtSchoolId" runat="server" placeholder="2021-0001" />
                </div>
                <div class="field-err" id="errSchoolId">School ID is required (e.g. 2021-0001)</div>
            </div>

            <div class="section-label">Academic details</div>

            <div class="row2">
                <!-- Program -->
                <div class="field">
                    <label>Program *</label>
                    <div class="input-wrap is-select" id="wrapProgram">
                        <span class="ico">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M22 10v6M2 10l10-5 10 5-10 5z"/>
                                <path d="M6 12v5c3 3 9 3 12 0v-5"/>
                            </svg>
                        </span>
                        <asp:DropDownList ID="ddlProgram" runat="server">
                            <asp:ListItem Text="Select program" Value="" />
                            <asp:ListItem Text="BSIT" Value="BSIT" />
                            <asp:ListItem Text="BSBA" Value="BSBA" />
                            <asp:ListItem Text="BSED" Value="BSED" />
                            <asp:ListItem Text="BEED" Value="BEED" />
                            <asp:ListItem Text="BSA"  Value="BSA"  />
                            <asp:ListItem Text="ACT"  Value="ACT"  />
                        </asp:DropDownList>
                    </div>
                    <div class="field-err" id="errProgram">Please select a program</div>
                </div>

                <!-- Year Level -->
                <div class="field">
                    <label>Year Level *</label>
                    <div class="input-wrap is-select" id="wrapYear">
                        <span class="ico">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="4" width="18" height="18" rx="2"/>
                                <path d="M16 2v4M8 2v4M3 10h18"/>
                            </svg>
                        </span>
                        <asp:DropDownList ID="ddlYearLevel" runat="server">
                            <asp:ListItem Text="Select year" Value="" />
                            <asp:ListItem Text="1st Year" Value="1" />
                            <asp:ListItem Text="2nd Year" Value="2" />
                            <asp:ListItem Text="3rd Year" Value="3" />
                            <asp:ListItem Text="4th Year" Value="4" />
                        </asp:DropDownList>
                    </div>
                    <div class="field-err" id="errYear">Please select year level</div>
                </div>
            </div>

            <div class="section-label">Security</div>

            <!-- Password -->
            <div class="field">
                <label>Password *</label>
                <div class="input-wrap has-eye" id="wrapPassword">
                    <span class="ico">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="11" width="18" height="11" rx="2"/>
                            <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                        </svg>
                    </span>
                    <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Min. 8 characters" />
                    <button type="button" class="eye-btn" id="togglePwd">
                        <svg id="eyeIconPwd" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                            <circle cx="12" cy="12" r="3"/>
                        </svg>
                    </button>
                </div>
                <div class="strength-track"><div class="strength-fill" id="strengthFill"></div></div>
                <div class="strength-hint" id="strengthHint"></div>
                <div class="field-err" id="errPassword">Password must be at least 8 characters</div>
            </div>

            <!-- Confirm Password -->
            <div class="field">
                <label>Confirm Password *</label>
                <div class="input-wrap has-eye" id="wrapConfirm">
                    <span class="ico">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="11" width="18" height="11" rx="2"/>
                            <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                        </svg>
                    </span>
                    <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" placeholder="Re-enter password" />
                    <button type="button" class="eye-btn" id="toggleConfirm">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                            <circle cx="12" cy="12" r="3"/>
                        </svg>
                    </button>
                </div>
                <div class="field-err" id="errConfirm">Passwords do not match</div>
            </div>

            <asp:Button ID="btnRegister" runat="server"
                Text="Create Account"
                CssClass="btn-submit"
                OnClick="btnRegister_Click"
                OnClientClick="return validateForm();" />

            <div class="login-cta">
                Already have an account? <a href="Login.aspx">Sign in here</a>
            </div>
        </div>
    </div>

</form>

<script>
    // ── Field references ──────────────────────────────────────────────────────
    var flds = {
        fullName: {
            inp: document.getElementById('<%= txtFullName.ClientID %>'),
            wrap: document.getElementById('wrapFullName'),
            err: document.getElementById('errFullName'),
            ok: function (v) { return v.trim().length >= 2; }
        },
        email: {
            inp: document.getElementById('<%= txtEmail.ClientID %>'),
            wrap: document.getElementById('wrapEmail'),
            err: document.getElementById('errEmail'),
            ok: function (v) { return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v); }
        },
        schoolId: {
            inp: document.getElementById('<%= txtSchoolId.ClientID %>'),
            wrap: document.getElementById('wrapSchoolId'),
            err: document.getElementById('errSchoolId'),
            ok: function (v) { return v.trim().length >= 4; }
        },
        program: {
            inp: document.getElementById('<%= ddlProgram.ClientID %>'),
            wrap: document.getElementById('wrapProgram'),
            err: document.getElementById('errProgram'),
            ok: function (v) { return v !== ''; }
        },
        year: {
            inp: document.getElementById('<%= ddlYearLevel.ClientID %>'),
            wrap: document.getElementById('wrapYear'),
            err:  document.getElementById('errYear'),
            ok:   function(v) { return v !== ''; }
        },
        password: {
            inp: document.getElementById('<%= txtPassword.ClientID %>'),
            wrap: document.getElementById('wrapPassword'),
            err:  document.getElementById('errPassword'),
            ok:   function(v) { return v.length >= 8; }
        },
        confirm: {
            inp: document.getElementById('<%= txtConfirmPassword.ClientID %>'),
            wrap: document.getElementById('wrapConfirm'),
            err:  document.getElementById('errConfirm'),
            ok:   function(v) {
                return v === document.getElementById('<%= txtPassword.ClientID %>').value && v.length > 0;
            }
        }
    };

    function setValid(f, valid) {
        f.wrap.classList.toggle('is-error', !valid);
        f.wrap.classList.toggle('is-valid',  valid);
        f.err.style.display = valid ? 'none' : 'block';
    }

    function checkField(f) {
        var v = f.inp.value;
        var valid = f.ok(v);
        setValid(f, valid);
        return valid;
    }

    // Attach blur/input listeners
    Object.keys(flds).forEach(function(k) {
        var f = flds[k];
        f.inp.addEventListener('input',  function() { checkField(f); updateSteps(); });
        f.inp.addEventListener('change', function() { checkField(f); updateSteps(); });
        f.inp.addEventListener('blur',   function() { checkField(f); });
    });

    // Also re-validate confirm when password changes
    flds.password.inp.addEventListener('input', function() {
        if (flds.confirm.inp.value) checkField(flds.confirm);
        updateStrength(this.value);
    });

    // ── Password strength ─────────────────────────────────────────────────────
    var fill = document.getElementById('strengthFill');
    var hint = document.getElementById('strengthHint');

    function updateStrength(v) {
        var score = 0;
        if (v.length >= 8)  score++;
        if (v.length >= 12) score++;
        if (/[A-Z]/.test(v)) score++;
        if (/[0-9]/.test(v)) score++;
        if (/[^A-Za-z0-9]/.test(v)) score++;

        var pct = Math.min(100, (score / 5) * 100);
        fill.style.width = pct + '%';

        if (!v) { fill.style.width = '0'; hint.textContent = ''; return; }
        if (pct < 30) { fill.style.background = '#ef4444'; hint.textContent = 'Weak — add uppercase, numbers or symbols'; hint.style.color = '#ef4444'; }
        else if (pct < 60) { fill.style.background = '#f59e0b'; hint.textContent = 'Fair — could be stronger'; hint.style.color = '#d97706'; }
        else if (pct < 90) { fill.style.background = '#1aaa72'; hint.textContent = 'Good password'; hint.style.color = '#14855a'; }
        else { fill.style.background = '#0a5c38'; hint.textContent = 'Strong password!'; hint.style.color = '#0a5c38'; }
    }

    // ── Step indicator ────────────────────────────────────────────────────────
    function updateSteps() {
        var p1 = flds.fullName.ok(flds.fullName.inp.value) &&
                 flds.email.ok(flds.email.inp.value) &&
                 flds.schoolId.ok(flds.schoolId.inp.value);
        var p2 = flds.program.ok(flds.program.inp.value) &&
                 flds.year.ok(flds.year.inp.value);
        var p3 = flds.password.ok(flds.password.inp.value) &&
                 flds.confirm.ok(flds.confirm.inp.value);

        var s1 = document.getElementById('s1');
        var s2 = document.getElementById('s2');
        var s3 = document.getElementById('s3');

        s1.classList.toggle('done',   p1);
        s1.classList.toggle('active', !p1);
        s2.classList.toggle('done',   p1 && p2);
        s2.classList.toggle('active', p1 && !p2);
        s3.classList.toggle('done',   p1 && p2 && p3);
        s3.classList.toggle('active', p1 && p2 && !p3);

        if (p1) { s1.querySelector('.step-num').textContent = '✓'; }
        else    { s1.querySelector('.step-num').textContent = '1'; }
        if (p1 && p2) { s2.querySelector('.step-num').textContent = '✓'; }
        else          { s2.querySelector('.step-num').textContent = '2'; }
        if (p1 && p2 && p3) { s3.querySelector('.step-num').textContent = '✓'; }
        else                { s3.querySelector('.step-num').textContent = '3'; }
    }

    // ── Eye toggles ───────────────────────────────────────────────────────────
    function setupEye(btnId, inputEl) {
        document.getElementById(btnId).addEventListener('click', function() {
            var type = inputEl.getAttribute('type') === 'password' ? 'text' : 'password';
            inputEl.setAttribute('type', type);
            this.querySelector('svg').innerHTML = type === 'text'
                ? '<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"/><line x1="1" y1="1" x2="23" y2="23"/>'
                : '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>';
        });
    }

    setupEye('togglePwd',     document.getElementById('<%= txtPassword.ClientID %>'));
    setupEye('toggleConfirm', document.getElementById('<%= txtConfirmPassword.ClientID %>'));

    // ── Form validation on submit ─────────────────────────────────────────────
    function validateForm() {
        var allOk = true;
        Object.keys(flds).forEach(function (k) {
            if (!checkField(flds[k])) allOk = false;
        });
        if (!allOk) {
            var ce = document.getElementById('clientError');
            ce.style.display = 'flex';
            setTimeout(function () { ce.style.display = 'none'; }, 4000);
        }
        updateSteps();
        return allOk;
    }
</script>
</body>
</html>
