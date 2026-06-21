<%@ Page Language="C#" AutoEventWireup="true" MasterPageFile="~/Admin/Master/AdminMaster.Master" CodeBehind="AdminDashboard.aspx.cs" Inherits="Iready.Admin.Pages.AdminDashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700&display=swap" rel="stylesheet">

    <style>
        /* Modern 2026 Dark Tech Theme Bases */
        body, .futuristic-container {
            font-family: 'Plus Jakarta Sans', sans-serif;
            background: radial-gradient(circle at top right, #1a1f3c 0%, #0d0f1d 100%) !important;
            color: #e2e8f0;
            min-vh-100;
        }

        /* Neon Glow & Glassmorphism Card Style */
        .glass-card {
            background: rgba(30, 41, 59, 0.45);
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 16px;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .glass-card:hover {
            transform: translateY(-4px);
            border-color: rgba(99, 102, 241, 0.4);
            box-shadow: 0 12px 20px rgba(0, 0, 0, 0.3), 0 0 15px rgba(99, 102, 241, 0.1);
        }

        /* Futuristic Left Indicator Bars with Gradient Glows */
        .border-glow-primary { border-left: 5px solid #6366f1 !important; }
        .border-glow-warning { border-left: 5px solid #f59e0b !important; }
        .border-glow-info { border-left: 5px solid #06b6d4 !important; }
        .border-glow-success { border-left: 5px solid #10b981 !important; }
        .border-glow-danger { border-left: 5px solid #ef4444 !important; }

        /* Dynamic Data Text Styles */
        .stat-label {
            font-size: 0.75rem;
            letter-spacing: 0.1em;
            color: #94a3b8;
        }
        .stat-value {
            font-size: 2.2rem;
            background: linear-gradient(135deg, #ffffff 0%, #cbd5e1 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        /* Sci-Fi Buttons */
        .btn-cyber {
            background: linear-gradient(135deg, rgba(99, 102, 241, 0.2) 0%, rgba(168, 85, 247, 0.2) 100%);
            border: 1px solid rgba(139, 92, 246, 0.4);
            color: #e2e8f0;
            border-radius: 12px;
            padding: 10px 20px;
            font-weight: 500;
            transition: all 0.2s;
        }
        .btn-cyber:hover {
            background: linear-gradient(135deg, #6366f1 0%, #a855f7 100%);
            color: #ffffff;
            box-shadow: 0 0 15px rgba(99, 102, 241, 0.4);
            border-color: transparent;
        }

        /* Clean System Alerts Panel */
        .cyber-alert {
            background: rgba(16, 185, 129, 0.06);
            border: 1px solid rgba(10, 185, 129, 0.2);
            border-radius: 12px;
            color: #34d399;
        }

        /* Modernized Tabs for GridView */
        .cyber-tabs {
            border-bottom: 1px solid rgba(255, 255, 255, 0.08) !important;
        }
        .cyber-tabs .nav-link {
            background: transparent !important;
            border: none !important;
            color: #94a3b8 !important;
            padding: 12px 24px;
            margin-bottom: -1px;
            transition: all 0.3s;
            position: relative;
        }
        .cyber-tabs .nav-link.active {
            color: #6366f1 !important;
            font-weight: 600;
        }
        .cyber-tabs .nav-link.active::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 20%;
            width: 60%;
            height: 3px;
            background: #6366f1;
            box-shadow: 0 0 8px #6366f1;
            border-radius: 3px;
        }

        /* Futuristic Transparent Table Adjustments */
        .table-cyber {
            color: #cbd5e1 !important;
            background: transparent !important;
        }
        .table-cyber th {
            background: rgba(15, 23, 42, 0.6) !important;
            color: #94a3b8 !important;
            font-weight: 600;
            text-transform: uppercase;
            font-size: 0.75rem;
            letter-spacing: 0.05em;
            border-bottom: 2px solid rgba(255, 255, 255, 0.08) !important;
        }
        .table-cyber td {
            border-bottom: 1px solid rgba(255, 255, 255, 0.04) !important;
            background: transparent !important;
            font-size: 0.9rem;
        }
        .table-cyber tr:hover td {
            background: rgba(255, 255, 255, 0.02) !important;
            color: #ffffff !important;
        }
        
        /* Modern Scrollbar customization */
        .custom-scroll::-webkit-scrollbar { width: 6px; height: 6px; }
        .custom-scroll::-webkit-scrollbar-track { background: rgba(0,0,0,0.1); }
        .custom-scroll::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.15); border-radius: 10px; }
        .custom-scroll::-webkit-scrollbar-thumb:hover { background: rgba(99, 102, 241, 0.4); }
    </style>

    <div class="futuristic-container container-fluid py-4 min-vh-100">
        <div class="row mb-4">
            <div class="col">
                <h2 class="fw-bold m-0 tracking-tight text-white">Admin Core Intelligence</h2>
                <small style="color: #64748b;">Live system telemetry diagnostics and student registry index</small>
            </div>
        </div>

        <div class="row g-3 mb-4">
            <div class="col-12 col-sm-6 col-lg-3">
                <div class="card h-100 glass-card border-glow-primary">
                    <div class="card-body py-3 px-4">
                        <div class="stat-label text-uppercase fw-bold mb-1">Total Registry</div>
                        <h3 class="stat-value fw-bold m-0">
                            <asp:Label ID="lblTotalStudents" runat="server" Text="0"></asp:Label>
                        </h3>
                    </div>
                </div>
            </div>
            
            <div class="col-12 col-sm-6 col-lg-3">
                <div class="card h-100 glass-card border-glow-warning">
                    <div class="card-body py-3 px-4">
                        <div class="stat-label text-uppercase fw-bold mb-1">Queue Requests</div>
                        <h3 class="stat-value fw-bold m-0 text-warning">
                            <asp:Label ID="lblPendingRequests" runat="server" Text="0"></asp:Label>
                        </h3>
                    </div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-lg-3">
                <div class="card h-100 glass-card border-glow-info">
                    <div class="card-body py-3 px-4">
                        <div class="stat-label text-uppercase fw-bold mb-1">Evaluations Run</div>
                        <h3 class="stat-value fw-bold m-0">
                            <asp:Label ID="lblTotalAssessments" runat="server" Text="0"></asp:Label>
                        </h3>
                    </div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-lg-3">
                <div class="card h-100 glass-card border-glow-success">
                    <div class="card-body py-3 px-4">
                        <div class="stat-label text-uppercase fw-bold mb-1">Status: Stable</div>
                        <h3 class="stat-value fw-bold m-0">
                            <asp:Label ID="lblPsychReady" runat="server" Text="0"></asp:Label>
                        </h3>
                    </div>
                </div>
            </div>

            <div class="col-12 col-sm-6 col-lg-3">
                <div class="card h-100 glass-card border-glow-danger">
                    <div class="card-body py-3 px-4">
                        <div class="stat-label text-uppercase fw-bold mb-1">Intervention Triggers</div>
                        <h3 class="stat-value fw-bold m-0">
                            <asp:Label ID="lblNeedsIntervention" runat="server" Text="0"></asp:Label>
                        </h3>
                    </div>
                </div>
            </div>
        </div>

        <div class="row g-4 mb-4">
            <div class="col-12 col-md-7 col-lg-8">
                <div class="card h-100 glass-card">
                    <div class="card-header bg-transparent border-0 pt-4 px-4 pb-1">
                        <h5 class="card-title m-0 fw-semibold text-white">System Operations Console</h5>
                    </div>
                    <div class="card-body d-flex flex-wrap gap-3 align-items-center px-4">
                        <asp:HyperLink ID="lnkUserMgmt" runat="server" NavigateUrl="~/UserManagement.aspx" CssClass="btn btn-cyber d-inline-flex align-items-center">
                            <span class="me-2">🎛️</span> Identity Matrix Directory
                        </asp:HyperLink>
                        <asp:HyperLink ID="lnkRegistrationMgmt" runat="server" NavigateUrl="~/RegistrationRequests.aspx" CssClass="btn btn-cyber d-inline-flex align-items-center">
                            <span class="me-2">⚡</span> Verify Registry Queue
                        </asp:HyperLink>
                    </div>
                </div>
            </div>

            <div class="col-12 col-md-5 col-lg-4">
                <div class="card h-100 glass-card">
                    <div class="card-header bg-transparent border-0 pt-4 px-4 pb-1">
                        <h5 class="card-title m-0 fw-semibold text-white">Active System Directives</h5>
                    </div>
                    <div class="card-body px-4">
                        <div class="cyber-alert p-3 m-0 d-flex align-items-center" role="alert">
                            <span class="me-2">🛡️</span>
                            <asp:Label ID="lblNoAlerts" runat="server" Text="All operational nodes secure. Zero unexpected deviations found." CssClass="small m-0 fw-medium"></asp:Label>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row">
            <div class="col-12">
                <div class="card glass-card">
                    <div class="card-header bg-transparent pt-4 px-4 pb-0 border-0">
                        <h5 class="card-title fw-semibold text-white mb-1">Master Data Stream Audit Logs</h5>
                        <p style="color: #64748b;" class="small mb-4">Real-time log tracing covering interface calls and account actions.</p>
                        
                        <ul class="nav cyber-tabs">
                            <li class="nav-item me-2">
                                <asp:Button ID="btnStudentTab" runat="server" Text="Terminal Data Feed" CssClass="nav-link active" OnClick="btnStudentTab_Click" />
                            </li>
                            <li class="nav-item">
                                <asp:Button ID="btnGuidanceTab" runat="server" Text="Administrative Access Activity" CssClass="nav-link" OnClick="btnGuidanceTab_Click" />
                            </li>
                        </ul>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive custom-scroll" style="max-height: 380px; overflow-y: auto;">
                            <asp:MultiView ID="mvAuditLogs" runat="server" ActiveViewIndex="0">
                                <asp:View ID="vwStudentLogs" runat="server">
                                    <asp:GridView ID="gvStudentLogs" runat="server" AutoGenerateColumns="False" CssClass="table table-cyber align-middle mb-0" GridLines="None" EmptyDataText="Data matrix trace streams currently empty.">
                                        <HeaderStyle CssClass="sticky-top" />
                                        <Columns>
                                            <asp:BoundField DataField="Timestamp" HeaderText="Sequence Stamp" DataFormatString="{0:yyyy.MM.dd // HH:mm:ss}" />
                                            <asp:BoundField DataField="Username" HeaderText="Identity ID" />
                                            <asp:BoundField DataField="Action" HeaderText="Operation Sequence" />
                                            <asp:BoundField DataField="IPAddress" HeaderText="Network Node IP" />
                                        </Columns>
                                    </asp:GridView>
                                </asp:View>

                                <asp:View ID="vwGuidanceLogs" runat="server">
                                    <asp:GridView ID="gvGuidanceLogs" runat="server" AutoGenerateColumns="False" CssClass="table table-cyber align-middle mb-0" GridLines="None" EmptyDataText="Data matrix trace streams currently empty.">
                                        <HeaderStyle CssClass="sticky-top" />
                                        <Columns>
                                            <asp:BoundField DataField="Timestamp" HeaderText="Sequence Stamp" DataFormatString="{0:yyyy.MM.dd // HH:mm:ss}" />
                                            <asp:BoundField DataField="Username" HeaderText="Operator ID" />
                                            <asp:BoundField DataField="Action" HeaderText="Override Execution" />
                                            <asp:BoundField DataField="Details" HeaderText="Target Specifications" />
                                        </Columns>
                                    </asp:GridView>
                                </asp:View>
                            </asp:MultiView>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>