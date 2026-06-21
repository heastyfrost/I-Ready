<%@ Page Language="C#" AutoEventWireup="true"  MasterPageFile="~/Admin/Master/AdminMaster.Master" CodeBehind="Logs.aspx.cs" Inherits="Iready.Admin.Pages.Logs" %>


<asp:Content ID="Content1" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    Counselor Registry
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .page-header { margin-bottom: 28px; }
        .page-header h1 { font-size: 28px; font-weight: 700; color: #fff; letter-spacing: -0.5px; }
        .page-header p { color: var(--ink70); font-size: 14px; margin-top: 4px; }

        .add-card {
            background: rgba(30, 41, 59, 0.45);
            border: 1px solid rgba(255, 255, 255, 0.06);
            border-radius: var(--r-xl);
            padding: 24px;
            margin-bottom: 32px;
        }
        .add-card h3 { font-size: 18px; font-weight: 700; color: #fff; margin-bottom: 20px; }
        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px; }
        .form-group { display: flex; flex-direction: column; gap: 6px; }
        .form-group label { font-size: 12px; font-weight: 600; color: var(--ink70); text-transform: uppercase; letter-spacing: 0.5px; }
        .form-input {
            background: #1e293b; border: 1px solid rgba(255,255,255,0.08);
            padding: 10px 14px; border-radius: var(--r-md); color: #fff;
            font-family: inherit; font-size: 14px; outline: none;
        }
        .form-input:focus { border-color: #6366f1; box-shadow: 0 0 0 3px rgba(99,102,241,0.15); }
        .btn-save {
            background: #6366f1; color: #fff; border: none;
            padding: 11px 24px; border-radius: var(--r-md); font-weight: 600;
            font-size: 14px; cursor: pointer; display: inline-flex; align-items: center; gap: 8px;
            transition: background 0.2s;
        }
        .btn-save:hover { background: #4f46e5; }

        .matrix-table-container {
            background: rgba(30, 41, 59, 0.25);
            border: 1px solid rgba(255, 255, 255, 0.06);
            border-radius: var(--r-xl); overflow: hidden;
        }
        .matrix-grid { width: 100%; border-collapse: collapse; }
        .matrix-grid th {
            background: rgba(15, 23, 42, 0.6); color: var(--ink70);
            font-weight: 600; font-size: 12px; text-transform: uppercase;
            letter-spacing: 0.5px; padding: 16px 20px; text-align: left;
            border-bottom: 1px solid rgba(255,255,255,0.06);
        }
        .matrix-grid td {
            padding: 14px 20px; color: var(--ink); font-size: 14px;
            border-bottom: 1px solid rgba(255,255,255,0.04); vertical-align: middle;
        }
        .matrix-grid tr:hover td { background: rgba(255,255,255,0.02); }
        .badge-active { background: rgba(16,185,129,0.15); color: #34d399; padding:2px 10px; border-radius:12px; font-size:12px; font-weight:600; }
        .badge-inactive { background: rgba(239,68,68,0.15); color: #f87171; padding:2px 10px; border-radius:12px; font-size:12px; font-weight:600; }
        .btn-mini {
            background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.08);
            color: var(--ink70); padding: 4px 12px; border-radius: 6px; cursor: pointer;
            font-size: 12px; transition: all 0.2s; text-decoration: none;
        }
        .btn-mini:hover { background: rgba(99,102,241,0.15); color: #fff; border-color: rgba(99,102,241,0.3); }
        .alert-msg { padding: 12px 16px; border-radius: var(--r-md); margin-bottom: 20px; font-weight: 500; display: none; }
        .alert-success { background: rgba(16,185,129,0.1); color: #34d399; border-left: 3px solid #10b981; }
        .alert-error { background: rgba(239,68,68,0.1); color: #f87171; border-left: 3px solid #ef4444; }
    </style>

    <div class="page-header">
        <h1>Guidance Counselor Registry</h1>
        <p>Onboard and manage counselling staff accounts.</p>
    </div>

    <div id="alertBox" runat="server" class="alert-msg"></div>

    <div class="add-card">
        <h3>Add New Counselor</h3>
        <div class="form-row">
            <div class="form-group">
                <label>Full Name</label>
                <asp:TextBox ID="txtFullName" runat="server" CssClass="form-input" placeholder="e.g. Juan Dela Cruz" />
            </div>
            <div class="form-group">
                <label>Email Address</label>
                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-input" TextMode="Email" placeholder="counselor@spamast.edu.ph" />
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label>Password</label>
                <asp:TextBox ID="txtPassword" runat="server" CssClass="form-input" TextMode="Password" placeholder="Min. 8 characters" />
            </div>
            <div class="form-group">
                <label>Confirm Password</label>
                <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-input" TextMode="Password" placeholder="Re-enter password" />
            </div>
        </div>
        <asp:Button ID="btnAddCounselor" runat="server" Text="Add Counselor" CssClass="btn-save" OnClick="btnAddCounselor_Click" />
    </div>

    <div class="matrix-table-container">
        <asp:GridView ID="gvCounselors" runat="server" AutoGenerateColumns="False" CssClass="matrix-grid" GridLines="None" 
            DataKeyNames="user_id" OnRowCommand="gvCounselors_RowCommand" ShowHeaderWhenEmpty="true">
            <Columns>
                <asp:BoundField DataField="full_name" HeaderText="Name" />
                <asp:BoundField DataField="email" HeaderText="Email" />
                <asp:TemplateField HeaderText="Status">
                    <ItemTemplate>
                        <span class='<%# Eval("status").ToString() == "active" ? "badge-active" : "badge-inactive" %>'>
                            <%# Eval("status") %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Actions">
                    <ItemTemplate>
                        <asp:LinkButton ID="btnToggle" runat="server" CommandName="ToggleStatus" CommandArgument='<%# Eval("user_id") %>' CssClass="btn-mini">
                            <%# Eval("status").ToString() == "active" ? "Suspend" : "Activate" %>
                        </asp:LinkButton>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <EmptyDataTemplate>
                <div style="padding: 40px; text-align: center; color: var(--ink40);">
                    No guidance counselors registered yet.
                </div>
            </EmptyDataTemplate>
        </asp:GridView>
    </div>
</asp:Content>