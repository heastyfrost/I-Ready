<%@ Page Language="C#" MasterPageFile="~/Guidance/Master/GuidanceMaster.Master" AutoEventWireup="true" CodeBehind="EncodeScores.aspx.cs" Inherits="Iready.Guidance.Pages.EncodeScores" %>


<asp:Content ID="Content1" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    Encode Scores
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<style>
    /* ══════════════════════════════════════════════════════════════
       PAGE‑SPECIFIC THEME VARIABLES (no master overrides)
    ══════════════════════════════════════════════════════════════ */
    :root {
        --enc-card-bg:   var(--panel-bg);           /* from master */
        --enc-border:    var(--border-color);
        --enc-input-bg:  rgba(0,0,0,0.03);
        --enc-input-bg-disabled: rgba(0,0,0,0.05);
        --enc-row-hover: rgba(0,0,0,0.02);
        --enc-accent:    #6366f1;
        --enc-pill-bg:   #eff6ff;
        --enc-pill-border: #bfdbfe;
        --enc-pill-text: #1d4ed8;
        --enc-step-bg:   #1a1a2e;
        --enc-step-text: #ffffff;
        --enc-btn-primary-bg: #1a1a2e;
        --enc-btn-primary-text: #fff;
        --enc-table-header-bg: #1a1a1a;
        --enc-table-header-text: #fff;
        --enc-class-ready-bg: #f0fdf4;
        --enc-class-ready-border: #86efac;
        --enc-class-needs-bg: #fff1f2;
        --enc-class-needs-border: #fca5a5;
        --enc-toast-success-bg: #dcfce7;
        --enc-toast-success-color: #166534;
        --enc-toast-error-bg: #fee2e2;
        --enc-toast-error-color: #991b1b;
    }

    [data-theme="dark"] {
        --enc-input-bg:  rgba(255,255,255,0.05);
        --enc-input-bg-disabled: rgba(255,255,255,0.03);
        --enc-row-hover: rgba(255,255,255,0.05);
        --enc-accent:    #818cf8;
        --enc-pill-bg:   #1e293b;
        --enc-pill-border: #334155;
        --enc-pill-text: #93c5fd;
        --enc-step-bg:   #ffffff;
        --enc-step-text: #1a1a2e;
        --enc-btn-primary-bg: #ffffff;
        --enc-btn-primary-text: #1a1a2e;
        --enc-table-header-bg: #0f172a;
        --enc-table-header-text: #e2e8f0;
        --enc-class-ready-bg: #064e3b;
        --enc-class-ready-border: #10b981;
        --enc-class-needs-bg: #7f1d1d;
        --enc-class-needs-border: #ef4444;
        --enc-toast-success-bg: #064e3b;
        --enc-toast-success-color: #6ee7b7;
        --enc-toast-error-bg: #7f1d1d;
        --enc-toast-error-color: #fca5a5;
    }

    /* ══════════════════════════════════════════════════════════════
       LAYOUT & TYPOGRAPHY
    ══════════════════════════════════════════════════════════════ */
    .pg-hdr { margin-bottom: 24px; }
    .pg-hdr h1 { font-size: 24px; margin: 0 0 4px 0; font-weight: 600; color: var(--text-primary); }
    .pg-hdr p  { color: var(--ink70); margin: 0; font-size: 14px; }

    .enc-card {
        background: var(--enc-card-bg);
        border: 1px solid var(--enc-border);
        border-radius: 14px;
        padding: 22px 24px;
        box-shadow: 0 1px 3px rgba(0,0,0,.05);
        margin-bottom: 20px;
    }
    .enc-card-title {
        font-size: 13px;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: .5px;
        color: var(--ink70);
        margin: 0 0 18px 0;
        padding-bottom: 12px;
        border-bottom: 1px solid var(--enc-border);
        display: flex;
        align-items: center;
        gap: 8px;
    }
    .enc-card-title .step-badge {
        background: var(--enc-step-bg);
        color: var(--enc-step-text);
        border-radius: 99px;
        font-size: 11px;
        font-weight: 700;
        padding: 2px 9px;
        letter-spacing: 0;
        text-transform: none;
    }

    /* ── Form elements ───────────────────────────────── */
    .form-row {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
        gap: 16px;
        margin-bottom: 16px;
    }
    .form-row.cols-2 { grid-template-columns: 1fr 1fr; }
    .form-row.cols-3 { grid-template-columns: 1fr 1fr 1fr; }

    .form-group { display: flex; flex-direction: column; gap: 6px; }
    .form-group label {
        font-size: 11px; font-weight: 700;
        color: var(--ink70); text-transform: uppercase; letter-spacing: .05em;
    }
    .form-control {
        background: var(--enc-input-bg);
        border: 1px solid var(--enc-border);
        border-radius: 8px;
        padding: 9px 12px;
        font-size: 14px;
        width: 100%;
        box-sizing: border-box;
        color: var(--ink);
        transition: border-color .15s, box-shadow .15s;
    }
    .form-control:focus  { outline: none; border-color: var(--enc-accent); box-shadow: 0 0 0 3px rgba(99,102,241,.1); }
    .form-control:disabled { background: var(--enc-input-bg-disabled); color: var(--ink40); cursor: not-allowed; }
    textarea.form-control { resize: vertical; }

    /* ── Student search ──────────────────────────────── */
    .search-wrap       { position: relative; }
    .ac-dropdown {
        position: absolute; top: calc(100% + 4px); left: 0; right: 0;
        background: var(--enc-card-bg);
        border: 1px solid var(--enc-border);
        border-radius: 10px;
        z-index: 300;
        display: none;
        max-height: 220px;
        overflow-y: auto;
        box-shadow: 0 8px 24px rgba(0,0,0,.1);
    }
    .ac-dropdown.open  { display: block; }
    .ac-item {
        padding: 10px 14px; cursor: pointer;
        border-bottom: 1px solid var(--enc-border);
        font-size: 14px;
        color: var(--ink);
    }
    .ac-item:last-child { border-bottom: none; }
    .ac-item:hover      { background: var(--enc-row-hover); }
    .ac-item .ac-meta   { font-size: 12px; color: var(--ink70); margin-top: 1px; }

    .selected-pill {
        display: inline-flex; align-items: center; gap: 8px;
        background: var(--enc-pill-bg); border: 1px solid var(--enc-pill-border);
        border-radius: 99px; padding: 6px 14px; margin-top: 8px;
        font-size: 13px; font-weight: 600; color: var(--enc-pill-text);
    }
    .selected-pill button {
        background: none; border: none; cursor: pointer;
        color: var(--enc-pill-text); font-size: 16px; line-height: 1; padding: 0;
        opacity: 0.7;
    }
    .selected-pill button:hover { opacity: 1; }

    /* ── Score table ─────────────────────────────────── */
    .score-section-label {
        font-size: 13px; font-weight: 700; color: var(--ink);
        margin: 0 0 10px 0;
        display: flex; align-items: center; gap: 8px;
    }
    .score-section-label span {
        font-size: 11px; font-weight: 500; color: var(--ink70);
        background: var(--enc-input-bg-disabled); border-radius: 6px; padding: 2px 8px;
    }
    .score-sep { border: none; border-top: 1px solid var(--enc-border); margin: 20px 0; }

    .score-table        { width: 100%; border-collapse: collapse; font-size: 13px; }
    .score-table th {
        background: var(--enc-table-header-bg); color: var(--enc-table-header-text);
        padding: 9px 14px; text-align: left;
        font-size: 11px; font-weight: 700;
        text-transform: uppercase; letter-spacing: .4px;
    }
    .score-table th:first-child { border-radius: 8px 0 0 0; }
    .score-table th:last-child  { border-radius: 0 8px 0 0; }
    .score-table td {
        padding: 9px 14px;
        border-bottom: 1px solid var(--enc-border);
        vertical-align: middle;
        color: var(--ink);
    }
    .score-table tr:last-child td { border-bottom: none; }
    .score-table tr:hover td      { background: var(--enc-row-hover); }

    .score-input {
        width: 80px; padding: 7px 10px;
        border: 1px solid var(--enc-border);
        border-radius: 7px; font-size: 14px;
        text-align: center; background: var(--enc-input-bg);
        color: var(--ink);
        transition: border-color .15s;
    }
    .score-input:focus { outline: none; border-color: var(--enc-accent); background: var(--enc-card-bg); }

    /* ── Badges (unchanged – semantic colours are fine) ── */
    .badge {
        display: inline-block; padding: 3px 11px;
        border-radius: 99px; font-size: 12px; font-weight: 600;
        white-space: nowrap;
    }
    .badge-pending   { background: #f3f4f6; color: #6b7280; }
    .badge-superior  { background: #ede9fe; color: #5b21b6; }
    .badge-above     { background: #dbeafe; color: #1d4ed8; }
    .badge-average   { background: #dcfce7; color: #15803d; }
    .badge-below     { background: #fef3c7; color: #92400e; }
    .badge-impaired  { background: #fee2e2; color: #991b1b; }

    /* ── Classification banner ───────────────────────── */
    .class-banner {
        display: none;
        border-radius: 12px;
        padding: 18px 22px;
        margin-bottom: 20px;
        border: 1.5px solid transparent;
    }
    .class-banner.ready {
        background: var(--enc-class-ready-bg); border-color: var(--enc-class-ready-border);
    }
    .class-banner.needs {
        background: var(--enc-class-needs-bg); border-color: var(--enc-class-needs-border);
    }
    .class-banner-top {
        display: flex; align-items: center; gap: 10px;
        font-size: 16px; font-weight: 700; margin-bottom: 4px;
    }
    .class-banner.ready .class-banner-top { color: #15803d; }
    .class-banner.needs .class-banner-top { color: #b91c1c; }
    .class-banner-sub { font-size: 13px; color: var(--ink70); line-height: 1.5; }

    /* ── Norm reference ──────────────────────────────── */
    .norm-toggle {
        font-size: 12px; font-weight: 600; color: var(--ink70);
        cursor: pointer; display: inline-flex; align-items: center; gap: 6px;
        background: none; border: none; padding: 0; margin-bottom: 14px;
    }
    .norm-toggle:hover { color: var(--ink); }
    .norm-table { width: 100%; border-collapse: collapse; font-size: 12px; }
    .norm-table th { background: var(--enc-input-bg-disabled); color: var(--ink); padding: 7px 12px; text-align: left; font-weight: 600; }
    .norm-table td { padding: 6px 12px; border-bottom: 1px solid var(--enc-border); color: var(--ink); }
    .norm-table tr:last-child td { border-bottom: none; }
    .norm-table tr.pass td { background: var(--enc-class-ready-bg); font-weight: 600; color: #15803d; }

    /* ── Buttons ─────────────────────────────────────── */
    .btn-row   { display: flex; gap: 10px; flex-wrap: wrap; margin-top: 18px; }
    .btn {
        padding: 10px 22px; border-radius: 8px; font-size: 14px;
        font-weight: 600; cursor: pointer; border: 1px solid var(--enc-border);
        background: var(--enc-card-bg); color: var(--ink);
        transition: background .15s;
    }
    .btn:hover            { background: var(--enc-row-hover); }
    .btn-primary          { background: var(--enc-btn-primary-bg); color: var(--enc-btn-primary-text); border-color: var(--enc-btn-primary-bg); }
    .btn-primary:hover    { opacity: 0.9; }
    .btn-primary:disabled { background: #9ca3af; border-color: #9ca3af; color: #fff; cursor: not-allowed; }

    /* ── Toast ───────────────────────────────────────── */
    #encToast {
        position: fixed; bottom: 24px; right: 24px;
        padding: 13px 20px; border-radius: 10px; font-size: 14px;
        font-weight: 500; z-index: 9999; display: none;
        box-shadow: 0 4px 20px rgba(0,0,0,.12);
        max-width: 340px;
        color: var(--ink);
    }
    #encToast.show    { display: block; }
    #encToast.success { background: var(--enc-toast-success-bg); color: var(--enc-toast-success-color); border-left: 4px solid #16a34a; }
    #encToast.error   { background: var(--enc-toast-error-bg); color: var(--enc-toast-error-color); border-left: 4px solid #dc2626; }

    /* ── Responsive ──────────────────────────────────── */
    @media (max-width: 700px) {
        .form-row.cols-2, .form-row.cols-3 { grid-template-columns: 1fr; }
        .score-input { width: 70px; }
        .enc-card    { padding: 16px; }
        .score-table th, .score-table td { padding: 8px 10px; }
    }
</style>

<!-- ── Page Header ──────────────────────────────────────────────── -->
<div class="pg-hdr">
    <h1>Encode Scores</h1>
    <p>Enter raw scores from paper answer sheets — classification is applied automatically.</p>
</div>

<!-- ══════════════════════════════════════════════════════════════
     STEP 1 — SELECT STUDENT
════════════════════════════════════════════════════════════════ -->
<div class="enc-card">
    <div class="enc-card-title">
        <span class="step-badge">1</span> Select Student
    </div>

    <div class="form-row cols-3">
        <div class="form-group" style="grid-column: span 2;">
            <label>Student Name or School ID</label>
            <div class="search-wrap">
                <input type="text" class="form-control" id="studentSearch"
                       placeholder="Type to search…" autocomplete="off" />
                <div class="ac-dropdown" id="acDropdown"></div>
            </div>
            <div id="selectedPill" style="display:none;">
                <span class="selected-pill">
                    <span id="pillName"></span>
                    <button type="button" onclick="clearStudent()" title="Remove">✕</button>
                </span>
            </div>
        </div>
        <div class="form-group">
            <label>School ID</label>
            <input type="text" class="form-control" id="schoolId" disabled placeholder="Auto-filled" />
        </div>
    </div>

    <div class="form-row cols-2">
        <div class="form-group">
            <label>Program</label>
            <input type="text" class="form-control" id="studentProgram" disabled placeholder="Auto-filled" />
        </div>
        <div class="form-group">
            <label>Year Level</label>
            <input type="text" class="form-control" id="studentYear" disabled placeholder="Auto-filled" />
        </div>
    </div>
</div>

<!-- ══════════════════════════════════════════════════════════════
     STEP 2 — ENCODE SCORES
════════════════════════════════════════════════════════════════ -->
<div class="enc-card">
    <div class="enc-card-title">
        <span class="step-badge">2</span> Encode Raw Scores
    </div>

    <!-- Mental Ability -->
    <div class="score-section-label">
        Mental Ability Test
        <span>Raw score 0–100</span>
    </div>
    <div class="form-row cols-2" style="margin-bottom:12px;">
        <div class="form-group">
            <label>Test Date</label>
            <input type="date" class="form-control" id="maDate" />
        </div>
    </div>
    <div style="overflow-x:auto;">
        <table class="score-table">
            <thead>
                <tr>
                    <th>Test</th>
                    <th>Raw Score</th>
                    <th>Percentile Rank</th>
                    <th>Verbal Interpretation</th>
                    <th>Threshold</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td style="font-weight:600;">Mental Ability Test</td>
                    <td><input type="number" class="score-input" id="maScore" min="0" max="100" placeholder="—" /></td>
                    <td><span class="badge badge-pending" id="maPct">—</span></td>
                    <td><span class="badge badge-pending" id="maVerbal">—</span></td>
                    <td style="font-size:12px;color:var(--ink70);">≥ 26th pct.</td>
                </tr>
            </tbody>
        </table>
    </div>

    <hr class="score-sep" />

    <!-- EQ -->
    <div class="score-section-label">
        Bar-On EQ-i:YV — Emotional Intelligence Test
        <span>Raw score 0–100 per scale</span>
    </div>
    <div class="form-row cols-2" style="margin-bottom:12px;">
        <div class="form-group">
            <label>Test Date</label>
            <input type="date" class="form-control" id="eqDate" />
        </div>
    </div>
    <div style="overflow-x:auto;">
        <table class="score-table">
            <thead>
                <tr>
                    <th>Scale</th>
                    <th>Raw Score</th>
                    <th>Percentile Rank</th>
                    <th>Level</th>
                    <th>Threshold</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>Intrapersonal</td>
                    <td><input type="number" class="score-input eq-score" data-scale="intra" min="0" max="100" placeholder="—" /></td>
                    <td><span class="badge badge-pending" id="eqPct_intra">—</span></td>
                    <td><span class="badge badge-pending" id="eqLvl_intra">—</span></td>
                    <td style="font-size:12px;color:var(--ink70);">≥ 26th pct.</td>
                </tr>
                <tr>
                    <td>Interpersonal</td>
                    <td><input type="number" class="score-input eq-score" data-scale="inter" min="0" max="100" placeholder="—" /></td>
                    <td><span class="badge badge-pending" id="eqPct_inter">—</span></td>
                    <td><span class="badge badge-pending" id="eqLvl_inter">—</span></td>
                    <td style="font-size:12px;color:var(--ink70);">≥ 26th pct.</td>
                </tr>
                <tr>
                    <td>Stress Management</td>
                    <td><input type="number" class="score-input eq-score" data-scale="stress" min="0" max="100" placeholder="—" /></td>
                    <td><span class="badge badge-pending" id="eqPct_stress">—</span></td>
                    <td><span class="badge badge-pending" id="eqLvl_stress">—</span></td>
                    <td style="font-size:12px;color:var(--ink70);">≥ 26th pct.</td>
                </tr>
                <tr>
                    <td>Adaptability</td>
                    <td><input type="number" class="score-input eq-score" data-scale="adapt" min="0" max="100" placeholder="—" /></td>
                    <td><span class="badge badge-pending" id="eqPct_adapt">—</span></td>
                    <td><span class="badge badge-pending" id="eqLvl_adapt">—</span></td>
                    <td style="font-size:12px;color:var(--ink70);">≥ 26th pct.</td>
                </tr>
                <tr>
                    <td>General Mood</td>
                    <td><input type="number" class="score-input eq-score" data-scale="mood" min="0" max="100" placeholder="—" /></td>
                    <td><span class="badge badge-pending" id="eqPct_mood">—</span></td>
                    <td><span class="badge badge-pending" id="eqLvl_mood">—</span></td>
                    <td style="font-size:12px;color:var(--ink70);">≥ 26th pct.</td>
                </tr>
                <tr>
                    <td>Positive Impression</td>
                    <td><input type="number" class="score-input eq-score" data-scale="pos" min="0" max="100" placeholder="—" /></td>
                    <td><span class="badge badge-pending" id="eqPct_pos">—</span></td>
                    <td><span class="badge badge-pending" id="eqLvl_pos">—</span></td>
                    <td style="font-size:12px;color:var(--ink70);">≥ 26th pct.</td>
                </tr>
                <tr style="background:var(--enc-input-bg);">
                    <td style="font-weight:700;color:var(--ink);">Total EQ <span style="font-size:11px;font-weight:500;color:var(--ink70);">(used for classification)</span></td>
                    <td><input type="number" class="score-input eq-score" data-scale="total" min="0" max="100" placeholder="—" /></td>
                    <td><span class="badge badge-pending" id="eqPct_total">—</span></td>
                    <td><span class="badge badge-pending" id="eqLvl_total">—</span></td>
                    <td style="font-size:12px;color:var(--ink70);">≥ 26th pct.</td>
                </tr>
            </tbody>
        </table>
    </div>

    <hr class="score-sep" />

    <!-- Personality -->
    <div class="score-section-label">
        Manchester Personality Questionnaire
        <span>Primary Dimensions + Big Five</span>
    </div>
    <div class="form-row cols-2" style="margin-bottom:12px;">
        <div class="form-group">
            <label>Test Date</label>
            <input type="date" class="form-control" id="pdDate" />
        </div>
    </div>
    <div style="overflow-x:auto;">
        <table class="score-table">
            <thead>
                <tr>
                    <th>Dimension</th>
                    <th>Raw Score</th>
                    <th>Percentile Rank</th>
                    <th>Level</th>
                    <th>Threshold</th>
                </tr>
            </thead>
            <tbody id="personalityBody"></tbody>
        </table>
    </div>
</div>

<!-- ══════════════════════════════════════════════════════════════
     CLASSIFICATION BANNER (auto-shown)
════════════════════════════════════════════════════════════════ -->
<div class="class-banner" id="classBanner">
    <div class="class-banner-top">
        <span id="bannerIcon"></span>
        <span id="bannerTitle"></span>
    </div>
    <div class="class-banner-sub" id="bannerSub"></div>
</div>

<!-- ══════════════════════════════════════════════════════════════
     STEP 3 — REVIEW & SAVE
════════════════════════════════════════════════════════════════ -->
<div class="enc-card">
    <div class="enc-card-title">
        <span class="step-badge">3</span> Review &amp; Save
    </div>

    <!-- Normative reference collapsible -->
    <details style="margin-bottom:16px;">
        <summary class="norm-toggle">📋 View Normative Score Reference Table</summary>
        <table class="norm-table" style="margin-top:10px;">
            <thead>
                <tr><th>Raw Score</th><th>Percentile</th><th>Verbal Interpretation</th></tr>
            </thead>
            <tbody>
                <tr><td>95–100</td><td>95th percentile and above</td><td>Intellectually Superior</td></tr>
                <tr><td>75–94</td><td>75th–94th percentile</td><td>Above the Average</td></tr>
                <tr class="pass"><td>26–74</td><td>26th–74th percentile</td><td>Average ← Minimum threshold to pass</td></tr>
                <tr><td>6–25</td><td>6th–25th percentile</td><td>Below Average</td></tr>
                <tr><td>0–5</td><td>5th percentile and below</td><td>Intellectually Impaired</td></tr>
            </tbody>
        </table>
        <p style="font-size:12px;color:var(--ink70);margin:8px 0 0 0;">
            A student is <strong>Psychologically Ready</strong> only if <em>all three</em> test scores
            (Mental Ability, Total EQ, and Personality average) fall within Average or above (≥ 26th percentile).
        </p>
    </details>

    <div class="form-row cols-2">
        <div class="form-group">
            <label>Classification (Auto-computed)</label>
            <input type="text" class="form-control" id="classDisplay" disabled placeholder="Will appear once scores are entered" />
            <input type="hidden" id="classValue" />
        </div>
        <div class="form-group">
            <label>Processed By</label>
            <input type="text" class="form-control" id="processedBy"
                   value="<%: Session["FullName"] ?? "Guidance" %>" disabled />
        </div>
    </div>
    <div class="form-group">
        <label>Counselor Remarks <span style="font-weight:400;text-transform:none;">(optional)</span></label>
        <textarea class="form-control" id="remarks" rows="3"
                  placeholder="Add any notes about this student's assessment…"></textarea>
    </div>

    <div class="btn-row">
        <button type="button" class="btn btn-primary" id="btnSave" onclick="saveScores()">
            Save &amp; Classify
        </button>
        <button type="button" class="btn" onclick="clearForm()">Clear Form</button>
    </div>
</div>

<div id="encToast"></div>

<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
<script>
    // ── Normative helper ────────────────────────────────────────────
    function applyNorm(raw) {
        if (raw === '' || raw === null || isNaN(raw)) return null;
        var n = parseFloat(raw);
        if (n < 0 || n > 100) return null;
        if (n >= 95) return { pct: '95th+', label: 'Intellectually Superior', cls: 'badge-superior', pass: true };
        if (n >= 75) return { pct: '75th–94th', label: 'Above the Average', cls: 'badge-above', pass: true };
        if (n >= 26) return { pct: '26th–74th', label: 'Average', cls: 'badge-average', pass: true };
        if (n >= 6) return { pct: '6th–25th', label: 'Below Average', cls: 'badge-below', pass: false };
        return { pct: '5th and below', label: 'Intellectually Impaired', cls: 'badge-impaired', pass: false };
    }

    function applyBadge(pctId, lvlId, raw) {
        var pEl = document.getElementById(pctId);
        var lEl = document.getElementById(lvlId);
        if (!pEl || !lEl) return;
        var n = applyNorm(raw);
        if (!n) {
            pEl.className = 'badge badge-pending'; pEl.textContent = '—';
            lEl.className = 'badge badge-pending'; lEl.textContent = '—';
        } else {
            pEl.className = 'badge ' + n.cls; pEl.textContent = n.pct;
            lEl.className = 'badge ' + n.cls; lEl.textContent = n.label;
        }
    }

    // ── Build personality rows ──────────────────────────────────────
    var pdDims = [
        { label: 'Originality', key: 'pd_originality', group: 'pd' },
        { label: 'Rule Consciousness', key: 'pd_rule_consciousness', group: 'pd' },
        { label: 'Openness to Change', key: 'pd_openness_to_change', group: 'pd' },
        { label: 'Assertiveness', key: 'pd_assertiveness', group: 'pd' },
        { label: 'Social Confidence', key: 'pd_social_confidence', group: 'pd' },
        { label: 'Empathy', key: 'pd_empathy', group: 'pd' },
        { label: 'Communicativeness', key: 'pd_communicativeness', group: 'pd' },
        { label: 'Independence', key: 'pd_independence', group: 'pd' },
        { label: 'Rationality', key: 'pd_rationality', group: 'pd' },
        { label: 'Competitiveness', key: 'pd_competitiveness', group: 'pd' },
        { label: 'Conscientiousness', key: 'pd_conscientiousness', group: 'pd' },
        { label: 'Perfectionism', key: 'pd_perfectionism', group: 'pd' },
        { label: 'Decisiveness', key: 'pd_decisiveness', group: 'pd' },
        { label: 'Apprehension', key: 'pd_apprehension', group: 'pd' },
        { label: 'Creativity', key: 'bf_creativity', group: 'bf' },
        { label: 'Agreeableness', key: 'bf_agreeableness', group: 'bf' },
        { label: 'Achievement', key: 'bf_achievement', group: 'bf' },
        { label: 'Extroversion', key: 'bf_extroversion', group: 'bf' },
        { label: 'Resilience', key: 'bf_resilience', group: 'bf' }
    ];

    (function buildPD() {
        var html = '';
        var lastGroup = '';
        pdDims.forEach(function (d) {
            if (d.group !== lastGroup) {
                lastGroup = d.group;
                var groupLabel = d.group === 'bf' ? 'Big Five Factors' : 'Primary Dimensions';
                html += '<tr style="background:var(--enc-input-bg);">' +
                    '<td colspan="5" style="font-size:11px;font-weight:700;color:var(--ink70);padding:8px 14px;text-transform:uppercase;letter-spacing:.4px;">' +
                    groupLabel +
                    '</td></tr>';
            }
            html += '<tr>' +
                '<td style="font-weight:500;">' + d.label + '</td>' +
                '<td><input type="number" class="score-input pd-score" data-key="' + d.key + '" min="0" max="100" placeholder="—" /></td>' +
                '<td><span class="badge badge-pending" id="pdPct_' + d.key + '">—</span></td>' +
                '<td><span class="badge badge-pending" id="pdLvl_' + d.key + '">—</span></td>' +
                '<td style="font-size:12px;color:var(--ink70);">≥ 26th pct.</td>' +
                '</tr>';
        });
        document.getElementById('personalityBody').innerHTML = html;

        document.querySelectorAll('.pd-score').forEach(function (inp) {
            inp.addEventListener('input', function () {
                applyBadge('pdPct_' + this.dataset.key, 'pdLvl_' + this.dataset.key, this.value);
                computeClassification();
            });
        });
    })();

    // ── Live listeners ──────────────────────────────────────────────
    document.getElementById('maScore').addEventListener('input', function () {
        applyBadge('maPct', 'maVerbal', this.value);
        computeClassification();
    });
    document.querySelectorAll('.eq-score').forEach(function (inp) {
        inp.addEventListener('input', function () {
            applyBadge('eqPct_' + this.dataset.scale, 'eqLvl_' + this.dataset.scale, this.value);
            computeClassification();
        });
    });

    // ── Auto-classification ─────────────────────────────────────────
    function computeClassification() {
        var maN = applyNorm(document.getElementById('maScore').value);
        var eqN = applyNorm(document.querySelector('.eq-score[data-scale="total"]').value);

        var pdInputs = document.querySelectorAll('.pd-score');
        var pdSum = 0, pdCount = 0;
        pdInputs.forEach(function (inp) {
            if (inp.value !== '' && !isNaN(inp.value)) { pdSum += parseFloat(inp.value); pdCount++; }
        });

        var banner = document.getElementById('classBanner');
        var dispEl = document.getElementById('classDisplay');
        var hidEl = document.getElementById('classValue');

        if (!maN || !eqN || pdCount === 0) {
            banner.style.display = 'none';
            dispEl.value = ''; hidEl.value = '';
            return;
        }

        var pdAvg = pdSum / pdCount;
        var pdN = applyNorm(pdAvg.toString());
        if (!pdN) return;

        var allPass = maN.pass && eqN.pass && pdN.pass;

        banner.style.display = 'block';
        if (allPass) {
            banner.className = 'class-banner ready';
            document.getElementById('bannerIcon').textContent = '✔';
            document.getElementById('bannerTitle').textContent = 'Psychologically Ready';
            document.getElementById('bannerSub').textContent =
                'All three test scores meet or exceed the 26th percentile threshold. ' +
                'A certificate notification will be generated upon saving.';
            dispEl.value = 'Psychologically Ready';
            hidEl.value = 'ready';
        } else {
            banner.className = 'class-banner needs';
            document.getElementById('bannerIcon').textContent = '⚠';
            document.getElementById('bannerTitle').textContent = 'Needs Intervention';
            var fail = [];
            if (!maN.pass) fail.push('Mental Ability (' + document.getElementById('maScore').value + ')');
            if (!eqN.pass) fail.push('Total EQ (' + document.querySelector('.eq-score[data-scale="total"]').value + ')');
            if (!pdN.pass) fail.push('Personality avg (' + pdAvg.toFixed(1) + ')');
            document.getElementById('bannerSub').textContent =
                'Below threshold: ' + fail.join(', ') + '. Student will be referred for counseling follow-up.';
            dispEl.value = 'Needs Intervention';
            hidEl.value = 'counseling';
        }
    }

    // ── Student search ──────────────────────────────────────────────
    var selectedStudent = null, searchTimer = null;
    var dropdown = document.getElementById('acDropdown');
    var searchEl = document.getElementById('studentSearch');

    function showToast(msg, type) {
        var t = document.getElementById('encToast');
        t.textContent = msg;
        t.className = type + ' show';
        setTimeout(function () { t.className = ''; }, 3500);
    }

    searchEl.addEventListener('input', function () {
        var q = this.value.trim();
        if (q.length < 2) { dropdown.classList.remove('open'); return; }
        clearTimeout(searchTimer);
        searchTimer = setTimeout(function () {
            dropdown.innerHTML = '<div class="ac-item" style="color:var(--ink70);">Searching…</div>';
            dropdown.classList.add('open');
            $.ajax({
                type: 'POST', url: 'EncodeScores.aspx/SearchStudents',
                data: JSON.stringify({ query: q }), contentType: 'application/json',
                success: function (r) {
                    var list = r.d || [];
                    alert("Server returned " + list.length + " students." +
                        (list.length > 0 ? "\nFirst: " + JSON.stringify(list[0]) : ""));
                    if (!list.length) {
                        dropdown.innerHTML = '<div class="ac-item" style="color:var(--ink70);">' +
                            'No eligible students found.<br>' +
                            '<span style="font-size:11px;">Students must be <b>scheduled</b> for a psych exam and not yet encoded.</span>' +
                            '</div>';
                        return;
                    }
                    dropdown.innerHTML = list.map(function (s, i) {
                        return '<div class="ac-item" data-idx="' + i + '">' +
                            '<strong>' + esc(s.full_name) + '</strong>' +
                            '<div class="ac-meta">' + esc(s.school_id) +
                            (s.program ? ' &middot; ' + esc(s.program) : '') +
                            (s.year_level ? ' ' + esc(s.year_level) : '') +
                            '</div></div>';
                    }).join('');
                    dropdown.querySelectorAll('.ac-item').forEach(function (el, i) {
                        el.addEventListener('click', function () { selectStudent(list[i]); });
                    });
                },
                error: function () {
                    dropdown.innerHTML = '<div class="ac-item" style="color:#dc2626;">Error loading students.</div>';
                }
            });
        }, 280);
    });

    document.addEventListener('click', function (e) {
        if (!e.target.closest('.search-wrap')) dropdown.classList.remove('open');
    });

    function selectStudent(s) {
        selectedStudent = s;
        searchEl.value = ''; searchEl.style.display = 'none';
        dropdown.classList.remove('open');
        document.getElementById('pillName').textContent = s.full_name;
        document.getElementById('selectedPill').style.display = 'block';
        document.getElementById('schoolId').value = s.school_id;
        document.getElementById('studentProgram').value = s.program || '';
        document.getElementById('studentYear').value = s.year_level || '';
        showToast('Loaded: ' + s.full_name, 'success');
    }

    window.clearStudent = function () {
        selectedStudent = null;
        searchEl.style.display = ''; searchEl.value = '';
        document.getElementById('selectedPill').style.display = 'none';
        document.getElementById('schoolId').value = '';
        document.getElementById('studentProgram').value = '';
        document.getElementById('studentYear').value = '';
        searchEl.focus();
    };

    // ── Save ────────────────────────────────────────────────────────
    window.saveScores = function () {
        if (!selectedStudent) { showToast('Please select a student first.', 'error'); return; }
        var cls = document.getElementById('classValue').value;
        if (!cls) { showToast('Please enter all required scores before saving.', 'error'); return; }

        var payload = {
            schoolId: selectedStudent.school_id,
            maDate: document.getElementById('maDate').value,
            maScore: document.getElementById('maScore').value,
            eqDate: document.getElementById('eqDate').value,
            pdDate: document.getElementById('pdDate').value,
            classification: cls,
            remarks: document.getElementById('remarks').value
        };
        document.querySelectorAll('.eq-score').forEach(function (inp) {
            payload['eq_' + inp.dataset.scale] = inp.value;
        });
        document.querySelectorAll('.pd-score').forEach(function (inp) {
            var n = applyNorm(inp.value);
            payload[inp.dataset.key] = n ? (n.pass ? (parseFloat(inp.value) >= 75 ? 'high' : 'average') : 'low') : '';
        });

        var btn = document.getElementById('btnSave');
        btn.disabled = true; btn.textContent = 'Saving…';

        $.ajax({
            type: 'POST', url: 'EncodeScores.aspx/SaveStudentScores',
            data: JSON.stringify({ data: payload }), contentType: 'application/json',
            success: function (r) {
                btn.disabled = false; btn.textContent = 'Save & Classify';
                if (r.d && r.d.success) {
                    showToast('Scores saved and student classified successfully!', 'success');
                    setTimeout(clearForm, 1800);
                } else {
                    showToast('Error: ' + (r.d && r.d.error ? r.d.error : 'Unknown error'), 'error');
                }
            },
            error: function (xhr) {
                btn.disabled = false; btn.textContent = 'Save & Classify';
                showToast('Server error: ' + xhr.status, 'error');
            }
        });
    };

    // ── Clear ───────────────────────────────────────────────────────
    window.clearForm = function () {
        clearStudent();
        ['maDate', 'maScore', 'eqDate', 'pdDate', 'remarks'].forEach(function (id) {
            var el = document.getElementById(id); if (el) el.value = '';
        });
        applyBadge('maPct', 'maVerbal', '');
        document.querySelectorAll('.eq-score').forEach(function (inp) {
            inp.value = '';
            applyBadge('eqPct_' + inp.dataset.scale, 'eqLvl_' + inp.dataset.scale, '');
        });
        document.querySelectorAll('.pd-score').forEach(function (inp) {
            inp.value = '';
            applyBadge('pdPct_' + inp.dataset.key, 'pdLvl_' + inp.dataset.key, '');
        });
        document.getElementById('classDisplay').value = '';
        document.getElementById('classValue').value = '';
        document.getElementById('classBanner').style.display = 'none';
    };

    function esc(s) {
        if (!s) return '';
        return String(s).replace(/[&<>"']/g, function (m) {
            return ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[m];
        });
    }
</script>

</asp:Content>
