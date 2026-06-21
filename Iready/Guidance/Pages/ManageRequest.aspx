<%@ Page Language="C#" MasterPageFile="~/Guidance/Master/GuidanceMaster.Master" AutoEventWireup="true" CodeBehind="ManageRequest.aspx.cs" Inherits="Iready.Guidance.Pages.ScheduleRequests" %>


<asp:Content ID="Content1" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    Case Management
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<%-- ──────────────────────────────────────────────────────────────
     Defensive Bootstrap 5 CDN include (CSS only — grid + utilities).
     We don't need Bootstrap's JS bundle since all interactivity here
     is custom vanilla JS. If Bootstrap is already loaded elsewhere,
     this duplicate <link> is harmless (same rules just parsed twice).
── ────────────────────────────────────────────────────────────── --%>
<link href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.3/css/bootstrap.min.css" rel="stylesheet" />

<style>
    /* ── Page‑specific theme variables (do NOT override master) ── */
    :root {
        --cm-ink:       #1e293b;
        --cm-ink70:     #475569;
        --cm-ink40:     #64748b;
        --cm-surface:   rgba(248,250,252,0.6);
        --cm-card:      #f1f8f2;
        --cm-border:    rgba(0,0,0,0.08);
        --cm-green:     #10b981;
        --cm-green-d:   rgba(16,185,129,0.1);
        --cm-blue:      #3b82f6;
        --cm-blue-d:    rgba(59,130,246,0.1);
        --cm-amber:     #f59e0b;
        --cm-amber-d:   rgba(245,158,11,0.1);
        --cm-red:       #ef4444;
        --cm-red-d:     rgba(239,68,68,0.1);
        --cm-radius:    14px;
        --cm-radius-sm: 8px;
    }

    [data-theme="dark"] {
        --cm-ink:       #e2e8f0;
        --cm-ink70:     #94a3b8;
        --cm-ink40:     #64748b;
        --cm-surface:   rgba(15,23,42,0.6);
        --cm-card:      rgba(30,41,59,0.55);
        --cm-border:    rgba(255,255,255,0.07);
        --cm-green-d:   rgba(16,185,129,0.12);
        --cm-blue-d:    rgba(59,130,246,0.12);
        --cm-amber-d:   rgba(245,158,11,0.12);
        --cm-red-d:     rgba(239,68,68,0.12);
    }

    /* ── Bootstrap reset guards ──
       Bootstrap's reboot sets some baseline font/box-sizing rules.
       Keep our own font-family + box-sizing authoritative inside this
       page's scope so Bootstrap's reboot doesn't fight the master page. */
    .cm-wrapper, .cm-wrapper * { box-sizing: border-box; }

    /* ── Layout ── */
    .cm-wrapper {
        display: flex; flex-direction: column; gap: 24px;
        padding: 4px 0 32px;
        background: var(--cm-surface);
    }

    /* ── Stat Cards ── */
    .stats-row { display: grid; grid-template-columns: repeat(4,1fr); gap: 14px; }
    .stat-card {
        background: var(--cm-card); border: 1px solid var(--cm-border);
        border-radius: var(--cm-radius); padding: 18px 20px;
        display: flex; align-items: center; gap: 14px;
        cursor: pointer; transition: border-color .2s, transform .15s;
        position: relative; overflow: hidden;
    }
    .stat-card::before {
        content: ''; position: absolute; inset: 0;
        background: linear-gradient(135deg, var(--accent-soft) 0%, transparent 60%);
        opacity: 0; transition: opacity .2s;
    }
    .stat-card:hover { transform: translateY(-2px); border-color: var(--accent); }
    .stat-card:hover::before { opacity: 1; }
    .stat-card.active { border-color: var(--accent); background: var(--accent-soft); }
    .stat-icon { width: 42px; height: 42px; border-radius: 10px; display: flex; align-items: center; justify-content: center; background: var(--accent-soft); flex-shrink: 0; }
    .stat-icon svg { width: 20px; height: 20px; stroke: var(--accent); stroke-width: 2; fill: none; }
    .stat-label { font-size: 11px; color: var(--cm-ink70); text-transform: uppercase; letter-spacing: .06em; font-weight: 600; }
    .stat-value { font-size: 26px; font-weight: 700; color: var(--accent); line-height: 1.1; }
    .stat-sub { font-size: 11px; color: var(--cm-ink40); margin-top: 2px; }

    .stat-all   { --accent: var(--cm-ink);   --accent-soft: rgba(128,128,128,0.08); }
    .stat-pend  { --accent: var(--cm-amber); --accent-soft: var(--cm-amber-d); }
    .stat-sched { --accent: var(--cm-blue);  --accent-soft: var(--cm-blue-d);  }
    .stat-done  { --accent: var(--cm-green); --accent-soft: var(--cm-green-d); }

    /* ── Card shell shared by both panes ── */
    .page-card {
        background: var(--cm-card); border: 1px solid var(--cm-border);
        border-radius: var(--cm-radius); padding: 24px;
        height: 100%;
    }

    /* ── Split layout row ──
       Bootstrap's .row/.col-lg-* handles the responsive split:
       >=992px -> side by side (7/5 split)
       <992px  -> stacked, full width, table first then detail
       This is the entire fix for the old modal bug class: the detail
       pane is a normal sibling in document flow, never position:fixed,
       so there is no stacking-context/z-index to fight. */
    .split-row { margin: 0 -7px; }
    .split-row > [class*="col-"] { padding: 0 7px; margin-bottom: 24px; }
    @media (min-width: 992px) {
        .split-row > [class*="col-"] { margin-bottom: 0; }
    }

    /* ── Toolbar ── */
    .toolbar { display: flex; align-items: center; gap: 12px; margin-bottom: 20px; flex-wrap: wrap; }
    .toolbar-title { font-size: 17px; font-weight: 700; color: var(--cm-ink); flex: 1; min-width: 120px; }
    .search-wrap { position: relative; }
    .search-wrap svg { position: absolute; left: 12px; top: 50%; transform: translateY(-50%); width: 16px; height: 16px; stroke: var(--cm-ink40); stroke-width: 2; fill: none; pointer-events: none; }
    #searchInput {
        background: rgba(128,128,128,0.08); border: 1px solid var(--cm-border);
        color: var(--cm-ink); padding: 9px 14px 9px 36px; border-radius: var(--cm-radius-sm); width: 100%; max-width: 240px;
        font-size: 13px; outline: none; transition: border-color .2s;
    }
    #searchInput:focus { border-color: var(--cm-green); box-shadow: none; }
    #searchInput::placeholder { color: var(--cm-ink40); }
    .btn-refresh {
        background: rgba(128,128,128,0.04); border: 1px solid var(--cm-border);
        color: var(--cm-ink70); padding: 9px 12px; border-radius: var(--cm-radius-sm);
        cursor: pointer; font-size: 13px; display: flex; align-items: center; gap: 6px;
        transition: all .2s;
    }
    .btn-refresh:hover { background: rgba(128,128,128,0.1); color: var(--cm-ink); }
    .btn-refresh svg { width: 15px; height: 15px; stroke: currentColor; stroke-width: 2; fill: none; }

    /* ── Table ── */
    .table-wrap { overflow-x: auto; }
    .data-table { width: 100%; border-collapse: collapse; min-width: 480px; }
    .data-table th {
        color: var(--cm-ink40); font-size: 11px; text-transform: uppercase;
        letter-spacing: .06em; padding: 10px 14px; text-align: left;
        border-bottom: 1px solid var(--cm-border); white-space: nowrap;
    }
    .data-table th.sortable { cursor: pointer; user-select: none; }
    .data-table th.sortable:hover { color: var(--cm-ink); }
    .data-table th .sort-icon { margin-left: 4px; opacity: .4; font-size: 10px; }
    .data-table th.sort-asc .sort-icon::after  { content: '▲'; opacity: 1; }
    .data-table th.sort-desc .sort-icon::after { content: '▼'; opacity: 1; }
    .data-table tbody tr { transition: background .15s; cursor: pointer; }
    .data-table tbody tr:hover { background: rgba(128,128,128,0.06); }
    .data-table tbody tr.row-active {
        background: var(--cm-green-d);
        box-shadow: inset 3px 0 0 var(--cm-green);
    }
    .data-table td {
        padding: 14px; border-bottom: 1px solid var(--cm-border);
        color: var(--cm-ink); font-size: 13.5px; vertical-align: middle;
    }
    .data-table tbody tr:last-child td { border-bottom: none; }
    .student-cell { display: flex; align-items: center; gap: 10px; }
    .avatar {
        width: 34px; height: 34px; border-radius: 50%; flex-shrink: 0;
        display: flex; align-items: center; justify-content: center;
        font-size: 12px; font-weight: 700; background: var(--cm-green-d); color: var(--cm-green);
    }
    .student-name { font-weight: 600; color: var(--cm-ink); }
    .request-type { color: var(--cm-ink70); font-size: 12px; margin-top: 1px; }

    /* ── Status Pills ── */
    .status-pill { padding: 4px 11px; border-radius: 20px; font-size: 11px; font-weight: 700; display: inline-flex; align-items: center; gap: 5px; letter-spacing: .03em; }
    .status-pill::before { content: ''; width: 6px; height: 6px; border-radius: 50%; background: currentColor; }
    .status-Pending   { background: var(--cm-amber-d); color: var(--cm-amber); border: 1px solid rgba(245,158,11,.25); }
    .status-Scheduled { background: var(--cm-blue-d);  color: var(--cm-blue);  border: 1px solid rgba(59,130,246,.25); }
    .status-Completed { background: var(--cm-green-d); color: var(--cm-green); border: 1px solid rgba(16,185,129,.25); }
    .status-Cancelled { background: var(--cm-red-d);   color: var(--cm-red);   border: 1px solid rgba(239,68,68,.25); }

    /* ── View button (table row action) ── */
    .btn-view {
        background: var(--cm-green-d); color: var(--cm-green);
        border: 1px solid rgba(16,185,129,.3); padding: 6px 14px;
        border-radius: 7px; cursor: pointer; font-size: 12px; font-weight: 600;
        transition: all .2s; white-space: nowrap;
    }
    .btn-view:hover { background: var(--cm-green); color: #fff; }
    .btn-view.is-active { background: var(--cm-green); color: #fff; }

    /* ── Empty / Loading States ── */
    .state-box { text-align: center; padding: 60px 20px; color: var(--cm-ink40); }
    .state-box svg { width: 44px; height: 44px; stroke: var(--cm-ink40); stroke-width: 1.5; fill: none; margin: 0 auto 14px; display: block; opacity: .5; }
    .state-box p { font-size: 14px; margin: 0; }
    .skeleton-row td { padding: 14px; }
    .skeleton { height: 14px; border-radius: 6px; background: rgba(128,128,128,0.1); animation: pulse 1.4s ease-in-out infinite; }
    .skeleton.w60 { width: 60%; }
    .skeleton.w40 { width: 40%; }
    .skeleton.w30 { width: 30%; }
    .skeleton.pill { height: 22px; width: 80px; border-radius: 20px; }
    @keyframes pulse { 0%,100%{ opacity:1 } 50%{ opacity:.4 } }

    /* ── Pagination ── */
    .pagination-bar { display: flex; align-items: center; justify-content: space-between; margin-top: 18px; gap: 12px; flex-wrap: wrap; }
    .page-info { font-size: 12px; color: var(--cm-ink40); }
    .page-btns { display: flex; gap: 6px; }
    .page-btn {
        background: rgba(128,128,128,0.06); border: 1px solid var(--cm-border);
        color: var(--cm-ink70); width: 32px; height: 32px; border-radius: 7px;
        cursor: pointer; font-size: 13px; display: flex; align-items: center; justify-content: center;
        transition: all .2s;
    }
    .page-btn:hover:not(:disabled) { background: rgba(128,128,128,0.12); color: var(--cm-ink); }
    .page-btn.active { background: var(--cm-green); color: #fff; border-color: var(--cm-green); }
    .page-btn:disabled { opacity: .3; cursor: not-allowed; }

    /* ──────────────────────────────────────────────────────────────
       DETAIL PANE (right side / stacked-below on mobile)
       Plain in-flow card. No position:fixed, no overlay, no z-index
       gymnastics needed — this is the whole point of the redesign.
    ── ────────────────────────────────────────────────────────────── */
    .detail-pane {
        position: sticky;
        top: 12px;
    }
    @media (max-width: 991.98px) {
        .detail-pane { position: static; }
    }

    .detail-empty {
        display: flex; flex-direction: column; align-items: center; justify-content: center;
        text-align: center; padding: 70px 24px; color: var(--cm-ink40);
        min-height: 320px;
    }
    .detail-empty svg { width: 48px; height: 48px; stroke: var(--cm-ink40); stroke-width: 1.5; fill: none; margin-bottom: 16px; opacity: .5; }
    .detail-empty p { font-size: 14px; margin: 0; max-width: 240px; }

    .detail-head-row { display: flex; align-items: center; gap: 14px; margin-bottom: 18px; padding-bottom: 18px; border-bottom: 1px solid var(--cm-border); }
    .detail-avatar {
        width: 46px; height: 46px; border-radius: 50%; flex-shrink: 0;
        background: var(--cm-green-d); color: var(--cm-green);
        display: flex; align-items: center; justify-content: center; font-weight: 700; font-size: 15px;
    }
    .detail-head-info { flex: 1; min-width: 0; }
    .detail-head-info h3 { margin: 0; font-size: 17px; color: var(--cm-ink); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .detail-head-info p { margin: 2px 0 0; font-size: 12px; color: var(--cm-ink40); }
    .detail-close-btn {
        background: rgba(128,128,128,0.06); border: 1px solid var(--cm-border); color: var(--cm-ink70);
        width: 32px; height: 32px; border-radius: 50%; cursor: pointer; font-size: 18px;
        display: flex; align-items: center; justify-content: center; line-height: 1; flex-shrink: 0;
        transition: all .2s;
    }
    .detail-close-btn:hover { background: var(--cm-red-d); color: var(--cm-red); border-color: rgba(239,68,68,.3); }

    .detail-body { max-height: calc(100vh - 280px); overflow-y: auto; padding-right: 4px; }
    @media (max-width: 991.98px) {
        .detail-body { max-height: none; }
    }

    .detail-section { margin-bottom: 18px; }
    .detail-section:last-child { margin-bottom: 0; }
    .detail-section h4 { font-size: 11px; color: var(--cm-ink40); text-transform: uppercase; letter-spacing: .07em; font-weight: 700; margin: 0 0 12px; }
    .detail-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
    .detail-item { background: rgba(128,128,128,0.04); border: 1px solid var(--cm-border); border-radius: 10px; padding: 12px 14px; }
    .detail-item-label { font-size: 11px; color: var(--cm-ink40); margin-bottom: 4px; }
    .detail-item-value { font-size: 13.5px; color: var(--cm-ink); font-weight: 500; word-break: break-word; }
    .detail-item-value.accent { color: var(--cm-green); }
    .notes-box { background: rgba(128,128,128,0.04); border: 1px solid var(--cm-border); border-radius: 10px; padding: 14px; font-size: 13.5px; color: var(--cm-ink); line-height: 1.6; }
    .history-item { display: flex; gap: 12px; padding: 10px 0; border-bottom: 1px solid var(--cm-border); }
    .history-item:last-child { border-bottom: none; padding-bottom: 0; }
    .history-dot { width: 8px; height: 8px; border-radius: 50%; background: var(--cm-green); flex-shrink: 0; margin-top: 5px; }
    .history-dot.past { background: var(--cm-ink40); }
    .history-info { flex: 1; }
    .history-date { font-size: 12px; color: var(--cm-ink70); }
    .history-desc { font-size: 13px; color: var(--cm-ink); margin-top: 2px; }

    .detail-foot-row { display: none; margin-top: 18px; border-top: 1px solid var(--cm-border); padding-top: 18px; gap: 10px; justify-content: flex-end; flex-wrap: wrap; }
    .detail-foot-row.show-foot { display: flex; }
    .btn-modal { padding: 9px 20px; border-radius: 9px; cursor: pointer; font-size: 13px; font-weight: 600; transition: all .2s; border: 1px solid transparent; }
    .btn-cancel { background: var(--cm-red-d); color: var(--cm-red); border-color: rgba(239,68,68,.25); }
    .btn-cancel:hover { background: var(--cm-red); color: #fff; }
    .btn-schedule { background: var(--cm-blue-d); color: var(--cm-blue); border-color: rgba(59,130,246,.3); }
    .btn-schedule:hover { background: var(--cm-blue); color: #fff; }
    .btn-complete { background: var(--cm-green-d); color: var(--cm-green); border-color: rgba(16,185,129,.3); }
    .btn-complete:hover { background: var(--cm-green); color: #fff; }
    .btn-modal:disabled { opacity: .5; cursor: not-allowed; }

    /* ── Inline Scheduling Form (Pending cases only) ── */
    .schedule-form {
        background: var(--cm-blue-d);
        border: 1px solid rgba(59,130,246,.25);
        border-radius: 10px;
        padding: 16px;
        margin-top: 4px;
    }
    .schedule-form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-bottom: 10px; }
    .schedule-form-row:last-of-type { margin-bottom: 0; }
    .schedule-field label {
        display: block; font-size: 11px; color: var(--cm-ink70); font-weight: 600;
        text-transform: uppercase; letter-spacing: .04em; margin-bottom: 5px;
    }
    .schedule-field input,
    .schedule-field select {
        width: 100%; background: var(--cm-card); border: 1px solid var(--cm-border);
        color: var(--cm-ink); padding: 8px 10px; border-radius: 7px;
        font-size: 13px; font-family: inherit; outline: none; transition: border-color .2s;
    }
    .schedule-field input:focus,
    .schedule-field select:focus { border-color: var(--cm-blue); }
    .schedule-error {
        color: var(--cm-red); font-size: 12px; margin-top: 8px; display: none;
    }
    .schedule-error.show { display: block; }
    .schedule-confirm-row { display: flex; justify-content: flex-end; margin-top: 12px; }

    /* ── Read-only schedule summary (Scheduled cases) ── */
    .schedule-readonly {
        background: rgba(128,128,128,0.04); border: 1px solid var(--cm-border);
        border-radius: 10px; padding: 12px 14px; display: flex; align-items: center; gap: 10px;
    }
    .schedule-readonly svg { width: 18px; height: 18px; stroke: var(--cm-blue); stroke-width: 2; fill: none; flex-shrink: 0; }
    .schedule-readonly-text { font-size: 13.5px; color: var(--cm-ink); font-weight: 500; }
    .schedule-readonly-sub { font-size: 11px; color: var(--cm-ink40); margin-top: 2px; }

    /* ── Toast ── */
    #toast {
        position: fixed; bottom: 28px; right: 28px; z-index: 9999;
        background: var(--cm-card); border: 1px solid var(--cm-border);
        color: var(--cm-ink); padding: 12px 18px; border-radius: 10px;
        font-size: 13px; font-weight: 500; display: flex; align-items: center; gap: 10px;
        box-shadow: 0 8px 24px rgba(0,0,0,0.1);
        opacity: 0; transform: translateY(10px); transition: all .25s; pointer-events: none;
    }
    #toast.show { opacity: 1; transform: none; }
    #toast .toast-dot { width: 8px; height: 8px; border-radius: 50%; background: var(--cm-green); flex-shrink: 0; }
    #toast.toast-error .toast-dot { background: var(--cm-red); }

    @media (max-width: 700px) {
        .stats-row { grid-template-columns: 1fr 1fr; }
        .detail-grid { grid-template-columns: 1fr; }
        .detail-foot-row { flex-direction: column; }
        .btn-modal { width: 100%; text-align: center; }
    }
</style>

<div class="cm-wrapper">

    <%-- ── Dashboard Stats ── --%>
    <div class="stats-row" id="statsRow">
        <div class="stat-card stat-all active" onclick="applyFilter('All', this)" title="Show all cases">
            <div class="stat-icon">
                <svg viewBox="0 0 24 24"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></svg>
            </div>
            <div>
                <div class="stat-label">Total Cases</div>
                <div class="stat-value" id="stat-all">—</div>
                <div class="stat-sub">All requests</div>
            </div>
        </div>
        <div class="stat-card stat-pend" onclick="applyFilter('Pending', this)" title="Show pending cases">
            <div class="stat-icon">
                <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
            </div>
            <div>
                <div class="stat-label">Pending</div>
                <div class="stat-value" id="stat-pending">—</div>
                <div class="stat-sub">Awaiting action</div>
            </div>
        </div>
        <div class="stat-card stat-sched" onclick="applyFilter('Scheduled', this)" title="Show scheduled cases">
            <div class="stat-icon">
                <svg viewBox="0 0 24 24"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
            </div>
            <div>
                <div class="stat-label">Scheduled</div>
                <div class="stat-value" id="stat-scheduled">—</div>
                <div class="stat-sub">Sessions booked</div>
            </div>
        </div>
        <div class="stat-card stat-done" onclick="applyFilter('Completed', this)" title="Show completed cases">
            <div class="stat-icon">
                <svg viewBox="0 0 24 24"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
            </div>
            <div>
                <div class="stat-label">Completed</div>
                <div class="stat-value" id="stat-completed">—</div>
                <div class="stat-sub">Sessions done</div>
            </div>
        </div>
    </div>

    <%-- ── Split Pane: Table (left) + Detail (right / below on mobile) ── --%>
    <div class="row split-row">

        <%-- LEFT: Table --%>
        <div class="col-12 col-lg-7">
            <div class="page-card">
                <div class="toolbar">
                    <span class="toolbar-title" id="tableTitle">All Cases</span>
                    <div class="search-wrap">
                        <svg viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                        <input type="text" id="searchInput" placeholder="Search student name…" oninput="onSearchInput(this.value)" autocomplete="off">
                    </div>
                    <button class="btn-refresh" onclick="refreshAll()" title="Refresh data">
                        <svg viewBox="0 0 24 24"><polyline points="23 4 23 10 17 10"/><path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"/></svg>
                        Refresh
                    </button>
                </div>

                <div class="table-wrap">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th class="sortable" onclick="sortTable('StudentName')" data-col="StudentName">Student <span class="sort-icon"></span></th>
                                <th class="sortable" onclick="sortTable('RequestType')" data-col="RequestType">Request Type <span class="sort-icon"></span></th>
                                <th class="sortable" onclick="sortTable('ScheduleDate')" data-col="ScheduleDate">Schedule <span class="sort-icon"></span></th>
                                <th>Status</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody id="casesBody">
                            <%-- Rows injected by JS --%>
                        </tbody>
                    </table>
                </div>

                <div class="pagination-bar" id="paginationBar" style="display:none;">
                    <span class="page-info" id="pageInfo"></span>
                    <div class="page-btns" id="pageBtns"></div>
                </div>
            </div>
        </div>

        <%-- RIGHT: Detail pane (stacks below on <992px) --%>
        <div class="col-12 col-lg-5">
            <div class="page-card detail-pane" id="detailPane">

                <%-- Empty state: shown when no case is selected --%>
                <div class="detail-empty" id="detailEmpty">
                    <svg viewBox="0 0 24 24"><path d="M9 12l2 2 4-4"/><circle cx="12" cy="12" r="10"/></svg>
                    <p>Select a case from the table to view its full details here.</p>
                </div>

                <%-- Populated state: hidden until a row is selected --%>
                <div id="detailContent" style="display:none;">
                    <div class="detail-head-row">
                        <div class="detail-avatar" id="detailAvatar">??</div>
                        <div class="detail-head-info">
                            <h3 id="detailStudentName">—</h3>
                            <p id="detailSubtitle"></p>
                        </div>
                        <button class="detail-close-btn" onclick="closeDetail()" title="Close">&times;</button>
                    </div>
                    <div class="detail-body" id="detailBodyContent">
                        <div class="state-box">…</div>
                    </div>
                    <div id="detailFooter" class="detail-foot-row"></div>
                </div>

            </div>
        </div>
    </div>
</div>

<%-- ── Toast ── --%>
<div id="toast"><span class="toast-dot"></span><span id="toastMsg"></span></div>

<script>
    // ──────────────────────────────────────────────────────────────
    // STATE
    // ──────────────────────────────────────────────────────────────
    var allCases = [];
    var filteredCases = [];
    var currentFilter = 'All';
    var currentSort = { col: 'ScheduleDate', dir: 'desc' };
    var searchTimer = null;
    var currentPage = 1;
    var pageSize = 10;
    var activeRequestId = null; // currently selected case shown in the detail pane

    // ──────────────────────────────────────────────────────────────
    // INIT
    // ──────────────────────────────────────────────────────────────
    document.addEventListener('DOMContentLoaded', function () {
        loadStats();
        loadCases('All');
    });

    // ──────────────────────────────────────────────────────────────
    // STATS
    // ──────────────────────────────────────────────────────────────
    function loadStats() {
        callWebMethod('GetDashboardStats', {}, function (data) {
            document.getElementById('stat-all').textContent = data.Total || 0;
            document.getElementById('stat-pending').textContent = data.Pending || 0;
            document.getElementById('stat-scheduled').textContent = data.Scheduled || 0;
            document.getElementById('stat-completed').textContent = data.Completed || 0;
        });
    }

    // ──────────────────────────────────────────────────────────────
    // FILTER (stat card click)
    // ──────────────────────────────────────────────────────────────
    function applyFilter(status, cardEl) {
        currentFilter = status;
        currentPage = 1;
        document.getElementById('searchInput').value = '';

        document.querySelectorAll('.stat-card').forEach(function (c) { c.classList.remove('active'); });
        if (cardEl) cardEl.classList.add('active');

        var titles = { All: 'All Cases', Pending: 'Pending Cases', Scheduled: 'Scheduled Cases', Completed: 'Completed Cases' };
        document.getElementById('tableTitle').textContent = titles[status] || status + ' Cases';

        loadCases(status);
    }

    // ──────────────────────────────────────────────────────────────
    // LOAD CASES
    // ──────────────────────────────────────────────────────────────
    function loadCases(status) {
        showSkeletons();
        callWebMethod('GetFilteredCases', { statusFilter: status }, function (data) {
            allCases = data || [];
            filteredCases = allCases.slice();
            sortData();
            renderTable();
        }, function () {
            showError('Failed to load cases. Please refresh.');
        });
    }

    // ──────────────────────────────────────────────────────────────
    // SEARCH (debounced — calls server-side SearchCases)
    // ──────────────────────────────────────────────────────────────
    function onSearchInput(val) {
        clearTimeout(searchTimer);
        if (val.trim() === '') {
            filteredCases = allCases.slice();
            currentPage = 1;
            sortData();
            renderTable();
            return;
        }
        searchTimer = setTimeout(function () {
            showSkeletons();
            callWebMethod('SearchCases', { keyword: val.trim(), statusFilter: currentFilter }, function (data) {
                filteredCases = data || [];
                currentPage = 1;
                sortData();
                renderTable();
            }, function () {
                showToast('Search failed — check your connection.', true);
            });
        }, 380);
    }

    // ──────────────────────────────────────────────────────────────
    // SORT
    // ──────────────────────────────────────────────────────────────
    function sortTable(col) {
        if (currentSort.col === col) {
            currentSort.dir = currentSort.dir === 'asc' ? 'desc' : 'asc';
        } else {
            currentSort.col = col;
            currentSort.dir = 'asc';
        }
        document.querySelectorAll('.data-table th').forEach(function (th) {
            th.classList.remove('sort-asc', 'sort-desc');
        });
        var th = document.querySelector('[data-col="' + col + '"]');
        if (th) th.classList.add('sort-' + currentSort.dir);
        sortData();
        renderTable();
    }

    function sortData() {
        var col = currentSort.col, dir = currentSort.dir;
        filteredCases.sort(function (a, b) {
            var va = (a[col] || '').toString().toLowerCase();
            var vb = (b[col] || '').toString().toLowerCase();
            if (va < vb) return dir === 'asc' ? -1 : 1;
            if (va > vb) return dir === 'asc' ? 1 : -1;
            return 0;
        });
    }

    // ──────────────────────────────────────────────────────────────
    // RENDER TABLE
    // ──────────────────────────────────────────────────────────────
    function renderTable() {
        var tbody = document.getElementById('casesBody');
        var total = filteredCases.length;

        if (total === 0) {
            tbody.innerHTML = '<tr><td colspan="5"><div class="state-box">'
                + '<svg viewBox="0 0 24 24"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>'
                + '<p>No cases found.</p></div></td></tr>';
            document.getElementById('paginationBar').style.display = 'none';
            return;
        }

        var start = (currentPage - 1) * pageSize;
        var end = Math.min(start + pageSize, total);
        var pageData = filteredCases.slice(start, end);
        var html = '';

        pageData.forEach(function (c) {
            var initials = getInitials(c.StudentName);
            var statusCls = 'status-' + (c.Status || 'Pending');
            var isActive = (c.RequestId === activeRequestId);
            html += '<tr class="' + (isActive ? 'row-active' : '') + '" onclick="selectCase(\'' + esc(c.RequestId) + '\',\'' + esc(c.StudentName) + '\')">'
                + '<td><div class="student-cell">'
                + '<div class="avatar">' + initials + '</div>'
                + '<div><div class="student-name">' + esc(c.StudentName) + '</div>'
                + '<div class="request-type">' + esc(c.RequestId) + '</div></div>'
                + '</div></td>'
                + '<td>' + esc(c.RequestType) + '</td>'
                + '<td style="color:var(--cm-ink70); font-size:12.5px;">' + esc(c.ScheduleDate) + '</td>'
                + '<td><span class="status-pill ' + statusCls + '">' + esc(c.Status) + '</span></td>'
                + '<td><button class="btn-view' + (isActive ? ' is-active' : '') + '" onclick="event.stopPropagation(); selectCase(\'' + esc(c.RequestId) + '\',\'' + esc(c.StudentName) + '\')">'
                + (isActive ? 'Viewing' : 'View')
                + '</button></td>'
                + '</tr>';
        });

        tbody.innerHTML = html;
        renderPagination(total, start, end);
    }

    // ──────────────────────────────────────────────────────────────
    // PAGINATION
    // ──────────────────────────────────────────────────────────────
    function renderPagination(total, start, end) {
        var bar = document.getElementById('paginationBar');
        var info = document.getElementById('pageInfo');
        var btns = document.getElementById('pageBtns');
        var pages = Math.ceil(total / pageSize);

        if (pages <= 1) { bar.style.display = 'none'; return; }
        bar.style.display = 'flex';
        info.textContent = 'Showing ' + (start + 1) + '–' + end + ' of ' + total + ' cases';

        var html = '';
        html += '<button class="page-btn" onclick="goPage(' + (currentPage - 1) + ')" ' + (currentPage === 1 ? 'disabled' : '') + '>&#8249;</button>';
        for (var p = 1; p <= pages; p++) {
            if (pages > 7 && p > 2 && p < pages - 1 && Math.abs(p - currentPage) > 1) {
                if (p === 3 || p === pages - 2) html += '<button class="page-btn" disabled style="pointer-events:none">…</button>';
                continue;
            }
            html += '<button class="page-btn' + (p === currentPage ? ' active' : '') + '" onclick="goPage(' + p + ')">' + p + '</button>';
        }
        html += '<button class="page-btn" onclick="goPage(' + (currentPage + 1) + ')" ' + (currentPage === pages ? 'disabled' : '') + '>&#8250;</button>';
        btns.innerHTML = html;
    }

    function goPage(p) {
        var pages = Math.ceil(filteredCases.length / pageSize);
        if (p < 1 || p > pages) return;
        currentPage = p;
        renderTable();
        document.querySelector('.col-lg-7 .page-card').scrollIntoView({ behavior: 'smooth', block: 'start' });
    }

    // ──────────────────────────────────────────────────────────────
    // SELECT CASE — populates the persistent detail pane
    // (Replaces the old openModal(); no overlay, no position:fixed.)
    // ──────────────────────────────────────────────────────────────
    function selectCase(requestId, studentName) {
        activeRequestId = requestId;

        // Update row highlight + button label without a full table reload
        document.querySelectorAll('#casesBody tr').forEach(function (tr) { tr.classList.remove('row-active'); });
        document.querySelectorAll('#casesBody .btn-view').forEach(function (b) { b.classList.remove('is-active'); b.textContent = 'View'; });
        var rows = Array.prototype.slice.call(document.querySelectorAll('#casesBody tr'));
        rows.forEach(function (tr) {
            if (tr.querySelector('.btn-view') && tr.getAttribute('onclick') && tr.getAttribute('onclick').indexOf("'" + requestId + "'") !== -1) {
                tr.classList.add('row-active');
                var btn = tr.querySelector('.btn-view');
                if (btn) { btn.classList.add('is-active'); btn.textContent = 'Viewing'; }
            }
        });

        document.getElementById('detailEmpty').style.display = 'none';
        document.getElementById('detailContent').style.display = 'block';

        document.getElementById('detailStudentName').textContent = studentName;
        document.getElementById('detailSubtitle').textContent = 'Case ID: ' + requestId;
        document.getElementById('detailAvatar').textContent = getInitials(studentName);
        document.getElementById('detailBodyContent').innerHTML = '<div class="state-box">…</div>';
        document.getElementById('detailFooter').classList.remove('show-foot');
        document.getElementById('detailFooter').innerHTML = '';

        // On mobile (stacked layout) the pane renders below the table —
        // scroll it into view so the selection is obviously acknowledged.
        if (window.innerWidth < 992) {
            document.getElementById('detailPane').scrollIntoView({ behavior: 'smooth', block: 'start' });
        }

        callWebMethod('GetCaseDetails', { requestId: requestId }, function (data) {
            if (activeRequestId !== requestId) return;
            renderDetailBody(data);
            renderDetailFooter(data);
        }, function () {
            document.getElementById('detailBodyContent').innerHTML = '<p style="color:var(--cm-red);">Failed to load details.</p>';
        });
    }

    function renderDetailBody(d) {
        var history = (d.SessionHistory || []).map(function (h) {
            return '<div class="history-item">'
                + '<div class="history-dot' + (h.IsPast ? ' past' : '') + '"></div>'
                + '<div class="history-info"><div class="history-date">' + esc(h.Date) + '</div>'
                + '<div class="history-desc">' + esc(h.Description) + '</div></div>'
                + '</div>';
        }).join('') || '<p style="color:var(--cm-ink40);font-size:13px;margin:0;">No session history yet.</p>';

        var status = (d.Status || '').toLowerCase();

        document.getElementById('detailBodyContent').innerHTML =
            '<div class="detail-section">'
            + '<h4>Student Information</h4>'
            + '<div class="detail-grid">'
            + detailItem('Year Level', d.YearLevel || '—')
            + detailItem('Email', d.Email || '—', true)
            + detailItem('Request Type', d.RequestType || '—')
            + detailItem('Assigned Counselor', d.CounselorName || '—', true)
            + '</div></div>'
            + '<div class="detail-section">'
            + '<h4>Schedule</h4>'
            + renderScheduleSection(d, status)
            + '</div>'
            + '<div class="detail-section">'
            + '<h4>Concern / Notes</h4>'
            + '<div class="notes-box">' + esc(d.Notes || 'No notes recorded for this case.') + '</div>'
            + '</div>'
            + '<div class="detail-section">'
            + '<h4>Session History</h4>'
            + history
            + '</div>';

        if (status === 'pending') {
            var dateInput = document.getElementById('schedDate');
            if (dateInput) {
                var today = new Date();
                var todayStr = today.getFullYear() + '-' + pad2(today.getMonth() + 1) + '-' + pad2(today.getDate());
                dateInput.min = todayStr;
                dateInput.value = todayStr;
            }
        }
    }

    function pad2(n) { return n < 10 ? '0' + n : '' + n; }

    // ──────────────────────────────────────────────────────────────
    // SCHEDULE SECTION — date/time/duration picker for Pending cases,
    // read-only summary for Scheduled cases, nothing for Completed/Cancelled.
    // ──────────────────────────────────────────────────────────────
    function renderScheduleSection(d, status) {
        if (status === 'pending') {
            return '<div class="schedule-form" id="scheduleForm">'
                + '<div class="schedule-form-row">'
                + '<div class="schedule-field"><label for="schedDate">Date</label>'
                + '<input type="date" id="schedDate"></div>'
                + '<div class="schedule-field"><label for="schedTime">Start Time</label>'
                + '<input type="time" id="schedTime"></div>'
                + '</div>'
                + '<div class="schedule-form-row" style="grid-template-columns: 1fr;">'
                + '<div class="schedule-field"><label for="schedDuration">Duration</label>'
                + '<select id="schedDuration">'
                + '<option value="15">15 minutes</option>'
                + '<option value="30" selected>30 minutes</option>'
                + '<option value="45">45 minutes</option>'
                + '<option value="60">60 minutes</option>'
                + '<option value="90">90 minutes</option>'
                + '</select></div>'
                + '</div>'
                + '<div class="schedule-error" id="scheduleError">Please select a date and start time.</div>'
                + '<div class="schedule-confirm-row">'
                + '<button class="btn-modal btn-schedule" id="confirmScheduleBtn" onclick="confirmSchedule(\'' + esc(d.RequestId) + '\')">Confirm Schedule</button>'
                + '</div>'
                + '</div>';
        }

        if (status === 'scheduled') {
            var dateStr = formatScheduleDisplay(d.ScheduleDate, d.StartTime);
            var endStr = formatEndTime(d.StartTime, d.DurationMinutes);
            return '<div class="schedule-readonly">'
                + '<svg viewBox="0 0 24 24"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>'
                + '<div><div class="schedule-readonly-text">' + esc(dateStr) + '</div>'
                + '<div class="schedule-readonly-sub">' + esc(d.StartTime || '') + (endStr ? ' – ' + esc(endStr) : '') + (d.DurationMinutes ? ' · ' + esc(d.DurationMinutes) + ' min' : '') + '</div></div>'
                + '</div>';
        }

        // Completed / Cancelled — show whatever was scheduled, read-only, no edit affordance
        if (d.ScheduleDate) {
            var dateStr2 = formatScheduleDisplay(d.ScheduleDate, d.StartTime);
            return '<div class="schedule-readonly" style="opacity:.7;">'
                + '<svg viewBox="0 0 24 24"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>'
                + '<div><div class="schedule-readonly-text">' + esc(dateStr2) + '</div>'
                + '<div class="schedule-readonly-sub">Was scheduled for this session</div></div>'
                + '</div>';
        }
        return '<p style="color:var(--cm-ink40);font-size:13px;margin:0;">No schedule was set for this case.</p>';
    }

    function formatScheduleDisplay(dateStr, timeStr) {
        if (!dateStr) return 'Not scheduled';
        try {
            var parts = dateStr.split('-'); // yyyy-MM-dd
            var d = new Date(parseInt(parts[0]), parseInt(parts[1]) - 1, parseInt(parts[2]));
            var dateLabel = d.toLocaleDateString('en-US', { weekday: 'short', month: 'short', day: 'numeric', year: 'numeric' });
            return timeStr ? dateLabel + ' · ' + to12Hour(timeStr) : dateLabel;
        } catch (e) {
            return dateStr;
        }
    }

    function formatEndTime(startTime, durationMinutes) {
        if (!startTime || !durationMinutes) return '';
        var bits = startTime.split(':');
        var totalMin = (parseInt(bits[0]) * 60) + parseInt(bits[1]) + parseInt(durationMinutes);
        var endH = Math.floor(totalMin / 60) % 24;
        var endM = totalMin % 60;
        var endStr = (endH < 10 ? '0' : '') + endH + ':' + (endM < 10 ? '0' : '') + endM;
        return to12Hour(endStr);
    }

    function to12Hour(time24) {
        var bits = time24.split(':');
        var h = parseInt(bits[0]);
        var m = bits[1];
        var period = h >= 12 ? 'PM' : 'AM';
        var h12 = h % 12 || 12;
        return h12 + ':' + m + ' ' + period;
    }

    // ──────────────────────────────────────────────────────────────
    // CONFIRM SCHEDULE — validates inputs, calls the dedicated
    // ScheduleCase WebMethod (sets date/time/duration AND status
    // server-side in one call).
    // ──────────────────────────────────────────────────────────────
    function confirmSchedule(requestId) {
        var dateEl = document.getElementById('schedDate');
        var timeEl = document.getElementById('schedTime');
        var durEl = document.getElementById('schedDuration');
        var errEl = document.getElementById('scheduleError');
        var btn = document.getElementById('confirmScheduleBtn');

        if (!dateEl.value || !timeEl.value) {
            errEl.classList.add('show');
            return;
        }
        errEl.classList.remove('show');
        btn.disabled = true;
        btn.textContent = 'Scheduling…';

        callWebMethod('ScheduleCase', {
            requestId: requestId,
            scheduleDate: dateEl.value,
            startTime: timeEl.value,
            durationMinutes: parseInt(durEl.value, 10)
        }, function (res) {
            if (res && res.Success) {
                showToast('Case scheduled');
                loadStats();
                loadCases(currentFilter);
                callWebMethod('GetCaseDetails', { requestId: requestId }, function (data) {
                    if (activeRequestId !== requestId) return;
                    renderDetailBody(data);
                    renderDetailFooter(data);
                }, function () { /* non-fatal */ });
            } else {
                btn.disabled = false;
                btn.textContent = 'Confirm Schedule';
                showToast((res && res.Message) || 'Scheduling failed — please try again.', true);
            }
        }, function () {
            btn.disabled = false;
            btn.textContent = 'Confirm Schedule';
            showToast('Network error.', true);
        });
    }

    function detailItem(label, value, accent) {
        return '<div class="detail-item">'
            + '<div class="detail-item-label">' + label + '</div>'
            + '<div class="detail-item-value' + (accent ? ' accent' : '') + '">' + esc(value) + '</div>'
            + '</div>';
    }

    function renderDetailFooter(d) {
        var status = (d.Status || '').toLowerCase();
        var footer = document.getElementById('detailFooter');
        var html = '';

        if (status === 'pending') {
            // Scheduling itself is handled by the inline form's "Confirm Schedule"
            // button (see renderScheduleSection). Footer here only offers Cancel.
            html += '<button class="btn-modal btn-cancel" onclick="updateStatusFromDetail(\'' + esc(d.RequestId) + '\', \'Cancelled\')">Cancel Case</button>';
        } else if (status === 'scheduled') {
            html += '<button class="btn-modal btn-complete" onclick="updateStatusFromDetail(\'' + esc(d.RequestId) + '\', \'Completed\')">Mark as Completed</button>';
            html += '<button class="btn-modal btn-cancel"   onclick="updateStatusFromDetail(\'' + esc(d.RequestId) + '\', \'Cancelled\')">Cancel Case</button>';
        } else if (status === 'completed' || status === 'cancelled') {
            html += '<button class="btn-modal btn-schedule" onclick="updateStatusFromDetail(\'' + esc(d.RequestId) + '\', \'Pending\')">Re-open & Reschedule</button>';
        }

        if (html) {
            footer.innerHTML = html;
            footer.classList.add('show-foot');
        }
    }

    // ──────────────────────────────────────────────────────────────
    // STATUS UPDATE FROM DETAIL PANE
    // (Replaces updateStatusFromModal(); same WebMethod call.)
    // ──────────────────────────────────────────────────────────────
    function updateStatusFromDetail(requestId, newStatus) {
        document.querySelectorAll('.btn-modal').forEach(function (b) { b.disabled = true; b.style.opacity = '.5'; });
        callWebMethod('UpdateCaseStatus', { requestId: requestId, newStatus: newStatus }, function (res) {
            if (res && res.Success) {
                showToast('Case marked as ' + newStatus);
                loadStats();
                loadCases(currentFilter);
                // Refresh the detail pane in place so the counselor keeps
                // their context instead of getting bounced back to empty.
                callWebMethod('GetCaseDetails', { requestId: requestId }, function (data) {
                    if (activeRequestId !== requestId) return;
                    document.getElementById('detailSubtitle').textContent = 'Case ID: ' + requestId;
                    renderDetailBody(data);
                    renderDetailFooter(data);
                }, function () { /* non-fatal if this refresh fails */ });
            } else {
                showToast('Update failed — please try again.', true);
                document.querySelectorAll('.btn-modal').forEach(function (b) { b.disabled = false; b.style.opacity = '1'; });
            }
        }, function () {
            showToast('Network error.', true);
            document.querySelectorAll('.btn-modal').forEach(function (b) { b.disabled = false; b.style.opacity = '1'; });
        });
    }

    // ──────────────────────────────────────────────────────────────
    // CLOSE DETAIL PANE — returns to empty state
    // ──────────────────────────────────────────────────────────────
    function closeDetail() {
        activeRequestId = null;
        document.getElementById('detailContent').style.display = 'none';
        document.getElementById('detailEmpty').style.display = 'flex';
        document.querySelectorAll('#casesBody tr').forEach(function (tr) { tr.classList.remove('row-active'); });
        document.querySelectorAll('#casesBody .btn-view').forEach(function (b) { b.classList.remove('is-active'); b.textContent = 'View'; });
    }

    // ──────────────────────────────────────────────────────────────
    // REFRESH
    // ──────────────────────────────────────────────────────────────
    function refreshAll() {
        loadStats();
        loadCases(currentFilter);
        showToast('Data refreshed');
    }

    // ──────────────────────────────────────────────────────────────
    // SKELETON LOADER
    // ──────────────────────────────────────────────────────────────
    function showSkeletons() {
        var rows = '';
        for (var i = 0; i < 5; i++) {
            rows += '<tr class="skeleton-row">'
                + '<td><div class="skeleton w60"></div></td>'
                + '<td><div class="skeleton w40"></div></td>'
                + '<td><div class="skeleton w40"></div></td>'
                + '<td><div class="skeleton pill"></div></td>'
                + '<td><div class="skeleton w30"></div></td>'
                + '</tr>';
        }
        document.getElementById('casesBody').innerHTML = rows;
        document.getElementById('paginationBar').style.display = 'none';
    }

    function showError(msg) {
        document.getElementById('casesBody').innerHTML =
            '<tr><td colspan="5"><div class="state-box">'
            + '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>'
            + '<p>' + esc(msg) + '</p></div></td></tr>';
    }

    // ──────────────────────────────────────────────────────────────
    // TOAST
    // ──────────────────────────────────────────────────────────────
    var _toastTimer;
    function showToast(msg, isError) {
        var t = document.getElementById('toast');
        document.getElementById('toastMsg').textContent = msg;
        t.className = 'show' + (isError ? ' toast-error' : '');
        clearTimeout(_toastTimer);
        _toastTimer = setTimeout(function () { t.className = ''; }, 3000);
    }

    // ──────────────────────────────────────────────────────────────
    // WEBMETHOD CALLER
    // ──────────────────────────────────────────────────────────────
    function callWebMethod(method, params, onSuccess, onError) {
        var xhr = new XMLHttpRequest();
        xhr.open('POST', 'ManageRequest.aspx/' + method, true);
        xhr.setRequestHeader('Content-Type', 'application/json; charset=utf-8');
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== 4) return;
            if (xhr.status === 200) {
                try {
                    var resp = JSON.parse(xhr.responseText);
                    onSuccess(resp.d !== undefined ? resp.d : resp);
                } catch (e) {
                    if (onError) onError(e);
                }
            } else {
                if (onError) onError(xhr.status);
            }
        };
        xhr.send(JSON.stringify(params));
    }

    // ──────────────────────────────────────────────────────────────
    // HELPERS
    // ──────────────────────────────────────────────────────────────
    function getInitials(name) {
        if (!name) return '?';
        var parts = name.trim().split(/\s+/);
        return (parts[0][0] + (parts[1] ? parts[1][0] : '')).toUpperCase();
    }
    function esc(str) {
        if (str == null) return '';
        return String(str)
            .replace(/&/g, '&amp;').replace(/</g, '&lt;')
            .replace(/>/g, '&gt;').replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }
</script>
</asp:Content>
