<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.example.model.Donation" %>
<%@ page import="com.example.model.Student" %>
<%
    List<Donation> donations = (List<Donation>) request.getAttribute("donations");
    Student currentUser = (Student) session.getAttribute("user");
    String currentFilter = (String) request.getAttribute("filter");
    if (currentFilter == null) currentFilter = "all";
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dons - Plateforme d'échange étudiant</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" integrity="sha384-1BmE4kWBq78iYhFldvKuhfTAU6auU8tT94WrHftjDbrCEXSU1oBoqyl2QvZ6jIW3" crossorigin="anonymous">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" integrity="sha512-9usAa10IRO0HhonpyAIVpjrylPvoDwiPUiKdWk5t3PyolY1cOd4DSE0Ga+ri4AuTroPR5aQvXU9xC6qOPnzFeg==" crossorigin="anonymous" referrerpolicy="no-referrer">
    <style>
        body {
            background-color: #f8f9fa;
        }
        .donation-card {
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            border: none;
            border-radius: 15px;
            overflow: hidden;
            background: white;
            margin-bottom: 20px;
        }
        .donation-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(0,0,0,0.15);
        }
        .donation-icon {
            background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }
        .owner-info {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 15px;
            margin-top: 15px;
        }
        .search-section {
            background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
            color: white;
            padding: 3rem 0;
            margin-bottom: 3rem;
        }
        .donation-badge {
            background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
            color: white;
            padding: 8px 15px;
            border-radius: 20px;
            font-weight: bold;
            font-size: 0.9em;
            display: inline-block;
        }
        .nav-tabs .nav-link.active {
            background-color: #28a745 !important;
            color: white !important;
            border-color: #28a745 !important;
        }
        .nav-tabs .nav-link {
            color: #28a745;
        }
        .nav-tabs .nav-link:hover {
            border-color: #28a745;
        }
        .card-header.bg-success {
            background-color: #28a745 !important;
        }
        .btn-outline-success:hover {
            background-color: #28a745;
            color: white;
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
                <% if (currentUser != null) { %>
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" href="#" id="navbarDropdown" role="button" data-bs-toggle="dropdown">
                        <i class="fas fa-user me-1"></i><%= currentUser.getName() %>
                    </a>
                    <ul class="dropdown-menu">
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/donations/add">
                            <i class="fas fa-plus me-2"></i>Ajouter un don
                        </a></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/donations/interests">
                            <i class="fas fa-heart me-2"></i>Mes intérêts reçus
                        </a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/auth/logout">Déconnexion</a></li>
                    </ul>
                </li>
                <% } else { %>
                <li class="nav-item">
                    <a class="nav-link" href="login.jsp">
                        <i class="fas fa-sign-in-alt me-1"></i>Connexion
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="register.jsp">
                        <i class="fas fa-user-plus me-1"></i>Inscription
                    </a>
                </li>
                <% } %>
            </ul>
        </div>
    </div>
</nav>

<!-- Search Section -->
<section class="search-section">
    <div class="container">
        <div class="row">
            <div class="col-lg-8 mx-auto text-center">
                <h1 class="display-5 mb-4">
                    <i class="fas fa-gift me-3"></i>Dons généreux
                </h1>
                <p class="lead mb-4">Découvrez les objets donnés par vos camarades étudiants</p>

                <div class="row">
                    <div class="col-md-8 mx-auto">
                        <form method="get" action="${pageContext.request.contextPath}/donations">
                            <div class="input-group input-group-lg">
                                <input type="text" name="search" class="form-control" placeholder="Rechercher un don..."
                                       value="<%= request.getParameter("search") != null ? request.getParameter("search") : "" %>">
                                <button class="btn btn-light" type="submit">
                                    <i class="fas fa-search"></i>
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Donations Section -->
<section class="py-5">
    <div class="container">
        <div class="row mb-4">
            <div class="col-md-6">
                <h3>Dons disponibles</h3>
            </div>
            <div class="col-md-6 text-end">
                <% if (currentUser != null) { %>
                <a href="${pageContext.request.contextPath}/donations/add" class="btn btn-success">
                    <i class="fas fa-plus me-2"></i>Faire un don
                </a>
                <% } else { %>
                <a href="login.jsp" class="btn btn-outline-success">
                    <i class="fas fa-sign-in-alt me-2"></i>Connectez-vous pour donner
                </a>
                <% } %>
            </div>
        </div>

        <!-- Filtres de navigation -->
        <% if (currentUser != null) { %>
        <div class="row mb-4">
            <div class="col-12">
                <ul class="nav nav-tabs" role="tablist">
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= "all".equals(currentFilter) ? "active" : "" %>"
                           href="${pageContext.request.contextPath}/donations">
                            <i class="fas fa-list me-1"></i>Tous les dons
                        </a>
                    </li>
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= "mine".equals(currentFilter) ? "active" : "" %>"
                           href="${pageContext.request.contextPath}/donations?filter=mine">
                            <i class="fas fa-user me-1"></i>Mes dons
                        </a>
                    </li>
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= "others".equals(currentFilter) ? "active" : "" %>"
                           href="${pageContext.request.contextPath}/donations?filter=others">
                            <i class="fas fa-users me-1"></i>Dons des autres
                        </a>
                    </li>
                </ul>
            </div>
        </div>
        <% } %>

        <!-- Liste des dons -->
        <% if (donations != null && !donations.isEmpty()) { %>
        <div class="row">
            <% for (Donation donation : donations) {
                boolean isMine = currentUser != null && donation.getOwner().getId().equals(currentUser.getId());
            %>
            <div class="col-lg-4 col-md-6 mb-4">
                <div class="card donation-card h-100 <%= isMine ? "border-success" : "" %>">
                    <% if (isMine) { %>
                    <div class="card-header bg-success text-white">
                        <i class="fas fa-user-check me-2"></i>Mon don
                    </div>
                    <% } %>
                    <div class="donation-icon">
                        <i class="fas fa-gift fa-3x mb-3"></i>
                        <h5 class="card-title text-white mb-0"><%= donation.getTitle() %></h5>
                    </div>
                    <div class="card-body">
                        <p class="card-text"><%= donation.getDescription() %></p>
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <span class="donation-badge">
                                <i class="fas fa-gift me-1"></i>GRATUIT
                            </span>
                            <small class="text-muted">
                                <i class="fas fa-user me-1"></i><%= donation.getOwner().getName() %>
                            </small>
                        </div>
                        <div class="owner-info">
                            <small class="text-muted">
                                <i class="fas fa-graduation-cap me-1"></i><%= donation.getOwner().getFiliere() %>
                                <% if (donation.getOwner().getPhone() != null && !donation.getOwner().getPhone().isEmpty()) { %>
                                <br><i class="fas fa-phone me-1"></i><%= donation.getOwner().getPhone() %>
                                <% } %>
                            </small>
                        </div>
                    </div>
                    <div class="card-footer bg-transparent">
                        <div class="d-grid gap-2">
                                 <%
                                boolean isAdmin = currentUser != null && "admin".equalsIgnoreCase(currentUser.getRole());
                                boolean canModify = isMine || isAdmin;
                                %>
                            <% if (canModify) { %>
                            <a href="${pageContext.request.contextPath}/donations/<%= donation.getId() %>/interests"
                               class="btn btn-success">
                                <i class="fas fa-users me-2"></i>Voir les intéressés
                            </a>
                            <a href="${pageContext.request.contextPath}/donations/<%= donation.getId() %>/edit"
                               class="btn btn-outline-primary">
                                <i class="fas fa-edit me-2"></i>Modifier
                            </a>
                            <% } else if (currentUser != null) { %>
                            <button class="btn btn-outline-success"
                                    onclick="showInterest(<%= donation.getId() %>, '<%= donation.getTitle().replace("'", "\\'") %>', '<%= donation.getOwner().getName().replace("'", "\\'") %>')">
                                <i class="fas fa-hand-holding-heart me-2"></i>Je suis intéressé
                            </button>
                            <% } else { %>
                            <a href="login.jsp" class="btn btn-outline-success">
                                <i class="fas fa-sign-in-alt me-2"></i>Connectez-vous
                            </a>
                            <% } %>
                        </div>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
        <% } else { %>
        <div class="text-center py-5">
            <i class="fas fa-gift fa-4x text-muted mb-4"></i>
            <h4 class="text-muted">Aucun don disponible</h4>
            <p class="text-muted">
                <% if ("mine".equals(currentFilter)) { %>
                Vous n'avez pas encore créé de don. Soyez généreux et faites votre premier don !
                <% } else if ("others".equals(currentFilter)) { %>
                Aucun autre étudiant n'a publié de don pour le moment.
                <% } else { %>
                Soyez le premier à faire un don généreux !
                <% } %>
            </p>
            <% if (currentUser != null) { %>
            <a href="${pageContext.request.contextPath}/donations/add" class="btn btn-success mt-3">
                <i class="fas fa-plus me-2"></i>Faire un don
            </a>
            <% } else { %>
            <a href="login.jsp" class="btn btn-outline-success mt-3">
                <i class="fas fa-sign-in-alt me-2"></i>Se connecter
            </a>
            <% } %>
        </div>
        <% } %>
    </div>
</section>

<!-- Modal pour confirmer l'intérêt -->
<div class="modal fade" id="interestModal" tabindex="-1" aria-labelledby="interestModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="interestModalLabel">
                    <i class="fas fa-hand-holding-heart me-2"></i>Exprimer votre intérêt
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <p>Êtes-vous sûr de vouloir exprimer votre intérêt pour ce don ?</p>
                <div class="alert alert-info">
                    <strong>Don :</strong> <span id="modalDonationTitle"></span><br>
                    <strong>Donateur :</strong> <span id="modalOwnerName"></span>
                </div>
                <div class="mb-3">
                    <label for="interestMessage" class="form-label">Message (optionnel)</label>
                    <textarea class="form-control" id="interestMessage" rows="3"
                              placeholder="Expliquez pourquoi vous êtes intéressé..."></textarea>
                    <div class="form-text">Ce message sera visible par le donateur.</div>
                </div>
                <div id="modalAlert"></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Annuler</button>
                <button type="button" class="btn btn-success" id="confirmInterestBtn" onclick="confirmInterest()">
                    <i class="fas fa-check me-2"></i>Confirmer
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Footer -->
<footer class="bg-dark text-light py-4 mt-5">
    <div class="container text-center">
        <p class="mb-0">&copy; 2024 Plateforme d'échange étudiant. Tous droits réservés.</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-ka7Sk0Gln4gmtz2MlQnikT1wXgYsOg+OMhuP+IlRH9sENBO0LRn5q+8nbTov4+1p" crossorigin="anonymous"></script>
<script>
    let currentDonationId = null;
    let interestModal = null;

    document.addEventListener('DOMContentLoaded', function() {
        interestModal = new bootstrap.Modal(document.getElementById('interestModal'));
    });

    function showInterest(donationId, title, ownerName) {
        currentDonationId = donationId;
        document.getElementById('modalDonationTitle').textContent = title;
        document.getElementById('modalOwnerName').textContent = ownerName;
        document.getElementById('modalAlert').innerHTML = '';
        document.getElementById('interestMessage').value = '';

        const confirmBtn = document.getElementById('confirmInterestBtn');
        confirmBtn.disabled = false;
        confirmBtn.innerHTML = '<i class="fas fa-check me-2"></i>Confirmer';

        interestModal.show();
    }

    function confirmInterest() {
        if (!currentDonationId) return;

        const message = document.getElementById('interestMessage').value.trim();
        const confirmBtn = document.getElementById('confirmInterestBtn');
        confirmBtn.disabled = true;
        confirmBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2" role="status" aria-hidden="true"></span>En cours...';

        const formData = new URLSearchParams();
        formData.append('donationId', currentDonationId);
        if (message) {
            formData.append('message', message);
        }

        fetch('${pageContext.request.contextPath}/donations/interest', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: formData.toString()
        })
            .then(response => response.json())
            .then(data => {
                const alertDiv = document.getElementById('modalAlert');
                if (data.success) {
                    alertDiv.innerHTML = `
                        <div class="alert alert-success alert-dismissible fade show" role="alert">
                            <i class="fas fa-check-circle me-2"></i>${data.message}
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                    `;

                    if (data.owner) {
                        alertDiv.innerHTML += `
                            <div class="alert alert-info">
                                <strong><i class="fas fa-user-check me-2"></i>Contactez le donateur :</strong><br>
                                <i class="fas fa-user me-2"></i>${data.owner.name}<br>
                                ${data.owner.phone ? '<i class="fas fa-phone me-2"></i><a href="tel:' + data.owner.phone + '">' + data.owner.phone + '</a><br>' : ''}
                                <i class="fas fa-envelope me-2"></i><a href="mailto:' + data.owner.email + '">' + data.owner.email + '</a><br>
                                <i class="fas fa-graduation-cap me-2"></i>${data.owner.filiere}
                            </div>
                        `;
                    }

                    setTimeout(() => {
                        interestModal.hide();
                        currentDonationId = null;
                    }, 3000);
                } else {
                    alertDiv.innerHTML = `
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <i class="fas fa-exclamation-triangle me-2"></i>${data.message}
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                    `;
                    confirmBtn.disabled = false;
                    confirmBtn.innerHTML = '<i class="fas fa-check me-2"></i>Confirmer';
                }
            })
            .catch(error => {
                document.getElementById('modalAlert').innerHTML = `
                    <div class="alert alert-danger alert-dismissible fade show" role="alert">
                        <i class="fas fa-exclamation-triangle me-2"></i>Une erreur est survenue. Veuillez réessayer.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                `;
                confirmBtn.disabled = false;
                confirmBtn.innerHTML = '<i class="fas fa-check me-2"></i>Confirmer';
            });
    }
</script>
</body>
</html>