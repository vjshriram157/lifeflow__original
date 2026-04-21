<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.bloodbank.util.FirebaseConfig,com.google.cloud.firestore.*,com.google.api.core.ApiFuture,java.util.List" %>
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
    <title>Emergency Broadcast | Admin | LifeFlow</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="<%=request.getContextPath()%>/assets/css/theme.css?v=4" rel="stylesheet">
</head>
<body>
<div class="d-flex">
    <!-- SIDEBAR -->
    <% request.setAttribute("activePage", "emergencies"); %>
    <jsp:include page="/WEB-INF/fragments/sidebar-admin.jspf" />

    <!-- MAIN CONTENT -->
    <div class="container-fluid p-4 p-md-5 w-100">
        <div class="d-flex justify-content-between align-items-center mb-5 fade-in-up">
            <div>
                <h2 class="fw-bold mb-1">Emergency Operations Center</h2>
                <p class="text-white-50">Broadcast critical alerts instantly to registered donors within range.</p>
            </div>
        </div>
        
        <div class="card card-modern border-0 mb-4 fade-in-up delay-100">
            <div class="card-body p-4 p-md-5">
                <div class="d-flex justify-content-between align-items-center mb-4 pb-3 border-bottom">
                    <h4 class="fw-bold mb-0 text-danger"><i class="fa-solid fa-triangle-exclamation me-2"></i> Critical Low Stocks Action Required</h4>
                    <span class="badge badge-soft-danger fs-6 border border-danger">Safety Limit &lt; 5</span>
                </div>
                
                <div class="table-responsive">
                    <table class="table table-modern align-middle mb-0 text-white">
                        <thead class="text-white-50 text-uppercase" style="font-size: 0.75rem; letter-spacing: 1px;">
                            <tr>
                                <th>Facility Details</th>
                                <th>City / Area</th>
                                <th>Crit. Blood Group</th>
                                <th>Current Stock Vol.</th>
                                <th class="text-end">Rapid Action</th>
                            </tr>
                        </thead>
                        <tbody>

                        <%
    boolean any = false;
    try {
        Firestore db = FirebaseConfig.getFirestore();
        // Fetch all stock that has units < 5
        ApiFuture<QuerySnapshot> stockFuture = db.collection("blood_stock").whereLessThan("units", 5L).get();
        List<QueryDocumentSnapshot> lowStockDocs = stockFuture.get().getDocuments();

        for (QueryDocumentSnapshot sDoc : lowStockDocs) {
            String bankId = sDoc.getString("blood_bank_id");
            if (bankId == null) continue;

            DocumentSnapshot bankDoc = db.collection("blood_banks").document(bankId).get().get();
            if (!bankDoc.exists() || !"APPROVED".equalsIgnoreCase(bankDoc.getString("status"))) {
                continue;
            }

            any = true;
            String bankName = bankDoc.getString("bank_name");
            String city = bankDoc.getString("city");
            String bloodGroup = sDoc.getString("blood_group");
            Long units = sDoc.getLong("units");
            long safetyStock = 5;
%>
                            <tr>
                                <td>
                                    <div class="fw-bold text-white"><%= bankName != null ? bankName : "Unknown Bank" %></div>
                                    <div class="text-light text-opacity-75 small"><i class="fa-solid fa-boxes-stacked me-1"></i> Auto System Trigger</div>
                                </td>
                                <td class="text-light text-opacity-75"><i class="fa-solid fa-location-dot me-1 text-danger"></i> <%= city != null ? city : "N/A" %></td>
                                <td>
                                    <span class="badge bg-danger rounded-pill px-3 fs-6 shadow-sm"><i class="fa-solid fa-droplet me-1"></i> <%= bloodGroup %></span>
                                </td>
                                <td>
                                    <h5 class="fw-bold mb-0 text-white">
                                        <%= units != null ? units : 0 %> <span class="text-white-50 fs-6 fw-normal">/ <%= safetyStock %> Required</span>
                                    </h5>
                                </td>
                                <td class="text-end">
                                    <button class="btn btn-premium btn-sm rounded-pill px-4 fw-bold shadow-sm"
                                            onclick="sendBroadcast('<%= bankId %>', '<%= bankName != null ? bankName.replace("'", "\\'") : "" %>', '<%= bloodGroup != null ? bloodGroup : "" %>')">
                                        <i class="fa-solid fa-podcast me-1"></i> Dispatch Request
                                    </button>
                                </td>
                            </tr>
<%
        }

        // Fetch all manual emergencies
        ApiFuture<QuerySnapshot> manualAlertsFuture = db.collection("emergency_alerts").whereEqualTo("status", "ACTIVE_MANUAL").get();
        List<QueryDocumentSnapshot> manualAlertDocs = manualAlertsFuture.get().getDocuments();

        for (QueryDocumentSnapshot aDoc : manualAlertDocs) {
            String bankId = aDoc.getString("bank_id");
            if (bankId == null) continue;

            DocumentSnapshot bankDoc = db.collection("blood_banks").document(bankId).get().get();
            if (!bankDoc.exists() || !"APPROVED".equalsIgnoreCase(bankDoc.getString("status"))) {
                continue;
            }

            any = true;
            String bankName = bankDoc.getString("bank_name");
            String city = bankDoc.getString("city");
            String bloodGroup = aDoc.getString("blood_group");
            String msg = aDoc.getString("message");
%>
                            <tr>
                                <td>
                                    <div class="fw-bold text-white"><%= bankName != null ? bankName : "Unknown Bank" %></div>
                                    <div class="text-danger small fw-bold"><i class="fa-solid fa-triangle-exclamation me-1"></i> Manual Override</div>
                                </td>
                                <td class="text-light text-opacity-75"><i class="fa-solid fa-location-dot me-1 text-danger"></i> <%= city != null ? city : "N/A" %></td>
                                <td>
                                    <span class="badge bg-danger rounded-pill px-3 fs-6 shadow-sm"><i class="fa-solid fa-droplet me-1"></i> <%= bloodGroup %></span>
                                </td>
                                <td>
                                    <span class="small text-white-50"><em>"<%= msg != null ? msg : "Urgent request." %>"</em></span>
                                </td>
                                <td class="text-end">
                                    <button class="btn btn-outline-danger btn-sm rounded-pill px-4 fw-bold"
                                            onclick="sendBroadcast('<%= bankId %>', '<%= bankName != null ? bankName.replace("'", "\\'") : "" %>', '<%= bloodGroup != null ? bloodGroup : "" %>')">
                                        <i class="fa-solid fa-podcast me-1"></i> Push Again
                                    </button>
                                </td>
                            </tr>
<%
        }
    } catch (Exception e) {
        out.print("<tr><td colspan='5' class='text-danger text-center py-5'><strong>Error loading critical data:</strong> " + e.getMessage() + "</td></tr>");
    }

    if (!any) {
%>
                            <tr>
                                <td colspan="5" class="text-center text-white-50 py-5">
                                    <i class="fa-solid fa-shield-heart fs-1 text-success mb-3 opacity-50"></i>
                                    <h5 class="fw-bold">All Supplies Stable</h5>
                                    <p class="mb-0">No blood groups are reporting levels beneath the safety stock threshold.</p>
                                </td>
                            </tr>
<%
    }
