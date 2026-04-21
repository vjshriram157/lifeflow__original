<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String role = (String) session.getAttribute("role");
    if (role == null || !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Analytics Dashboard | LifeFlow</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
<link href="<%=request.getContextPath()%>/assets/css/theme.css" rel="stylesheet">
<style>
    #heatmap { height: 450px; border-radius: var(--radius-md); z-index: 1; }
</style>
</head>
<body>
<div class="d-flex">
    <!-- SIDEBAR -->
    <div class="sidebar p-4">
        <a href="<%=request.getContextPath()%>/index.jsp" class="brand mb-5 text-decoration-none">
            <i class="fa-solid fa-droplet text-danger"></i> Life<span class="text-white">Flow</span>
            <span class="badge bg-danger ms-2 fs-6 rounded-pill" style="font-family:'Inter'; letter-spacing:0">Admin</span>
        </a>
        <ul class="nav flex-column gap-2 mt-4">
            <li><a href="home.jsp" class="nav-link"><i class="fa-solid fa-border-all"></i> Dashboard</a></li>
            <li><a href="<%=request.getContextPath()%>/adminPendingApprovals.jsp" class="nav-link"><i class="fa-solid fa-user-check"></i> Approvals</a></li>
            <li><a href="emergencyBroadcast.jsp" class="nav-link"><i class="fa-solid fa-tower-broadcast"></i> Emergencies</a></li>
            <li><a href="analytics.jsp" class="nav-link active"><i class="fa-solid fa-chart-line"></i> Analytics</a></li>
            <li><a href="adminDirectory.jsp" class="nav-link"><i class="fa-solid fa-address-book"></i> User Directory</a></li>
        </ul>
        <div class="mt-auto pt-5 pb-3">
            <a href="<%=request.getContextPath()%>/LogoutServlet" class="btn btn-outline-light btn-sm w-100 rounded-pill"><i class="fa-solid fa-right-from-bracket me-2"></i>Sign Out</a>
        </div>
    </div>

    <!-- MAIN CONTENT -->
    <div class="container-fluid p-4 p-md-5 w-100">
        <div class="d-flex justify-content-between align-items-center mb-5 fade-in-up">
            <div>
                <h2 class="fw-bold mb-1">Intelligence & Forecasting</h2>
                <p class="text-white-50">Real-time data visualization of donation volume and shortage heatmaps.</p>
            </div>
            <div>
                <button class="btn btn-outline-secondary rounded-pill px-4" onclick="window.location.reload()"><i class="fa-solid fa-rotate-right me-2"></i>Refresh Data</button>
            </div>
        </div>
        
        <div class="row g-4">
            <!-- Chart Section -->
            <div class="col-md-7 fade-in-up delay-100">
                <div class="card card-modern h-100">
                    <div class="card-body p-4 p-md-5">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h5 class="fw-bold mb-0"><i class="fa-solid fa-chart-simple text-danger me-2"></i> Donation Trends by Volume</h5>
                        </div>
                        <div style="height: 450px; position: relative;">
                            <canvas id="donationChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Heatmap Section -->
            <div class="col-md-5 fade-in-up delay-200">
                <div class="card card-modern h-100">
                    <div class="card-body p-4 p-md-5">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h5 class="fw-bold mb-0"><i class="fa-solid fa-map-location-dot text-danger me-2"></i> Demand Heatmap</h5>
                            <span class="badge badge-soft-danger"><i class="fa-solid fa-circle-dot fa-fade me-1"></i> Live</span>
                        </div>
                        <div id="heatmap" class="border"></div>
                    </div>
                </div>
            </div>
        </div>

        <!-- AI Forecast Section -->
        <div class="row mt-4 mb-5 fade-in-up delay-300">
            <div class="col-12">
                <div class="card card-modern">
                    <div class="card-body p-4 p-md-5">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h5 class="fw-bold mb-0"><i class="fa-solid fa-microchip text-primary me-2"></i> AI-Driven Demand Forecasting</h5>
                            <span class="badge bg-primary bg-opacity-10 text-primary rounded-pill px-3 shadow-sm">30-Day Outlook</span>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-modern align-middle mb-0" id="forecastTable">
                                <thead class="text-white-50 text-uppercase" style="font-size: 0.75rem; letter-spacing: 1px;">
                                    <tr>
                                        <th>Facility ID</th>
                                        <th>Blood Group</th>
                                        <th>Current Stock</th>
                                        <th>Predicted Demand (30 Days)</th>
                                        <th>Status Indicator</th>
                                    </tr>
                                </thead>
                                <tbody id="forecastBody">
                                    <tr><td colspan='5' class='text-center py-4'><i class='fa-solid fa-spinner fa-spin text-white-50 me-2'></i> Running prediction models...</td></tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script src="https://unpkg.com/leaflet.heat/dist/leaflet-heat.js"></script>

<script>
    // Fetch and render Donation Chart
    fetch('<%=request.getContextPath()%>/api/analytics?metric=donationsByMonth')
        .then(res => res.json())
        .then(data => {
            if(data.error) return console.error("Analytics Error: " + data.error);
            const rawData = data.data || [];
            if(rawData.length === 0) {
                document.getElementById('donationChart').parentElement.innerHTML = '<div class="h-100 d-flex align-items-center justify-content-center flex-column text-white-50"><i class="fa-solid fa-chart-bar fs-1 mb-3 text-light"></i><p>No completed donations on record yet.</p></div>';
                return;
            }
            
            const labels = [];
            const datasetsMap = {};
            
            rawData.forEach(item => {
                const label = item.year + '-' + item.month.toString().padStart(2, '0');
                if(!labels.includes(label)) labels.push(label);
                
                if(!datasetsMap[item.bloodGroup]) {
                    const colors = {
                        'A+': '#ef4444', 'A-': '#b91c1c', 'B+': '#3b82f6', 'B-': '#1d4ed8',
                        'AB+': '#8b5cf6', 'AB-': '#6d28d9', 'O+': '#10b981', 'O-': '#047857'
                    };
                    datasetsMap[item.bloodGroup] = {
                        label: item.bloodGroup,
                        data: {},
                        backgroundColor: colors[item.bloodGroup] || '#f59e0b',
                        borderRadius: 4
                    };
                }
                datasetsMap[item.bloodGroup].data[label] = item.count;
            });
            
            labels.sort();
            const datasets = Object.values(datasetsMap).map(ds => {
                return {
                    label: ds.label,
                    backgroundColor: ds.backgroundColor,
                    borderRadius: ds.borderRadius,
                    data: labels.map(l => ds.data[l] || 0)
                };
            });

            Chart.defaults.font.family = "'Inter', sans-serif";
            new Chart(document.getElementById('donationChart'), {
                type: 'bar',
                data: { labels, datasets },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    interaction: { mode: 'index', intersect: false },
                    plugins: {
                        legend: { position: 'top', labels: { usePointStyle: true, padding: 20 } }
                    },
                    scales: {
                        x: { stacked: true, grid: { display: false } },
                        y: { stacked: true, beginAtZero: true, border: { display: false } }
                    }
                }
            });
        }).catch(err => console.error(err));

    // Fetch and render Heatmap
    const map = L.map('heatmap').setView([20.5937, 78.9629], 4); 
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '© OpenStreetMap', maxZoom: 18
    }).addTo(map);

    fetch('<%=request.getContextPath()%>/api/analytics?metric=heatmapDemand')
        .then(res => res.json())
        .then(data => {
            if(data.error) return console.error("Heatmap Error: " + data.error);
            const points = data.points || [];
            if(points.length === 0) {
                const mapEl = document.getElementById('heatmap');
                mapEl.classList.add('d-flex', 'align-items-center', 'justify-content-center', 'bg-dark');
                mapEl.innerHTML = '<div class="text-center text-white"><i class="fa-solid fa-earth-americas fs-1 mb-3 text-white"></i><p class="m-0">No blood shortages reported across regions.</p></div>';
                return;
            }
            
            if (typeof L.heatLayer !== 'undefined') {
                const heatData = points.map(p => [p.lat, p.lng, p.weight * 5]);
                L.heatLayer(heatData, {radius: 30, blur: 20, maxZoom: 17, gradient: {0.4: 'yellow', 0.65: 'orange', 1: 'red'}}).addTo(map);
            } else {
                points.forEach(p => {
                    L.circleMarker([p.lat, p.lng], {
                        radius: Math.min(p.weight * 2, 20), color: '#e11d48', fillOpacity: 0.6
                    }).addTo(map).bindPopup("Deficit weight: " + p.weight);
                });
            }
            
            if(points.length > 0) {
                const lats = points.map(p => p.lat);
                const lngs = points.map(p => p.lng);
                map.fitBounds([[Math.min(...lats), Math.min(...lngs)], [Math.max(...lats), Math.max(...lngs)]], {padding: [50, 50]});
            }
        }).catch(err => console.error(err));

    // Fetch and render Forecast
    fetch('<%=request.getContextPath()%>/api/demand-prediction')
        .then(res => res.json())
        .then(data => {
            const tbody = document.getElementById('forecastBody');
            if(data.error) {
                tbody.innerHTML = `<tr><td colspan="5" class="text-danger py-4"><i class="fa-solid fa-triangle-exclamation me-2"></i> Error: ${data.error}</td></tr>`;
                return;
            }
            const predictions = data.predictions || [];
            if(predictions.length === 0) {
                tbody.innerHTML = `<tr><td colspan="5" class="text-center text-white-50 py-5">Insufficient historical data to generate reliable forecasts.</td></tr>`;
                return;
            }
            
            // Sort by risk (highest deficit first)
            predictions.sort((a, b) => (b.forecastUnits - b.currentStock) - (a.forecastUnits - a.currentStock));
            
            let html = '';
            predictions.forEach(p => {
                const deficit = p.forecastUnits - p.currentStock;
                let statusHtml = '';
                let trClass = '';
                
                if(deficit > 0) {
                    statusHtml = `<span class="badge bg-danger bg-opacity-10 text-danger border border-danger border-opacity-25 rounded-pill px-3"><i class="fa-solid fa-arrow-trend-down me-1"></i> Critical Risk (Short ${deficit} units)</span>`;
                    trClass = 'bg-danger bg-opacity-10'; // Gentle highlight
                } else if(deficit > -5) {
                    statusHtml = `<span class="badge bg-warning bg-opacity-10 text-warning-emphasis border border-warning border-opacity-25 rounded-pill px-3"><i class="fa-solid fa-scale-unbalanced me-1"></i> Marginal Safety</span>`;
                } else {
                    statusHtml = `<span class="badge bg-success bg-opacity-10 text-success border border-success border-opacity-25 rounded-pill px-3"><i class="fa-solid fa-check me-1"></i> Optimal Stock</span>`;
                }

                html += `<tr class="${deficit > 0 ? '' : ''}">
                    <td><div class="fw-bold text-white-50 small" style="font-family:monospace;">${p.bankId.length > 10 ? p.bankId.substring(0,8)+'...' : p.bankId}</div></td>
                    <td><span class="badge badge-soft-danger px-3 fs-6">${p.bloodGroup}</span></td>
                    <td class="fw-bold ${p.currentStock < 5 ? 'text-danger' : 'text-white'}">${p.currentStock} Units</td>
                    <td class="fw-bold text-primary">${p.forecastUnits} Units</td>
                    <td>${statusHtml}</td>
                </tr>`;
            });
            tbody.innerHTML = html;
        }).catch(err => {
            document.getElementById('forecastBody').innerHTML = `<tr><td colspan="5" class="text-danger py-4">System failed to analyze data models.</td></tr>`;
        });
</script>
</body>
</html>
