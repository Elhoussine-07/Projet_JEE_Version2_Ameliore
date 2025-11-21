<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.example.model.LostAndFound" %>
<%@ page import="com.example.model.LostAndFoundClaim" %>
<%@ page import="com.example.model.Student" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%
    LostAndFound lostAndFound = (LostAndFound) request.getAttribute("lostAndFound");
    List<LostAndFoundClaim> claims = (List<LostAndFoundClaim>) request.getAttribute("claims");
    Student currentUser = (Student) session.getAttribute("user");
    DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy à HH:mm");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Réclamations - <%= lostAndFound.getTitle() %></title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .claim-card {
            border-left: 4px solid #ffc107;
            transition: all 0.3s ease;
        }
        .claim-card:hover {
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            transform: translateX(5px);
        }
        .status-badge {
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 0.85em;
            font-weight: 600;
        }
        .status-PENDING { background-color: #ffc107; color: #000; }
        .status-VERIFIED { background-color: #17a2b8; color: #fff; }
        .status-APPROVED { background-color: #28a745; color: #fff; }
        .status-REJECTED { background-color: #dc3545; color: #fff; }
        .status-RETURNED { background-color: #6c757d; color: #fff; }
        .order-badge {
            background: linear-gradient(135deg, #ffc107 0%, #fd7e14 100%);
            color: white;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            font-size: 1.2em;
        }
        .proof-section {
            background-color: #fff3cd;
            border-left: 4px solid #ffc107;
            padding: 15px;
            border-radius: 5px;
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
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/lostfound/claims">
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
                    <i class="fas fa-users me-2"></i>Personnes réclamant cet objet
                </h1>
                <p class="mb-0 mt-2">Objet : <strong><%= lostAndFound.getTitle() %></strong></p>
            </div>
            <div class="col-md-4 text-end">
                <a href="${pageContext.request.contextPath}/lostfound?filter=mine" class="btn btn-dark">
                    <i class="fas fa-arrow-left me-2"></i>Retour à mes objets
                </a>
            </div>
        </div>
    </div>
</section>

<!-- Main Content -->
<section class="py-5">
    <div class="container">
        <div class="row">
            <div class="col-lg-10 mx-auto">
                <!-- Info Card -->
                <div class="card mb-4">
                    <div class="card-body">
                        <div class="row align-items-center">
                            <div class="col-md-8">
                                <h5 class="card-title mb-1"><%= lostAndFound.getTitle() %></h5>
                                <p class="text-muted mb-2"><%= lostAndFound.getDescription() %></p>
                                <p class="mb-0">
                                        <span class="badge bg-warning text-dark">
                                            <i class="fas fa-map-marker-alt me-1"></i><%= lostAndFound.getLocation() %>
                                        </span>
                                </p>
                            </div>
                            <div class="col-md-4 text-center">
                                <div class="display-4 text-warning"><%= claims.size() %></div>
                                <small class="text-muted">réclamation(s)</small>
                            </div>
                        </div>
                    </div>
                </div>

                <% if (claims != null && !claims.isEmpty()) { %>
                <div class="alert alert-info">
                    <i class="fas fa-info-circle me-2"></i>
                    Les réclamations sont listées dans l'ordre de réception. Vérifiez les preuves avant de rendre l'objet.
                </div>

                <% int order = 1; %>
                <% for (LostAndFoundClaim claim : claims) { %>
                <div class="card claim-card mb-3">
                    <div class="card-body">
                        <div class="row">
                            <div class="col-auto">
                                <div class="order-badge">
                                    <%= order++ %>
                                </div>
                            </div>
                            <div class="col">
                                <div class="d-flex justify-content-between align-items-start mb-3">
                                    <div>
                                        <h5 class="mb-1">
                                            <i class="fas fa-user me-2"></i><%= claim.getStudent().getName() %>
                                        </h5>
                                        <p class="text-muted mb-1">
                                            <i class="fas fa-graduation-cap me-2"></i><%= claim.getStudent().getFiliere() %>
                                        </p>
                                        <% if (claim.getStudent().getPhone() != null && !claim.getStudent().getPhone().isEmpty()) { %>
                                        <p class="mb-1">
                                            <i class="fas fa-phone me-2"></i>
                                            <a href="tel:<%= claim.getStudent().getPhone() %>"><%= claim.getStudent().getPhone() %></a>
                                        </p>
                                        <% } %>
                                        <p class="mb-0">
                                            <i class="fas fa-envelope me-2"></i>
                                            <a href="mailto:<%= claim.getStudent().getEmail() %>"><%= claim.getStudent().getEmail() %></a>
                                        </p>
                                    </div>
                                    <div>
                                                    <span class="status-badge status-<%= claim.getStatus().name() %>">
                                                        <%= claim.getStatus().getLabel() %>
                                                    </span>
                                    </div>
                                </div>

                                <!-- Preuve -->
                                <% if (claim.getProofDescription() != null && !claim.getProofDescription().isEmpty()) { %>
                                <div class="proof-section mb-3">
                                    <strong><i class="fas fa-check-circle me-2"></i>Preuve fournie :</strong>
                                    <p class="mb-0 mt-2"><%= claim.getProofDescription() %></p>
                                </div>
                                <% } %>

                                <!-- Message -->
                                <% if (claim.getMessage() != null && !claim.getMessage().isEmpty()) { %>
                                <div class="alert alert-light mb-3">
                                    <strong><i class="fas fa-comment me-2"></i>Message :</strong>
                                    <p class="mb-0 mt-2"><%= claim.getMessage() %></p>
                                </div>
                                <% } %>

                                <div class="d-flex justify-content-between align-items-center">
                                    <small class="text-muted">
                                        <i class="fas fa-clock me-1"></i>
                                        Réclamé le <%= claim.getCreatedAt().format(formatter) %>
                                    </small>
                                    <div class="btn-group" role="group">
                                        <button class="btn btn-sm btn-outline-warning"
                                                onclick="updateStatus(<%= claim.getId() %>, 'RETURNED')"
                                                title="Objet rendu">
                                            <i class="fas fa-handshake me-1"></i>Rendu
                                        </button>
                                        <button class="btn btn-sm btn-outline-danger"
                                                onclick="updateStatus(<%= claim.getId() %>, 'REJECTED')"
                                                title="Rejeter la réclamation">
                                            <i class="fas fa-times me-1"></i>Rejeté
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <% } %>
                <% } else { %>
                <div class="text-center py-5">
                    <i class="fas fa-inbox fa-4x text-muted mb-4"></i>
                    <h4 class="text-muted">Aucune réclamation pour le moment</h4>
                    <p class="text-muted">Personne n'a encore réclamé cet objet.</p>
                </div>
                <% } %>
            </div>
        </div>
    </div>
</section>

<!-- Footer -->
<footer class="bg-dark text-light py-4 mt-5">
    <div class="container text-center">
        <p class="mb-0">&copy; 2024 Plateforme d'échange étudiant. Tous droits réservés.</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function updateStatus(claimId, status) {
        if (!confirm('Êtes-vous sûr de vouloir changer le statut ?')) {
            return;
        }

        fetch('${pageContext.request.contextPath}/lostfound/claim/update-status', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'claimId=' + claimId + '&status=' + status
        })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    location.reload();
                } else {
                    alert('Erreur: ' + data.message);
                }
            })
            .catch(error => {
                alert('Une erreur est survenue');
            });
    }
</script>
</body>
</html>