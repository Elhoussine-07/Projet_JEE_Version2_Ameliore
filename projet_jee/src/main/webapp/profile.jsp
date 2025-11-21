<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.example.model.Student" %>
<%
    Student currentUser = (Student) request.getAttribute("currentUser");
    String successMessage = (String) session.getAttribute("successMessage");
    if (successMessage != null) {
        session.removeAttribute("successMessage");
    }
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mon Profil - Plateforme d'échange étudiant</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .profile-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 3rem 0;
            margin-bottom: 3rem;
        }
        .profile-avatar {
            width: 120px;
            height: 120px;
            background: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 3rem;
            color: #667eea;
            margin: 0 auto 1rem;
            border: 5px solid rgba(255,255,255,0.3);
        }
        .info-card {
            border: none;
            border-radius: 15px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }
        .info-label {
            font-weight: 600;
            color: #6c757d;
            margin-bottom: 5px;
        }
        .info-value {
            font-size: 1.1rem;
            color: #212529;
        }
        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 15px;
            padding: 20px;
            text-align: center;
        }
    </style>
</head>
<body>
<!-- Navigation -->
<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">
        <a class="navbar-brand" href="index.jsp">
            <i class="fas fa-graduation-cap me-2"></i>Échange Étudiant
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav me-auto">
                <li class="nav-item">
                    <a class="nav-link" href="${pageContext.request.contextPath}/products">
                        <i class="fas fa-shopping-cart me-1"></i>Ventes
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="${pageContext.request.contextPath}/donations">
                        <i class="fas fa-gift me-1"></i>Dons
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="${pageContext.request.contextPath}/lostfound">
                        <i class="fas fa-search me-1"></i>Objets trouvés
                    </a>
                </li>
            </ul>
            <ul class="navbar-nav">
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle active" href="#" id="navbarDropdown" role="button" data-bs-toggle="dropdown">
                        <i class="fas fa-user me-1"></i><%= currentUser.getName() %>
                    </a>
                    <ul class="dropdown-menu">
                        <li><a class="dropdown-item active" href="${pageContext.request.contextPath}/profile">
                            <i class="fas fa-user-circle me-2"></i>Mon Profil
                        </a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/products/add">Ajouter un produit</a></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/donations/add">Ajouter un don</a></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/lostfound/add">Signaler un objet</a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/auth/logout">Déconnexion</a></li>
                    </ul>
                </li>
            </ul>
        </div>
    </div>
</nav>

<!-- Profile Header -->
<section class="profile-header">
    <div class="container">
        <div class="row">
            <div class="col-lg-8 mx-auto text-center">
                <div class="profile-avatar">
                    <i class="fas fa-user"></i>
                </div>
                <h1 class="display-5 mb-2"><%= currentUser.getName() %></h1>
                <p class="lead mb-0">
                    <i class="fas fa-graduation-cap me-2"></i><%= currentUser.getFiliere() != null ? currentUser.getFiliere() : "Filière non renseignée" %>
                </p>
            </div>
        </div>
    </div>
</section>