%>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Toast Notification -->
<div class="position-fixed top-0 end-0 p-4" style="z-index: 9999;">
    <div id="dispatchToast" class="toast align-items-center border-0" role="alert" aria-live="assertive" data-bs-autohide="true" data-bs-delay="6000">
        <div class="d-flex">
            <div class="toast-body fw-bold" id="toastMessage" style="font-size: 1rem;"></div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
        </div>
    </div>
</div>

<script>
    function showToast(message, isSuccess) {
        const toastEl = document.getElementById('dispatchToast');
        const msgEl = document.getElementById('toastMessage');
        msgEl.textContent = message;
        toastEl.className = 'toast align-items-center border-0 text-white ' + (isSuccess ? 'bg-success' : 'bg-danger');
        const toast = new bootstrap.Toast(toastEl);
        toast.show();
    }

    function sendBroadcast(bankId, bankName, bloodGroup) {
        if (!confirm('Dispatch high-priority alert for ' + bloodGroup + ' donors near ' + bankName + '?')) {
            return;
        }

        const btn = event.currentTarget;
        const originalHtml = btn.innerHTML;
        btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin me-1"></i> Dispatching...';
        btn.disabled = true;

        const formData = new URLSearchParams();
        formData.append('bankId', bankId);
        formData.append('bloodGroup', bloodGroup);
        formData.append('radiusKm', '100');

        fetch('<%= request.getContextPath() %>/api/emergency-broadcast', {
            method: 'POST',
            body: formData,
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
        })
        .then(async res => {
            const data = await res.json();
            if (res.ok) {
                showToast('✅ Dispatched! ' + (data.emailCount || 0) + ' donors notified by email.', true);
            } else {
                showToast('❌ Error: ' + (data.error || 'Dispatch failed'), false);
            }
        })
        .catch(err => {
            showToast('❌ Network error: Could not reach dispatch server.', false);
            console.error(err);
        })
        .finally(() => {
            btn.innerHTML = originalHtml;
            btn.disabled = false;
        });
    }
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
