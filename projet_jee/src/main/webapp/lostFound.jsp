<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.example.model.LostAndFound" %>
<%@ page import="com.example.model.Student" %>
<%
    List<LostAndFound> lostAndFounds = (List<LostAndFound>) request.getAttribute("lostAndFounds");
    Student currentUser = (Student) session.getAttribute("user");
    java.util.Map<Long, Integer> claimCounts = (java.util.Map<Long, Integer>) request.getAttribute("claimCounts");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Objets trouvés - Plateforme d'échange étudiant</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" integrity="sha384-1BmE4kWBq78iYhFldvKuhfTAU6auU8tT94WrHftjDbrCEXSU1oBoqyl2QvZ6jIW3" crossorigin="anonymous">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            background-color: #f8f9fa;
        }
        .lostfound-card {
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            border: none;
            border-radius: 15px;
            overflow: hidden;
            background: white;
            margin-bottom: 20px;
        }
        .lostfound-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(0,0,0,0.15);
        }
        .lostfound-icon {
            background: linear-gradient(135deg, #ffc107 0%, #fd7e14 100%);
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
            background: linear-gradient(135deg, #ffc107 0%, #fd7e14 100%);
            color: white;
            padding: 3rem 0;
            margin-bottom: 3rem;
        }
        .location-badge {
            background: linear-gradient(135deg, #ffc107 0%, #fd7e14 100%);
            color: white;
            padding: 8px 15px;
            border-radius: 20px;
            font-weight: bold;
            font-size: 0.9em;
            display: inline-block;
        }
        .nav-tabs .nav-link.active {
            background-color: #ffc107 !important;
            color: #212529 !important;
            border-color: #ffc107 !important;
        }
        .nav-tabs .nav-link {
            color: #ffc107;
        }
        .nav-tabs .nav-link:hover {
            border-color: #ffc107;
        }
        .card-header.bg-warning {
            background-color: #ffc107 !important;
        }
        .btn-outline-warning:hover {
            background-color: #ffc107;
            color: #212529;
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
                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/lostfound/claims">
                            <i class="fas fa-hand-paper me-2"></i>Mes réclamations reçues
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
                    <i class="fas fa-search me-3"></i>Objets trouvés
                </h1>
                <p class="lead mb-4">Retrouvez vos objets perdus ou aidez d'autres à retrouver les leurs</p>

                <div class="row">
                    <div class="col-md-8 mx-auto">
                        <div class="input-group">
                            <input type="text" class="form-control form-control-lg" placeholder="Rechercher un objet...">
                            <button class="btn btn-light btn-lg" type="button">
                                <i class="fas fa-search"></i>
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Lost and Found Section -->
<section class="py-5">
    <div class="container">
        <div class="row mb-4">
            <div class="col-md-6">
                <h3>Objets signalés</h3>
            </div>
            <div class="col-md-6 text-end">
                <% if (currentUser != null) { %>
                <a href="${pageContext.request.contextPath}/lostfound/add" class="btn btn-warning">
                    <i class="fas fa-plus me-2"></i>Signaler un objet
                </a>
                <% } else { %>
                <a href="login.jsp" class="btn btn-outline-warning">
                    <i class="fas fa-sign-in-alt me-2"></i>Connectez-vous pour signaler
                </a>
                <% } %>
            </div>
        </div>

        <% if (currentUser != null) { %>
        <div class="row mb-4">
            <div class="col-12">
                <ul class="nav nav-tabs" role="tablist">
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= (request.getAttribute("filter") == null || "all".equals(request.getAttribute("filter"))) ? "active" : "" %>"
                           href="${pageContext.request.contextPath}/lostfound">
                            <i class="fas fa-list me-1"></i>Tous les objets
                        </a>
                    </li>
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= "mine".equals(request.getAttribute("filter")) ? "active" : "" %>"
                           href="${pageContext.request.contextPath}/lostfound?filter=mine">
                            <i class="fas fa-user me-1"></i>Mes objets
                        </a>
                    </li>
                    <li class="nav-item" role="presentation">
                        <a class="nav-link <%= "others".equals(request.getAttribute("filter")) ? "active" : "" %>"
                           href="${pageContext.request.contextPath}/lostfound?filter=others">
                            <i class="fas fa-users me-1"></i>Objets des autres
                        </a>
                    </li>
                </ul>
            </div>
        </div>
        <% } %>

        <% if (lostAndFounds != null && !lostAndFounds.isEmpty()) { %>
        <div class="row">
            <% for (LostAndFound lostAndFound : lostAndFounds) {
                boolean isMine = currentUser != null && lostAndFound.getOwner().getId().equals(currentUser.getId());
                boolean isAdmin = currentUser != null && "admin".equalsIgnoreCase(currentUser.getRole());
                boolean canModify = isMine || isAdmin;
                int claimCount = claimCounts != null && claimCounts.containsKey(lostAndFound.getId()) ? claimCounts.get(lostAndFound.getId()) : 0;
            %>
            <div class="col-lg-4 col-md-6 mb-4">
                <div class="card lostfound-card h-100 <%= isMine ? "border-warning" : "" %>">
                    <% if (isMine) { %>
                    <div class="card-header bg-warning text-dark d-flex justify-content-between align-items-center">
                        <span><i class="fas fa-user-check me-2"></i>Mon objet</span>
                        <% if (claimCount > 0) { %>
                        <span class="badge bg-danger">
                            <i class="fas fa-hand-paper me-1"></i><%= claimCount %> réclamation(s)
                        </span>
                        <% } %>
                    </div>
                    <% } %>
                    <div class="lostfound-icon">
                        <i class="fas fa-search fa-3x mb-3"></i>
                        <h5 class="card-title text-white mb-0"><%= lostAndFound.getTitle() %></h5>
                    </div>
                    <div class="card-body">
                        <p class="card-text"><%= lostAndFound.getDescription() %></p>
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <span class="location-badge">
                                <i class="fas fa-map-marker-alt me-1"></i><%= lostAndFound.getLocation() %>
                            </span>
                            <small class="text-muted">
                                <i class="fas fa-user me-1"></i><%= lostAndFound.getOwner().getName() %>
                            </small>
                        </div>
                        <div class="owner-info">
                            <small class="text-muted">
                                <i class="fas fa-graduation-cap me-1"></i><%= lostAndFound.getOwner().getFiliere() %>
                                <% if (lostAndFound.getOwner().getPhone() != null && !lostAndFound.getOwner().getPhone().isEmpty()) { %>
                                <br><i class="fas fa-phone me-1"></i><%= lostAndFound.getOwner().getPhone() %>
                                <% } %>
                            </small>
                        </div>
                    </div>
                    <div class="card-footer bg-transparent">
                        <div class="d-grid">
                            <% if (canModify) { %>
                            <div class="d-flex gap-2">
                                <a href="${pageContext.request.contextPath}/lostfound/<%= lostAndFound.getId() %>/edit" class="btn btn-outline-primary flex-fill">
                                    <i class="fas fa-edit me-2"></i>Modifier
                                </a>
                                <% if (claimCount > 0 || isAdmin) { %>
                                <a href="${pageContext.request.contextPath}/lostfound/<%= lostAndFound.getId() %>/claims" class="btn btn-warning flex-fill">
                                    <i class="fas fa-users me-2"></i>Voir <%= claimCount %> réclamation(s)
                                </a>
                                <% } %>
                            </div>
                            <% } else if (currentUser != null) { %>
                            <button class="btn btn-outline-warning" onclick="showClaim(<%= lostAndFound.getId() %>, '<%= lostAndFound.getTitle().replace("'", "\\'") %>', '<%= lostAndFound.getOwner().getName().replace("'", "\\'") %>')">
                                <i class="fas fa-hand-paper me-2"></i>C'est le mien !
                            </button>
                            <% } else { %>
                            <a href="login.jsp" class="btn btn-outline-warning">
                                <i class="fas fa-sign-in-alt me-2"></i>Connectez-vous pour réclamer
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
            <i class="fas fa-search fa-4x text-muted mb-4"></i>
            <h4 class="text-muted">Aucun objet signalé</h4>
            <p class="text-muted">Aucun objet perdu n'a été signalé pour le moment.</p>
            <% if (currentUser != null) { %>
            <a href="${pageContext.request.contextPath}/lostfound/add" class="btn btn-warning mt-3">
                <i class="fas fa-plus me-2"></i>Signaler un objet
            </a>
            <% } else { %>
            <a href="login.jsp" class="btn btn-outline-warning mt-3">
                <i class="fas fa-sign-in-alt me-2"></i>Se connecter
            </a>
            <% } %>
        </div>
        <% } %>
    </div>
</section>

<!-- Modal pour réclamer un objet -->
<div class="modal fade" id="claimModal" tabindex="-1" aria-labelledby="claimModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header bg-warning">
                <h5 class="modal-title" id="claimModalLabel">
                    <i class="fas fa-hand-paper me-2"></i>Réclamer cet objet
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <p><strong>Objet :</strong> <span id="modalObjectTitle"></span></p>
                <p><strong>Trouvé par :</strong> <span id="modalOwnerName"></span></p>

                <div class="mb-3">
                    <label for="proofDescription" class="form-label">
                        <i class="fas fa-check-circle me-1"></i>Décrivez comment vous pouvez prouver que c'est votre objet <span class="text-danger">*</span>
                    </label>
                    <textarea class="form-control" id="proofDescription" rows="3"
                              placeholder="Ex: Mon téléphone est noir avec une coque bleue, il y a une rayure sur l'écran..."></textarea>
                    <small class="text-muted">Soyez précis pour prouver que c'est bien votre objet</small>
                </div>

                <div class="mb-3">
                    <label for="claimMessage" class="form-label">
                        <i class="fas fa-comment me-1"></i>Message (optionnel)
                    </label>
                    <textarea class="form-control" id="claimMessage" rows="2"
                              placeholder="Message au trouveur..."></textarea>
                </div>

                <div id="modalAlert"></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Annuler</button>
                <button type="button" class="btn btn-warning" id="confirmClaimBtn" onclick="confirmClaim()">
                    <i class="fas fa-check me-2"></i>Confirmer ma réclamation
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

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-ka7Sk0Gln4gmtz2MlQnikT1wXgYsOg+OMhuP+IlRH9sENBO0LRn5q+8nbTov4+1p" crossorigin="anonymous"></script>
<script>
    let currentLostAndFoundId = null;
    let claimModal = null;

    document.addEventListener('DOMContentLoaded', function() {
        claimModal = new bootstrap.Modal(document.getElementById('claimModal'));
    });

    function showClaim(lostAndFoundId, title, ownerName) {
        currentLostAndFoundId = lostAndFoundId;
        document.getElementById('modalObjectTitle').textContent = title;
        document.getElementById('modalOwnerName').textContent = ownerName;
        document.getElementById('modalAlert').innerHTML = '';
        document.getElementById('proofDescription').value = '';
        document.getElementById('claimMessage').value = '';

        const confirmBtn = document.getElementById('confirmClaimBtn');
        confirmBtn.disabled = false;
        confirmBtn.innerHTML = '<i class="fas fa-check me-2"></i>Confirmer ma réclamation';

        claimModal.show();
    }

    function confirmClaim() {
        if (!currentLostAndFoundId) return;

        const proofDescription = document.getElementById('proofDescription').value.trim();
        const message = document.getElementById('claimMessage').value.trim();

        if (!proofDescription) {
            document.getElementById('modalAlert').innerHTML = `
                    <div class="alert alert-warning">
                        <i class="fas fa-exclamation-triangle me-2"></i>
                        Veuillez décrire comment vous pouvez prouver que c'est votre objet.
                    </div>
                `;
            return;
        }

        const confirmBtn = document.getElementById('confirmClaimBtn');
        confirmBtn.disabled = true;
        confirmBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>En cours...';

        const formData = new URLSearchParams();
        formData.append('lostAndFoundId', currentLostAndFoundId);
        formData.append('proofDescription', proofDescription);
        formData.append('message', message);

        fetch('${pageContext.request.contextPath}/lostfound/claim', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: formData
        })
            .then(response => response.json())
            .then(data => {
                const alertDiv = document.getElementById('modalAlert');
                if (data.success) {
                    alertDiv.innerHTML = `
                        <div class="alert alert-success alert-dismissible fade show">
                            <i class="fas fa-check-circle me-2"></i>${data.message}
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                    `;

                    if (data.owner) {
                        alertDiv.innerHTML += `
                            <div class="alert alert-info">
                                <strong>Contactez le trouveur :</strong><br>
                                <i class="fas fa-user me-2"></i>${data.owner.name}<br>
                                ${data.owner.phone ? '<i class="fas fa-phone me-2"></i>' + data.owner.phone + '<br>' : ''}
                                <i class="fas fa-graduation-cap me-2"></i>${data.owner.filiere}
                            </div>
                        `;
                    }

                    setTimeout(() => {
                        claimModal.hide();
                        currentLostAndFoundId = null;
                    }, 3000);
                } else {
                    alertDiv.innerHTML = `
                        <div class="alert alert-danger alert-dismissible fade show">
                            <i class="fas fa-exclamation-triangle me-2"></i>${data.message}
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                    `;
                    confirmBtn.disabled = false;
                    confirmBtn.innerHTML = '<i class="fas fa-check me-2"></i>Confirmer ma réclamation';
                }
            })
            .catch(error => {
                document.getElementById('modalAlert').innerHTML = `
                    <div class="alert alert-danger alert-dismissible fade show">
                        <i class="fas fa-exclamation-triangle me-2"></i>Une erreur est survenue. Veuillez réessayer.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                `;
                confirmBtn.disabled = false;
                confirmBtn.innerHTML = '<i class="fas fa-check me-2"></i>Confirmer ma réclamation';
            });
    }
</script>
</body>
</html>