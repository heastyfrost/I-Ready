<%@ Page Title="Student Dashboard" Language="C#" MasterPageFile="~/Student/Master/StudentMaster.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="Iready.Student.Pages.Dashboard" %>

<asp:Content ID="ContentBreadcrumb" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    Dashboard
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        /* Component-Specific Scoped Styles */
        .welcome-section {
            margin-bottom: 2.5rem;
        }

        .welcome-title {
            font-size: 1.8rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
            letter-spacing: -0.5px;
        }

        .welcome-subtitle {
            color: var(--ink70);
            font-size: 1rem;
        }

        .dashboard-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 2rem;
        }

        .calm-card {
            background-color: var(--white);
            border: 1px solid var(--ink12);
            border-radius: 20px;
            padding: 2rem;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.01);
            margin-bottom: 2rem;
        }

        .card-title {
            font-size: 1.2rem;
            font-weight: 600;
            margin-bottom: 1.25rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .status-container {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 1.25rem;
            border-radius: 16px;
            background-color: var(--paper);
            border: 1px solid var(--ink06);
        }

        .status-label {
            font-weight: 500;
            color: var(--ink70);
        }

        .status-badge {
            padding: 0.5rem 1rem;
            border-radius: 50px;
            font-weight: 600;
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: inline-block;
        }

        /* Contextual Status Classes mapped directly from master layout configurations */
        .status-badge.ready {
            background-color: var(--g50);
            color: var(--g700);
            border: 1px solid var(--g100);
        }

        .status-badge.pending {
            background-color: #fffaf0;
            color: #744210;
            border: 1px solid #feebc8;
        }

        .feedback-text {
            line-height: 1.7;
            color: var(--ink);
            font-size: 1rem;
        }

        .btn-submit-request {
            background-color: var(--g400);
            color: white;
            border: none;
            padding: 0.85rem 1.5rem;
            font-weight: 600;
            border-radius: 12px;
            cursor: pointer;
            width: 100%;
            transition: background 0.2s ease, transform 0.1s ease;
            font-size: 0.95rem;
            text-align: center;
        }

        .btn-submit-request:hover {
            background-color: var(--g500);
            transform: translateY(-1px);
        }

        @media (max-width: 992px) {
            .dashboard-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>

    <div class="welcome-section">
        <h1 class="welcome-title">Mabuhay, <asp:Label ID="lblStudentName" runat="server" Text="Student"></asp:Label>!</h1>
        <p class="welcome-subtitle">Track your clearance status and check assessment milestones here.</p>
    </div>

    <div class="dashboard-grid">
        <div class="left-column">
            
            <div class="calm-card">
                <h2 class="card-title">Clearance Status</h2>
                <div class="status-container">
                    <span class="status-label">Evaluation Standing:</span>
                    <asp:Label ID="lblStatusBadge" runat="server" CssClass="status-badge pending" Text="Pending Result"></asp:Label>
                </div>
            </div>

            <div class="calm-card">
                <h2 class="card-title">Personalized Guidance Feedback</h2>
                <div class="feedback-text">
                    <asp:Literal ID="litFeedbackText" runat="server" Text="Your standardized psychological scoring results have not been finalized yet. Once encoded by the Guidance Staff, your helpful narrative feedback will show up right here to aid your self-awareness."></asp:Literal>
                </div>
            </div>

        </div>

        <div class="right-column">
            <div class="calm-card">
                <h2 class="card-title">Schedule Request</h2>
                <p style="color: var(--ink70); font-size: 0.9rem; margin-bottom: 1.5rem; line-height: 1.5;">
                    Need to reserve an examination window? File a slot for your supervised physical answer-sheet session.
                </p>
                <asp:Button ID="btnOpenRequest" runat="server" CssClass="btn-submit-request" Text="File New Request" OnClick="btnOpenRequest_Click" />
            </div>
        </div>
    </div>
</asp:Content>