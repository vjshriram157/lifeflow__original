<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>LifeFlow - Premium Blood Bank Management</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%=request.getContextPath()%>/assets/css/theme.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        .hero-section {
            padding: 12rem 0 8rem;
            background: radial-gradient(circle at top right, rgba(225, 29, 72, 0.1), transparent),
                        radial-gradient(circle at bottom left, rgba(15, 23, 42, 1), #020617);
            text-align: center;
        }
        .hero-title {
            font-family: 'Poppins', sans-serif;
            font-weight: 800;
            font-size: 5rem;
            line-height: 1.1;
            margin-bottom: 2rem;
            letter-spacing: -2px;
        }
        .hero-title span.outline {
            -webkit-text-stroke: 1px rgba(255, 255, 255, 0.3);
            color: transparent;
        }
        .hero-subtitle {
            color: var(--text-secondary);
            font-size: 1.25rem;
            max-width: 700px;
            margin: 0 auto 4rem;
            line-height: 1.6;
        }
        .vision-card {
            background: linear-gradient(180deg, rgba(225, 29, 72, 0.05) 0%, transparent 100%);
            border: var(--border-glass);
            border-radius: var(--radius-lg);
            padding: 3rem;
            height: 100%;
        }
        .icon-circle {
            width: 64px;
            height: 64px;
            background: rgba(225, 29, 72, 0.1);
            color: var(--primary-crimson);
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            margin-bottom: 2rem;
            font-size: 1.5rem;
        }
        .feature-grid {
            padding: 8rem 0;
        }
        .section-header {
            text-align: center;
            margin-bottom: 5rem;
        }
        .section-tag {
            color: var(--primary-crimson);
            font-weight: 700;
            letter-spacing: 2px;
            text-transform: uppercase;
            font-size: 0.85rem;
            margin-bottom: 1rem;
            display: block;
        }
    </style>
</head>
<body>

<%@ include file="/WEB-INF/fragments/header.jspf" %>

<!-- Hero Section -->
<section class="hero-section">
    <div class="container fade-in-up">
        <h1 class="hero-title">
            <span class="outline"><fmt:message key="hero.title_part1" /></span> <span style="color: var(--primary-crimson)"><fmt:message key="hero.title_part2" /></span><br>
            <fmt:message key="hero.title_part3" /> <span style="color: var(--primary-crimson)"><fmt:message key="hero.title_part4" /></span>
        </h1>
        <p class="hero-subtitle">
            <fmt:message key="hero.subtitle" />
        </p>
        
        <div class="row g-4 justify-content-center text-start mt-5">
            <div class="col-lg-5">
                <div class="vision-card">
                    <div class="icon-circle">
                        <i class="fa-solid fa-eye"></i>
                    </div>
                    <h3 class="text-white fw-bold mb-3"><fmt:message key="vision.title" /></h3>
                    <p class="text-secondary mb-0"><fmt:message key="vision.text" /></p>
                </div>
            </div>
            <div class="col-lg-5">
                <div class="vision-card">
                    <div class="icon-circle">
                        <i class="fa-solid fa-bullseye"></i>
                    </div>
                    <h3 class="text-white fw-bold mb-3"><fmt:message key="mission.title" /></h3>
                    <p class="text-secondary mb-0"><fmt:message key="mission.text" /></p>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Features Section -->
<section class="feature-grid">
    <div class="container">
        <div class="section-header">
            <span class="section-tag">Core Capabilities</span>
            <h2 class="display-4 fw-bold text-white">Advanced Healthcare Framework</h2>
        </div>
        
        <div class="row g-4 justify-content-center">
            <div class="col-lg-4">
                <div class="card-premium p-5 h-100">
                    <div class="icon-circle">
                        <i class="fa-solid fa-clock"></i>
                    </div>
                    <h4 class="text-white fw-bold mb-3"><fmt:message key="features.alerts.title" /></h4>
                    <p class="text-secondary mb-0"><fmt:message key="features.alerts.text" /></p>
                </div>
            </div>
            <div class="col-lg-4">
                <div class="card-premium p-5 h-100">
                    <div class="icon-circle">
                        <i class="fa-solid fa-user-shield"></i>
                    </div>
                    <h4 class="text-white fw-bold mb-3"><fmt:message key="features.donors.title" /></h4>
                    <p class="text-secondary mb-0"><fmt:message key="features.donors.text" /></p>
                </div>
            </div>
            <div class="col-lg-4">
                <div class="card-premium p-5 h-100">
                    <div class="icon-circle">
                        <i class="fa-solid fa-chart-pie"></i>
                    </div>
                    <h4 class="text-white fw-bold mb-3"><fmt:message key="features.tracking.title" /></h4>
                    <p class="text-secondary mb-0"><fmt:message key="features.tracking.text" /></p>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Support Section -->
<section class="container mb-5 pb-5">
    <div class="card-premium p-5 text-center" style="background: radial-gradient(circle at center, rgba(225, 29, 72, 0.1), transparent);">
        <div class="icon-circle mx-auto">
            <i class="fa-solid fa-headset"></i>
        </div>
        <h2 class="display-5 fw-bold text-white mb-3"><fmt:message key="support.title" /></h2>
        <p class="text-secondary fs-5 mx-auto mb-5" style="max-width: 600px;">
            <fmt:message key="support.subtitle" />
        </p>
        <a href="<%=request.getContextPath()%>/contact.jsp" class="btn btn-join py-3 px-5 fs-5">
            <i class="fa-solid fa-comments me-2"></i> <fmt:message key="support.btn" />
        </a>
    </div>
</section>

<%@ include file="/WEB-INF/fragments/footer.jspf" %>

<jsp:include page="/chatWidget.jsp" />
</body>
</html>
