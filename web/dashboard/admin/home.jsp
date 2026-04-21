<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.bloodbank.util.FirebaseConfig,com.google.cloud.firestore.*,com.google.api.core.ApiFuture,java.util.List" %>
<%
    String role = (String) session.getAttribute("role");
    if (role == null || !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    int totalDonors = 0, totalBanks = 0, pendingApprovals = 0, activeAlerts = 0;
    try {
        Firestore db = FirebaseConfig.getFirestore();
        totalDonors = db.collection("users").whereEqualTo("role", "DONOR").whereEqualTo("status", "APPROVED").get().get().size();
        totalBanks = db.collection("blood_banks").whereEqualTo("status", "APPROVED").get().get().size();
        pendingApprovals = db.collection("users").whereEqualTo("status", "PENDING").get().get().size();
        activeAlerts = db.collection("emergency_alerts").get().get().size();
    } catch (Exception e) {}
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Admin Dashboard | LifeFlow</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
<link href="<%=request.getContextPath()%>/assets/css/theme.css?v=3" rel="stylesheet">
</head>
<body>
<div class="d-flex">

    <!-- SIDEBAR -->
    <% String activePage = "dashboard"; request.setAttribute("activePage", activePage); %>
    <jsp:include page="/WEB-INF/fragments/sidebar-admin.jspf" />

    <!-- MAIN CONTENT -->
    <div class="container-fluid p-4 p-md-5 w-100">
        <div class="d-flex justify-content-between align-items-center mb-5 fade-in-up">
            <div>
                <h2 class="fw-bold mb-1">Overview Dashboard <span class="badge badge-soft-danger align-middle fs-6">Live</span></h2>
                <p class="text-light text-opacity-75">Welcome back, Administrator. Here's what's happening today.</p>
            </div>
        </div>

        <!-- STATS -->
        <div class="row g-4 mb-5 fade-in-up delay-100">
            <div class="col-md-3">
                <div class="card card-modern h-100">
                    <div class="card-body p-4 d-flex align-items-center gap-3">
                        <div class="bg-primary bg-opacity-10 text-primary p-3 rounded-circle fs-3"><i class="fa-solid fa-users"></i></div>
                        <div>
                            <div class="text-light text-opacity-75 text-uppercase fw-bold" style="font-size:0.75rem; letter-spacing:1px">Total Donors</div>
                            <h2 class="fw-bold mb-0 text-white"><%= totalDonors %></h2>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card card-modern h-100">
                    <div class="card-body p-4 d-flex align-items-center gap-3">
                        <div class="bg-info bg-opacity-10 text-info p-3 rounded-circle fs-3"><i class="fa-solid fa-hospital"></i></div>
                        <div>
                            <div class="text-light text-opacity-75 text-uppercase fw-bold" style="font-size:0.75rem; letter-spacing:1px">Blood Banks</div>
                            <h2 class="fw-bold mb-0 text-white"><%= totalBanks %></h2>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card card-modern h-100">
                    <div class="card-body p-4 d-flex align-items-center gap-3">
                        <div class="bg-warning bg-opacity-10 text-warning p-3 rounded-circle fs-3"><i class="fa-solid fa-user-clock"></i></div>
                        <div>
                            <div class="text-light text-opacity-75 text-uppercase fw-bold" style="font-size:0.75rem; letter-spacing:1px">Pending Approvals</div>
                            <h2 class="fw-bold mb-0 text-white"><%= pendingApprovals %></h2>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card card-modern h-100">
                    <div class="card-body p-4 d-flex align-items-center gap-3">
                        <div class="bg-danger bg-opacity-10 text-danger p-3 rounded-circle fs-3"><i class="fa-solid fa-tower-broadcast"></i></div>
                        <div>
                            <div class="text-light text-opacity-75 text-uppercase fw-bold" style="font-size:0.75rem; letter-spacing:1px">Emergency Alerts</div>
                            <h2 class="fw-bold mb-0 text-white"><%= activeAlerts %></h2>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row fade-in-up delay-200">
            <!-- RECENT ACTIVITY -->
            <div class="col-md-8">
                <div class="card card-modern mb-4">
                    <div class="card-body p-4">
                        <h5 class="fw-bold mb-4"><i class="fa-solid fa-clock-rotate-left text-danger me-2"></i> Latest Registrations</h5>
                        <div class="table-responsive">
                            <table class="table table-modern align-middle mb-0 text-white">
                                <thead>
                                    <tr>
                                        <th>User Details</th>
                                        <th>Role</th>
                                        <th>Status</th>
                                        <th>Registered</th>
                                    </tr>
                                </thead>
                                <tbody>
                                <%
                                try {
                                    Firestore db = FirebaseConfig.getFirestore();
                                    // Order by descending created_at to get latest.
                                    // Due to limitations of not having an index in dev maybe, but limit(5) and orderBy is usually fine.
                                    List<QueryDocumentSnapshot> recentUsers = db.collection("users")
                                        .orderBy("created_at", com.google.cloud.firestore.Query.Direction.DESCENDING)
                                        .limit(5).get().get().getDocuments();
                                    
                                    for (QueryDocumentSnapshot doc : recentUsers) {
                                        String stat = doc.getString("status");
                                        String badgeCls = "badge-soft-success";
                                        if ("PENDING".equals(stat)) badgeCls = "badge-soft-warning";
                                        if ("REJECTED".equals(stat)) badgeCls = "badge-soft-danger";
                                        
                                        java.util.Date created = null;
                                        Object createdAtObj = doc.get("created_at");
                                        if (createdAtObj instanceof com.google.cloud.Timestamp) {
                                            created = ((com.google.cloud.Timestamp) createdAtObj).toDate();
                                        } else if (createdAtObj instanceof String) {
                                            try {
                                                created = java.sql.Timestamp.valueOf((String) createdAtObj);
                                            } catch (Exception ignores) {}
                                        }
                                %>
                                    <tr>
                                        <td><div class="fw-bold text-white"><%= doc.getString("full_name") %></div></td>
                                        <td><span class="badge badge-soft-info"><%= doc.getString("role") %></span></td>
                                        <td><span class="badge <%=badgeCls%>"><%= stat %></span></td>
                                        <td class="text-white-50" style="font-size:0.85rem;"><i class="fa-regular fa-calendar me-1"></i> <%= created != null ? new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(created) : "N/A" %></td>
                                    </tr>
                                <%  }
                                } catch(Exception e) { out.print("<tr><td colspan='4'>Error: "+e.getMessage()+"</td></tr>"); }
                                %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <!-- QUICK ACTIONS -->
            <div class="col-md-4">
                <div class="card card-modern h-100">
                    <div class="card-body p-4 position-relative z-1">
                        <h5 class="fw-bold mb-4"><i class="fa-solid fa-bolt text-danger me-2"></i> Quick Actions</h5>
                        <div class="d-flex flex-column gap-3">
                            <a href="<%=request.getContextPath()%>/adminPendingApprovals.jsp" class="btn btn-outline-premium rounded-pill p-3 text-start shadow-sm fw-bold">
                                <i class="fa-solid fa-user-check me-2"></i> Verify Pending Users
                            </a>
                            <a href="emergencyBroadcast.jsp" class="btn btn-outline-premium rounded-pill p-3 text-start fw-bold">
                                <i class="fa-solid fa-satellite-dish me-2"></i> Broadcast Emergency Alert
                            </a>
                            <a href="<%=request.getContextPath()%>/ExportReport" class="btn btn-outline-premium rounded-pill p-3 text-start fw-bold">
                                <i class="fa-solid fa-file-csv me-2"></i> Export System Report
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- PEER-TO-PEER REQUEST MONITORING -->
        <div class="row fade-in-up delay-300">
            <div class="col-12">
                <div class="card card-modern mb-5">
                    <div class="card-body p-4 p-md-5">
                        <h4 class="fw-bold mb-4"><i class="fa-solid fa-arrow-trend-down text-danger me-2"></i> Peer-to-Peer Request Monitoring</h4>
                        <div class="table-responsive">
                            <table class="table table-modern align-middle mb-0 text-white">
                                <thead>
                                    <tr>
                                        <th>Requester</th>
                                        <th>Group</th>
                                        <th>Hospital & City</th>
                                        <th>Urgency</th>
                                        <th>Status</th>
                                        <th>Created</th>
                                    </tr>
                                </thead>
                                <tbody>
                                <%
                                try {
                                    Firestore dbP2P = FirebaseConfig.getFirestore();
                                    List<QueryDocumentSnapshot> p2pReqs = dbP2P.collection("peer_requests")
                                        .orderBy("created_at", com.google.cloud.firestore.Query.Direction.DESCENDING)
                                        .limit(10).get().get().getDocuments();
                                    
                                    boolean hasP2pData = false;
                                    for (QueryDocumentSnapshot doc : p2pReqs) {
                                        hasP2pData = true;
                                %>
                                    <tr>
                                        <td><div class="fw-bold text-white"><%= doc.getString("requester_name") %></div></td>
                                        <td><span class="badge badge-soft-danger fs-6"><%= doc.getString("blood_group") %></span></td>
                                        <td><div class="text-white-50"><%= doc.getString("hospital_city") %></div></td>
                                        <td><%= doc.getString("urgency") %></td>
                                        <td><span class="badge badge-soft-warning"><%= doc.getString("status") %></span></td>
                                        <td class="text-white-50" style="font-size:0.85rem;"><%= doc.getString("created_at") %></td>
                                    </tr>
                                <%  }
                                    if (!hasP2pData) out.print("<tr><td colspan='6' class='text-center py-4 text-white-50'>No peer-to-peer requests found.</td></tr>");
                                } catch(Exception e) {}
                                %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </div>
</div>
<jsp:include page="/chatWidget.jsp" />
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
