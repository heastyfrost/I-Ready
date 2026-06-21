<%@ Page Language="C#" AutoEventWireup="true" MasterPageFile="~/Admin/Master/AdminMaster.Master" CodeBehind="UserManagement.aspx.cs" Inherits="Iready.Admin.Pages.UserManagement" %>

<asp:Content ID="Content1" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    Identity Matrix Directory
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        /* ========== IDENTITY MATRIX STYLES ========== */
        .page-header {
            margin-bottom: 28px;
        }
        .page-header h1 {
            font-size: 28px;
            font-weight: 700;
            color: #fff;
            letter-spacing: -0.5px;
        }
        .page-header p {
            color: var(--ink70);
            font-size: 14px;
            margin-top: 4px;
        }

        /* Matrix Mini Status Cards */
        .matrix-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 20px;
            margin-bottom: 32px;
        }
        .stat-node {
            background: rgba(30, 41, 59, 0.45);
            border: 1px solid rgba(255, 255, 255, 0.06);
            border-radius: var(--r-lg);
            padding: 20px;
            display: flex;
            align-items: center;
            gap: 16px;
        }
        .node-icon {
            width: 48px;
            height: 48px;
            border-radius: var(--r-md);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
        }
        .node-icon.blue { background: rgba(99, 102, 241, 0.15); color: #818cf8; border: 1px solid rgba(99, 102, 241, 0.2); }
        .node-icon.green { background: rgba(16, 185, 129, 0.15); color: #34d399; border: 1px solid rgba(16, 185, 129, 0.2); }
        .node-icon.amber { background: rgba(245, 158, 11, 0.15); color: #fbbf24; border: 1px solid rgba(245, 158, 11, 0.2); }

        .node-info span { display: block; font-size: 12px; font-weight: 600; color: var(--ink40); text-transform: uppercase; letter-spacing: 0.5px; }
        .node-info strong { display: block; font-size: 24px; font-weight: 700; color: #fff; margin-top: 2px; }

        /* Control Bar Filters */
        .control-bar {
            background: rgba(15, 23, 42, 0.4);
            border: 1px solid rgba(255, 255, 255, 0.06);
            border-radius: var(--r-xl);
            padding: 20px;
            margin-bottom: 24px;
            display: flex;
            flex-wrap: wrap;
            gap: 16px;
            align-items: center;
            justify-content: space-between;
        }
        .search-box {
            position: relative;
            flex: 1;
            min-width: 280px;
        }
        .search-box i {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--ink40);
        }
        .txt-search {
            width: 100%;
            background: rgba(255, 255, 255, 0.04);
            border: 1px solid rgba(255, 255, 255, 0.08);
            padding: 11px 16px 11px 40px;
            border-radius: var(--r-md);
            color: #fff;
            font-family: inherit;
            font-size: 14px;
            transition: all 0.2s;
        }
        .txt-search:focus {
            outline: none;
            border-color: #6366f1;
            background: rgba(99, 102, 241, 0.05);
            box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.15);
        }
        .filter-group {
            display: flex;
            gap: 12px;
        }
        .ddl-filter {
            background: #1e293b;
            border: 1px solid rgba(255, 255, 255, 0.08);
            padding: 10px 16px;
            border-radius: var(--r-md);
            color: var(--ink);
            font-family: inherit;
            font-size: 14px;
            cursor: pointer;
        }
        .btn-action {
            background: #6366f1;
            color: #fff;
            border: none;
            padding: 11px 20px;
            border-radius: var(--r-md);
            font-weight: 600;
            font-size: 14px;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: background 0.2s;
        }
        .btn-action:hover { background: #4f46e5; }

        /* Data Matrix Table Style Framework */
        .matrix-table-container {
            background: rgba(30, 41, 59, 0.25);
            border: 1px solid rgba(255, 255, 255, 0.06);
            border-radius: var(--r-xl);
            overflow: hidden;
        }
        .matrix-grid {
            width: 100%;
            border-collapse: collapse !important;
            border: none !important;
        }
        .matrix-grid th {
            background: rgba(15, 23, 42, 0.6) !important;
            color: var(--ink70) !important;
            font-weight: 600 !important;
            font-size: 12px !important;
            text-transform: uppercase !important;
            letter-spacing: 0.5px !important;
            padding: 16px 20px !important;
            text-align: left !important;
            border-bottom: 1px solid rgba(255, 255, 255, 0.06) !important;
        }
        .matrix-grid td {
            padding: 16px 20px !important;
            color: var(--ink) !important;
            font-size: 14px !important;
            border-bottom: 1px solid rgba(255, 255, 255, 0.04) !important;
            vertical-align: middle !important;
        }
        .matrix-grid tr:hover td {
            background: rgba(255, 255, 255, 0.02);
        }

        /* Status UI Component Badges */
        .badge {
            display: inline-flex;
            align-items: center;
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
        }
        .badge.active { background: rgba(16, 185, 129, 0.15); color: #34d399; }
        .badge.pending { background: rgba(245, 158, 11, 0.15); color: #fbbf24; }
        .badge.suspended { background: rgba(239, 68, 68, 0.15); color: #f87171; }

        .role-txt {
            font-weight: 500;
            color: #a5b4fc;
        }

        .action-btn-cell {
            display: flex;
            gap: 8px;
        }
        .btn-mini {
            background: rgba(255, 255, 255, 0.04);
            border: 1px solid rgba(255, 255, 255, 0.08);
            color: var(--ink70);
            width: 32px;
            height: 32px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.2s;
        }
        .btn-mini:hover {
            background: rgba(99, 102, 241, 0.15);
            color: #fff;
            border-color: rgba(99, 102, 241, 0.3);
        }
    </style>

    <div class="page-header">
        <h1>Identity Matrix</h1>
        <p>Manage node access controls, clearance ranks, and core profile diagnostics.</p>
    </div>

    <div class="matrix-stats">
        <div class="stat-node">
            <div class="node-icon blue"><i class="fa-solid fa-users"></i></div>
            <div class="node-info">
                <span>Total Registries</span>
                <strong id="lblTotal" runat="server">0</strong>
            </div>
        </div>
        <div class="stat-node">
            <div class="node-icon green"><i class="fa-solid fa-user-check"></i></div>
            <div class="node-info">
                <span>Active Channels</span>
                <strong id="lblActive" runat="server">0</strong>
            </div>
        </div>
        <div class="stat-node">
            <div class="node-icon amber"><i class="fa-solid fa-user-clock"></i></div>
            <div class="node-info">
                <span>Pending Handshakes</span>
                <strong id="lblPending" runat="server">0</strong>
            </div>
        </div>
    </div>

    <div class="control-bar">
        <div class="search-box">
            <i class="fa-solid fa-magnifying-glass"></i>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="txt-search" placeholder="Query Matrix by name or key identifier..." AutoPostBack="true" OnTextChanged="txtSearch_TextChanged" />
        </div>
        <div class="filter-group">
            <asp:DropDownList ID="ddlRole" runat="server" CssClass="ddl-filter" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                <asp:ListItem Text="All Roles" Value="" />
                <asp:ListItem Text="Administrator" Value="Admin" />
                <asp:ListItem Text="Student Vector" Value="Student" />
                <asp:ListItem Text="Personnel Node" Value="Personnel" />
            </asp:DropDownList>
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="ddl-filter" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                <asp:ListItem Text="All Statuses" Value="" />
                <asp:ListItem Text="Active" Value="Active" />
                <asp:ListItem Text="Pending" Value="Pending" />
                <asp:ListItem Text="Suspended" Value="Suspended" />
            </asp:DropDownList>
        </div>
    </div>

    <div class="matrix-table-container">
        <asp:GridView ID="gvIdentityMatrix" runat="server" AutoGenerateColumns="False" DataKeyNames="UserID" CssClass="matrix-grid" GridLines="None" ShowHeaderWhenEmpty="true" OnRowCommand="gvIdentityMatrix_RowCommand">
            <Columns>
                <asp:BoundField DataField="UserID" HeaderText="Node ID" SortExpression="UserID" ItemStyle-Width="90px" />
                <asp:BoundField DataField="FullName" HeaderText="Identity Name" SortExpression="FullName" />
                <asp:BoundField DataField="Email" HeaderText="Data Channel (Email)" SortExpression="Email" />
                
                <asp:TemplateField HeaderText="Clearance Rank">
                    <ItemTemplate>
                        <span class="role-txt"><%# Eval("Role") %></span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Status State">
                    <ItemTemplate>
                        <span class='badge <%# Eval("Status").ToString().ToLower() %>'>
                            <%# Eval("Status") %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Directives">
                    <ItemTemplate>
                        <div class="action-btn-cell">
                            <asp:LinkButton ID="btnToggle" runat="server" CommandName="ToggleState" CommandArgument='<%# Container.DisplayIndex %>' CssClass="btn-mini" ToolTip="Modify Status Channel">
                                <i class="fa-solid fa-shuffle"></i>
                            </asp:LinkButton>
                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="PurgeNode" CommandArgument='<%# Eval("UserID") %>' CssClass="btn-mini" ToolTip="Purge Registration" OnClientClick="return confirm('Purge this record element from the architecture?');">
                                <i class="fa-solid fa-trash-can"></i>
                            </asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <EmptyDataTemplate>
                <div style="padding: 40px; text-align: center; color: var(--ink40); font-size: 14px;">
                    <i class="fa-solid fa-triangle-exclamation" style="font-size: 24px; margin-bottom: 12px; color: #fbbf24; display:block;"></i>
                    No identities match the current query parameters inside the Matrix grid.
                </div>
            </EmptyDataTemplate>
        </asp:GridView>
    </div>
</asp:Content>