<%@ Page Language="C#"  MasterPageFile="~/Guidance/Master/GuidanceMaster.Master" AutoEventWireup="true" CodeBehind="Overview.aspx.cs" Inherits="Iready.Guidance.Pages.Overview" %>

<asp:Content ID="Content1" ContentPlaceHolderID="BreadcrumbTitle" runat="server">
    Analytics Dashboard
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <style>
        /* ── Page header ── */
        .pg-hdr { margin-bottom: 24px; }
        .pg-hdr h1 { font-size: 24px; margin: 0 0 4px 0; color: var(--text-primary); }
        .pg-hdr p  { color: var(--ink70); margin: 0; }

        /* ── Summary cards ── */
        .analytics-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 18px;
            margin-bottom: 28px;
        }
        .an-card {
            background: var(--panel-bg);
            border: 1px solid var(--border-color);
            border-radius: 14px;
            padding: 20px 24px;
            box-shadow: 0 1px 3px rgba(0,0,0,.05);
        }
        .an-card-label {
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: .5px;
            color: var(--ink70);
            margin-bottom: 8px;
        }
        .an-card-value {
            font-size: 36px;
            font-weight: 700;
            line-height: 1;
            margin-bottom: 4px;
        }
        .an-card-sub {
            font-size: 12px;
            color: var(--ink70);
        }
        /* accent colours kept static for readability */
        .an-card.total   .an-card-value { color: var(--text-primary); }
        .an-card.ready   .an-card-value { color: #16a34a; }
        .an-card.needs   .an-card-value { color: #dc2626; }
        .an-card.pending .an-card-value { color: #d97706; }
        .an-card.rate    .an-card-value { color: #2563eb; }

        /* ── Chart cards ── */
        .chart-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 24px;
        }
        @media (max-width: 860px) { .chart-row { grid-template-columns: 1fr; } }

        .chart-card {
            background: var(--panel-bg);
            border: 1px solid var(--border-color);
            border-radius: 14px;
            padding: 22px 24px 18px;
            box-shadow: 0 1px 3px rgba(0,0,0,.05);
        }
        .chart-card-full {
            background: var(--panel-bg);
            border: 1px solid var(--border-color);
            border-radius: 14px;
            padding: 22px 24px 18px;
            box-shadow: 0 1px 3px rgba(0,0,0,.05);
            margin-bottom: 24px;
        }
        .chart-card h4, .chart-card-full h4 {
            font-size: 15px;
            font-weight: 600;
            margin: 0 0 18px 0;
            color: var(--text-primary);
        }
        .chart-wrap          { position: relative; width: 100%; height: 280px; }
        .chart-wrap-pie      { position: relative; width: 100%; height: 260px; }
        .chart-wrap-trend    { position: relative; width: 100%; height: 260px; }

        /* ── Program breakdown table ── */
        .breakdown-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
            margin-top: 4px;
            color: var(--text-primary);
        }
        .breakdown-table th {
            background: #1a1a2e;
            color: #ffffff;
            padding: 9px 14px;
            text-align: left;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: .4px;
        }
        [data-theme="dark"] .breakdown-table th {
            background: #0f172a;
        }
        .breakdown-table td {
            padding: 10px 14px;
            border-bottom: 1px solid var(--border-color);
            vertical-align: middle;
        }
        .breakdown-table tr:last-child td { border-bottom: none; }
        .breakdown-table tr:hover td { background: var(--bg-color); }

        /* inline bar inside table */
        .mini-bar-wrap { display: flex; align-items: center; gap: 8px; }
        .mini-bar-bg   { flex: 1; background: rgba(128,128,128,0.1); border-radius: 4px; height: 8px; overflow: hidden; }
        .mini-bar-fill { height: 8px; border-radius: 4px; background: #16a34a; transition: width .4s; }
        .mini-bar-pct  { font-size: 12px; font-weight: 600; color: #16a34a; width: 38px; text-align: right; }

        .badge-ready   { background:#dcfce7; color:#16a34a; padding:2px 10px; border-radius:20px; font-size:12px; font-weight:600; }
        .badge-needs   { background:#fee2e2; color:#dc2626; padding:2px 10px; border-radius:20px; font-size:12px; font-weight:600; }
        .badge-pending { background:#fef3c7; color:#d97706; padding:2px 10px; border-radius:20px; font-size:12px; font-weight:600; }

        /* skeleton */
        .skeleton {
            background: linear-gradient(90deg, rgba(128,128,128,0.05) 25%, rgba(128,128,128,0.1) 50%, rgba(128,128,128,0.05) 75%);
            background-size: 200% 100%;
            animation: shimmer 1.2s infinite;
            border-radius: 6px;
        }
        @keyframes shimmer { 0%{background-position:200% 0} 100%{background-position:-200% 0} }
    </style>

    <!-- Page Header -->
    <div class="pg-hdr">
        <h1>Analytics Dashboard</h1>
        <p>Student Readiness Status Overview — Descriptive analytics for internship assessment outcomes.</p>
    </div>

    <!-- ── Summary Cards ──────────────────────────────────────────── -->
    <div class="analytics-cards">
        <div class="an-card total">
            <div class="an-card-label">Total Assessed</div>
            <div class="an-card-value" id="cardTotal">—</div>
            <div class="an-card-sub">Active students</div>
        </div>
        <div class="an-card ready">
            <div class="an-card-label">Psychologically Ready</div>
            <div class="an-card-value" id="cardReady">—</div>
            <div class="an-card-sub">Cleared for internship</div>
        </div>
        <div class="an-card needs">
            <div class="an-card-label">Needs Intervention</div>
            <div class="an-card-value" id="cardNeeds">—</div>
            <div class="an-card-sub">Referred for counseling</div>
        </div>
        <div class="an-card pending">
            <div class="an-card-label">Pending</div>
            <div class="an-card-value" id="cardPending">—</div>
            <div class="an-card-sub">Awaiting assessment</div>
        </div>
        <div class="an-card rate">
            <div class="an-card-label">Readiness Rate</div>
            <div class="an-card-value" id="cardRate">—</div>
            <div class="an-card-sub">Of assessed students</div>
        </div>
    </div>

    <!-- ── Row 1: Bar chart + Pie chart ──────────────────────────── -->
    <div class="chart-row">
        <div class="chart-card">
            <h4>Readiness by Program</h4>
            <div class="chart-wrap">
                <canvas id="barChart"></canvas>
            </div>
        </div>
        <div class="chart-card">
            <h4>Overall Classification Distribution</h4>
            <div class="chart-wrap-pie">
                <canvas id="pieChart"></canvas>
            </div>
        </div>
    </div>

    <!-- ── Row 2: Trend line ──────────────────────────────────────── -->
    <div class="chart-card-full">
        <h4>Readiness Trend — Monthly Scores Encoded</h4>
        <div class="chart-wrap-trend">
            <canvas id="trendChart"></canvas>
        </div>
    </div>

    <!-- ── Row 3: Program breakdown table ────────────────────────── -->
    <div class="chart-card-full">
        <h4>Program Breakdown</h4>
        <table class="breakdown-table">
            <thead>
                <tr>
                    <th>Program</th>
                    <th>Total</th>
                    <th>Psychologically Ready</th>
                    <th>Needs Intervention</th>
                    <th>Pending</th>
                    <th>Readiness Rate</th>
                </tr>
            </thead>
            <tbody id="breakdownBody">
                <tr><td colspan="6"><div class="skeleton" style="height:36px;"></div></td></tr>
            </tbody>
        </table>
    </div>

    <!-- Chart.js CDN -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>

    <script>
        var barInst = null, pieInst = null, trendInst = null;

        // ── Load summary cards ──────────────────────────────────────
        $.ajax({
            type: 'POST',
            url: 'Overview.aspx/GetOverviewStats',
            contentType: 'application/json',
            success: function (r) {
                var d = r.d;
                var total = d.totalStudents || 0;
                var ready = d.passedAssessments || 0;
                var needs = d.failedAssessments || 0;
                var pending = d.pendingAssessments || 0;
                var assessed = ready + needs;
                var rate = assessed > 0 ? Math.round((ready / assessed) * 100) : 0;

                $('#cardTotal').text(total);
                $('#cardReady').text(ready);
                $('#cardNeeds').text(needs);
                $('#cardPending').text(pending);
                $('#cardRate').text(rate + '%');
            }
        });

        // ── Load bar + pie + breakdown ──────────────────────────────
        $.ajax({
            type: 'POST',
            url: 'Overview.aspx/GetProgramBreakdown',
            contentType: 'application/json',
            success: function (r) {
                var data = r.d;
                if (!data || !data.length) {
                    $('#breakdownBody').html('<tr><td colspan="6" style="padding:20px;color:var(--ink40);">No data available.</td></tr>');
                    return;
                }

                // ── Bar chart ──
                var labels = data.map(function (p) { return p.program; });
                var readyD = data.map(function (p) { return p.ready; });
                var needsD = data.map(function (p) { return p.needs; });
                var pendingD = data.map(function (p) { return p.pending; });

                if (barInst) barInst.destroy();
                barInst = new Chart(document.getElementById('barChart').getContext('2d'), {
                    type: 'bar',
                    data: {
                        labels: labels,
                        datasets: [
                            { label: 'Psychologically Ready', data: readyD, backgroundColor: '#16a34a' },
                            { label: 'Needs Intervention', data: needsD, backgroundColor: '#dc2626' },
                            { label: 'Pending', data: pendingD, backgroundColor: '#d97706' }
                        ]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: { legend: { position: 'bottom', labels: { font: { size: 12 } } } },
                        scales: {
                            x: { stacked: false },
                            y: { beginAtZero: true, ticks: { stepSize: 1, precision: 0 } }
                        }
                    }
                });

                // ── Pie chart ──
                var totReady = readyD.reduce(function (a, b) { return a + b; }, 0);
                var totNeeds = needsD.reduce(function (a, b) { return a + b; }, 0);
                var totPending = pendingD.reduce(function (a, b) { return a + b; }, 0);

                if (pieInst) pieInst.destroy();
                pieInst = new Chart(document.getElementById('pieChart').getContext('2d'), {
                    type: 'doughnut',
                    data: {
                        labels: ['Psychologically Ready', 'Needs Intervention', 'Pending'],
                        datasets: [{
                            data: [totReady, totNeeds, totPending],
                            backgroundColor: ['#16a34a', '#dc2626', '#d97706'],
                            borderWidth: 2,
                            borderColor: '#fff'
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: { position: 'bottom', labels: { font: { size: 12 } } },
                            tooltip: {
                                callbacks: {
                                    label: function (ctx) {
                                        var total = ctx.dataset.data.reduce(function (a, b) { return a + b; }, 0);
                                        var pct = total > 0 ? Math.round((ctx.parsed / total) * 100) : 0;
                                        return ctx.label + ': ' + ctx.parsed + ' (' + pct + '%)';
                                    }
                                }
                            }
                        }
                    }
                });

                // ── Breakdown table ──
                var html = '';
                data.forEach(function (p) {
                    var assessed = p.ready + p.needs;
                    var rate = assessed > 0 ? Math.round((p.ready / assessed) * 100) : 0;
                    html += '<tr>' +
                        '<td><strong>' + escHtml(p.program) + '</strong></td>' +
                        '<td>' + p.total + '</td>' +
                        '<td><span class="badge-ready">' + p.ready + '</span></td>' +
                        '<td><span class="badge-needs">' + p.needs + '</span></td>' +
                        '<td><span class="badge-pending">' + p.pending + '</span></td>' +
                        '<td>' +
                        '<div class="mini-bar-wrap">' +
                        '<div class="mini-bar-bg"><div class="mini-bar-fill" style="width:' + rate + '%"></div></div>' +
                        '<span class="mini-bar-pct">' + rate + '%</span>' +
                        '</div>' +
                        '</td>' +
                        '</tr>';
                });
                $('#breakdownBody').html(html);
            },
            error: function () {
                $('#breakdownBody').html('<tr><td colspan="6" style="padding:20px;color:#c00;">Failed to load data.</td></tr>');
            }
        });

        // ── Load trend line ─────────────────────────────────────────
        $.ajax({
            type: 'POST',
            url: 'Overview.aspx/GetTrendsData',
            contentType: 'application/json',
            success: function (r) {
                var d = r.d;
                if (!d || !d.labels) return;
                if (trendInst) trendInst.destroy();
                trendInst = new Chart(document.getElementById('trendChart').getContext('2d'), {
                    type: 'line',
                    data: {
                        labels: d.labels,
                        datasets: [
                            {
                                label: 'Psychologically Ready',
                                data: d.ready,
                                borderColor: '#16a34a',
                                backgroundColor: 'rgba(22,163,74,0.08)',
                                borderWidth: 2,
                                tension: 0.35,
                                pointBackgroundColor: '#16a34a',
                                fill: true
                            },
                            {
                                label: 'Needs Intervention',
                                data: d.needs,
                                borderColor: '#dc2626',
                                backgroundColor: 'rgba(220,38,38,0.06)',
                                borderWidth: 2,
                                tension: 0.35,
                                pointBackgroundColor: '#dc2626',
                                fill: true
                            }
                        ]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: { legend: { position: 'bottom', labels: { font: { size: 12 } } } },
                        scales: {
                            y: { beginAtZero: true, ticks: { stepSize: 1, precision: 0 } }
                        }
                    }
                });
            }
        });

        function escHtml(str) {
            if (!str) return '';
            return String(str).replace(/[&<>"']/g, function (m) {
                return ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[m];
            });
        }
    </script>

</asp:Content>