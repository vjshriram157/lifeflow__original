<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Features | LifeFlow</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="<%=request.getContextPath()%>/assets/css/theme.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        .features-header {
            padding: 10rem 0 5rem;
            background: linear-gradient(180deg, #020617 0%, var(--bg-dark) 100%);
            text-align: center;
        }
        .accent-pill {
            background: rgba(225, 29, 72, 0.15);
            color: var(--primary-crimson);
            border-radius: var(--radius-pill);
            padding: 0.5rem 1.2rem;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }
        .feature-showcase {
            padding: 5rem 0;
        }
        .showcase-card {
            background: var(--surface-dark);
            border: var(--border-glass);
            border-radius: var(--radius-lg);
            padding: 3.5rem;
            height: 100%;
            transition: var(--transition-premium);
            text-align: center;
        }
        .showcase-card:hover {
            transform: translateY(-10px);
            border-color: rgba(225, 29, 72, 0.4);
            box-shadow: var(--shadow-premium);
        }
        .icon-box {
            width: 80px;
            height: 80px;
            background: rgba(225, 29, 72, 0.1);
            color: var(--primary-crimson);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            margin: 0 auto 2.5rem;
        }
    </style>
</head>
<body>

<%@ include file="/WEB-INF/fragments/header.jspf" %>

<div class="features-header">
    <div class="container fade-in-up">
        <div class="accent-pill mb-4">
            <i class="fa-solid fa-microchip"></i> <fmt:message key="nav.features_tag" />
        </div>
        <h1 class="display-3 fw-bold text-white mb-4" style="font-family: 'Poppins';"><fmt:message key="nav.features_title" /></h1>
        <p class="text-secondary fs-5 mx-auto" style="max-width: 650px;"><fmt:message key="nav.features_subtitle" /></p>
    </div>
</div>

<main class="feature-showcase container mb-5 pb-5">
    <div class="row g-4 fade-in-up delay-100">
        
        <div class="col-lg-6">
            <div class="showcase-card">
                <div class="icon-box">
                    <i class="fa-solid fa-magnifying-glass-location"></i>
                </div>
                <h3 class="text-white fw-bold mb-3"><fmt:message key="nav.feat.search" /></h3>
                <p class="text-secondary fs-5"><fmt:message key="nav.feat.search_text" /></p>
            </div>
        </div>

        <div class="col-lg-6">
            <div class="showcase-card">
                <div class="icon-box">
                    <i class="fa-solid fa-boxes-stacked"></i>
                </div>
                <h3 class="text-white fw-bold mb-3"><fmt:message key="nav.feat.stock" /></h3>
                <p class="text-secondary fs-5"><fmt:message key="nav.feat.stock_text" /></p>
            </div>
        </div>

        <div class="col-lg-6">
            <div class="showcase-card">
                <div class="icon-box">
                    <i class="fa-solid fa-comment-sms"></i>
                </div>
                <h3 class="text-white fw-bold mb-3"><fmt:message key="nav.feat.alerts" /></h3>
                <p class="text-secondary fs-5"><fmt:message key="nav.feat.alerts_text" /></p>
            </div>
        </div>

        <div class="col-lg-6">
            <div class="showcase-card">
                <div class="icon-box">
                    <i class="fa-solid fa-cloud-bolt"></i>
                </div>
                <h3 class="text-white fw-bold mb-3"><fmt:message key="nav.feat.firebase" /></h3>
                <p class="text-secondary fs-5"><fmt:message key="nav.feat.firebase_text" /></p>
            </div>
        </div>

    </div>
</main>

<%@ include file="/WEB-INF/fragments/footer.jspf" %>

</body>
</html>
