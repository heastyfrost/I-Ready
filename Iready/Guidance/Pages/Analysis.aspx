<%@ Page Title="Assessment Results" Language="C#" MasterPageFile="~/Guidance/Master/GuidanceMaster.Master" AutoEventWireup="true" CodeBehind="Analysis.aspx.cs" Inherits="Iready.Guidance.Pages.AssessmentResults" %>


<asp:Content ID="Content1" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    Assessment Results
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<style>
    /* ── Page‑specific theme variables ── */
    :root {
        --an-card-bg:          var(--panel-bg);
        --an-card-border:      var(--border-color);
        --an-text-primary:     var(--text-primary);
        --an-text-secondary:   var(--ink70);
        --an-text-muted:       var(--ink40);
        --an-input-bg:         rgba(0,0,0,0.03);
        --an-input-border:     var(--border-color);
        --an-table-header-bg:  #1a1a2e;
        --an-table-header-text:#ffffff;
        --an-table-row-hover:  rgba(0,0,0,0.02);
        --an-btn-primary-bg:   #1a1a2e;
        --an-btn-primary-text: #ffffff;
        --an-btn-outline-bg:   transparent;
        --an-btn-outline-text: var(--ink70);
        --an-btn-outline-border: var(--border-color);
        --an-badge-pending:    #f3f4f6;
        --an-badge-pending-text:#6b7280;
        --an-badge-ready:      #dcfce7;
        --an-badge-ready-text: #15803d;
        --an-badge-counseling: #fee2e2;
        --an-badge-counseling-text: #991b1b;
        --an-modal-overlay:    rgba(0,0,0,0.5);
        --an-modal-bg:         var(--panel-bg);
        --an-modal-border:     var(--border-color);
        --an-bulk-bg:          #1e293b;
        --an-bulk-text:        #ffffff;
    }

    [data-theme="dark"] {
        --an-input-bg:         rgba(255,255,255,0.05);
        --an-table-header-bg:  #0f172a;
        --an-table-header-text:#e2e8f0;
        --an-table-row-hover:  rgba(255,255,255,0.05);
        --an-btn-primary-bg:   #ffffff;
        --an-btn-primary-text: #1a1a2e;
        --an-btn-outline-bg:   rgba(255,255,255,0.05);
        --an-btn-outline-text: var(--ink70);
        --an-btn-outline-border: var(--border-color);
        --an-badge-pending:    #1e293b;
        --an-badge-pending-text:#94a3b8;
        --an-badge-ready:      #064e3b;
        --an-badge-ready-text: #6ee7b7;
        --an-badge-counseling: #7f1d1d;
        --an-badge-counseling-text: #fca5a5;
        --an-modal-overlay:    rgba(0,0,0,0.7);
        --an-modal-bg:         var(--panel-bg);
        --an-bulk-bg:          #0f172a;
        --an-bulk-text:        #e2e8f0;
    }

    /* ── Global resets for content area ── */
    .pg-hdr { margin-bottom: 24px; }
    .pg-hdr h1 { font-size: 24px; font-weight: 600; margin: 0 0 4px; color: var(--text-primary); }
    .pg-hdr p  { color: var(--ink70); font-size: 14px; margin: 0; }

    /* ── Stat cards ── */
    .stats-container { display: flex; gap: 16px; margin-bottom: 24px; flex-wrap: wrap; }
    .stat-card {
        flex: 1; min-width: 140px; padding: 16px;
        background: var(--an-card-bg); border: 1px solid var(--an-card-border);
        border-radius: 8px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);
        text-align: left; transition: transform 0.2s, box-shadow 0.2s;
        cursor: pointer;
    }
    .stat-card:hover { transform: translateY(-2px); box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
    .stat-val { font-size: 24px; font-weight: 700; color: var(--an-text-primary); margin-bottom: 4px; }
    .stat-lbl { font-size: 12px; color: var(--an-text-secondary); font-weight: 500; }
    .stat-card.status-pending { border-left: 4px solid #f59e0b; }
    .stat-card.status-ready   { border-left: 4px solid #10b981; }
    .stat-card.status-counseling { border-left: 4px solid #ef4444; }

    /* ── Toolbar ── */
    .toolbar-wrapper { margin-bottom: 16px; }
    .toolbar {
        display: flex; flex-wrap: wrap; gap: 10px; align-items: center;
        background: var(--an-card-bg); border: 1px solid var(--an-card-border);
        border-radius: 8px; padding: 12px 16px;
    }
    .search-box {
        position: relative; display: flex; align-items: center;
        flex: 1; min-width: 200px;
    }
    .search-box i {
        position: absolute; left: 12px; color: var(--an-text-muted);
        font-size: 14px; pointer-events: none;
    }
    .search-box input {
        width: 100%; padding: 8px 12px 8px 34px;
        background: var(--an-input-bg); border: 1px solid var(--an-input-border);
        border-radius: 6px; font-size: 13px; color: var(--an-text-primary);
        outline: none; transition: border-color 0.2s;
    }
    .search-box input:focus { border-color: #6366f1; }
    .filter-select {
        background: var(--an-input-bg); border: 1px solid var(--an-input-border);
        border-radius: 6px; padding: 8px 12px; font-size: 13px;
        color: var(--an-text-primary); outline: none; cursor: pointer;
        min-width: 140px;
    }
    .btn-outline {
        background: var(--an-btn-outline-bg); color: var(--an-btn-outline-text);
        border: 1px solid var(--an-btn-outline-border); border-radius: 6px;
        padding: 8px 14px; font-size: 13px; font-weight: 500;
        cursor: pointer; display: inline-flex; align-items: center; gap: 6px;
        transition: background 0.15s, color 0.15s;
    }
    .btn-outline:hover { background: rgba(128,128,128,0.1); color: var(--an-text-primary); }

    .btn-primary {
        background: var(--an-btn-primary-bg); color: var(--an-btn-primary-text);
        border: 1px solid var(--an-btn-primary-bg); border-radius: 6px;
        padding: 8px 16px; font-size: 13px; font-weight: 600; cursor: pointer;
        transition: opacity 0.15s;
    }
    .btn-primary:hover { opacity: 0.9; }

    .btn-link {
        background: none; border: none; color: #1a6fb5; text-decoration: underline;
        cursor: pointer; padding: 0; font-size: 12px;
    }
    .btn-link:hover { color: #0f4c7a; }

    .advanced-filters {
        background: var(--an-card-bg); border: 1px solid var(--an-card-border);
        border-radius: 6px; padding: 12px; margin-top: 8px;
    }
    .advanced-filters .form-group { margin: 0; }
    .advanced-filters label { font-size: 11px; font-weight: 700; color: var(--an-text-secondary); }
    .advanced-filters .form-control {
        padding: 4px 8px; font-size: 12px; background: var(--an-input-bg);
        border: 1px solid var(--an-input-border); border-radius: 4px;
        color: var(--an-text-primary);
    }

    /* ── Bulk action bar ── */
    .bulk-action-bar {
        display: flex; align-items: center; justify-content: space-between;
        background: var(--an-bulk-bg); color: var(--an-bulk-text);
        padding: 12px 20px; border-radius: 6px; margin-bottom: 16px;
        animation: slideDown 0.2s ease-out;
    }
    @keyframes slideDown { from { transform: translateY(-10px); opacity: 0; } to { transform: translateY(0); opacity: 1; } }
    .bulk-buttons { display: flex; gap: 8px; align-items: center; }
    .bulk-action-bar .filter-select {
        background: #fff; color: #333; height: 30px; padding: 2px 6px;
    }

    /* ── Table ── */
    .table-container {
        overflow-x: auto; background: var(--an-card-bg);
        border: 1px solid var(--an-card-border); border-radius: 8px;
        padding: 16px;
    }
    .table-container table {
        width: 100%; border-collapse: collapse; font-size: 13px;
    }
    .table-container th {
        background: var(--an-table-header-bg); color: var(--an-table-header-text);
        padding: 10px 14px; text-align: left; font-size: 11px;
        font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px;
        white-space: nowrap;
    }
    .table-container th:first-child { border-radius: 6px 0 0 0; }
    .table-container th:last-child  { border-radius: 0 6px 0 0; }
    .table-container td {
        padding: 10px 14px; border-bottom: 1px solid var(--an-card-border);
        color: var(--an-text-primary); vertical-align: middle;
    }
    .table-container tr:last-child td { border-bottom: none; }
    .table-container tr:hover td { background: var(--an-table-row-hover); }
    .sort-icon { font-size: 10px; margin-left: 4px; color: var(--an-text-muted); }

    /* ── Badges ── */
    .badge {
        display: inline-block; padding: 3px 11px; border-radius: 99px;
        font-size: 12px; font-weight: 600; white-space: nowrap;
    }
    .badge-pending    { background: var(--an-badge-pending); color: var(--an-badge-pending-text); }
    .badge-approved   { background: var(--an-badge-ready);   color: var(--an-badge-ready-text); }
    .badge-rejected   { background: var(--an-badge-counseling); color: var(--an-badge-counseling-text); }
    .badge-ready      { background: var(--an-badge-ready);   color: var(--an-badge-ready-text); }
    .badge-counseling { background: var(--an-badge-counseling); color: var(--an-badge-counseling-text); }

    /* ── Buttons inside table ── */
    .btn-view-toggle {
        background: #4b5563; color: #fff; border: none;
        padding: 6px 14px; border-radius: 6px; font-size: 12px;
        font-weight: 600; cursor: pointer; white-space: nowrap;
        transition: background 0.2s;
    }
    .btn-view-toggle:hover { background: #374151; }
    .view-sub-btns {
        display: flex; flex-direction: column; gap: 4px;
        background: var(--an-input-bg); border: 1px solid var(--an-card-border);
        padding: 8px; border-radius: 6px; margin-top: 6px;
    }
    .btn-view-eq {
        background: #1a6fb5; color: #fff; border: none;
        padding: 5px 11px; border-radius: 5px; font-size: 12px;
        cursor: pointer; white-space: nowrap;
    }
    .btn-view-eq:hover { background: #155a96; }
    .btn-view-mental {
        background: #2d8a5a; color: #fff; border: none;
        padding: 5px 11px; border-radius: 5px; font-size: 12px;
        cursor: pointer; white-space: nowrap;
    }
    .btn-view-mental:hover { background: #226b46; }

    .utility-row-btns {
        display: flex; gap: 6px; margin-top: 6px;
        border-top: 1px solid var(--an-card-border); padding-top: 6px;
        justify-content: flex-end;
    }
    .btn-icon-sm {
        background: var(--an-input-bg); border: 1px solid var(--an-card-border);
        border-radius: 4px; padding: 3px 6px; font-size: 11px;
        cursor: pointer; color: var(--an-text-secondary);
    }
    .btn-icon-sm:hover { background: rgba(128,128,128,0.1); color: var(--an-text-primary); }

    /* ── Modal ── */
    .modal-overlay {
        display: none; position: fixed; inset: 0;
        background: var(--an-modal-overlay); z-index: 1000;
        align-items: center; justify-content: center; padding: 20px;
    }
    .modal-overlay.show { display: flex; }
    .modal-box {
        background: var(--an-modal-bg); border: 1px solid var(--an-modal-border);
        border-radius: 12px; padding: 24px; width: 100%; max-width: 500px;
        box-shadow: 0 12px 40px rgba(0,0,0,0.2);
    }
    .modal-title { font-size: 18px; font-weight: 700; color: var(--an-text-primary); margin-bottom: 8px; }
    .modal-sub   { font-size: 13px; color: var(--an-text-secondary); margin-bottom: 16px; }
    .modal-footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 20px; }

    /* result modal specific */
    .result-modal-box {
        max-width: 820px; width: 95vw; max-height: 90vh; overflow-y: auto;
        position: relative; padding: 32px 36px 24px;
    }
    .modal-close-btn {
        position: absolute; top: 14px; right: 18px; background: none;
        border: none; font-size: 24px; cursor: pointer; color: var(--an-text-secondary);
        line-height: 1;
    }
    .modal-close-btn:hover { color: var(--an-text-primary); }

    .result-school-header {
        text-align: center; margin-bottom: 18px; padding-bottom: 12px;
        border-bottom: 2px solid #333;
    }
    .result-school-name {
        font-size: 13px; font-weight: 700; text-transform: uppercase;
        letter-spacing: 0.4px; line-height: 1.5; color: var(--an-text-primary);
    }
    .result-info-grid { margin-bottom: 14px; }
    .result-info-row {
        display: flex; align-items: baseline; gap: 6px; margin-bottom: 6px;
        flex-wrap: wrap;
    }
    .result-label { font-size: 12px; font-weight: 700; color: var(--an-text-primary); white-space: nowrap; }
    .result-value { font-size: 12px; min-width: 100px; flex: 1; color: var(--an-text-primary); }
    .result-value.underline { border-bottom: 1px solid var(--an-text-primary); padding-bottom: 1px; }
    .result-section-title {
        font-size: 13px; font-weight: 700; text-align: center; margin: 14px 0 10px;
        text-decoration: underline; text-transform: uppercase; color: var(--an-text-primary);
    }
    .result-sub-title { font-size: 12px; font-weight: 700; margin: 10px 0 6px; color: var(--an-text-primary); }
    .result-table { width: 100%; border-collapse: collapse; font-size: 11.5px; margin-bottom: 6px; }
    .result-table th {
        background: #2c2c2c; color: #fff; padding: 6px 8px; text-align: center;
        font-size: 11px; font-weight: 600; letter-spacing: 0.3px; border: 1px solid #555;
    }
    .result-table td {
        border: 1px solid #bbb; padding: 5px 8px; vertical-align: middle;
        line-height: 1.4; color: var(--an-text-primary);
    }
    .scale-cell { font-weight: 600; white-space: nowrap; width: 140px; }
    .result-table-6col .scale-cell { width: 110px; }
    .check-cell { text-align: center; width: 60px; font-size: 15px; }
    .result-prepared-by { margin-top: 22px; font-size: 12px; line-height: 1.7; color: var(--an-text-primary); }
    .result-preparer-name { font-weight: 700; }

    /* skeleton */
    .skeleton {
        height: 40px; background: var(--an-input-bg);
        border-radius: 4px; animation: pulse 1.4s infinite;
    }
    @keyframes pulse { 0%,100%{opacity:1} 50%{opacity:0.4} }

    /* responsive */
    @media (max-width: 700px) {
        .stats-container { flex-direction: column; }
        .toolbar { flex-direction: column; align-items: flex-start; }
        .table-container th, .table-container td { padding: 8px 10px; }
    }
</style>

<div class="pg-hdr">
    <h1>Assessment Results</h1>
    <p>View, manage, and batch-process student psychological assessment outcomes.</p>
</div>

<div class="stats-container">
    <div class="stat-card" onclick="filterByStatusStat('')">
        <div class="stat-val" id="statTotal">0</div>
        <div class="stat-lbl">Total Assessed</div>
    </div>
    <div class="stat-card status-pending" onclick="filterByStatusStat('pending')">
        <div class="stat-val" id="statPending">0</div>
        <div class="stat-lbl">Pending Review</div>
    </div>
    <div class="stat-card status-ready" onclick="filterByStatusStat('ready')">
        <div class="stat-val" id="statReady">0</div>
        <div class="stat-lbl">Ready for Internship</div>
    </div>
    <div class="stat-card status-counseling" onclick="filterByStatusStat('counseling')">
        <div class="stat-val" id="statCounseling">0</div>
        <div class="stat-lbl">Needs Counseling</div>
    </div>
</div>

<div class="toolbar-wrapper">
    <div class="toolbar">
        <div class="search-box">
            <i class="fa-solid fa-magnifying-glass"></i>
            <input type="text" id="searchInput" placeholder="Search name, ID, or remarks..." onkeyup="filterResults()" />
        </div>
        <select class="filter-select" id="statusFilter" onchange="filterResults()">
            <option value="">All Statuses</option>
            <option value="pending">Pending</option>
            <option value="ready">Ready for Internship</option>
            <option value="counseling">Need Counseling</option>
        </select>
        <select class="filter-select" id="programFilter" onchange="filterResults()">
            <option value="">All Programs</option>
            <option value="BSIT">BSIT</option>
            <option value="BSIT-EnS">BSIT-EnS</option>
            <option value="ACT">ACT</option>
        </select>
        <select class="filter-select" id="yearFilter" onchange="filterResults()">
            <option value="">All Year Levels</option>
            <option value="1st Year">1st Year</option>
            <option value="2nd Year">2nd Year</option>
            <option value="3rd Year">3rd Year</option>
            <option value="4th Year">4th Year</option>
        </select>
        <button type="button" class="btn-outline" onclick="$('.advanced-filters').toggle()">
            <i class="fa-solid fa-sliders"></i> Dates
        </button>
        <button type="button" class="btn-outline" onclick="exportResults(false)">Export CSV</button>
    </div>

    <div class="advanced-filters" style="display: none;">
        <div style="display: flex; gap: 15px; align-items: center; flex-wrap: wrap;">
            <div class="form-group" style="margin:0;">
                <label>Processed From:</label>
                <input type="date" id="dateFrom" class="form-control" onchange="filterResults()" />
            </div>
            <div class="form-group" style="margin:0;">
                <label>Processed To:</label>
                <input type="date" id="dateTo" class="form-control" onchange="filterResults()" />
            </div>
            <button type="button" class="btn-link" style="margin-top:15px;" onclick="resetDateFilters()">Clear Dates</button>
        </div>
    </div>
</div>

<div id="bulkActionBar" class="bulk-action-bar" style="display: none;">
    <span id="bulkCountText">0 students selected</span>
    <div class="bulk-buttons">
        <select id="bulkStatusSelect" class="filter-select" style="background:#fff; color:#333; height:30px;">
            <option value="">-- Change Status To --</option>
            <option value="ready">Ready for Internship</option>
            <option value="counseling">Need Counseling</option>
            <option value="pending">Pending</option>
        </select>
        <button class="btn-primary" style="background:#2d8a5a; border-color:#2d8a5a;" onclick="applyBulkStatus()">Apply Status</button>
        <button class="btn-outline" style="color:#fff; border-color:#fff;" onclick="exportResults(true)">Export Selected</button>
    </div>
</div>

<div class="table-container">
    <table>
        <thead>
            <tr>
                <th style="width:40px; text-align:center;"><input type="checkbox" id="selectAllCheck" onclick="toggleSelectAll(this)" /></th>
                <th onclick="sortTable('student_name')" style="cursor:pointer;">Student <i class="fa-solid fa-sort sort-icon"></i></th>
                <th onclick="sortTable('school_id')" style="cursor:pointer;">School ID <i class="fa-solid fa-sort sort-icon"></i></th>
                <th onclick="sortTable('program')" style="cursor:pointer;">Program <i class="fa-solid fa-sort sort-icon"></i></th>
                <th onclick="sortTable('status')" style="cursor:pointer;">Status <i class="fa-solid fa-sort sort-icon"></i></th>
                <th>Processed By</th>
                <th onclick="sortTable('processed_at')" style="cursor:pointer;">Processed At <i class="fa-solid fa-sort sort-icon"></i></th>
                <th>Remarks</th>
                <th style="text-align:center;">Actions</th>
            </tr>
        </thead>
        <tbody id="resultsBody">
            <tr><td colspan="9"><div class="skeleton"></div></td></tr>
        </tbody>
    </table>
</div>

<!-- Update Modal -->
<div class="modal-overlay" id="updateModal">
    <div class="modal-box">
        <div class="modal-title">Update Assessment</div>
        <div class="modal-sub" id="modalStudentInfo"></div>
        <input type="hidden" id="updateSchoolId" />
        <div class="form-group">
            <label>Status</label>
            <select class="form-control filter-select" id="updateStatus" style="width:100%;">
                <option value="pending">Pending</option>
                <option value="ready">Ready for Internship</option>
                <option value="counseling">Need Counseling</option>
            </select>
        </div>
        <div class="form-group">
            <label>Remarks</label>
            <textarea class="form-control" id="updateRemarks" rows="3" style="width:100%; background: var(--an-input-bg); color: var(--an-text-primary); border:1px solid var(--an-card-border);"></textarea>
        </div>
        <div class="modal-footer">
            <button class="btn-outline" onclick="closeModal('updateModal')">Cancel</button>
            <button class="btn-primary" onclick="saveUpdate()">Save Changes</button>
        </div>
    </div>
</div>

<!-- EQ / Personality Modal -->
<div class="modal-overlay" id="eqModal">
    <div class="modal-box result-modal-box">
        <button class="modal-close-btn" onclick="closeModal('eqModal')">&times;</button>
        <div class="result-school-header">
            <div class="result-school-name">SOUTHERN PHILIPPINES AGRI-BUSINESS AND<br>MARINE AND AQUATIC SCHOOL OF TECHNOLOGY</div>
        </div>
        <div class="result-info-grid">
            <div class="result-info-row">
                <span class="result-label">Name:</span>
                <span class="result-value underline" id="eqStudentName"></span>
                <span class="result-label">Course &amp; Year:</span>
                <span class="result-value underline" id="eqCourseYear"></span>
            </div>
            <div class="result-info-row">
                <span class="result-label">Test Date:</span>
                <span class="result-value underline" id="eqTestDate"></span>
                <span class="result-label">Name of Test:</span>
                <span class="result-value underline">Bar-On EQ-i:YV</span>
            </div>
        </div>
        <div class="result-section-title">Emotional Intelligence Test Result</div>
        <table class="result-table">
            <thead>
                <tr><th>SCALE</th><th>DESCRIPTION</th><th>LOW</th><th>AVERAGE</th><th>HIGH</th></tr>
            </thead>
            <tbody>
                <tr><td class="scale-cell">Intrapersonal Scale</td><td>These individuals understand their emotions...</td><td class="check-cell" id="eq_intra_low"></td><td class="check-cell" id="eq_intra_avg"></td><td class="check-cell" id="eq_intra_high"></td></tr>
                <tr><td class="scale-cell">Interpersonal Scale</td><td>These individuals are likely to have satisfying...</td><td class="check-cell" id="eq_inter_low"></td><td class="check-cell" id="eq_inter_avg"></td><td class="check-cell" id="eq_inter_high"></td></tr>
                <tr><td class="scale-cell">Stress Management Scale</td><td>These individuals are generally calm...</td><td class="check-cell" id="eq_stress_low"></td><td class="check-cell" id="eq_stress_avg"></td><td class="check-cell" id="eq_stress_high"></td></tr>
                <tr><td class="scale-cell">Adaptability Scale</td><td>These individuals are flexible...</td><td class="check-cell" id="eq_adapt_low"></td><td class="check-cell" id="eq_adapt_avg"></td><td class="check-cell" id="eq_adapt_high"></td></tr>
                <tr><td class="scale-cell">Total EQ</td><td>These individuals are generally effective...</td><td class="check-cell" id="eq_total_low"></td><td class="check-cell" id="eq_total_avg"></td><td class="check-cell" id="eq_total_high"></td></tr>
                <tr><td class="scale-cell">General Mood Scale</td><td>These individuals are optimistic...</td><td class="check-cell" id="eq_mood_low"></td><td class="check-cell" id="eq_mood_avg"></td><td class="check-cell" id="eq_mood_high"></td></tr>
                <tr><td class="scale-cell">Positive Impression Scale</td><td>These individuals may be attempting...</td><td class="check-cell" id="eq_pos_low"></td><td class="check-cell" id="eq_pos_avg"></td><td class="check-cell" id="eq_pos_high"></td></tr>
            </tbody>
        </table>

        <div class="result-info-grid" style="margin-top:28px;">
            <div class="result-info-row">
                <span class="result-label">Name:</span>
                <span class="result-value underline" id="pStudentName"></span>
                <span class="result-label">Course &amp; Year:</span>
                <span class="result-value underline" id="pCourseYear"></span>
            </div>
            <div class="result-info-row">
                <span class="result-label">Test Date:</span>
                <span class="result-value underline" id="pTestDate"></span>
                <span class="result-label">Name of Test:</span>
                <span class="result-value underline">Manchester Personality Questionnaire</span>
            </div>
        </div>
        <div class="result-section-title">Personality Test Result</div>
        <div class="result-sub-title">Primary Dimensions</div>
        <table class="result-table result-table-6col">
            <thead>
                <tr><th>SCALE</th><th>LEFT DESCRIPTION</th><th>LOW</th><th>AVERAGE</th><th>HIGH</th><th>RIGHT DESCRIPTION</th></tr>
            </thead>
            <tbody id="primaryDimsBody"></tbody>
        </table>
        <div class="result-sub-title" style="margin-top:18px;">Big Five Factors</div>
        <table class="result-table result-table-6col">
            <thead>
                <tr><th>SCALE</th><th>LEFT DESCRIPTION</th><th>LOW</th><th>AVERAGE</th><th>HIGH</th><th>RIGHT DESCRIPTION</th></tr>
            </thead>
            <tbody id="bigFiveBody"></tbody>
        </table>
        <div class="result-prepared-by">
            <div>Prepared by:</div>
            <div class="result-preparer-name">MARGARET E. DEPALUBOS, RPm</div>
            <div>School Psychometrician</div>
            <div>Lic. No.: 0027971</div>
        </div>
        <div class="modal-footer" style="margin-top:20px;">
            <button class="btn-outline" onclick="closeModal('eqModal')">Close</button>
        </div>
    </div>
</div>

<!-- Mental Ability Modal -->
<div class="modal-overlay" id="mentalModal">
    <div class="modal-box result-modal-box">
        <button class="modal-close-btn" onclick="closeModal('mentalModal')">&times;</button>
        <div class="result-school-header">
            <div class="result-school-name">SOUTHERN PHILIPPINES AGRI-BUSINESS AND<br>MARINE AND AQUATIC SCHOOL OF TECHNOLOGY</div>
        </div>
        <div class="result-info-grid">
            <div class="result-info-row">
                <span class="result-label">Name:</span>
                <span class="result-value underline" id="maStudentName"></span>
                <span class="result-label">Course &amp; Year:</span>
                <span class="result-value underline" id="maCourseYear"></span>
            </div>
            <div class="result-info-row">
                <span class="result-label">Test Date:</span>
                <span class="result-value underline" id="maTestDate"></span>
            </div>
        </div>
        <div class="result-section-title">MENTAL ABILITY TEST RESULT</div>
        <table class="result-table">
            <thead>
                <tr><th>RAW SCORE</th><th>PERCENTILE</th><th>VERBAL INTERPRETATION</th></tr>
            </thead>
            <tbody>
                <tr>
                    <td class="check-cell" id="ma_raw"></td>
                    <td class="check-cell" id="ma_percentile"></td>
                    <td class="check-cell" id="ma_verbal"></td>
                </tr>
            </tbody>
        </table>
        <div class="result-prepared-by">
            <div>Prepared by:</div>
            <div class="result-preparer-name">MARGARET E. DEPALUBOS, RPm</div>
            <div>School Psychometrician</div>
            <div>Lic. No.: 0027971</div>
        </div>
        <div class="modal-footer" style="margin-top:20px;">
            <button class="btn-outline" onclick="closeModal('mentalModal')">Close</button>
        </div>
    </div>
</div>

<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
<script>
    // ── Global state ──────────────────────────────────────────────────────
    var primaryDimensions = [
        { scale: 'Originality', left: 'Implements ideas and changes', right: 'Originates action, invents things', col: 'pd_originality' },
        { scale: 'Rule Consciousness', left: 'Keeps to rules, reduces risks', right: 'Challenges assumptions, takes risks', col: 'pd_rule_consciousness' },
        { scale: 'Openness to Change', left: 'Practical, grounded, task oriented', right: 'Imaginative, change oriented, experimental', col: 'pd_openness_to_change' },
        { scale: 'Assertiveness', left: 'Holds back ideas, gives way to others', right: 'Assertive, persuasive, convincing', col: 'pd_assertiveness' },
        { scale: 'Social Confidence', left: 'Less comfortable in social situations', right: 'Fits in quickly, interacts effectively', col: 'pd_social_confidence' },
        { scale: 'Empathy', left: 'Individualistic, self-reliant', right: 'Supportive, sensitive, considerate', col: 'pd_empathy' },
        { scale: 'Communicativeness', left: 'Reserved, quiet, distant from people', right: 'Communicative, open, expressive', col: 'pd_communicativeness' },
        { scale: 'Independence', left: 'Sociable, group oriented', right: 'Self-contained, works well alone', col: 'pd_independence' },
        { scale: 'Rationality', left: 'Intuitive, spontaneous', right: 'Logical, reflective, systematic', col: 'pd_rationality' },
        { scale: 'Competitiveness', left: 'Accommodating, less committed to career', right: 'Committed to career, contesting', col: 'pd_competitiveness' },
        { scale: 'Conscientiousness', left: 'Radical, challenging, expedient', right: 'Conscientious, preserving', col: 'pd_conscientiousness' },
        { scale: 'Perfectionism', left: 'Less methodical, less detail oriented', right: 'Quality driven, detail oriented, methodical', col: 'pd_perfectionism' },
        { scale: 'Decisiveness', left: 'Cautious, slower to take initiative', right: 'Decisive, controlling', col: 'pd_decisiveness' },
        { scale: 'Apprehension', left: 'Calm, relaxed', right: 'Apprehensive, worried', col: 'pd_apprehension' }
    ];

    var bigFiveFactors = [
        { scale: 'Creativity', left: 'Adaptive, pragmatic, implementation focused', right: 'Innovative, change oriented, nonconformist', col: 'bf_creativity' },
        { scale: 'Agreeableness', left: 'Individualistic, self-reliant, independent', right: 'Participative, rational, team player', col: 'bf_agreeableness' },
        { scale: 'Achievement', left: 'Accommodating, expedient', right: 'Quality driven, achieving, conscientious', col: 'bf_achievement' },
        { scale: 'Extroversion', left: 'Reserved, socially inhibited, introvert', right: 'Communicative, outgoing, extrovert', col: 'bf_extroversion' },
        { scale: 'Resilience', left: 'Apprehensive, worried, anxious', right: 'Calm, stable, decisive', col: 'bf_resilience' }
    ];

    var allResults = [];
    var activeSortColumn = '';
    var isAscending = true;

    $(function () {
        buildDimensionRows('primaryDimsBody', primaryDimensions, 'pd');
        buildDimensionRows('bigFiveBody', bigFiveFactors, 'bf');
        loadResults();
    });

    function buildDimensionRows(tbodyId, dims, prefix) {
        var html = '';
        dims.forEach(function (d, i) {
            var key = prefix + '_' + i;
            html += '<tr>' +
                '<td class="scale-cell">' + d.scale + '</td>' +
                '<td>' + d.left + '</td>' +
                '<td class="check-cell" id="' + key + '_low"></td>' +
                '<td class="check-cell" id="' + key + '_avg"></td>' +
                '<td class="check-cell" id="' + key + '_high"></td>' +
                '<td>' + d.right + '</td>' +
                '</tr>';
        });
        $('#' + tbodyId).html(html);
    }

    function loadResults() {
        $.ajax({
            type: 'POST',
            url: 'Analysis.aspx/GetAllResults',
            contentType: 'application/json',
            success: function (r) {
                allResults = r.d || [];
                calculateStatistics(allResults);
                filterResults();
            },
            error: function (xhr, status, error) {
                alert('Failed to load data. Status: ' + status + ', Error: ' + error);
            }
        });
    }

    function calculateStatistics(data) {
        var total = data.length;
        var pending = data.filter(function (x) { return x.status === 'pending'; }).length;
        var ready = data.filter(function (x) { return x.status === 'ready'; }).length;
        var counseling = data.filter(function (x) { return x.status === 'counseling'; }).length;

        $('#statTotal').text(total);
        $('#statPending').text(pending);
        $('#statReady').text(ready);
        $('#statCounseling').text(counseling);
    }

    function filterByStatusStat(statusValue) {
        $('#statusFilter').val(statusValue);
        filterResults();
    }

    function resetDateFilters() {
        $('#dateFrom').val('');
        $('#dateTo').val('');
        filterResults();
    }

    function filterResults() {
        var search = $('#searchInput').val().toLowerCase();
        var status = $('#statusFilter').val();
        var program = $('#programFilter').val();
        var yearLevel = $('#yearFilter').val();
        var dFrom = $('#dateFrom').val() ? new Date($('#dateFrom').val()) : null;
        var dTo = $('#dateTo').val() ? new Date($('#dateTo').val()) : null;

        if (dTo) dTo.setHours(23, 59, 59, 999);

        var filtered = allResults.filter(function (r) {
            var matchesSearch = !search ||
                (r.student_name || '').toLowerCase().includes(search) ||
                (r.school_id || '').toLowerCase().includes(search) ||
                (r.remarks && r.remarks.toLowerCase().includes(search));

            var matchesStatus = !status || r.status === status;
            var matchesProgram = !program || r.program === program;
            var matchesYear = !yearLevel || (r.course_year && r.course_year.includes(yearLevel));

            var matchesDate = true;
            if (r.processed_at && (dFrom || dTo)) {
                var procDate = new Date(r.processed_at);
                if (dFrom && procDate < dFrom) matchesDate = false;
                if (dTo && procDate > dTo) matchesDate = false;
            } else if (!r.processed_at && (dFrom || dTo)) {
                matchesDate = false;
            }

            return matchesSearch && matchesStatus && matchesProgram && matchesYear && matchesDate;
        });

        renderTable(filtered);
    }

    function sortTable(columnName) {
        if (activeSortColumn === columnName) {
            isAscending = !isAscending;
        } else {
            activeSortColumn = columnName;
            isAscending = true;
        }

        allResults.sort(function (a, b) {
            var valA = (a[columnName] || '').toString().toLowerCase();
            var valB = (b[columnName] || '').toString().toLowerCase();

            if (columnName === 'processed_at') {
                valA = a.processed_at ? new Date(a.processed_at) : new Date(0);
                valB = b.processed_at ? new Date(b.processed_at) : new Date(0);
            }

            if (valA < valB) return isAscending ? -1 : 1;
            if (valA > valB) return isAscending ? 1 : -1;
            return 0;
        });

        filterResults();
    }

    function renderTable(results) {
        $('#selectAllCheck').prop('checked', false);
        updateBulkActionBar();

        if (!results || results.length === 0) {
            $('#resultsBody').html('<tr><td colspan="9" style="text-align:center;padding:20px;">No records found.</td></tr>');
            return;
        }
        var html = '';
        results.forEach(function (r) {
            var badge = r.status === 'ready' ? 'badge-approved' : (r.status === 'counseling' ? 'badge-rejected' : 'badge-pending');
            var statusText = r.status === 'ready' ? 'Ready for Internship' : (r.status === 'counseling' ? 'Need Counseling' : 'Pending');
            var sid = escapeHtml(r.school_id);
            var sname = escapeHtml(r.student_name);

            html += '<tr>' +
                '<td style="text-align:center;"><input type="checkbox" class="row-checkbox" data-id="' + sid + '" onclick="updateBulkActionBar()" /></td>' +
                '<td><strong>' + sname + '</strong></td>' +
                '<td>' + sid + '</td>' +
                '<td>' + escapeHtml(r.program) + '</td>' +
                '<td><span class="badge ' + badge + '">' + statusText + '</span></td>' +
                '<td>' + escapeHtml(r.processed_by || '—') + '</td>' +
                '<td>' + escapeHtml(r.processed_at || '—') + '</td>' +
                '<td>' + escapeHtml(r.remarks || '—') + '</td>' +
                '<td>' +
                '  <button type="button" class="btn-view-toggle" onclick="toggleViewBtns(this, \'' + sid + '\')">👁 View</button>' +
                '  <div class="view-sub-btns" style="display:none;">' +
                '    <button type="button" class="btn-view-eq" onclick="openEqModal(\'' + sid + '\')">EQ / Personality</button>' +
                '    <button type="button" class="btn-view-mental" onclick="openMentalModal(\'' + sid + '\')">Mental Ability</button>' +
                '    <button type="button" class="btn-primary" style="margin-top:6px;" onclick="openUpdateModal(\'' + sname + '\',\'' + sid + '\',\'' + r.status + '\',\'' + escapeHtml(r.remarks || '') + '\')">Update Status</button>' +
                '    <div class="utility-row-btns">' +
                '       <button type="button" class="btn-icon-sm" onclick="triggerEmailAction(\'' + sid + '\')"><i class="fa-solid fa-envelope"></i> Email</button>' +
                '       <button type="button" class="btn-icon-sm" onclick="triggerScheduleAction(\'' + sid + '\')"><i class="fa-solid fa-calendar-days"></i> Schedule</button>' +
                '       <button type="button" class="btn-icon-sm" onclick="triggerPrintRow(\'' + sid + '\')"><i class="fa-solid fa-print"></i> Print</button>' +
                '    </div>' +
                '  </div>' +
                '</td>' +
                '</tr>';
        });
        $('#resultsBody').html(html);
    }

    function toggleViewBtns(btn, schoolId) {
        var subBtns = $(btn).next('.view-sub-btns');
        var isVisible = subBtns.is(':visible');
        $('.view-sub-btns').hide();
        $('.btn-view-toggle').text('👁 View');
        if (!isVisible) {
            subBtns.show();
            $(btn).text('✕ Close');
        }
    }

    function toggleSelectAll(masterCanvas) {
        $('.row-checkbox').prop('checked', $(masterCanvas).is(':checked'));
        updateBulkActionBar();
    }

    function updateBulkActionBar() {
        var count = $('.row-checkbox:checked').length;
        if (count > 0) {
            $('#bulkCountText').text(count + ' student(s) selected');
            $('#bulkActionBar').slideDown(150);
        } else {
            $('#bulkActionBar').slideUp(150);
        }
    }

    function applyBulkStatus() {
        var targetStatus = $('#bulkStatusSelect').val();
        if (!targetStatus) { alert('Please select a valid target status.'); return; }
        var ids = $('.row-checkbox:checked').map(function () { return $(this).attr('data-id'); }).get();
        if (!ids.length) return;
        if (!confirm('Update ' + ids.length + ' students?')) return;

        $.ajax({
            type: 'POST',
            url: 'Analysis.aspx/BatchUpdateAssessment',
            data: JSON.stringify({ schoolIds: ids, status: targetStatus }),
            contentType: 'application/json',
            success: function (r) { alert('Batch update complete'); loadResults(); },
            error: function () { alert('Batch update failed'); }
        });
    }

    function triggerEmailAction(sid) { alert('Email triggered for ' + sid); }
    function triggerScheduleAction(sid) { alert('Schedule for ' + sid); }
    function triggerPrintRow(sid) { window.print(); }

    function openEqModal(schoolId) {
        $.ajax({
            type: 'POST',
            url: 'Analysis.aspx/GetEqResult',
            data: JSON.stringify({ schoolId: schoolId }),
            contentType: 'application/json',
            success: function (r) {
                var d = r.d;
                $('#eqStudentName').text(d.student_name || '');
                $('#eqCourseYear').text(d.course_year || '');
                $('#eqTestDate').text(d.eq_test_date || '');
                $('#pStudentName').text(d.student_name || '');
                $('#pCourseYear').text(d.course_year || '');
                $('#pTestDate').text(d.personality_test_date || '');
                fillCheck('eq_intra', d.eq_intra);
                fillCheck('eq_inter', d.eq_inter);
                fillCheck('eq_stress', d.eq_stress);
                fillCheck('eq_adapt', d.eq_adapt);
                fillCheck('eq_total', d.eq_total);
                fillCheck('eq_mood', d.eq_mood);
                fillCheck('eq_pos', d.eq_pos);
                primaryDimensions.forEach(function (dim, i) { fillCheck('pd_' + i, d[dim.col]); });
                bigFiveFactors.forEach(function (dim, i) { fillCheck('bf_' + i, d[dim.col]); });
                openModal('eqModal');
            },
            error: function () { alert('Failed to load EQ result'); }
        });
    }

    function openMentalModal(schoolId) {
        $.ajax({
            type: 'POST',
            url: 'Analysis.aspx/GetMentalAbilityResult',
            data: JSON.stringify({ schoolId: schoolId }),
            contentType: 'application/json',
            success: function (r) {
                var d = r.d;
                $('#maStudentName').text(d.student_name || '');
                $('#maCourseYear').text(d.course_year || '');
                $('#maTestDate').text(d.test_date || '');
                $('#ma_raw').text(d.raw_score || '');
                $('#ma_percentile').text(d.percentile || '');
                $('#ma_verbal').text(d.verbal_interpretation || '');
                openModal('mentalModal');
            },
            error: function () { alert('Failed to load Mental Ability result'); }
        });
    }

    function fillCheck(prefix, level) {
        $('#' + prefix + '_low, #' + prefix + '_avg, #' + prefix + '_high').text('');
        if (level === 'low') $('#' + prefix + '_low').text('✔');
        if (level === 'average') $('#' + prefix + '_avg').text('✔');
        if (level === 'high') $('#' + prefix + '_high').text('✔');
    }

    function openUpdateModal(name, schoolId, status, remarks) {
        $('#modalStudentInfo').text('Student: ' + name + ' (' + schoolId + ')');
        $('#updateSchoolId').val(schoolId);
        $('#updateStatus').val(status);
        $('#updateRemarks').val(remarks);
        openModal('updateModal');
    }

    function saveUpdate() {
        var schoolId = $('#updateSchoolId').val();
        var status = $('#updateStatus').val();
        var remarks = $('#updateRemarks').val();
        $.ajax({
            type: 'POST',
            url: 'Analysis.aspx/UpdateAssessment',
            data: JSON.stringify({ schoolId: schoolId, status: status, remarks: remarks }),
            contentType: 'application/json',
            success: function (r) {
                if (r.d.success) {
                    alert('Assessment updated!');
                    closeModal('updateModal');
                    loadResults();
                } else { alert(r.d.error || 'Update failed'); }
            },
            error: function () { alert('Server error'); }
        });
    }

    function exportResults(selectedOnly) {
        var csv = "Student Name,School ID,Program,Status,Processed By,Processed At,Remarks\n";
        var targets = selectedOnly ? $('.row-checkbox:checked').closest('tr') : $('#resultsBody tr');
        if (targets.length === 0 || (targets.length === 1 && $(targets[0]).find('td').length <= 1)) {
            alert('No records to export.');
            return;
        }
        targets.each(function () {
            var cells = $(this).find('td');
            if (cells.length > 1) {
                var row = [
                    cells.eq(1).text().trim(),
                    cells.eq(2).text().trim(),
                    cells.eq(3).text().trim(),
                    cells.eq(4).text().trim(),
                    cells.eq(5).text().trim(),
                    cells.eq(6).text().trim(),
                    cells.eq(7).text().trim()
                ];
                csv += row.map(function (c) { return '"' + c.replace(/"/g, '""') + '"'; }).join(',') + '\n';
            }
        });
        var blob = new Blob(["\uFEFF" + csv], { type: "text/csv" });
        var link = document.createElement('a');
        link.href = URL.createObjectURL(blob);
        link.download = selectedOnly ? "selected_assessment_results.csv" : "all_assessment_results.csv";
        link.click();
        URL.revokeObjectURL(link.href);
    }

    function escapeHtml(text) { return text ? text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#039;") : ''; }
    function openModal(id) { $('#' + id).fadeIn(150).css('display', 'flex'); }
    function closeModal(id) { $('#' + id).fadeOut(150); }
</script>
</asp:Content>