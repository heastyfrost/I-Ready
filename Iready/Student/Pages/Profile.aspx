<%@ Page Title="Student Profile" Language="C#" MasterPageFile="~/Student/Master/StudentMaster.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="Iready.Student.Pages.Profile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    My Profile
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    
    <style>
        :root {
            --primary-color: #0A4D27; /* SPAMAST Forest Green */
            --primary-hover: #06341A;
            --danger-color: #b91c1c;
            --danger-bg: #fee2e2;
            --success-color: #0f5c3a;
            --success-bg: #e3f7ec;
            --neutral-disabled: #f3f4f6;
            --border-color: #e5e7eb;
            --text-muted: #6b7280;
        }

        .password-toggle {
            position: absolute;
            right: 8px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            cursor: pointer;
            color: var(--text-muted);
            font-size: 14px;
            padding: 4px;
            display: flex;
            align-items: center;
        }
        .password-toggle:hover { color: var(--primary-color); }
        .profile-avatar { box-shadow: 0 4px 12px rgba(10, 77, 39, 0.15); transition: transform 0.2s; }
        .profile-avatar:hover { transform: scale(1.03); }
        .form-card { transition: box-shadow 0.2s; }
        .form-card:hover { box-shadow: 0 4px 20px rgba(0,0,0,0.05); }
        
        .btn-enabled-state { background-color: var(--primary-color) !important; color: white !important; }
        .btn-enabled-state:hover { background-color: var(--primary-hover) !important; }
        .btn-disabled-state { background-color: #e5e7eb !important; color: #9ca3af !important; border: 1px solid #d1d5db !important; cursor: not-allowed !important; }
    </style>

    <div class="pg-hdr">
        <h1>My Profile</h1>
        <p>Manage your personal information, institutional records, and security preferences.</p>
    </div>

    <div class="prof-card" style="max-width: 100%; margin-bottom: 28px; display: flex; align-items: center; gap: 24px; flex-wrap: wrap; justify-content: space-between; border-bottom: 2px solid var(--border-color); padding-bottom: 20px;">
        <div style="display: flex; align-items: center; gap: 20px;">
            <div id="avatarContainer" class="profile-avatar" style="width: 80px; height: 80px; background: linear-gradient(135deg, var(--primary-color), #146938); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white; font-size: 32px; font-weight: 700; text-transform: uppercase;">
                <%: Session["UserInitial"] ?? "ST" %>
            </div>
            <div>
                <h2 style="margin: 0 0 4px 0; font-size: 24px;" id="displayName">Loading...</h2>
                <div style="display: flex; gap: 12px; align-items: center; flex-wrap: wrap;">
                    <span class="badge" id="statusBadge" style="background: var(--success-bg); color: var(--success-color); padding: 4px 10px; border-radius: 12px; font-size: 13px; font-weight: 500;">
                        <i class="fa-solid fa-circle" style="font-size: 8px; vertical-align: middle; margin-right: 2px;"></i> Active
                    </span>
                    <span style="color: var(--text-muted); font-size: 14px;"><i class="fa-regular fa-id-card"></i> <span id="displaySchoolId">—</span></span>
                </div>
            </div>
        </div>
        <div>
            <button type="button" class="btn-outline" onclick="loadProfile();" style="cursor: pointer; padding: 8px 16px; border: 1px solid var(--border-color); background: white; border-radius: 6px;"><i class="fa-solid fa-rotate-right"></i> Refresh</button>
        </div>
    </div>

    <div class="two-columns" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 28px;">
        
        <div class="form-card" style="width: 100%; background: white; border: 1px solid var(--border-color); border-radius: 8px; padding: 24px;">
            <h3 style="margin-top: 0; margin-bottom: 20px; font-size: 18px; display: flex; align-items: center; gap: 8px; color: var(--primary-color);">
                <i class="fa-regular fa-user"></i> Personal Information
            </h3>
            
            <div style="background: #f9fafb; padding: 14px; border-radius: 6px; margin-bottom: 20px; border-left: 4px solid #d1d5db;">
                <span style="font-size: 11px; font-weight: 600; text-transform: uppercase; color: var(--text-muted); display: block; margin-bottom: 10px;">Institutional Records (Read-Only)</span>
                <div class="form-group" style="margin-bottom: 12px;">
                    <label style="font-size: 13px; font-weight: 500; display: block; margin-bottom: 4px;">Official Full Name</label>
                    <input type="text" class="form-control" id="fullName" disabled style="background: var(--neutral-disabled); color: #4b5563; width: 100%; padding: 8px; border: 1px solid var(--border-color); border-radius: 4px;" />
                </div>
                <div class="form-row" style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                    <div class="form-group">
                        <label style="font-size: 13px; font-weight: 500; display: block; margin-bottom: 4px;">School ID</label>
                        <input type="text" class="form-control" id="schoolId" disabled style="background: var(--neutral-disabled); color: #4b5563; width: 100%; padding: 8px; border: 1px solid var(--border-color); border-radius: 4px;" />
                    </div>
                    <div class="form-group">
                        <label style="font-size: 13px; font-weight: 500; display: block; margin-bottom: 4px;">System Status</label>
                        <input type="text" class="form-control" id="accountStatus" disabled style="background: var(--neutral-disabled); color: #4b5563; font-weight: 500; width: 100%; padding: 8px; border: 1px solid var(--border-color); border-radius: 4px;" />
                    </div>
                </div>
            </div>

            <div style="margin-bottom: 16px;">
                <span style="font-size: 11px; font-weight: 600; text-transform: uppercase; color: var(--text-muted); display: block; margin-bottom: 10px;">Editable Contact & Program Info</span>
                <div class="form-group" style="margin-bottom: 12px;">
                    <label style="font-size: 13px; font-weight: 500; display: block; margin-bottom: 4px;">Email Address <span style="color:red;">*</span></label>
                    <input type="email" class="form-control" id="email" style="width: 100%; padding: 8px; border: 1px solid var(--border-color); border-radius: 4px;" />
                </div>
                <div class="form-row" style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                    <div class="form-group">
                        <label style="font-size: 13px; font-weight: 500; display: block; margin-bottom: 4px;">Academic Program</label>
                        <select class="form-control" id="program" style="width: 100%; padding: 8px; border: 1px solid var(--border-color); border-radius: 4px;">
                            <option value="">Select Program</option>
                            <option value="BSIT">BS Information Technology</option>
                            <option value="BSBA">BS Business Administration</option>
                            <option value="BSED">BS Education</option>
                            <option value="BEED">Bachelor of Elementary Education</option>
                            <option value="BSA">BS Accountancy</option>
                            <option value="ACT">ACT (Associate in Computer Technology)</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label style="font-size: 13px; font-weight: 500; display: block; margin-bottom: 4px;">Current Year Level</label>
                        <select class="form-control" id="yearLevel" style="width: 100%; padding: 8px; border: 1px solid var(--border-color); border-radius: 4px;">
                            <option value="">Select Year</option>
                            <option value="1">1st Year</option>
                            <option value="2">2nd Year</option>
                            <option value="3">3rd Year</option>
                            <option value="4">4th Year</option>
                        </select>
                    </div>
                </div>
            </div>

            <div style="margin-top: 24px;">
                <button type="button" class="btn-primary" id="updateProfileBtn" style="width: 100%; justify-content: center; display: flex; align-items: center; gap: 8px; padding: 10px; border: none; border-radius: 6px; font-weight: 500; cursor: pointer; transition: background 0.2s;">
                    <i class="fa-regular fa-floppy-disk"></i> Save Profile Data
                </button>
            </div>
        </div>

        <div class="form-card" style="width: 100%; background: white; border: 1px solid var(--border-color); border-radius: 8px; padding: 24px;">
            <h3 style="margin-top: 0; margin-bottom: 20px; font-size: 18px; display: flex; align-items: center; gap: 8px; color: var(--primary-color);">
                <i class="fa-solid fa-lock"></i> Security Management
            </h3>
            
            <div class="form-group" style="margin-bottom: 16px;">
                <label style="font-size: 13px; font-weight: 500; display: block; margin-bottom: 4px;">Current Password</label>
                <div class="input-wrapper" style="position: relative;">
                    <input type="password" class="form-control" id="currentPassword" placeholder="Confirm your present password" style="width: 100%; padding: 8px 40px 8px 8px; border: 1px solid var(--border-color); border-radius: 4px;" />
                    <button type="button" class="password-toggle" onclick="togglePassword('currentPassword', this)">
                        <i class="fa-regular fa-eye-slash"></i>
                    </button>
                </div>
            </div>
            
            <div class="form-group" style="margin-bottom: 16px;">
                <label style="font-size: 13px; font-weight: 500; display: block; margin-bottom: 4px;">New Target Password</label>
                <div class="input-wrapper" style="position: relative;">
                    <input type="password" class="form-control" id="newPassword" placeholder="Minimum 6 characters structural rule" style="width: 100%; padding: 8px 40px 8px 8px; border: 1px solid var(--border-color); border-radius: 4px;" />
                    <button type="button" class="password-toggle" onclick="togglePassword('newPassword', this)">
                        <i class="fa-regular fa-eye-slash"></i>
                    </button>
                </div>
            </div>
            
            <div class="form-group" style="margin-bottom: 20px;">
                <label style="font-size: 13px; font-weight: 500; display: block; margin-bottom: 4px;">Verify New Password</label>
                <div class="input-wrapper" style="position: relative;">
                    <input type="password" class="form-control" id="confirmPassword" placeholder="Match new target value completely" style="width: 100%; padding: 8px 40px 8px 8px; border: 1px solid var(--border-color); border-radius: 4px;" />
                    <button type="button" class="password-toggle" onclick="togglePassword('confirmPassword', this)">
                        <i class="fa-regular fa-eye-slash"></i>
                    </button>
                </div>
            </div>
            
            <div>
                <button type="button" class="btn-primary" id="changePasswordBtn" style="width: 100%; justify-content: center; display: flex; align-items: center; gap: 8px; padding: 10px; border: none; border-radius: 6px; font-weight: 500; background: #4b5563; color: white; cursor: pointer; transition: background 0.2s;">
                    <i class="fa-solid fa-key"></i> Update System Password
                </button>
            </div>
            
            <div class="footer-note" style="margin-top: 16px; font-size: 12px; text-align: center; color: var(--text-muted);">
                <i class="fa-regular fa-circle-question"></i> System requires alphanumeric validation combinations.
            </div>
        </div>
    </div>

    <script type="text/javascript">
        $(document).ready(function () {
            loadProfile();
            $('#updateProfileBtn').click(updateProfile);
            $('#changePasswordBtn').click(changePassword);
        });

        function validateEmailFormat(email) {
            const regex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
            return regex.test(email);
        }

        function loadProfile() {
            $.ajax({
                type: 'POST',
                url: 'Profile.aspx/GetProfile',
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (r) {
                    if (r.d) {
                        if (r.d.sessionExpired) {
                            window.location.href = '../Login.aspx';
                            return;
                        }

                        $('#fullName').val(r.d.fullName);
                        $('#displayName').text(r.d.fullName.split(' ')[0] || 'Student');
                        $('#email').val(r.d.email);
                        $('#schoolId').val(r.d.schoolId);
                        $('#displaySchoolId').text(r.d.schoolId);
                        $('#program').val(r.d.program);
                        $('#yearLevel').val(r.d.yearLevel);
                        $('#accountStatus').val(r.d.accountStatus ? r.d.accountStatus.toUpperCase() : 'ACTIVE');

                        if (r.d.fullName) {
                            $('#avatarContainer').text(r.d.fullName.trim().charAt(0));
                        }

                        const status = (r.d.accountStatus || 'active').toLowerCase();
                        if (status === 'active') {
                            // FIX: Added icon mapping inside the JS load as well
                            $('#statusBadge').css({ background: 'var(--success-bg)', color: 'var(--success-color)' })
                                .html('<i class="fa-solid fa-circle" style="font-size: 8px; vertical-align: middle; margin-right: 2px;"></i> Active');
                        } else {
                            $('#statusBadge').css({ background: 'var(--danger-bg)', color: 'var(--danger-color)' })
                                .html('<i class="fa-solid fa-circle" style="font-size: 8px; vertical-align: middle; margin-right: 2px;"></i> Inactive');
                        }

                        const currentYear = r.d.yearLevel;
                        const currentProg = r.d.program;
                        const possessesAuthorization = (currentYear === '4') || (currentProg && currentProg.toUpperCase() === 'ACT');

                        if (!possessesAuthorization) {
                            $('#updateProfileBtn')
                                .prop('disabled', true)
                                .removeClass('btn-enabled-state')
                                .addClass('btn-disabled-state')
                                .html('<i class="fa-solid fa-ban"></i> Changes Restricted (4th Year/ACT Access Only)');
                        } else {
                            $('#updateProfileBtn')
                                .prop('disabled', false)
                                .removeClass('btn-disabled-state')
                                .addClass('btn-enabled-state')
                                .html('<i class="fa-regular fa-floppy-disk"></i> Save Profile Data');
                        }
                    }
                },
                error: function () {
                    if (typeof showToast === 'function') showToast('System context connectivity failure.', 'error');
                    else alert('System context connectivity failure.');
                }
            });
        }

        function updateProfile() {
            const emailVal = $('#email').val().trim();
            const programVal = $('#program').val();
            const yearLevelVal = $('#yearLevel').val();

            if (!emailVal || !programVal || !yearLevelVal) {
                if (typeof showToast === 'function') showToast('Please complete all execution parameters.', 'error');
                else alert('Please complete all execution parameters.');
                return;
            }

            if (!validateEmailFormat(emailVal)) {
                if (typeof showToast === 'function') showToast('Invalid email organizational mapping address.', 'error');
                else alert('Invalid email organizational mapping address.');
                return;
            }

            const payload = { email: emailVal, program: programVal, yearLevel: yearLevelVal };
            const btn = $('#updateProfileBtn');
            const nativeContent = btn.html();

            btn.prop('disabled', true).html('<i class="fa-solid fa-spinner fa-spin"></i> Submitting...');

            $.ajax({
                type: 'POST',
                url: 'Profile.aspx/UpdateProfile',
                data: JSON.stringify(payload),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (r) {
                    if (r.d && r.d.success) {
                        if (typeof showToast === 'function') showToast('Operational data committed systematically.', 'success');
                        else alert('Operational data committed systematically.');
                        loadProfile();
                    } else {
                        if (typeof showToast === 'function') showToast(r.d.error || 'Pipeline execution warning.', 'error');
                        else alert(r.d.error || 'Pipeline execution warning.');
                        btn.prop('disabled', false).html(nativeContent);
                    }
                },
                error: function () {
                    if (typeof showToast === 'function') showToast('Critical server handling failure processing update.', 'error');
                    else alert('Critical server handling failure processing update.');
                    btn.prop('disabled', false).html(nativeContent);
                }
            });
        }

        function changePassword() {
            const current = $('#currentPassword').val();
            const newPwd = $('#newPassword').val();
            const confirm = $('#confirmPassword').val();

            if (!current || !newPwd || !confirm) {
                if (typeof showToast === 'function') showToast('All configuration keys are required.', 'error');
                return;
            }
            if (newPwd !== confirm) {
                if (typeof showToast === 'function') showToast('Target authorization structural match failure.', 'error');
                return;
            }
            if (newPwd.length < 6) {
                if (typeof showToast === 'function') showToast('Password structures must equal or exceed 6 characters.', 'error');
                return;
            }

            const btn = $('#changePasswordBtn');
            btn.prop('disabled', true).html('<i class="fa-solid fa-spinner fa-spin"></i> Commit updates...');

            $.ajax({
                type: 'POST',
                url: 'Profile.aspx/ChangePassword',
                data: JSON.stringify({ currentPassword: current, newPassword: newPwd }),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (r) {
                    if (r.d && r.d.success) {
                        if (typeof showToast === 'function') showToast('System security parameters successfully updated.', 'success');
                        $('#currentPassword, #newPassword, #confirmPassword').val('');
                    } else {
                        if (typeof showToast === 'function') showToast(r.d.error || 'Security update rejection.', 'error');
                    }
                    btn.prop('disabled', false).html('<i class="fa-solid fa-key"></i> Update System Password');
                },
                error: function () {
                    if (typeof showToast === 'function') showToast('Internal systemic security pipeline fault.', 'error');
                    btn.prop('disabled', false).html('<i class="fa-solid fa-key"></i> Update System Password');
                }
            });
        }

        function togglePassword(fieldId, btn) {
            const field = $('#' + fieldId);
            const isProtected = field.attr('type') === 'password';
            field.attr('type', isProtected ? 'text' : 'password');
            $(btn).find('i').toggleClass('fa-eye fa-eye-slash');
        }
    </script>
</asp:Content>