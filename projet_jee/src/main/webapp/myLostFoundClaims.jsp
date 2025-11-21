<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.example.model.LostAndFound" %>
<%@ page import="com.example.model.LostAndFoundClaim" %>
<%@ page import="com.example.model.Student" %>
<%
    List<LostAndFound> myLostAndFounds = (List<LostAndFound>) request.getAttribute("myLostAndFounds");
    Map<Long, List<LostAndFoundClaim>> lostAndFoundClaims = (Map<Long, List<LostAndFoundClaim>>) request.getAttribute("lostAndFoundClaims");
    Map<Long, Integer> claimCounts = (Map<Long, Integer>) request.getAttribute("claimCounts");
    Student currentUser = (Student) session.getAttribute("user");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mes réclamations reçues - Plateforme d'échange étudiant</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .lostfound-summary {
            border-left: 4px solid #ffc107;
            transition: all 0.3s ease;
        }
        .lostfound-summary:hover {
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            transform: translateY(-2px);
        }
        .claim-badge {
            background: linear-gradient(135deg, #ffc107 0%, #fd7e14 100%);
            color: white;
            padding: 10px 20px;
            border-radius: 30px;
            font-weight: bold;
            display: inline-block;
        }
        .no-claims {
            opacity: 0.6;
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
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" href="#" id="navbarDropdown" role="button" data-bs-toggle="dropdown">
                        <i class="fas fa-user me-1"></i><%= currentUser.getName() %>
                    </a>
                    <ul class="dropdown-menu">
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/lostfound/add">Signaler un objet</a></li>
                        <li><a class="dropdown-item active" href="${pageContext.request.contextPath}/lostfound/claims">
                            <i class="fas fa-hand-paper me-2"></i>Mes réclamations reçues
                        </a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/auth/logout">Déconnexion</a></li>
                    </ul>
                </li>
            </ul>
        </div>
    </div>
</nav>

<!-- Header Section -->
<section class="bg-warning py-4">
    <div class="container">
        <div class="row align-items-center">
            <div class="col-md-8">
                <h1 class="h3 mb-0">
                    <i class="fas fa-hand-paper me-2"></i>Réclamations reçues pour mes objets trouvés
                </h1>
                <p class="mb-0 mt-2">Gérez les demandes de réclamation pour vos objets</p>
            </div>
            <div class="col-md-4 text-end">
                <a href="${pageContext.request.contextPath}/lostfound?filter=mine" class="btn btn-dark">
                    <i class="fas fa-arrow-left me-2"></i>Mes objets
                </a>
            </div>
        </div>
    </div>
</section>

<!-- Main Content -->
<section class="py-5">
    <div class="container">
        <% if (myLostAndFounds != null && !myLostAndFounds.isEmpty()) { %>
        <div class="row">
            <%
                int totalClaims = 0;
                for (LostAndFound lostAndFound : myLostAndFounds) {
                    int count = claimCounts.get(lostAndFound.getId());
                    totalClaims += count;
                }
            %>
            <div class="col-12 mb-4">
                <div class="alert alert-info">
                    <div class="row align-items-center">
                        <div class="col-md-8">
                            <i class="fas fa-info-circle me-2"></i>
                            Vous avez <strong><%= myLostAndFounds.size() %></strong> objet(s) trouvé(s) avec un total de <strong><%= totalClaims %></strong> réclamation(s)
                        </div>
                        <div class="col-md-4 text-end">
                            <a href="${pageContext.request.contextPath}/lostfound/add" class="btn btn-warning">
                                <i class="fas fa-plus me-2"></i>Signaler un objet
                            </a>
                        </div>
                    </div>
                </div>
            </div>

            <% for (LostAndFound lostAndFound : myLostAndFounds) {
                int count = claimCounts.get(lostAndFound.getId());
                List<LostAndFoundClaim> claims = lostAndFoundClaims.get(lostAndFound.getId());
            %>
            <div class="col-lg-6 mb-4">
                <div class="card lostfound-summary h-100 <%= count == 0 ? "no-claims" : "" %>">
                    <div class="card-header bg-warning d-flex justify-content-between align-items-center">
                        <span><i class="fas fa-search me-2"></i><%= lostAndFound.getTitle() %></span>
                        <% if (count > 0) { %>
                        <span class="badge bg-danger">
                                            <%= count %> <i class="fas fa-hand-paper"></i>
                                        </span>
                        <% } %>
                    </div>
                    <div class="card-body">
                        <p class="card-text"><%= lostAndFound.getDescription() %></p>
                        <p class="mb-3">
                                        <span class="badge bg-warning text-dark">
                                            <i class="fas fa-map-marker-alt me-1"></i><%= lostAndFound.getLocation() %>
                                        </span>
                        </p>

                        <% if (count > 0) { %>
                        <div class="mb-3">
                            <div class="claim-badge">
                                <i class="fas fa-users me-2"></i><%= count %> personne(s) réclament cet objet
                            </div>
                        </div>

                        <div class="list-group mb-3">
                            <%
                                int displayCount = Math.min(3, claims.size());
                                for (int i = 0; i < displayCount; i++) {
                                    LostAndFoundClaim claim = claims.get(i);
                            %>
                            <div class="list-group-item">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <strong><%= i + 1 %>.</strong>
                                        <i class="fas fa-user ms-2 me-1"></i><%= claim.getStudent().getName() %>
                                    </div>
                                    <small class="text-muted"><%= claim.getStatus().getLabel() %></small>
                                </div>
                            </div>
                            <% } %>
                            <% if (claims.size() > 3) { %>
                            <div class="list-group-item text-center text-muted">
                                <small>+ <%= claims.size() - 3 %> autre(s)</small>
                            </div>
                            <% } %>
                        </div>

                        <div class="d-grid">
                            <a href="${pageContext.request.contextPath}/lostfound/<%= lostAndFound.getId() %>/claims"
                               class="btn btn-warning">
                                <i class="fas fa-eye me-2"></i>Voir toutes les réclamations
                            </a>
                        </div>
                        <% } else { %>
                        <div class="text-center py-3">
                            <i class="fas fa-inbox fa-3x text-muted mb-2"></i>
                            <p class="text-muted mb-0">Aucune réclamation pour le moment</p>
                        </div>
                        <% } %>
                    </div>
                    <div class="card-footer bg-transparent">
                        <div class="d-flex justify-content-between">
                            <a href="${pageContext.request.contextPath}/lostfound/<%= lostAndFound.getId() %>/edit"
                               class="btn btn-sm btn-outline-primary">
                                <i class="fas fa-edit me-1"></i>Modifier
                            </a>
                            <small class="text-muted align-self-center">
                                <i class="fas fa-clock me-1"></i>Objet trouvé
                            </small>
                        </div>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
        <% } else { %>
        <div class="text-center py-5">
            <i class="fas fa-search fa-4x text-muted mb-4"></i>
            <h4 class="text-muted">Vous n'avez pas encore signalé d'objet trouvé</h4>
            <p class="text-muted">Commencez par signaler votre premier objet trouvé !</p>
            <a href="${pageContext.request.contextPath}/lostfound/add" class="btn btn-warning mt-3">
                <i class="fas fa-plus me-2"></i>Signaler un objet trouvé
            </a>
        </div>
        <% } %>
    </div>
</section>

<!-- Footer -->
<footer class="bg-dark text-light py-4 mt-5">
    <div class="container text-center">
        <p class="mb-0">&copy; 2024 Plateforme d'échange étudiant. Tous droits réservés.</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>