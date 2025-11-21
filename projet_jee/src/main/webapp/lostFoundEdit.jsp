<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.example.model.LostAndFound" %>
<%@ page import="com.example.model.Student" %>
<%
    LostAndFound lostAndFound = (LostAndFound) request.getAttribute("lostAndFound");
    Student currentUser = (Student) request.getAttribute("currentUser");
    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Modifier l'objet - Plateforme d'échange étudiant</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .form-section {
            background: linear-gradient(135deg, #ffc107 0%, #fd7e14 100%);
            color: white;
            padding: 3rem 0;
            margin-bottom: 3rem;
        }
        .card-custom {
            border: none;
            border-radius: 15px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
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
                    <a class="nav-link active" href="${pageContext.request.contextPath}/lostfound">
                        <i class="fas fa-search me-1"></i>Objets trouvés
                    </a>
                </li>
            </ul>
            <ul class="navbar-nav">
                <% if (currentUser != null) { %>
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" href="#" id="navbarDropdown" role="button" data-bs-toggle="dropdown">
                        <i class="fas fa-user me-1"></i><%= currentUser.getName() %>
                    </a>
                    <ul class="dropdown-menu">
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/products/add">Ajouter un produit</a></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/donations/add">Ajouter un don</a></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/lostfound/add">Signaler un objet</a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/auth/logout">Déconnexion</a></li>
                    </ul>
                </li>
                <% } %>
            </ul>
        </div>
    </div>
</nav>

<!-- Header Section -->
<section class="form-section">
    <div class="container">
        <div class="row">
            <div class="col-lg-8 mx-auto text-center">
                <h1 class="display-5 mb-3">
                    <i class="fas fa-edit me-3"></i>Modifier l'objet trouvé
                </h1>
                <p class="lead">Mettez à jour les informations de l'objet</p>
            </div>
        </div>
    </div>
</section>

<!-- Form Section -->
<section class="py-5">
    <div class="container">
        <div class="row justify-content-center">
            <div class="col-lg-8">
                <div class="card card-custom">
                    <div class="card-body p-4">
                        <% if (error != null) { %>
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <i class="fas fa-exclamation-triangle me-2"></i><%= error %>
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } %>

                        <form action="${pageContext.request.contextPath}/lostfound/update" method="post">
                            <input type="hidden" name="lostAndFoundId" value="<%= lostAndFound.getId() %>">

                            <div class="mb-4">
                                <label for="title" class="form-label">
                                    <i class="fas fa-heading me-2"></i>Titre de l'objet <span class="text-danger">*</span>
                                </label>
                                <input type="text" class="form-control form-control-lg" id="title" name="title"
                                       value="<%= lostAndFound.getTitle() %>" required
                                       placeholder="Ex: Téléphone Samsung, Portefeuille noir, Clés USB...">
                            </div>

                            <div class="mb-4">
                                <label for="description" class="form-label">
                                    <i class="fas fa-align-left me-2"></i>Description <span class="text-danger">*</span>
                                </label>
                                <textarea class="form-control" id="description" name="description" rows="6" required
                                          placeholder="Décrivez l'objet trouvé en détail (couleur, marque, état...)"><%= lostAndFound.getDescription() %></textarea>
                                <div class="form-text">
                                    Plus vous êtes précis, plus il sera facile au propriétaire de reconnaître son objet.
                                </div>
                            </div>

                            <div class="mb-4">
                                <label for="location" class="form-label">
                                    <i class="fas fa-map-marker-alt me-2"></i>Lieu où l'objet a été trouvé <span class="text-danger">*</span>
                                </label>
                                <input type="text" class="form-control form-control-lg" id="location" name="location"
                                       value="<%= lostAndFound.getLocation() %>" required
                                       placeholder="Ex: Bibliothèque universitaire, Amphi A, Cafétéria...">
                                <div class="form-text">
                                    Indiquez le lieu précis pour aider le propriétaire à confirmer qu'il s'agit bien de son objet.
                                </div>
                            </div>

                            <div class="alert alert-warning">
                                <i class="fas fa-info-circle me-2"></i>
                                <strong>Important :</strong> Assurez-vous que les informations sont exactes pour faciliter la restitution de l'objet à son propriétaire.
                            </div>

                            <div class="d-flex justify-content-between align-items-center">
                                <a href="${pageContext.request.contextPath}/lostfound" class="btn btn-outline-secondary">
                                    <i class="fas fa-arrow-left me-2"></i>Annuler
                                </a>
                                <div>
                                    <button type="button" class="btn btn-danger me-2" data-bs-toggle="modal" data-bs-target="#deleteModal">
                                        <i class="fas fa-trash me-2"></i>Supprimer
                                    </button>
                                    <button type="submit" class="btn btn-warning">
                                        <i class="fas fa-save me-2"></i>Enregistrer les modifications
                                    </button>
                                </div>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- Informations sur le propriétaire -->
                <div class="card card-custom mt-4">
                    <div class="card-body">
                        <h5 class="card-title">
                            <i class="fas fa-user me-2"></i>Vos informations de contact
                        </h5>
                        <p class="text-muted mb-0">
                            <i class="fas fa-graduation-cap me-2"></i><%= currentUser.getFiliere() %><br>
                            <% if (currentUser.getPhone() != null && !currentUser.getPhone().isEmpty()) { %>
                            <i class="fas fa-phone me-2"></i><%= currentUser.getPhone() %>
                            <% } else { %>
                            <i class="fas fa-exclamation-triangle me-2 text-warning"></i>
                            Pensez à ajouter votre numéro de téléphone dans votre profil pour faciliter le contact.
                            <% } %>
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Modal de confirmation de suppression -->
<div class="modal fade" id="deleteModal" tabindex="-1" aria-labelledby="deleteModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title" id="deleteModalLabel">
                    <i class="fas fa-exclamation-triangle me-2"></i>Confirmer la suppression
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <p>Êtes-vous sûr de vouloir supprimer cet objet trouvé ?</p>
                <div class="alert alert-warning">
                    <strong>Attention :</strong> Cette action est irréversible. Toutes les réclamations liées seront également supprimées.
                </div>
                <p><strong>Objet :</strong> <%= lostAndFound.getTitle() %></p>
                <p><strong>Lieu :</strong> <%= lostAndFound.getLocation() %></p>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Annuler</button>
                <form action="${pageContext.request.contextPath}/lostfound/<%= lostAndFound.getId() %>/delete" method="get" style="display: inline;">
                    <button type="submit" class="btn btn-danger">
                        <i class="fas fa-trash me-2"></i>Supprimer définitivement
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- Footer -->
<footer class="bg-dark text-light py-4 mt-5">
    <div class="container text-center">
        <p>&copy; 2025 Plateforme d'échange étudiant. Tous droits réservés.</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>