<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.example.model.Donation" %>
<%@ page import="com.example.model.DonationInterest" %>
<%@ page import="com.example.model.Student" %>
<%
    List<Donation> myDonations = (List<Donation>) request.getAttribute("myDonations");
    Map<Long, List<DonationInterest>> donationInterests = (Map<Long, List<DonationInterest>>) request.getAttribute("donationInterests");
    Map<Long, Integer> interestCounts = (Map<Long, Integer>) request.getAttribute("interestCounts");
    Student currentUser = (Student) session.getAttribute("user");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mes intérêts reçus - Plateforme d'échange étudiant</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .donation-summary {
            border-left: 4px solid #28a745;
            transition: all 0.3s ease;
        }
        .donation-summary:hover {
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            transform: translateY(-2px);
        }
        .interest-badge {
            background: linear-gradient(135deg, #28a745 0%, #20c997 100%);
            color: white;
            padding: 10px 20px;
            border-radius: 30px;
            font-weight: bold;
            display: inline-block;
        }
        .no-interests {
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
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/donations/add">Ajouter un don</a></li>
                        <li><a class="dropdown-item active" href="${pageContext.request.contextPath}/donations/interests">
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
                    <i class="fas fa-heart me-2"></i>Intérêts reçus pour mes dons
                </h1>
                <p class="mb-0 mt-2">Gérez les demandes d'intérêt pour vos dons</p>
            </div>
            <div class="col-md-4 text-end">
                <a href="${pageContext.request.contextPath}/donations?filter=mine" class="btn btn-light">
                    <i class="fas fa-arrow-left me-2"></i>Mes dons
                </a>
            </div>
        </div>
    </div>
</section>

<!-- Main Content -->
<section class="py-5">
    <div class="container">
        <% if (myDonations != null && !myDonations.isEmpty()) { %>
        <div class="row">
            <%
                int totalInterests = 0;
                for (Donation donation : myDonations) {
                    int count = interestCounts.get(donation.getId());
                    totalInterests += count;
                }
            %>
            <div class="col-12 mb-4">
                <div class="alert alert-info">
                    <div class="row align-items-center">
                        <div class="col-md-8">
                            <i class="fas fa-info-circle me-2"></i>
                            Vous avez <strong><%= myDonations.size() %></strong> don(s) avec un total de <strong><%= totalInterests %></strong> personne(s) intéressée(s)
                        </div>
                        <div class="col-md-4 text-end">
                            <a href="${pageContext.request.contextPath}/donations/add" class="btn btn-success">
                                <i class="fas fa-plus me-2"></i>Ajouter un don
                            </a>
                        </div>
                    </div>
                </div>
            </div>

            <% for (Donation donation : myDonations) {
                int count = interestCounts.get(donation.getId());
                List<DonationInterest> interests = donationInterests.get(donation.getId());
            %>
            <div class="col-lg-6 mb-4">
                <div class="card donation-summary h-100 <%= count == 0 ? "no-interests" : "" %>">
                    <div class="card-header bg-success text-white d-flex justify-content-between align-items-center">
                        <span><i class="fas fa-gift me-2"></i><%= donation.getTitle() %></span>
                        <% if (count > 0) { %>
                        <span class="badge bg-warning text-dark">
                                            <%= count %> <i class="fas fa-heart"></i>
                                        </span>
                        <% } %>
                    </div>
                    <div class="card-body">
                        <p class="card-text"><%= donation.getDescription() %></p>

                        <% if (count > 0) { %>
                        <div class="mb-3">
                            <div class="interest-badge">
                                <i class="fas fa-users me-2"></i><%= count %> personne(s) intéressée(s)
                            </div>
                        </div>

                        <div class="list-group mb-3">
                            <%
                                int displayCount = Math.min(3, interests.size());
                                for (int i = 0; i < displayCount; i++) {
                                    DonationInterest interest = interests.get(i);
                            %>
                            <div class="list-group-item">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <strong><%= i + 1 %>.</strong>
                                        <i class="fas fa-user ms-2 me-1"></i><%= interest.getStudent().getName() %>
                                    </div>
                                    <small class="text-muted"><%= interest.getStatus().getLabel() %></small>
                                </div>
                            </div>
                            <% } %>
                            <% if (interests.size() > 3) { %>
                            <div class="list-group-item text-center text-muted">
                                <small>+ <%= interests.size() - 3 %> autre(s)</small>
                            </div>
                            <% } %>
                        </div>

                        <div class="d-grid">
                            <a href="${pageContext.request.contextPath}/donations/<%= donation.getId() %>/interests"
                               class="btn btn-success">
                                <i class="fas fa-eye me-2"></i>Voir tous les intéressés
                            </a>
                        </div>
                        <% } else { %>
                        <div class="text-center py-3">
                            <i class="fas fa-inbox fa-3x text-muted mb-2"></i>
                            <p class="text-muted mb-0">Aucun intérêt pour le moment</p>
                        </div>
                        <% } %>
                    </div>
                    <div class="card-footer bg-transparent">
                        <div class="d-flex justify-content-between">
                            <a href="${pageContext.request.contextPath}/donations/<%= donation.getId() %>/edit"
                               class="btn btn-sm btn-outline-primary">
                                <i class="fas fa-edit me-1"></i>Modifier
                            </a>
                            <small class="text-muted align-self-center">
                                <i class="fas fa-gift me-1"></i>GRATUIT
                            </small>
                        </div>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
        <% } else { %>
        <div class="text-center py-5">
            <i class="fas fa-gift fa-4x text-muted mb-4"></i>
            <h4 class="text-muted">Vous n'avez pas encore de don</h4>
            <p class="text-muted">Commencez par créer votre premier don !</p>
            <a href="${pageContext.request.contextPath}/donations/add" class="btn btn-success mt-3">
                <i class="fas fa-plus me-2"></i>Créer mon premier don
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