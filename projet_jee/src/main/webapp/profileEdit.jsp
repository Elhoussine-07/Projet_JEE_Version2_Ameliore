<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.example.model.Student" %>
<%
    Student currentUser = (Student) request.getAttribute("currentUser");
    String error = (String) request.getAttribute("error");
    String passwordError = (String) request.getAttribute("passwordError");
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
    <title>Modifier mon profil - Plateforme d'échange étudiant</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .profile-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 3rem 0;
            margin-bottom: 3rem;
        }
        .card-custom {
            border: none;
            border-radius: 15px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            margin-bottom: 20px;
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
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/profile">
                            <i class="fas fa-user-circle me-2"></i>Mon Profil
                        </a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/auth/logout">Déconnexion</a></li>
                    </ul>
                </li>
            </ul>
        </div>
    </div>
</nav>

<!-- Header -->
<section class="profile-header">
    <div class="container">
        <div class="row">
            <div class="col-lg-8 mx-auto text-center">
                <h1 class="display-5 mb-3">
                    <i class="fas fa-user-edit me-3"></i>Modifier mon profil
                </h1>
                <p class="lead">Mettez à jour vos informations personnelles</p>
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
            <div class="col-lg-8 mx-auto">
                <!-- Formulaire informations personnelles -->
                <div class="card card-custom">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">
                            <i class="fas fa-id-card me-2"></i>Informations personnelles
                        </h5>
                    </div>
                    <div class="card-body">
                        <% if (error != null) { %>
                        <div class="alert alert-danger alert-dismissible fade show">
                            <i class="fas fa-exclamation-triangle me-2"></i><%= error %>
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } %>

                        <form action="${pageContext.request.contextPath}/profile/update" method="post">
                            <div class="mb-3">
                                <label for="name" class="form-label">
                                    <i class="fas fa-user me-2"></i>Nom complet <span class="text-danger">*</span>
                                </label>
                                <input type="text" class="form-control" id="name" name="name"
                                       value="<%= currentUser.getName() %>" required>
                            </div>

                            <div class="mb-3">
                                <label for="email" class="form-label">
                                    <i class="fas fa-envelope me-2"></i>Email <span class="text-danger">*</span>
                                </label>
                                <input type="email" class="form-control" id="email" name="email"
                                       value="<%= currentUser.getEmail() %>" required>
                                <div class="form-text">
                                    Votre adresse email pour vous connecter
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="filiere" class="form-label">
                                    <i class="fas fa-graduation-cap me-2"></i>Filière
                                </label>
                                <input type="text" class="form-control" id="filiere" name="filiere"
                                       value="<%= currentUser.getFiliere() != null ? currentUser.getFiliere() : "" %>"
                                       placeholder="Ex: Informatique, Génie Civil...">
                                <div class="form-text">
                                    Votre filière d'études
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="phone" class="form-label">
                                    <i class="fas fa-phone me-2"></i>Téléphone
                                </label>
                                <input type="tel" class="form-control" id="phone" name="phone"
                                       value="<%= currentUser.getPhone() != null ? currentUser.getPhone() : "" %>"
                                       placeholder="Ex: 0612345678">
                                <div class="form-text">
                                    Votre numéro pour être contacté (recommandé)
                                </div>
                            </div>

                            <div class="d-flex justify-content-between">
                                <a href="${pageContext.request.contextPath}/profile" class="btn btn-outline-secondary">
                                    <i class="fas fa-arrow-left me-2"></i>Retour
                                </a>
                                <button type="submit" class="btn btn-primary">
                                    <i class="fas fa-save me-2"></i>Enregistrer les modifications
                                </button>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- Formulaire changement de mot de passe -->
                <div class="card card-custom">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">
                            <i class="fas fa-lock me-2"></i>Changer le mot de passe
                        </h5>
                    </div>
                    <div class="card-body">
                        <% if (passwordError != null) { %>
                        <div class="alert alert-danger alert-dismissible fade show">
                            <i class="fas fa-exclamation-triangle me-2"></i><%= passwordError %>
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } %>

                        <form action="${pageContext.request.contextPath}/profile/change-password" method="post">
                            <div class="mb-3">
                                <label for="currentPassword" class="form-label">
                                    <i class="fas fa-key me-2"></i>Mot de passe actuel <span class="text-danger">*</span>
                                </label>
                                <input type="password" class="form-control" id="currentPassword"
                                       name="currentPassword" required>
                            </div>

                            <div class="mb-3">
                                <label for="newPassword" class="form-label">
                                    <i class="fas fa-lock me-2"></i>Nouveau mot de passe <span class="text-danger">*</span>
                                </label>
                                <input type="password" class="form-control" id="newPassword"
                                       name="newPassword" required minlength="6">
                                <div class="form-text">
                                    Minimum 6 caractères
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="confirmPassword" class="form-label">
                                    <i class="fas fa-lock me-2"></i>Confirmer le nouveau mot de passe <span class="text-danger">*</span>
                                </label>
                                <input type="password" class="form-control" id="confirmPassword"
                                       name="confirmPassword" required minlength="6">
                            </div>

                            <button type="submit" class="btn btn-warning w-100">
                                <i class="fas fa-key me-2"></i>Changer le mot de passe
                            </button>
                        </form>
                    </div>
                </div>

                <!-- Zone de danger -->
                <div class="card card-custom border-danger">
                    <div class="card-header bg-danger text-white">
                        <h5 class="mb-0">
                            <i class="fas fa-exclamation-triangle me-2"></i>Zone de danger
                        </h5>
                    </div>
                    <div class="card-body">
                        <p class="text-muted mb-3">
                            Une fois votre compte supprimé, toutes vos données seront définitivement perdues.
                        </p>
                        <button class="btn btn-outline-danger" data-bs-toggle="modal" data-bs-target="#deleteAccountModal">
                            <i class="fas fa-trash me-2"></i>Supprimer mon compte
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Modal de suppression de compte -->
<div class="modal fade" id="deleteAccountModal" tabindex="-1" aria-labelledby="deleteAccountModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title" id="deleteAccountModalLabel">
                    <i class="fas fa-exclamation-triangle me-2"></i>Supprimer mon compte
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="alert alert-danger">
                    <strong>Attention !</strong> Cette action est irréversible.
                </div>
                <p>Êtes-vous sûr de vouloir supprimer votre compte ?</p>
                <p>Toutes vos données seront définitivement supprimées :</p>
                <ul>
                    <li>Vos produits en vente</li>
                    <li>Vos dons</li>
                    <li>Vos objets trouvés</li>
                    <li>Votre historique</li>
                </ul>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Annuler</button>
                <button type="button" class="btn btn-danger" disabled>
                    Supprimer mon compte (fonctionnalité désactivée)
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Footer -->
<footer class="bg-dark text-light py-4 mt-5">
    <div class="container text-center">
        <p class="mb-0">&copy; 2025 Plateforme d'échange étudiant. Tous droits réservés.</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>