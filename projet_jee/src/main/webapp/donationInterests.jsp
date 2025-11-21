<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.example.model.Donation" %>
<%@ page import="com.example.model.DonationInterest" %>
<%@ page import="com.example.model.Student" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%
    Donation donation = (Donation) request.getAttribute("donation");
    List<DonationInterest> interests = (List<DonationInterest>) request.getAttribute("interests");
    Student currentUser = (Student) session.getAttribute("user");
    DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy à HH:mm");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Personnes intéressées - <%= donation.getTitle() %></title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" integrity="sha384-1BmE4kWBq78iYhFldvKuhfTAU6auU8tT94WrHftjDbrCEXSU1oBoqyl2QvZ6jIW3" crossorigin="anonymous">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .interest-card {
            border-left: 4px solid #28a745;
            transition: all 0.3s ease;
        }
        .interest-card:hover {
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
        .status-CONTACTED { background-color: #17a2b8; color: #fff; }
        .status-ACCEPTED { background-color: #28a745; color: #fff; }
        .status-REJECTED { background-color: #dc3545; color: #fff; }
        .order-badge {
            background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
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
                    <a class="nav-link active" href="${pageContext.request.contextPath}/donations">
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
                    <a class="nav-link dropdown-toggle" href="#" id="navbarDropdown" role="button" data-bs-toggle="dropdown">
                        <i class="fas fa-user me-1"></i><%= currentUser.getName() %>
                    </a>
                    <ul class="dropdown-menu">
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/donations/interests">
                            <i class="fas fa-heart me-2"></i>Mes intérêts reçus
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
<section class="bg-success text-white py-4">
    <div class="container">
        <div class="row align-items-center">
            <div class="col-md-8">
                <h1 class="h3 mb-0">
                    <i class="fas fa-users me-2"></i>Personnes intéressées
                </h1>
                <p class="mb-0 mt-2">Don : <strong><%= donation.getTitle() %></strong></p>
            </div>
            <div class="col-md-4 text-end">
                <a href="${pageContext.request.contextPath}/donations?filter=mine" class="btn btn-light">
                    <i class="fas fa-arrow-left me-2"></i>Retour à mes dons
                </a>
            </div>
        </div>
    </div>
</section>

<!-- Main Content -->
<section class="py-5">
    <div class="container">
        <div class="row">
            <div class="col-lg-8 mx-auto">
                <!-- Info Card -->
                <div class="card mb-4">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h5 class="card-title mb-1"><%= donation.getTitle() %></h5>
                                <p class="text-muted mb-0"><%= donation.getDescription() %></p>
                            </div>
                            <div class="text-center">
                                <div class="display-4 text-success"><%= interests.size() %></div>
                                <small class="text-muted">personne(s) intéressée(s)</small>
                            </div>
                        </div>
                    </div>
                </div>

                <% if (interests != null && !interests.isEmpty()) { %>
                <div class="alert alert-info">
                    <i class="fas fa-info-circle me-2"></i>
                    Les personnes sont listées dans l'ordre de leur demande. Contactez-les dans cet ordre pour être équitable.
                </div>

                <% int order = 1; %>
                <% for (DonationInterest interest : interests) { %>
                <div class="card interest-card mb-3">
                    <div class="card-body">
                        <div class="row align-items-center">
                            <div class="col-auto">
                                <div class="order-badge">
                                    <%= order++ %>
                                </div>
                            </div>
                            <div class="col">
                                <div class="d-flex justify-content-between align-items-start mb-2">
                                    <div>
                                        <h5 class="mb-1">
                                            <i class="fas fa-user me-2"></i><%= interest.getStudent().getName() %>
                                        </h5>
                                        <p class="text-muted mb-1">
                                            <i class="fas fa-graduation-cap me-2"></i><%= interest.getStudent().getFiliere() %>
                                        </p>
                                        <% if (interest.getStudent().getPhone() != null && !interest.getStudent().getPhone().isEmpty()) { %>
                                        <p class="mb-1">
                                            <i class="fas fa-phone me-2"></i>
                                            <a href="tel:<%= interest.getStudent().getPhone() %>"><%= interest.getStudent().getPhone() %></a>
                                        </p>
                                        <% } %>
                                        <p class="mb-0">
                                            <i class="fas fa-envelope me-2"></i>
                                            <a href="mailto:<%= interest.getStudent().getEmail() %>"><%= interest.getStudent().getEmail() %></a>
                                        </p>
                                    </div>
                                    <div>
                                                    <span class="status-badge status-<%= interest.getStatus().name() %>">
                                                        <%= interest.getStatus().getLabel() %>
                                                    </span>
                                    </div>
                                </div>

                                <% if (interest.getMessage() != null && !interest.getMessage().isEmpty()) { %>
                                <div class="alert alert-light mb-2">
                                    <strong>Message :</strong> <%= interest.getMessage() %>
                                </div>
                                <% } %>

                                <div class="d-flex justify-content-between align-items-center">
                                    <small class="text-muted">
                                        <i class="fas fa-clock me-1"></i>
                                        Demandé le <%= interest.getCreatedAt().format(formatter) %>
                                    </small>
                                    <div class="btn-group" role="group">
                                        <button class="btn btn-sm btn-outline-success" onclick="updateStatus(<%= interest.getId() %>, 'ACCEPTED')">
                                            <i class="fas fa-check me-1"></i>Accepté
                                        </button>
                                        <button class="btn btn-sm btn-outline-danger" onclick="updateStatus(<%= interest.getId() %>, 'REJECTED')">
                                            <i class="fas fa-times me-1"></i>Refusé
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
                    <i class="fas fa-heart-broken fa-4x text-muted mb-4"></i>
                    <h4 class="text-muted">Aucune personne intéressée pour le moment</h4>
                    <p class="text-muted">Soyez patient, quelqu'un sera intéressé bientôt !</p>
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
    function updateStatus(interestId, status) {
        if (!confirm('Êtes-vous sûr de vouloir changer le statut ?')) {
            return;
        }

        fetch('${pageContext.request.contextPath}/donations/interest/update-status', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'interestId=' + interestId + '&status=' + status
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