<!-- Main Content -->
<section class="py-4">
    <div class="container">
        <% if (successMessage != null) { %>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <i class="fas fa-check-circle me-2"></i><%= successMessage %>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
        <% } %>

        <div class="row">
            <!-- Informations personnelles -->
            <div class="col-lg-8">
                <div class="card info-card">
                    <div class="card-header bg-white d-flex justify-content-between align-items-center">
                        <h5 class="mb-0">
                            <i class="fas fa-id-card me-2"></i>Informations personnelles
                        </h5>
                        <a href="${pageContext.request.contextPath}/profile/edit" class="btn btn-primary">
                            <i class="fas fa-edit me-2"></i>Modifier
                        </a>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <div class="info-label">
                                    <i class="fas fa-user me-2"></i>Nom complet
                                </div>
                                <div class="info-value"><%= currentUser.getName() %></div>
                            </div>
                            <div class="col-md-6 mb-3">
                                <div class="info-label">
                                    <i class="fas fa-envelope me-2"></i>Email
                                </div>
                                <div class="info-value"><%= currentUser.getEmail() %></div>
                            </div>
                            <div class="col-md-6 mb-3">
                                <div class="info-label">
                                    <i class="fas fa-graduation-cap me-2"></i>Filière
                                </div>
                                <div class="info-value">
                                    <%= currentUser.getFiliere() != null && !currentUser.getFiliere().isEmpty() ?
                                            currentUser.getFiliere() :
                                            "<span class='text-muted'>Non renseigné</span>" %>
                                </div>
                            </div>
                            <div class="col-md-6 mb-3">
                                <div class="info-label">
                                    <i class="fas fa-phone me-2"></i>Téléphone
                                </div>
                                <div class="info-value">
                                    <%= currentUser.getPhone() != null && !currentUser.getPhone().isEmpty() ?
                                            currentUser.getPhone() :
                                            "<span class='text-muted'>Non renseigné</span>" %>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Statistiques -->
            <div class="col-lg-4">
                <div class="stat-card mb-3">
                    <i class="fas fa-shopping-cart fa-2x mb-2"></i>
                    <h3 class="mb-0"><%= currentUser.getProducts() != null ? currentUser.getProducts().size() : 0 %></h3>
                    <p class="mb-0">Produits en vente</p>
                </div>
                <div class="stat-card mb-3" style="background: linear-gradient(135deg, #28a745 0%, #20c997 100%);">
                    <i class="fas fa-gift fa-2x mb-2"></i>
                    <h3 class="mb-0"><%= currentUser.getDonations() != null ? currentUser.getDonations().size() : 0 %></h3>
                    <p class="mb-0">Dons proposés</p>
                </div>
                <div class="stat-card" style="background: linear-gradient(135deg, #ffc107 0%, #fd7e14 100%);">
                    <i class="fas fa-search fa-2x mb-2"></i>
                    <h3 class="mb-0"><%= currentUser.getLostAndFounds() != null ? currentUser.getLostAndFounds().size() : 0 %></h3>
                    <p class="mb-0">Objets trouvés</p>
                </div>
            </div>
        </div>

        <!-- Actions rapides -->
        <div class="row mt-4">
            <div class="col-12">
                <div class="card info-card">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">
                            <i class="fas fa-bolt me-2"></i>Actions rapides
                        </h5>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-4 mb-3">
                                <a href="${pageContext.request.contextPath}/products?filter=mine" class="btn btn-outline-primary w-100">
                                    <i class="fas fa-shopping-cart me-2"></i>Mes ventes
                                </a>
                            </div>
                            <div class="col-md-4 mb-3">
                                <a href="${pageContext.request.contextPath}/donations?filter=mine" class="btn btn-outline-success w-100">
                                    <i class="fas fa-gift me-2"></i>Mes dons
                                </a>
                            </div>
                            <div class="col-md-4 mb-3">
                                <a href="${pageContext.request.contextPath}/lostfound?filter=mine" class="btn btn-outline-warning w-100">
                                    <i class="fas fa-search me-2"></i>Mes objets trouvés
                                </a>
                            </div>
                            <div class="col-md-4 mb-3">
                                <a href="${pageContext.request.contextPath}/donations/interests" class="btn btn-outline-info w-100">
                                    <i class="fas fa-heart me-2"></i>Intérêts reçus
                                </a>
                            </div>
                            <div class="col-md-4 mb-3">
                                <a href="${pageContext.request.contextPath}/lostfound/claims" class="btn btn-outline-secondary w-100">
                                    <i class="fas fa-hand-paper me-2"></i>Réclamations reçues
                                </a>
                            </div>
                            <div class="col-md-4 mb-3">
                                <a href="${pageContext.request.contextPath}/profile/edit" class="btn btn-outline-dark w-100">
                                    <i class="fas fa-cog me-2"></i>Paramètres
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Footer -->
<footer class="bg-dark text-light py-4 mt-5">
    <div class="container text-center">
        <p class="mb-0">&copy; 2025 Plateforme d'échange étudiant. Tous droits réservés.</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>