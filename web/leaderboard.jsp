<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Leaderboard | LifeFlow</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%=request.getContextPath()%>/assets/css/theme.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        .leaderboard-header {
            padding: 10rem 0 4rem;
            background: radial-gradient(circle at top, rgba(225, 29, 72, 0.15) 0%, transparent 70%);
            text-align: center;
        }
        .trophy-glow {
            width: 100px;
            height: 100px;
            background: linear-gradient(135deg, #fbbf24, #d97706);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 3rem;
            color: white;
            margin: 0 auto 2rem;
            box-shadow: 0 0 40px rgba(251, 191, 36, 0.4);
            position: relative;
        }
        .trophy-glow::after {
            content: '';
            position: absolute;
            inset: -10px;
            border: 2px dashed rgba(251, 191, 36, 0.3);
            border-radius: 50%;
            animation: rotate 10s linear infinite;
        }
        @keyframes rotate { from { transform: rotate(0deg); } to { transform: rotate(360deg); } }

        .leaderboard-container {
            max-width: 900px;
            margin: 0 auto 8rem;
        }
        .empty-state-card {
            background: var(--surface-dark);
            border: var(--border-glass);
            border-radius: var(--radius-lg);
            padding: 5rem;
            text-align: center;
            background: radial-gradient(circle at center, rgba(255, 255, 255, 0.02), transparent);
        }
        .medal-icon {
            font-size: 4rem;
            opacity: 0.1;
            margin-bottom: 2rem;
        }
        .rank-table {
            background: var(--surface-dark);
            border: var(--border-glass);
            border-radius: var(--radius-xl);
            overflow: hidden;
            box-shadow: var(--shadow-premium);
        }
        .rank-row {
            padding: 1.5rem 2rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
            display: flex;
            align-items: center;
            transition: var(--transition-premium);
        }
        .rank-row:last-child { border-bottom: none; }
        .rank-row:hover { background: rgba(255, 255, 255, 0.02); }
        
        .rank-number {
            width: 50px;
            font-weight: 800;
            font-size: 1.25rem;
            color: var(--text-secondary);
        }
        .rank-1 .rank-number { color: #fbbf24; }
        .rank-2 .rank-number { color: #94a3b8; }
        .rank-3 .rank-number { color: #d97706; }
        
        .donor-avatar {
            width: 48px;
            height: 48px;
            background: var(--bg-dark);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            color: var(--primary-crimson);
            margin-right: 1.5rem;
        }
        .count-badge {
            margin-left: auto;
            background: rgba(225, 29, 72, 0.1);
            color: var(--primary-crimson);
            padding: 0.5rem 1.25rem;
            border-radius: var(--radius-pill);
            font-weight: 700;
        }
    </style>
</head>
<body>

<%@ include file="/WEB-INF/fragments/header.jspf" %>

<div class="leaderboard-header">
    <div class="container fade-in-up">
        <div class="trophy-glow">
            <i class="fa-solid fa-trophy"></i>
        </div>
        <h1 class="display-3 fw-bold text-white mb-3" style="font-family: 'Poppins';">Lifesaver Leaderboard</h1>
        <p class="text-secondary fs-5 mx-auto" style="max-width: 650px;">
            Recognizing the top contributors across the network. Because of these heroes, countless lives are saved every single day.
        </p>
    </div>
</div>

<main class="container leaderboard-container fade-in-up delay-100">
    <!-- Real-time Container -->
    <div id="leaderboardContent">
        <!-- Default Empty State -->
        <div class="empty-state-card">
            <div class="medal-icon">
                <i class="fa-solid fa-medal"></i>
            </div>
            <h2 class="text-white fw-bold mb-3">Awaiting Our First Heroes</h2>
            <p class="text-secondary mb-0">The leaderboard will update as soon as donations are completed.</p>
        </div>
    </div>
</main>

<%@ include file="/WEB-INF/fragments/footer.jspf" %>

<!-- Firebase SDK -->
<script src="https://www.gstatic.com/firebasejs/9.23.0/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/9.23.0/firebase-firestore-compat.js"></script>

<script>
    // Firebase Configuration - Official Config Implementation
    const firebaseConfig = {
        apiKey: "AIzaSyBwXhgtNkvU_NZdo7f1lH0d3rhpeC4L6hU",
        authDomain: "lifeflow-30d1a.firebaseapp.com",
        projectId: "lifeflow-30d1a",
        storageBucket: "lifeflow-30d1a.appspot.com",
        messagingSenderId: "715011188489",
        appId: "1:715011188489:web:99155d5421d27c46c295d8"
    };

    // Initialize Firebase
    let db = null;
    try {
        const app = firebase.initializeApp(firebaseConfig);
        db = firebase.firestore(app);
        console.log("Firebase initialized successfully with project lifeflow-30d1a");
    } catch(e) {
        console.error("Firebase init failed:", e);
    }

    function renderLeaderboard(donors) {
        const container = document.getElementById('leaderboardContent');
        if (!donors || donors.length === 0) return; // Keep empty state

        let html = '<div class="rank-table">';
        donors.forEach((donor, index) => {
            const initials = donor.name ? donor.name.split(' ').map(n => n[0]).join('') : 'D';
            html += `
                <div class="rank-row rank-${index + 1}">
                    <div class="rank-number">#${index + 1}</div>
                    <div class="donor-avatar">${initials}</div>
                    <div class="donor-info">
                        <div class="text-white fw-bold">${donor.name || 'Anonymous Donor'}</div>
                        <div class="text-secondary small">Verified Contributor</div>
                    </div>
                    <div class="count-badge">${donor.count} Donations</div>
                </div>
            `;
        });
        html += '</div>';
        container.innerHTML = html;
    </div>

    // Listen for real-time updates
    if (db) {
        db.collection("users")
          .where("role", "==", "DONOR")
          .where("donation_count", ">", 0)
          .orderBy("donation_count", "desc")
          .limit(10)
          .onSnapshot((querySnapshot) => {
            const donors = [];
            querySnapshot.forEach((doc) => {
                const data = doc.data();
                donors.push({
                    name: data.full_name,
                    count: data.donation_count
                });
            });
            renderLeaderboard(donors);
          }, (error) => {
              console.error("Firestore listen failed:", error);
          });
    } else {
        // Mock data for demo purposes if config is missing
        console.warn("Firebase not configured. Showing demo data.");
        /* 
        setTimeout(() => {
            renderLeaderboard([
                { name: "Vijay Shriram", count: 12 },
                { name: "John Smith", count: 8 },
                { name: "Sarah Williams", count: 5 }
            ]);
        }, 1000);
        */
    }
</script>

</body>
</html>
