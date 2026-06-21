<%@ Page Language="C#" MasterPageFile="~/Guidance/Master/GuidanceMaster.Master" AutoEventWireup="true" CodeBehind="Students.aspx.cs" Inherits="Iready.Guidance.Pages.Students" %>

<asp:Content ID="Content2" ContentPlaceHolderID="BreadcrumbTitle" runat="server">Manage Students</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="MainContent" runat="server">
<style>
    /* ── Page‑specific theme variables (do NOT override master) ── */
    :root {
        --st-ink:       #1e293b;
        --st-ink70:     #475569;
        --st-ink40:     #64748b;
        --st-surface:   rgba(248,250,252,0.6);
        --st-card-bg:   #ffffff;
        --st-border:    rgba(0,0,0,0.08);
        --st-green:     #10b981;
        --st-green-d:   rgba(16,185,129,0.1);
        --st-blue:      #3b82f6;
        --st-blue-d:    rgba(59,130,246,0.1);
        --st-amber:     #f59e0b;
        --st-amber-d:   rgba(245,158,11,0.1);
        --st-red:       #ef4444;
        --st-red-d:     rgba(239,68,68,0.1);
        --st-purple:    #8b5cf6;
        --st-purple-d:  rgba(139,92,246,0.1);
        --st-r:         14px;
        --st-rs:        8px;
    }

    /* Dark theme overrides */
    [data-theme="dark"] {
        --st-ink:       #e2e8f0;
        --st-ink70:     #94a3b8;
        --st-ink40:     #64748b;
        --st-surface:   rgba(15,23,42,0.6);
        --st-card-bg:   rgba(30,41,59,0.55);
        --st-border:    rgba(255,255,255,0.07);
        --st-green-d:   rgba(16,185,129,0.12);
        --st-blue-d:    rgba(59,130,246,0.12);
        --st-amber-d:   rgba(245,158,11,0.12);
        --st-red-d:     rgba(239,68,68,0.12);
        --st-purple-d:  rgba(167,139,250,0.12);
    }

    /* ── Page wrapper ── */
    .st-wrap { display:flex; flex-direction:column; gap:20px; padding:4px 0 36px; }

    /* ── Stat row ── */
    .st-stats { display:grid; grid-template-columns:repeat(4,1fr); gap:14px; }
    .st-stat {
        background:var(--st-card-bg); border:1px solid var(--st-border);
        border-radius:var(--st-r); padding:16px 18px;
        display:flex; align-items:center; gap:12px;
    }
    .st-stat-icon {
        width:40px; height:40px; border-radius:10px; flex-shrink:0;
        display:flex; align-items:center; justify-content:center;
        background:var(--ic-bg);
    }
    .st-stat-icon svg { width:19px; height:19px; stroke:var(--ic-color); stroke-width:2; fill:none; }
    .st-stat-lbl { font-size:11px; color:var(--st-ink40); text-transform:uppercase; letter-spacing:.06em; font-weight:600; }
    .st-stat-val { font-size:24px; font-weight:700; color:var(--ic-color); line-height:1.1; }
    .ic-total  { --ic-color:var(--st-ink);   --ic-bg:rgba(128,128,128,0.08); }
    .ic-active { --ic-color:var(--st-green); --ic-bg:var(--st-green-d); }
    .ic-pend   { --ic-color:var(--st-amber); --ic-bg:var(--st-amber-d); }
    .ic-couns  { --ic-color:var(--st-purple);--ic-bg:var(--st-purple-d); }

    /* ── Toolbar ── */
    .st-toolbar {
        background:var(--st-card-bg); border:1px solid var(--st-border);
        border-radius:var(--st-r); padding:16px 18px;
        display:flex; flex-wrap:wrap; gap:10px; align-items:center;
    }
    .search-wrap { position:relative; flex:1; min-width:200px; }
    .search-wrap svg { position:absolute; left:11px; top:50%; transform:translateY(-50%); width:15px; height:15px; stroke:var(--st-ink40); stroke-width:2; fill:none; pointer-events:none; }
    #searchInput {
        width:100%; background:rgba(128,128,128,0.08); border:1px solid var(--st-border);
        color:var(--st-ink); padding:9px 12px 9px 34px; border-radius:var(--st-rs);
        font-size:13px; outline:none; transition:border-color .2s; box-sizing:border-box;
    }
    #searchInput:focus { border-color:var(--st-green); }
    #searchInput::placeholder { color:var(--st-ink40); }

    .st-select {
        background:rgba(128,128,128,0.08); border:1px solid var(--st-border);
        color:var(--st-ink70); padding:9px 12px; border-radius:var(--st-rs);
        font-size:13px; outline:none; cursor:pointer; transition:border-color .2s;
        appearance:none; -webkit-appearance:none;
        background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 24 24' fill='none' stroke='%2364748b' stroke-width='2'%3E%3Cpolyline points='6 9 12 15 18 9'/%3E%3C/svg%3E");
        background-repeat:no-repeat; background-position:right 10px center;
        padding-right:28px;
    }
    .st-select:focus { border-color:var(--st-green); color:var(--st-ink); }
    .st-select option { background:var(--st-card-bg); color:var(--st-ink); }

    .btn-toolbar {
        background:rgba(128,128,128,0.04); border:1px solid var(--st-border);
        color:var(--st-ink70); padding:9px 14px; border-radius:var(--st-rs);
        cursor:pointer; font-size:13px; font-weight:600;
        display:flex; align-items:center; gap:7px; transition:all .2s; white-space:nowrap;
    }
    .btn-toolbar svg { width:15px; height:15px; stroke:currentColor; stroke-width:2; fill:none; }
    .btn-toolbar:hover { background:rgba(128,128,128,0.1); color:var(--st-ink); }
    .btn-toolbar.green { color:var(--st-green); border-color:rgba(16,185,129,0.3); background:var(--st-green-d); }
    .btn-toolbar.green:hover { background:var(--st-green); color:#fff; }

    /* ── Export dropdown ── */
    .export-wrap { position:relative; }
    .export-wrap .exp-menu {
        display:none; position:absolute; top:calc(100% + 6px); right:0;
        background:var(--st-card-bg); border:1px solid var(--st-border);
        border-radius:10px; min-width:180px; z-index:500;
        box-shadow:0 12px 32px rgba(0,0,0,0.1); overflow:hidden;
        animation:expIn .15s ease;
    }
    @keyframes expIn { from{opacity:0;transform:translateY(-6px)} to{opacity:1;transform:none} }
    .export-wrap.open .exp-menu { display:block; }
    .exp-header { padding:8px 14px 6px; font-size:10px; color:var(--st-ink40); text-transform:uppercase; letter-spacing:.08em; font-weight:700; border-bottom:1px solid var(--st-border); }
    .exp-item {
        display:flex; align-items:center; gap:10px;
        padding:10px 14px; cursor:pointer; transition:background .15s;
        color:var(--st-ink70); font-size:13px; font-weight:500;
        border-bottom:1px solid var(--st-border);
    }
    .exp-item:last-child { border-bottom:none; }
    .exp-item:hover { background:rgba(128,128,128,0.08); color:var(--st-ink); }
    .exp-item:hover .exp-icon { opacity:1; }
    .exp-icon {
        width:28px; height:28px; border-radius:6px; flex-shrink:0;
        display:flex; align-items:center; justify-content:center;
        opacity:.7; transition:opacity .15s;
    }
    .exp-icon svg { width:15px; height:15px; stroke-width:2; fill:none; stroke:currentColor; }
    .exp-icon.ic-csv    { background:var(--st-green-d);  color:var(--st-green); }
    .exp-icon.ic-excel  { background:var(--st-blue-d);   color:var(--st-blue); }
    .exp-icon.ic-pdf    { background:var(--st-red-d);    color:var(--st-red); }
    .exp-icon.ic-docx   { background:var(--st-purple-d); color:var(--st-purple); }
    .exp-desc { font-size:11px; color:var(--st-ink40); margin-top:1px; }

    .filter-pill {
        display:inline-flex; align-items:center; gap:6px;
        background:rgba(128,128,128,0.05); border:1px solid var(--st-border);
        color:var(--st-ink70); padding:5px 12px; border-radius:20px; font-size:12px;
        cursor:pointer; transition:all .2s; white-space:nowrap;
    }
    .filter-pill.active { background:var(--st-green-d); color:var(--st-green); border-color:rgba(16,185,129,0.35); }
    .filter-pill:hover:not(.active) { background:rgba(128,128,128,0.1); color:var(--st-ink); }

    /* ── Active filter chips ── */
    .filter-chips { display:flex; flex-wrap:wrap; gap:8px; align-items:center; }
    .chip {
        display:inline-flex; align-items:center; gap:6px;
        background:var(--st-blue-d); color:var(--st-blue); border:1px solid rgba(59,130,246,0.3);
        padding:4px 10px; border-radius:20px; font-size:12px; font-weight:600;
    }
    .chip-x { cursor:pointer; opacity:.7; font-size:14px; line-height:1; }
    .chip-x:hover { opacity:1; }
    .chips-clear { font-size:12px; color:var(--st-ink40); cursor:pointer; transition:color .2s; }
    .chips-clear:hover { color:var(--st-red); }

    /* ── Main card ── */
    .st-card {
        background:var(--st-card-bg); border:1px solid var(--st-border);
        border-radius:var(--st-r); padding:20px 22px;
    }
    .st-card-hdr { display:flex; align-items:center; justify-content:space-between; margin-bottom:16px; flex-wrap:wrap; gap:10px; }
    .st-card-title { font-size:15px; font-weight:700; color:var(--st-ink); }
    .result-count { font-size:12px; color:var(--st-ink40); }

    /* ── Table ── */
    .tbl-wrap { overflow-x:auto; }
    .st-tbl { width:100%; border-collapse:collapse; min-width:680px; }
    .st-tbl th {
        color:var(--st-ink40); font-size:11px; text-transform:uppercase; letter-spacing:.06em;
        padding:10px 14px; text-align:left; border-bottom:1px solid var(--st-border);
        white-space:nowrap; user-select:none;
    }
    .st-tbl th.sortable { cursor:pointer; }
    .st-tbl th.sortable:hover { color:var(--st-ink); }
    .st-tbl th .si { margin-left:4px; font-size:9px; opacity:.3; }
    .st-tbl th.sa .si::after { content:'▲'; opacity:1; }
    .st-tbl th.sd .si::after { content:'▼'; opacity:1; }
    .st-tbl tbody tr { cursor:pointer; transition:background .15s; }
    .st-tbl tbody tr:hover { background:rgba(128,128,128,0.06); }
    .st-tbl tbody tr:hover .row-hint { opacity:1; }
    .st-tbl td { padding:13px 14px; border-bottom:1px solid var(--st-border); color:var(--st-ink); font-size:13.5px; vertical-align:middle; }
    .st-tbl tbody tr:last-child td { border-bottom:none; }
    .row-hint { opacity:0; font-size:11px; color:var(--st-green); transition:opacity .2s; }

    /* student cell */
    .stu-cell { display:flex; align-items:center; gap:10px; }
    .stu-av {
        width:34px; height:34px; border-radius:50%; flex-shrink:0;
        display:flex; align-items:center; justify-content:center;
        font-size:12px; font-weight:700; color:var(--st-green);
        background:var(--st-green-d); border:1px solid rgba(16,185,129,0.2);
    }
    .stu-name { font-weight:600; color:var(--st-ink); font-size:13.5px; }
    .stu-id   { font-size:11px; color:var(--st-ink40); margin-top:1px; }

    /* badges */
    .badge { padding:4px 10px; border-radius:20px; font-size:11px; font-weight:700; display:inline-flex; align-items:center; gap:5px; letter-spacing:.03em; }
    .badge::before { content:''; width:5px; height:5px; border-radius:50%; background:currentColor; flex-shrink:0; }
    .b-ready     { background:var(--st-green-d);  color:var(--st-green);  border:1px solid rgba(16,185,129,0.25); }
    .b-pending   { background:var(--st-amber-d);  color:var(--st-amber);  border:1px solid rgba(245,158,11,0.25); }
    .b-counseling{ background:var(--st-purple-d); color:var(--st-purple); border:1px solid rgba(167,139,250,0.25); }
    .b-active    { background:var(--st-green-d);  color:var(--st-green);  border:1px solid rgba(16,185,129,0.25); }
    .b-inactive  { background:var(--st-red-d);    color:var(--st-red);    border:1px solid rgba(239,68,68,0.25); }

    /* ── Skeleton ── */
    .sk { height:13px; border-radius:6px; background:rgba(128,128,128,0.1); animation:skpulse 1.4s ease-in-out infinite; }
    .sk.w50{width:50%} .sk.w70{width:70%} .sk.w35{width:35%} .sk.pill{height:20px;width:70px;border-radius:20px;}
    @keyframes skpulse{0%,100%{opacity:1}50%{opacity:.35}}

    /* ── State box ── */
    .state-box { text-align:center; padding:52px 20px; color:var(--st-ink40); }
    .state-box svg { width:42px; height:42px; stroke:var(--st-ink40); stroke-width:1.5; fill:none; margin:0 auto 12px; display:block; opacity:.4; }
    .state-box p { font-size:14px; }

    /* ── Pagination ── */
    .pag-bar { display:flex; align-items:center; justify-content:space-between; margin-top:16px; flex-wrap:wrap; gap:10px; }
    .pag-info { font-size:12px; color:var(--st-ink40); }
    .pag-btns { display:flex; gap:5px; }
    .pag-btn { background:rgba(128,128,128,0.06); border:1px solid var(--st-border); color:var(--st-ink70); width:30px; height:30px; border-radius:7px; cursor:pointer; font-size:12px; display:flex; align-items:center; justify-content:center; transition:all .2s; }
    .pag-btn:hover:not(:disabled) { background:rgba(128,128,128,0.12); color:var(--st-ink); }
    .pag-btn.active { background:var(--st-green); color:#fff; border-color:var(--st-green); }
    .pag-btn:disabled { opacity:.3; cursor:not-allowed; }

    /* ── Modal ── */
    .mo { display:none; position:fixed; inset:0; background:rgba(5,7,16,0.78); backdrop-filter:blur(6px); z-index:1000; align-items:center; justify-content:center; padding:16px; }
    .mo.show { display:flex; }
    .mo-box {
        background:var(--st-card-bg); border:1px solid var(--st-border);
        width:100%; max-width:680px; border-radius:18px;
        box-shadow:0 24px 60px rgba(0,0,0,0.1);
        animation:moin .24s ease; max-height:92vh; display:flex; flex-direction:column;
    }
    @keyframes moin{from{opacity:0;transform:translateY(16px) scale(.98)}to{opacity:1;transform:none}}
    .mo-hdr {
        padding:18px 22px 16px; border-bottom:1px solid var(--st-border);
        display:flex; align-items:center; gap:14px;
        background:var(--st-card-bg); border-radius:18px 18px 0 0; flex-shrink:0;
    }
    .mo-av {
        width:48px; height:48px; border-radius:50%; flex-shrink:0;
        background:var(--st-green-d); color:var(--st-green); border:2px solid rgba(16,185,129,0.3);
        display:flex; align-items:center; justify-content:center; font-size:15px; font-weight:700;
    }
    .mo-hdr-info { flex:1; min-width:0; }
    .mo-hdr-info h3 { color:var(--st-ink); margin:0; font-size:17px; font-weight:700; }
    .mo-hdr-info p  { color:var(--st-ink40); font-size:12px; margin:3px 0 0; }
    .mo-close { background:rgba(128,128,128,0.06); border:1px solid var(--st-border); color:var(--st-ink70); width:32px; height:32px; border-radius:50%; cursor:pointer; font-size:18px; display:flex; align-items:center; justify-content:center; transition:all .2s; flex-shrink:0; }
    .mo-close:hover { background:var(--st-red-d); color:var(--st-red); }

    .mo-tabs { display:flex; gap:0; border-bottom:1px solid var(--st-border); padding:0 22px; flex-shrink:0; }
    .mo-tab { padding:12px 18px; font-size:13px; font-weight:600; color:var(--st-ink40); cursor:pointer; border-bottom:2px solid transparent; margin-bottom:-1px; transition:all .2s; white-space:nowrap; }
    .mo-tab:hover { color:var(--st-ink); }
    .mo-tab.active { color:var(--st-green); border-bottom-color:var(--st-green); }

    .mo-body { padding:22px; overflow-y:auto; flex:1; }
    .mo-panel { display:none; }
    .mo-panel.active { display:block; }

    /* info grid */
    .info-grid { display:grid; grid-template-columns:1fr 1fr; gap:10px; }
    .info-item { background:rgba(128,128,128,0.04); border:1px solid var(--st-border); border-radius:10px; padding:12px 14px; }
    .info-lbl  { font-size:11px; color:var(--st-ink40); margin-bottom:4px; }
    .info-val  { font-size:13.5px; color:var(--st-ink); font-weight:500; }
    .info-val.hl { color:var(--st-green); }
    .info-val.em { color:var(--st-blue); }

    /* status editor */
    .status-ed { background:rgba(128,128,128,0.04); border:1px solid var(--st-border); border-radius:12px; padding:16px 18px; margin-bottom:14px; }
    .status-ed-lbl { font-size:12px; color:var(--st-ink40); margin-bottom:10px; font-weight:600; text-transform:uppercase; letter-spacing:.05em; }
    .status-btns { display:flex; flex-wrap:wrap; gap:8px; }
    .status-opt { padding:7px 16px; border-radius:8px; font-size:13px; font-weight:600; cursor:pointer; border:1px solid var(--st-border); background:rgba(128,128,128,0.04); color:var(--st-ink70); transition:all .2s; }
    .status-opt:hover { background:rgba(128,128,128,0.1); color:var(--st-ink); }
    .status-opt.sel-ready     { background:var(--st-green-d);  color:var(--st-green);  border-color:rgba(16,185,129,0.35); }
    .status-opt.sel-pending   { background:var(--st-amber-d);  color:var(--st-amber);  border-color:rgba(245,158,11,0.35); }
    .status-opt.sel-counseling{ background:var(--st-purple-d); color:var(--st-purple); border-color:rgba(167,139,250,0.35); }
    .status-opt.sel-active    { background:var(--st-green-d);  color:var(--st-green);  border-color:rgba(16,185,129,0.35); }
    .status-opt.sel-inactive  { background:var(--st-red-d);    color:var(--st-red);    border-color:rgba(239,68,68,0.35); }

    .btn-save { background:var(--st-green-d); color:var(--st-green); border:1px solid rgba(16,185,129,0.3); padding:9px 22px; border-radius:9px; cursor:pointer; font-size:13px; font-weight:700; transition:all .2s; }
    .btn-save:hover { background:var(--st-green); color:#fff; }
    .btn-save:disabled { opacity:.4; cursor:not-allowed; }

    /* section label */
    .sec-lbl { font-size:11px; color:var(--st-ink40); text-transform:uppercase; letter-spacing:.07em; font-weight:700; margin:0 0 12px; }

    /* concerns list */
    .concern-item { background:rgba(128,128,128,0.04); border:1px solid var(--st-border); border-radius:10px; padding:13px 15px; margin-bottom:9px; }
    .concern-meta { display:flex; justify-content:space-between; align-items:center; margin-bottom:6px; }
    .concern-type { font-size:12px; color:var(--st-purple); font-weight:600; }
    .concern-date { font-size:11px; color:var(--st-ink40); }
    .concern-note { font-size:13px; color:var(--st-ink); line-height:1.55; }

    /* ── Toast ── */
    #st-toast { position:fixed; bottom:24px; right:24px; z-index:9999; background:var(--st-card-bg); border:1px solid var(--st-border); color:var(--st-ink); padding:11px 16px; border-radius:10px; font-size:13px; font-weight:500; display:flex; align-items:center; gap:9px; box-shadow:0 8px 24px rgba(0,0,0,0.1); opacity:0; transform:translateY(8px); transition:all .22s; pointer-events:none; }
    #st-toast.show { opacity:1; transform:none; }
    .t-dot { width:7px; height:7px; border-radius:50%; background:var(--st-green); flex-shrink:0; }
    #st-toast.t-err .t-dot { background:var(--st-red); }

    @media(max-width:680px){
        .st-stats { grid-template-columns:1fr 1fr; }
        .info-grid { grid-template-columns:1fr; }
        .mo-tabs { overflow-x:auto; }
    }
</style>

<div class="st-wrap">

    <%-- ── Stats ── --%>
    <div class="st-stats">
        <div class="st-stat ic-total">
            <div class="st-stat-icon"><svg viewBox="0 0 24 24"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg></div>
            <div><div class="st-stat-lbl">Total Students</div><div class="st-stat-val" id="s-total">—</div></div>
        </div>
        <div class="st-stat ic-active">
            <div class="st-stat-icon"><svg viewBox="0 0 24 24"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg></div>
            <div><div class="st-stat-lbl">Active</div><div class="st-stat-val" id="s-active">—</div></div>
        </div>
        <div class="st-stat ic-pend">
            <div class="st-stat-icon"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></div>
            <div><div class="st-stat-lbl">Pending Assessment</div><div class="st-stat-val" id="s-pending">—</div></div>
        </div>
        <div class="st-stat ic-couns">
            <div class="st-stat-icon"><svg viewBox="0 0 24 24"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg></div>
            <div><div class="st-stat-lbl">In Counseling</div><div class="st-stat-val" id="s-counseling">—</div></div>
        </div>
    </div>

    <%-- ── Toolbar ── --%>
    <div class="st-toolbar">
        <div class="search-wrap">
            <svg viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
            <input type="text" id="searchInput" placeholder="Search by name, ID, email…" oninput="onSearch(this.value)" autocomplete="off">
        </div>

        <select class="st-select" id="programFilter" onchange="applyFilters()" title="Filter by program">
            <option value="">All Programs</option>
            <option value="BSIT">BSIT</option>
            <option value="BSBA">BSBA</option>
            <option value="BSED">BSED</option>
            <option value="BEED">BEED</option>
            <option value="BSA">BSA</option>
            <option value="ACT">ACT</option>
        </select>

        <select class="st-select" id="yearFilter" onchange="applyFilters()" title="Filter by year level">
            <option value="">All Years</option>
            <option value="1st">1st Year</option>
            <option value="2nd">2nd Year</option>
            <option value="3rd">3rd Year</option>
            <option value="4th">4th Year</option>
        </select>

        <select class="st-select" id="assessFilter" onchange="applyFilters()" title="Filter by assessment">
            <option value="">All Assessments</option>
            <option value="pending">Pending</option>
            <option value="ready">Ready</option>
            <option value="counseling">Counseling</option>
        </select>

        <select class="st-select" id="accountFilter" onchange="applyFilters()" title="Filter by account status">
            <option value="">All Accounts</option>
            <option value="active">Active</option>
            <option value="inactive">Inactive</option>
        </select>

        <button class="btn-toolbar" onclick="refreshData()" title="Refresh list">
            <svg viewBox="0 0 24 24"><polyline points="23 4 23 10 17 10"/><path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"/></svg>
            Refresh
        </button>

      
          

        <button class="btn-toolbar" onclick="clearAllFilters()" id="clearBtn" style="display:none; color:var(--red);" title="Clear all filters">
            <svg viewBox="0 0 24 24"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
            Clear Filters
        </button>
    </div>

    <%-- ── Active filter chips ── --%>
    <div class="filter-chips" id="filterChips" style="display:none;"></div>

    <%-- ── Main table card ── --%>
    <div class="st-card">
        <div class="st-card-hdr">
            <span class="st-card-title" id="tblTitle">All Students</span>
            <span class="result-count" id="resultCount"></span>
        </div>

        <div class="tbl-wrap">
            <table class="st-tbl">
                <thead>
                    <tr>
                        <th style="width:42px">#</th>
                        <th class="sortable" onclick="sortBy('full_name')" data-col="full_name">Name <span class="si"></span></th>
                        <th class="sortable" onclick="sortBy('school_id')" data-col="school_id">School ID <span class="si"></span></th>
                        <th class="sortable" onclick="sortBy('program')" data-col="program">Program <span class="si"></span></th>
                        <th class="sortable" onclick="sortBy('year_level')" data-col="year_level">Year <span class="si"></span></th>
                        <th>Assessment</th>
                        <th>Account</th>
                        <th style="width:60px"></th>
                    </tr>
                </thead>
                <tbody id="studentsBody"></tbody>
            </table>
        </div>

        <div class="pag-bar" id="pagBar" style="display:none;">
            <span class="pag-info" id="pagInfo"></span>
            <div class="pag-btns" id="pagBtns"></div>
        </div>
    </div>
</div>

<%-- ── Student Modal ── --%>
<div class="mo" id="stuModal" onclick="onMoOverlay(event)">
    <div class="mo-box" role="dialog" aria-modal="true" aria-labelledby="moName">
        <div class="mo-hdr">
            <div class="mo-av" id="moAv">??</div>
            <div class="mo-hdr-info">
                <h3 id="moName">Loading…</h3>
                <p id="moSub"></p>
            </div>
            <button class="mo-close" onclick="closeMo()" aria-label="Close">&times;</button>
        </div>

        <div class="mo-tabs">
            <div class="mo-tab active" onclick="switchTab('profile', this)">Profile</div>
            <div class="mo-tab" onclick="switchTab('status', this)">Update Status</div>
            <div class="mo-tab" onclick="switchTab('concerns', this)">Concerns</div>
        </div>

        <div class="mo-body">
            <%-- Profile Tab --%>
            <div class="mo-panel active" id="tab-profile">
                <div class="info-grid" id="moInfoGrid">
                    <div class="info-item"><div class="info-lbl">Loading</div><div class="info-val">—</div></div>
                </div>
            </div>

            <%-- Status Tab --%>
            <div class="mo-panel" id="tab-status">
                <div class="status-ed">
                    <div class="status-ed-lbl">Assessment Status</div>
                    <div class="status-btns" id="assessBtns">
                        <button class="status-opt" onclick="selectStatus('assessment','pending',this)">Pending</button>
                        <button class="status-opt" onclick="selectStatus('assessment','ready',this)">Ready</button>
                        <button class="status-opt" onclick="selectStatus('assessment','counseling',this)">Counseling</button>
                    </div>
                </div>
                <div class="status-ed">
                    <div class="status-ed-lbl">Account Status</div>
                    <div class="status-btns" id="acctBtns">
                        <button class="status-opt" onclick="selectStatus('account','active',this)">Active</button>
                        <button class="status-opt" onclick="selectStatus('account','inactive',this)">Inactive</button>
                    </div>
                </div>
                <button class="btn-save" id="saveStatusBtn" onclick="saveStatus()">Save Changes</button>
            </div>

            <%-- Concerns Tab --%>
            <div class="mo-panel" id="tab-concerns">
                <p class="sec-lbl">Counseling Concerns</p>
                <div id="moConcerns">
                    <div class="state-box" style="padding:30px 0;">
                        <svg viewBox="0 0 24 24"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>
                        <p>No concerns recorded.</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<%-- ── Toast ── --%>
<div id="st-toast"><span class="t-dot"></span><span id="st-toastMsg"></span></div>

<script>
    // ─────────────────────────────────────────────────────────────
    // STATE
    // ─────────────────────────────────────────────────────────────
    var allStudents = [];
    var filtered = [];
    var sort = { col: 'full_name', dir: 'asc' };
    var page = 1;
    var pageSize = 12;
    var searchTimer = null;
    var activeSchoolId = null;
    var pendingAssess = null;
    var pendingAcct = null;

    // ─────────────────────────────────────────────────────────────
    // INIT
    // ─────────────────────────────────────────────────────────────
    document.addEventListener('DOMContentLoaded', function () {
        loadAll();
    });

    // ─────────────────────────────────────────────────────────────
    // LOAD
    // ─────────────────────────────────────────────────────────────
    function loadAll() {
        showSkeletons();
        xhr('GetAllStudents', {}, function (data) {
            allStudents = data || [];
            computeStats();
            applyFilters();
        }, function () {
            showErr('Failed to load students. Please refresh.');
        });
    }

    function refreshData() {
        loadAll();
        showToast('Data refreshed');
    }

    // ─────────────────────────────────────────────────────────────
    // STATS
    // ─────────────────────────────────────────────────────────────
    function computeStats() {
        var total = allStudents.length;
        var active = allStudents.filter(function (s) { return s.account_status === 'active'; }).length;
        var pend = allStudents.filter(function (s) { return s.assessment_status === 'pending'; }).length;
        var couns = allStudents.filter(function (s) { return s.assessment_status === 'counseling'; }).length;
        setText('s-total', total);
        setText('s-active', active);
        setText('s-pending', pend);
        setText('s-counseling', couns);
    }

    // ─────────────────────────────────────────────────────────────
    // SEARCH (debounced)
    // ─────────────────────────────────────────────────────────────
    function onSearch(val) {
        clearTimeout(searchTimer);
        searchTimer = setTimeout(function () { applyFilters(); }, 280);
    }

    // ─────────────────────────────────────────────────────────────
    // FILTERS
    // ─────────────────────────────────────────────────────────────
    function applyFilters() {
        var q = (document.getElementById('searchInput').value || '').toLowerCase().trim();
        var prog = document.getElementById('programFilter').value;
        var yr = document.getElementById('yearFilter').value;
        var assess = document.getElementById('assessFilter').value;
        var acct = document.getElementById('accountFilter').value;

        filtered = allStudents.filter(function (s) {
            var matchQ = !q || s.full_name.toLowerCase().includes(q)
                || s.school_id.toLowerCase().includes(q)
                || (s.email || '').toLowerCase().includes(q);
            var matchP = !prog || s.program === prog;
            var matchY = !yr || s.year_level === yr;
            var matchA = !assess || s.assessment_status === assess;
            var matchAc = !acct || s.account_status === acct;
            return matchQ && matchP && matchY && matchA && matchAc;
        });

        page = 1;
        sortData();
        renderChips(q, prog, yr, assess, acct);
        renderTable();
    }

    function clearAllFilters() {
        document.getElementById('searchInput').value = '';
        document.getElementById('programFilter').value = '';
        document.getElementById('yearFilter').value = '';
        document.getElementById('assessFilter').value = '';
        document.getElementById('accountFilter').value = '';
        applyFilters();
    }

    // ─────────────────────────────────────────────────────────────
    // FILTER CHIPS
    // ─────────────────────────────────────────────────────────────
    function renderChips(q, prog, yr, assess, acct) {
        var chips = [];
        if (q) chips.push({ label: 'Search: "' + q + '"', clear: function () { document.getElementById('searchInput').value = ''; applyFilters(); } });
        if (prog) chips.push({ label: 'Program: ' + prog, clear: function () { document.getElementById('programFilter').value = ''; applyFilters(); } });
        if (yr) chips.push({ label: 'Year: ' + yr, clear: function () { document.getElementById('yearFilter').value = ''; applyFilters(); } });
        if (assess) chips.push({ label: 'Assessment: ' + cap(assess), clear: function () { document.getElementById('assessFilter').value = ''; applyFilters(); } });
        if (acct) chips.push({ label: 'Account: ' + cap(acct), clear: function () { document.getElementById('accountFilter').value = ''; applyFilters(); } });

        var bar = document.getElementById('filterChips');
        var clearBtn = document.getElementById('clearBtn');

        if (chips.length === 0) {
            bar.style.display = 'none';
            clearBtn.style.display = 'none';
            return;
        }
        clearBtn.style.display = 'flex';
        bar.style.display = 'flex';

        var html = '';
        chips.forEach(function (c, i) {
            html += '<span class="chip" data-chip="' + i + '">' + esc(c.label) + ' <span class="chip-x" onclick="chipClear(' + i + ')">×</span></span>';
        });
        bar.innerHTML = html;
        bar._chips = chips;

        setText('tblTitle', chips.length > 0 ? 'Filtered Students' : 'All Students');
    }

    function chipClear(i) {
        var bar = document.getElementById('filterChips');
        if (bar._chips && bar._chips[i]) bar._chips[i].clear();
    }

    // ─────────────────────────────────────────────────────────────
    // SORT
    // ─────────────────────────────────────────────────────────────
    function sortBy(col) {
        if (sort.col === col) sort.dir = sort.dir === 'asc' ? 'desc' : 'asc';
        else { sort.col = col; sort.dir = 'asc'; }
        document.querySelectorAll('.st-tbl th').forEach(function (th) { th.classList.remove('sa', 'sd'); });
        var th = document.querySelector('[data-col="' + col + '"]');
        if (th) th.classList.add(sort.dir === 'asc' ? 'sa' : 'sd');
        sortData();
        renderTable();
    }

    function sortData() {
        var col = sort.col, dir = sort.dir;
        filtered.sort(function (a, b) {
            var va = (a[col] || '').toString().toLowerCase();
            var vb = (b[col] || '').toString().toLowerCase();
            return va < vb ? (dir === 'asc' ? -1 : 1) : va > vb ? (dir === 'asc' ? 1 : -1) : 0;
        });
    }

    // ─────────────────────────────────────────────────────────────
    // RENDER TABLE
    // ─────────────────────────────────────────────────────────────
    function renderTable() {
        var tbody = document.getElementById('studentsBody');
        var total = filtered.length;
        document.getElementById('resultCount').textContent = total + ' student' + (total !== 1 ? 's' : '');

        if (total === 0) {
            tbody.innerHTML = '<tr><td colspan="8"><div class="state-box">'
                + '<svg viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>'
                + '<p>No students match your filters.</p></div></td></tr>';
            document.getElementById('pagBar').style.display = 'none';
            return;
        }

        var s = (page - 1) * pageSize;
        var e = Math.min(s + pageSize, total);
        var html = '';

        for (var i = s; i < e; i++) {
            var st = filtered[i];
            var init = getInit(st.full_name);
            var aBadge = 'b-' + (st.assessment_status || 'pending');
            var acBadge = st.account_status === 'active' ? 'b-active' : 'b-inactive';
            html += '<tr onclick="openModal(\'' + esc(st.school_id) + '\')" title="View ' + esc(st.full_name) + '\'s profile">'
                + '<td style="color:var(--st-ink40);font-size:12px;">' + (i + 1) + '</td>'
                + '<td><div class="stu-cell"><div class="stu-av">' + init + '</div>'
                + '<div><div class="stu-name">' + esc(st.full_name) + '</div>'
                + '<div class="stu-id">' + esc(st.email || '') + '</div></div></div></td>'
                + '<td style="font-family:monospace;font-size:13px;color:var(--st-ink70);">' + esc(st.school_id) + '</td>'
                + '<td>' + esc(st.program || '—') + '</td>'
                + '<td style="color:var(--st-ink70);">' + esc(st.year_level || '—') + '</td>'
                + '<td><span class="badge ' + aBadge + '">' + cap(st.assessment_status || 'pending') + '</span></td>'
                + '<td><span class="badge ' + acBadge + '">' + cap(st.account_status || 'active') + '</span></td>'
                + '<td><span class="row-hint">View →</span></td>'
                + '</tr>';
        }

        tbody.innerHTML = html;
        renderPagination(total, s, e);
    }

    // ─────────────────────────────────────────────────────────────
    // PAGINATION
    // ─────────────────────────────────────────────────────────────
    function renderPagination(total, s, e) {
        var bar = document.getElementById('pagBar');
        var pages = Math.ceil(total / pageSize);
        if (pages <= 1) { bar.style.display = 'none'; return; }
        bar.style.display = 'flex';
        document.getElementById('pagInfo').textContent = 'Showing ' + (s + 1) + '–' + e + ' of ' + total;

        var html = '<button class="pag-btn" onclick="goPage(' + (page - 1) + ')"' + (page === 1 ? ' disabled' : '') + '>&#8249;</button>';
        for (var p = 1; p <= pages; p++) {
            if (pages > 7 && p > 2 && p < pages - 1 && Math.abs(p - page) > 1) {
                if (p === 3 || p === pages - 2) html += '<button class="pag-btn" disabled style="pointer-events:none">…</button>';
                continue;
            }
            html += '<button class="pag-btn' + (p === page ? ' active' : '') + '" onclick="goPage(' + p + ')">' + p + '</button>';
        }
        html += '<button class="pag-btn" onclick="goPage(' + (page + 1) + ')"' + (page === pages ? ' disabled' : '') + '>&#8250;</button>';
        document.getElementById('pagBtns').innerHTML = html;
    }

    function goPage(p) {
        var pages = Math.ceil(filtered.length / pageSize);
        if (p < 1 || p > pages) return;
        page = p;
        renderTable();
        document.querySelector('.st-card').scrollIntoView({ behavior: 'smooth', block: 'start' });
    }

    // ─────────────────────────────────────────────────────────────
    // MODAL — OPEN
    // ─────────────────────────────────────────────────────────────
    function openModal(schoolId) {
        activeSchoolId = schoolId;
        pendingAssess = null;
        pendingAcct = null;

        var st = allStudents.find(function (s) { return s.school_id === schoolId; });
        if (!st) return;

        document.getElementById('moAv').textContent = getInit(st.full_name);
        document.getElementById('moName').textContent = st.full_name;
        document.getElementById('moSub').textContent = st.school_id + ' · ' + (st.program || '') + ' · ' + (st.year_level || '');

        // Profile tab
        document.getElementById('moInfoGrid').innerHTML =
            infoItem('School ID', st.school_id, false)
            + infoItem('Program', st.program || '—', false)
            + infoItem('Year Level', st.year_level || '—', false)
            + infoItem('Email', st.email || '—', 'em')
            + infoItem('Assessment', cap(st.assessment_status || 'pending'), 'hl')
            + infoItem('Account Status', cap(st.account_status || 'active'), false);

        // Status tab — highlight current
        setActiveBtns('assessBtns', 'assessment', st.assessment_status || 'pending');
        setActiveBtns('acctBtns', 'account', st.account_status || 'active');
        document.getElementById('saveStatusBtn').disabled = false;

        // Reset to profile tab
        switchTab('profile', document.querySelector('.mo-tab'));

        // Load concerns
        loadConcerns(schoolId);

        document.getElementById('stuModal').classList.add('show');
        document.body.style.overflow = 'hidden';
    }

    function infoItem(lbl, val, cls) {
        return '<div class="info-item"><div class="info-lbl">' + esc(lbl) + '</div><div class="info-val' + (cls ? ' ' + cls : '') + '">' + esc(val) + '</div></div>';
    }

    function setActiveBtns(containerId, type, currentVal) {
        var btns = document.getElementById(containerId).querySelectorAll('.status-opt');
        btns.forEach(function (b) {
            var v = b.textContent.trim().toLowerCase();
            b.className = 'status-opt' + (v === currentVal.toLowerCase() ? ' sel-' + v : '');
        });
    }

    // ─────────────────────────────────────────────────────────────
    // TAB SWITCHING
    // ─────────────────────────────────────────────────────────────
    function switchTab(name, el) {
        document.querySelectorAll('.mo-tab').forEach(function (t) { t.classList.remove('active'); });
        document.querySelectorAll('.mo-panel').forEach(function (p) { p.classList.remove('active'); });
        var tabEl = el || document.querySelector('.mo-tab');
        tabEl.classList.add('active');
        document.getElementById('tab-' + name).classList.add('active');
    }

    // ─────────────────────────────────────────────────────────────
    // CONCERNS
    // ─────────────────────────────────────────────────────────────
    function loadConcerns(schoolId) {
        document.getElementById('moConcerns').innerHTML =
            '<div class="state-box" style="padding:28px 0;"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg><p>Loading…</p></div>';

        xhr('GetStudentConcerns', { schoolId: schoolId }, function (data) {
            if (!data || data.length === 0) {
                document.getElementById('moConcerns').innerHTML =
                    '<div class="state-box" style="padding:28px 0;"><svg viewBox="0 0 24 24"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg><p>No concerns recorded yet.</p></div>';
                return;
            }
            var html = '';
            data.forEach(function (c) {
                html += '<div class="concern-item">'
                    + '<div class="concern-meta"><span class="concern-type">' + esc(c.Type || 'General') + '</span><span class="concern-date">' + esc(c.Date) + '</span></div>'
                    + '<div class="concern-note">' + esc(c.Note || '—') + '</div>'
                    + '</div>';
            });
            document.getElementById('moConcerns').innerHTML = html;
        });
    }

    // ─────────────────────────────────────────────────────────────
    // STATUS SELECTION
    // ─────────────────────────────────────────────────────────────
    function selectStatus(type, val, btn) {
        var containerId = type === 'assessment' ? 'assessBtns' : 'acctBtns';
        var btns = document.getElementById(containerId).querySelectorAll('.status-opt');
        btns.forEach(function (b) { b.className = 'status-opt'; });
        btn.className = 'status-opt sel-' + val;
        if (type === 'assessment') pendingAssess = val;
        else pendingAcct = val;
    }

    // ─────────────────────────────────────────────────────────────
    // SAVE STATUS
    // ─────────────────────────────────────────────────────────────
    function saveStatus() {
        if (!pendingAssess && !pendingAcct) {
            showToast('No changes to save.', true);
            return;
        }
        var btn = document.getElementById('saveStatusBtn');
        btn.disabled = true;
        btn.textContent = 'Saving…';

        xhr('UpdateStudentStatus', {
            schoolId: activeSchoolId,
            assessmentStatus: pendingAssess,
            accountStatus: pendingAcct
        }, function (res) {
            btn.disabled = false;
            btn.textContent = 'Save Changes';
            if (res && res.Success) {
                // Update local cache
                var st = allStudents.find(function (s) { return s.school_id === activeSchoolId; });
                if (st) {
                    if (pendingAssess) st.assessment_status = pendingAssess;
                    if (pendingAcct) st.account_status = pendingAcct;
                }
                pendingAssess = null;
                pendingAcct = null;
                computeStats();
                renderTable();
                showToast('Status updated successfully');
            } else {
                showToast((res && res.Message) || 'Update failed. Try again.', true);
            }
        }, function () {
            btn.disabled = false;
            btn.textContent = 'Save Changes';
            showToast('Network error. Please retry.', true);
        });
    }

    // ─────────────────────────────────────────────────────────────
    // CLOSE MODAL
    // ─────────────────────────────────────────────────────────────
    function closeMo() {
        activeSchoolId = null;
        document.getElementById('stuModal').classList.remove('show');
        document.body.style.overflow = '';
    }
    function onMoOverlay(e) {
        if (e.target === document.getElementById('stuModal')) closeMo();
    }

    // ─────────────────────────────────────────────────────────────
    // EXPORT — dropdown toggle
    // ─────────────────────────────────────────────────────────────
   

    // ─────────────────────────────────────────────────────────────
    // EXPORT — shared data helpers
    // ─────────────────────────────────────────────────────────────
 
    // ─────────────────────────────────────────────────────────────
    // EXPORT — CSV
    // ─────────────────────────────────────────────────────────────
    function exportCSV() {
        var rows = filtered.map(function (s) {
            return getRow(s).map(function (c) { return '"' + c.replace(/"/g, '""') + '"'; }).join(',');
        });
        var csv = "\uFEFF" + EXP_HEADERS.join(',') + '\n' + rows.join('\n');
        triggerDownload(new Blob([csv], { type: 'text/csv;charset=utf-8;' }), 'students_' + dateTag() + '.csv');
        showToast('CSV exported — ' + filtered.length + ' students');
    }

    // ─────────────────────────────────────────────────────────────
    // EXPORT — Excel (.xlsx) via SheetJS
    // ─────────────────────────────────────────────────────────────
    function exportExcel() {
        loadScript('https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js', function () {
            var wsData = [EXP_HEADERS].concat(filtered.map(getRow));
            var wb = XLSX.utils.book_new();
            var ws = XLSX.utils.aoa_to_sheet(wsData);

            // Column widths
            ws['!cols'] = [10, 26, 10, 10, 30, 18, 14].map(function (w) { return { wch: w }; });

            // Header row style
            EXP_HEADERS.forEach(function (_, ci) {
                var cell = ws[XLSX.utils.encode_cell({ r: 0, c: ci })];
                if (cell) {
                    cell.s = {
                        font: { bold: true, color: { rgb: 'FFFFFF' } },
                        fill: { fgColor: { rgb: '0F4C2A' } },
                        alignment: { horizontal: 'center' }
                    };
                }
            });

            XLSX.utils.book_append_sheet(wb, ws, 'Students');
            XLSX.writeFile(wb, 'students_' + dateTag() + '.xlsx');
            showToast('Excel exported — ' + filtered.length + ' students');
        });
    }

    // ─────────────────────────────────────────────────────────────
    // EXPORT — PDF table via jsPDF + autoTable
    // ─────────────────────────────────────────────────────────────
    function exportPDF() {
        loadScript('https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js', function () {
            loadScript('https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.8.2/jspdf.plugin.autotable.min.js', function () {
                var doc = new window.jspdf.jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4' });
                var today = new Date().toLocaleDateString('en-PH', { year: 'numeric', month: 'long', day: 'numeric' });

                // Header block
                doc.setFillColor(15, 23, 42);
                doc.rect(0, 0, 297, 22, 'F');
                doc.setTextColor(255, 255, 255);
                doc.setFontSize(13); doc.setFont(undefined, 'bold');
                doc.text('SPAMAST Guidance — Student List', 14, 10);
                doc.setFontSize(8); doc.setFont(undefined, 'normal');
                doc.text('Generated: ' + today + '  |  Total: ' + filtered.length + ' students', 14, 17);

                doc.autoTable({
                    startY: 26,
                    head: [EXP_HEADERS],
                    body: filtered.map(getRow),
                    styles: { fontSize: 8, cellPadding: 3, textColor: [226, 232, 240] },
                    headStyles: {
                        fillColor: [16, 185, 129], textColor: [255, 255, 255],
                        fontStyle: 'bold', halign: 'left'
                    },
                    alternateRowStyles: { fillColor: [20, 30, 48] },
                    bodyStyles: { fillColor: [15, 23, 42] },
                    columnStyles: { 0: { cellWidth: 22 }, 1: { cellWidth: 44 }, 2: { cellWidth: 16 }, 3: { cellWidth: 16 }, 4: { cellWidth: 52 }, 5: { cellWidth: 28 }, 6: { cellWidth: 24 } },
                    didDrawPage: function (d) {
                        // Footer
                        var pg = doc.getNumberOfPages();
                        doc.setFontSize(7); doc.setTextColor(100, 116, 139);
                        doc.text('Page ' + d.pageNumber + ' of ' + pg, 283, 205, { align: 'right' });
                        doc.text('SPAMAST Guidance Office', 14, 205);
                    }
                });

                doc.save('students_' + dateTag() + '.pdf');
                showToast('PDF exported — ' + filtered.length + ' students');
            });
        });
    }

    // ─────────────────────────────────────────────────────────────
    // EXPORT — DOCX via docx.js
    // ─────────────────────────────────────────────────────────────
    function exportDOCX() {
        loadScript('https://unpkg.com/docx@8.5.0/build/index.js', function () {
            var D = window.docx;
            var today = new Date().toLocaleDateString('en-PH', { year: 'numeric', month: 'long', day: 'numeric' });
            var GREEN = '10B981';
            var DARK = '0F172A';
            var HEADER = '1E293B';

            // Header row cells
            var headerCells = EXP_HEADERS.map(function (h) {
                return new D.TableCell({
                    children: [new D.Paragraph({
                        children: [new D.TextRun({ text: h, bold: true, color: 'FFFFFF', size: 18 })],
                        alignment: D.AlignmentType.CENTER
                    })],
                    shading: { fill: GREEN, type: D.ShadingType.SOLID },
                    margins: { top: 60, bottom: 60, left: 80, right: 80 }
                });
            });

            // Data rows
            var dataRows = filtered.map(function (s, idx) {
                return new D.TableRow({
                    children: getRow(s).map(function (cell) {
                        return new D.TableCell({
                            children: [new D.Paragraph({
                                children: [new D.TextRun({ text: cell, size: 17, color: 'C8D6E5' })]
                            })],
                            shading: { fill: idx % 2 === 0 ? '1E293B' : '172035', type: D.ShadingType.SOLID },
                            margins: { top: 50, bottom: 50, left: 80, right: 80 }
                        });
                    })
                });
            });

            var doc = new D.Document({
                sections: [{
                    properties: { page: { size: { orientation: D.PageOrientation.LANDSCAPE } } },
                    children: [
                        // Title
                        new D.Paragraph({
                            children: [new D.TextRun({ text: 'SPAMAST Guidance Office', bold: true, size: 28, color: GREEN })],
                            spacing: { after: 80 }
                        }),
                        new D.Paragraph({
                            children: [new D.TextRun({ text: 'Student List Report', bold: true, size: 24, color: 'E2E8F0' })],
                            spacing: { after: 60 }
                        }),
                        new D.Paragraph({
                            children: [new D.TextRun({ text: 'Generated: ' + today + '   |   Total Students: ' + filtered.length, size: 18, color: '64748B' })],
                            spacing: { after: 300 }
                        }),
                        // Table
                        new D.Table({
                            width: { size: 100, type: D.WidthType.PERCENTAGE },
                            rows: [
                                new D.TableRow({ children: headerCells, tableHeader: true })
                            ].concat(dataRows)
                        }),
                        // Footer note
                        new D.Paragraph({
                            children: [new D.TextRun({ text: 'This document is generated by the iReady Guidance System.', size: 16, color: '475569', italics: true })],
                            spacing: { before: 400 }
                        })
                    ]
                }]
            });

            D.Packer.toBlob(doc).then(function (blob) {
                triggerDownload(blob, 'students_' + dateTag() + '.docx');
                showToast('Word document exported — ' + filtered.length + ' students');
            });
        });
    }

    // ─────────────────────────────────────────────────────────────
    // EXPORT — shared utils
    // ─────────────────────────────────────────────────────────────
    function triggerDownload(blob, filename) {
        var url = URL.createObjectURL(blob);
        var a = document.createElement('a');
        a.href = url; a.download = filename; a.click();
        setTimeout(function () { URL.revokeObjectURL(url); }, 1000);
    }

    var _scriptCache = {};
    function loadScript(src, cb) {
        if (_scriptCache[src]) { cb(); return; }
        var s = document.createElement('script');
        s.src = src;
        s.onload = function () { _scriptCache[src] = true; cb(); };
        s.onerror = function () { showToast('Failed to load export library.', true); };
        document.head.appendChild(s);
    }

    // ─────────────────────────────────────────────────────────────
    // SKELETON
    // ─────────────────────────────────────────────────────────────
    function showSkeletons() {
        var rows = '';
        for (var i = 0; i < 6; i++) {
            rows += '<tr>'
                + '<td><div class="sk w50" style="width:20px;"></div></td>'
                + '<td><div class="sk w70"></div></td>'
                + '<td><div class="sk w50"></div></td>'
                + '<td><div class="sk w35"></div></td>'
                + '<td><div class="sk" style="width:30px;"></div></td>'
                + '<td><div class="sk pill"></div></td>'
                + '<td><div class="sk pill"></div></td>'
                + '<td></td>'
                + '</tr>';
        }
        document.getElementById('studentsBody').innerHTML = rows;
        document.getElementById('pagBar').style.display = 'none';
    }

    function showErr(msg) {
        document.getElementById('studentsBody').innerHTML =
            '<tr><td colspan="8"><div class="state-box">'
            + '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>'
            + '<p>' + esc(msg) + '</p></div></td></tr>';
    }

    // ─────────────────────────────────────────────────────────────
    // TOAST
    // ─────────────────────────────────────────────────────────────
    var _toastT;
    function showToast(msg, isErr) {
        var t = document.getElementById('st-toast');
        document.getElementById('st-toastMsg').textContent = msg;
        t.className = 'show' + (isErr ? ' t-err' : '');
        clearTimeout(_toastT);
        _toastT = setTimeout(function () { t.className = ''; }, 3000);
    }

    // ─────────────────────────────────────────────────────────────
    // XHR HELPER
    // ─────────────────────────────────────────────────────────────
    function xhr(method, params, ok, fail) {
        var r = new XMLHttpRequest();
        r.open('POST', 'Students.aspx/' + method, true);
        r.setRequestHeader('Content-Type', 'application/json; charset=utf-8');
        r.onreadystatechange = function () {
            if (r.readyState !== 4) return;
            if (r.status === 200) {
                try { var d = JSON.parse(r.responseText); ok(d.d !== undefined ? d.d : d); }
                catch (e) { if (fail) fail(e); }
            } else { if (fail) fail(r.status); }
        };
        r.send(JSON.stringify(params));
    }

    // ─────────────────────────────────────────────────────────────
    // HELPERS
    // ─────────────────────────────────────────────────────────────
    function getInit(n) {
        if (!n) return '?';
        var p = n.trim().split(/\s+/);
        return (p[0][0] + (p[1] ? p[1][0] : '')).toUpperCase();
    }
    function cap(s) { return s ? s.charAt(0).toUpperCase() + s.slice(1) : ''; }
    function esc(s) {
        if (s == null) return '';
        return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;').replace(/'/g, '&#39;');
    }
    function setText(id, val) { var el = document.getElementById(id); if (el) el.textContent = val; }
</script>
</asp:Content>