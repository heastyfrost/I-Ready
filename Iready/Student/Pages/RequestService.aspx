<%@ Page Title="Counseling" Language="C#" MasterPageFile="~/Student/Master/StudentMaster.Master" AutoEventWireup="true" CodeBehind="RequestService.aspx.cs" Inherits="Iready.Student.Pages.Counseling" %>


<asp:Content ID="ContentBreadcrumb" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    Guidance Services
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        :root {
            --primary-green: #0A4D27;
            --accent-green: #198754;
            --hover-green: #083e1f;
            --light-green: #f4f9f5;
            --border-green: #d1e7dd;
            --dark-slate: #1e293b;
            --text-muted: #64748b;
            --pure-white: #ffffff;
        }

        .unified-container {
            font-family: inherit;
            color: var(--dark-slate);
        }

        .page-header-block {
            margin-bottom: 2rem;
            border-left: 4px solid var(--primary-green);
            padding-left: 1rem;
        }

        .page-title {
            font-size: 1.75rem;
            font-weight: 700;
            color: var(--primary-green);
            margin-bottom: 0.25rem;
        }

        .layout-grid {
            display: grid;
            grid-template-columns: 1.25fr 1fr;
            gap: 2rem;
            align-items: start;
        }

        .form-card {
            background-color: var(--pure-white);
            border: 1px solid #e2e8f0;
            border-top: 4px solid var(--primary-green);
            border-radius: 12px;
            padding: 2rem;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }

        .sidebar-card {
            background-color: var(--pure-white);
            border: 1px solid var(--border-green);
            border-radius: 12px;
            padding: 1.75rem;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02);
            transition: all 0.3s ease;
        }

        .sidebar-card.info-highlight {
            background-color: var(--light-green);
        }

        .card-heading {
            font-size: 1.2rem;
            font-weight: 600;
            margin-bottom: 1.25rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: var(--primary-green);
        }

        .form-group {
            margin-bottom: 1.25rem;
        }

        .form-label {
            font-weight: 600;
            font-size: 0.9rem;
            margin-bottom: 0.4rem;
            display: block;
            color: var(--dark-slate);
        }

        .form-input-element {
            width: 100%;
            padding: 0.75rem 1rem;
            border-radius: 8px;
            border: 1px solid #cbd5e1;
            background: var(--pure-white);
            color: var(--dark-slate);
            font-family: inherit;
            font-size: 0.9rem;
            transition: all 0.15s ease;
        }

        .form-input-element:focus {
            outline: none;
            border-color: var(--accent-green);
            box-shadow: 0 0 0 3px rgba(25, 135, 84, 0.15);
        }

        .info-list {
            margin: 0;
            padding-left: 1.25rem;
            line-height: 1.6;
            color: var(--dark-slate);
            font-size: 0.9rem;
        }

        .info-list li {
            margin-bottom: 0.75rem;
        }

        .tracking-banner {
            display: none;
            background-color: #dcfce7;
            border: 1px solid #bbf7d0;
            color: #166534;
            padding: 1rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
        }

        .tracking-banner a {
            color: var(--primary-green);
            font-weight: 700;
            text-decoration: underline;
        }

        @media (max-width: 960px) {
            .layout-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>

    <div class="container-fluid py-4 unified-container">
        <div id="successTrackingBanner" class="tracking-banner">
            <span><i class="fas fa-check-circle me-2"></i>Your service request has been successfully submitted!</span>
            <a href="<%= ResolveUrl("~/Student/Pages/Dashboard.aspx") %>">Track Status &rarr;</a>
        </div>

        <div class="page-header-block">
            <h2 class="page-title">Guidance Center Services</h2>
            <p class="page-subtitle">Interact, request assessments, or schedule a consultation with the Guidance Office.</p>
        </div>

        <div class="layout-grid">
            
            <div class="form-card">
                <h5 class="card-heading">
                    <i class="fas fa-paper-plane"></i>Application Form
                </h5>

                <div class="form-group">
                    <label class="form-label">Service Type <span class="text-danger">*</span></label>
                    <asp:DropDownList ID="ddlServiceType" runat="server" ClientIDMode="Static" CssClass="form-input-element" onchange="handleServiceTypeChange()">
                        <asp:ListItem Text="-- Select Service --" Value="" />
                        <asp:ListItem Text="Counseling Support" Value="counseling" />
                        <asp:ListItem Text="Psychological Examination" Value="psych_exam" />
                        <asp:ListItem Text="OJT &amp; Internship Placement" Value="internship" />
                    </asp:DropDownList>
                </div>

                <div class="form-group" id="counselingReasonGroup" style="display: none;">
                    <label class="form-label">Reason for Consultation <span class="text-danger">*</span></label>
                    <asp:DropDownList ID="ddlReason" runat="server" ClientIDMode="Static" CssClass="form-input-element">
                        <asp:ListItem Text="-- Select Reason --" Value="" />
                        <asp:ListItem Text="Academic Performance Concerns" Value="Academic" />
                        <asp:ListItem Text="Career Guidance &amp; Planning" Value="Career" />
                        <asp:ListItem Text="Personal or Emotional Support" Value="Personal" />
                    </asp:DropDownList>
                </div>

                <div class="form-group">
                    <label class="form-label">Preferred Target Date <span class="text-muted">(Optional)</span></label>
                    <asp:TextBox ID="txtPreferredDate" runat="server" ClientIDMode="Static" TextMode="Date" CssClass="form-input-element" />
                    <small class="text-muted d-block mt-1" style="font-size: 0.8rem;">
                        <i class="fas fa-info-circle me-1"></i>Note: Only the Guidance Staff are authorized to set the final date and time for your transaction or assessment based on available slots.
                    </small>
                </div>

                <div class="form-group">
                    <label class="form-label">Context Notes &amp; Explanation <span class="text-muted">(Additional Details)</span></label>
                    <asp:TextBox ID="txtNotes" runat="server" ClientIDMode="Static" TextMode="MultiLine" Rows="4" CssClass="form-input-element" placeholder="Provide a brief detail or explanation regarding your request..." MaxLength="4000" />
                    <div id="charCounter" class="text-end text-muted small mt-1" style="font-size: 0.8rem;">0 / 4000 characters</div>
                </div>

                <button type="button" id="btnSubmitRequest" class="btn-submit-action w-100" onclick="executeSubmitPipeline()">
                    <i class="fa-regular fa-paper-plane"></i>Submit Request
                </button>
            </div>

            <div id="contextualSidebarPanel" class="sidebar-card info-highlight">
                <h5 id="sidebarTitle" class="card-heading">
                    <i class="fa-solid fa-circle-info"></i>Office Information
                </h5>
                <div id="sidebarContent">
                    <p style="font-size: 0.9rem; line-height: 1.6;">Please select a service type from the form to view its specific guidelines, instructions, and administrative operational parameters.</p>
                    <hr style="border: 0; border-top: 1px solid var(--border-green); margin: 1rem 0;" />
                    <h4 style="font-size: 0.9rem; font-weight: 700; margin-bottom: 0.5rem; color: var(--primary-green);"><i class="fa-regular fa-clock me-1"></i>Office Hours:</h4>
                    <p style="font-size: 0.85rem; line-height: 1.5; color: var(--dark-slate);">
                        Monday - Friday, 8:00 AM - 5:00 PM<br/>
                        <a href="mailto:guidance@spamast.edu.ph" style="color: var(--primary-green); text-decoration: underline;">guidance@spamast.edu.ph</a>
                    </p>
                </div>
            </div>

        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script>
        $(document).ready(function () {
            // Set configuration bounds for the calendar engine (Min target is always tomorrow)
            const tomorrow = new Date();
            tomorrow.setDate(tomorrow.getDate() + 1);
            const targetFormat = tomorrow.toISOString().split('T')[0];
            $('#txtPreferredDate').attr('min', targetFormat);

            // Counter logging engine framework
            $('#txtNotes').on('input', function () {
                const len = this.value.length;
                $('#charCounter').text(len + ' / 4000 characters');
            });
        });

        // Dynamic Switching Engine framework for UI mapping and contextual layout sidebar elements
        // Translated to neat professional English parameters
        function handleServiceTypeChange() {
            const selectedType = $('#ddlServiceType').val();
            const reasonGroup = $('#counselingReasonGroup');
            const sidebarTitle = $('#sidebarTitle');
            const sidebarContent = $('#sidebarContent');

            reasonGroup.hide();

            if (selectedType === "counseling") {
                reasonGroup.fadeIn(200);
                sidebarTitle.html('<i class="fa-solid fa-handshake-angle me-2"></i>Counseling Support Support');
                sidebarContent.html(`
                    <ul class="info-list">
                        <li><strong>Strictly Confidential:</strong> All information shared within the bounds of counseling sessions is fully protected under professional ethics and institution regulations.</li>
                        <li><strong>Track Selection:</strong> You are free to guide the focus towards Academic, Personal, or Career development tracks.</li>
                        <li>For immediate emergencies or high-stakes emotional crises, please walk straight into our physical campus clinic office immediately.</li>
                    </ul>
                `);
            } else if (selectedType === "psych_exam") {
                sidebarTitle.html('<i class="fa-solid fa-file-signature me-2"></i>Psychological Exam');
                sidebarContent.html(`
                    <ul class="info-list">
                        <li><strong>Finalized Schedule:</strong> Testing processes feature highly restrictive session seat thresholds. The designated Guidance Specialist confirms your definitive schedule slot.</li>
                        <li><strong>Required Materials:</strong> Ensure to bring your validated Student ID, a permanent black ink pen, and pencils upon issuance of your authorized physical testing slip.</li>
                        <li>Test scoring outputs will be issued following evaluations by our resident guidance psychometrician.</li>
                    </ul>
                `);
            } else if (selectedType === "internship") {
                sidebarTitle.html('<i class="fa-solid fa-briefcase me-2"></i>OJT &amp; Internship Placement');
                sidebarContent.html(`
                    <ul class="info-list">
                        <li><strong>Pre-requisite:</strong> Confirm completion of all curriculum structural core units before queueing for system evaluation allocation.</li>
                        <li><strong>Accountability Clearance:</strong> The background verification logic auto-audits pending lab liabilities or balance record blocks.</li>
                        <li>Off-campus deployments strictly mandate direct endorsement signatures signed by your respective academic College Dean.</li>
                    </ul>
                `);
            } else {
                // Default View Content fallback values
                sidebarTitle.html('<i class="fa-solid fa-circle-info me-2"></i>Office Information');
                sidebarContent.html(`
                    <p style="font-size: 0.9rem; line-height: 1.6;">Please select a service type from the form to view its specific guidelines, instructions, and administrative operational parameters.</p>
                    <hr style="border: 0; border-top: 1px solid var(--border-green); margin: 1rem 0;" />
                    <h4 style="font-size: 0.9rem; font-weight: 700; margin-bottom: 0.5rem; color: var(--primary-green);"><i class="fa-regular fa-clock me-1"></i>Office Hours:</h4>
                    <p style="font-size: 0.85rem; line-height: 1.5; color: var(--dark-slate);">Monday - Friday, 8:00 AM - 5:00 PM<br/>guidance@spamast.edu.ph</p>
                `);
            }
        }

        // Operational AJAX execution validation pipeline
        function executeSubmitPipeline() {
            const reqType = $('#ddlServiceType').val();
            const reason = $('#ddlReason').val();
            const targetDate = $('#txtPreferredDate').val();
            const notesValue = $('#txtNotes').val().trim();

            // Client side validation checks
            if (!reqType) {
                alert('Please select a service type.');
                $('#ddlServiceType').focus();
                return;
            }
            if (reqType === "counseling" && !reason) {
                alert('Please select your reason for consultation.');
                $('#ddlReason').focus();
                return;
            }

            const btn = $('#btnSubmitRequest');
            btn.prop('disabled', true).html('<i class="fa-solid fa-spinner fa-spin"></i> Submitting Request...');

            $.ajax({
                type: 'POST',
                url: '<%= ResolveUrl("RequestService.aspx/SubmitServiceRequest") %>',
                data: JSON.stringify({ requestType: reqType, counselingReason: reason, preferredDate: targetDate, notes: notesValue }),
                contentType: 'application/json; charset=utf-8',
                dataType: 'json',
                success: function (response) {
                    if (response.d && response.d.success) {
                        alert('Your request has been successfully recorded in the database.');

                        // Reveal tracking link immediately 
                        $('#successTrackingBanner').css('display', 'flex');

                        // Reset forms fields values securely
                        $('#ddlServiceType').val('');
                        $('#ddlReason').val('');
                        $('#txtPreferredDate').val('');
                        $('#txtNotes').val('');
                        $('#charCounter').text('0 / 4000 characters');
                        handleServiceTypeChange();

                        // Auto scroll to tracking window anchor location cleanly
                        window.scrollTo({ top: 0, behavior: 'smooth' });
                    } else {
                        alert(response.d.error || 'An internal database structural engine runtime exception occurred.');
                    }
                },
                error: function () {
                    alert('Could not reach the server. Please check your network connection.');
                },
                complete: function () {
                    btn.prop('disabled', false).html('<i class="fa-regular fa-paper-plane"></i>Submit Request');
                }
            });
        }
    </script>
</asp:Content>