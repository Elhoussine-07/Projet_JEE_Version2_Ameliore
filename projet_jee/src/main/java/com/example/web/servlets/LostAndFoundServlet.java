package com.example.web.servlets;

import com.example.model.LostAndFound;
import com.example.model.LostAndFoundClaim;
import com.example.model.Student;
import com.example.service.LostAndFoundClaimService;
import com.example.service.LostAndFoundService;
import com.example.util.AuthUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@WebServlet("/lostfound/*")
public class LostAndFoundServlet extends HttpServlet {

    private LostAndFoundService lostAndFoundService;
    private LostAndFoundClaimService claimService;

    @Override
    public void init() throws ServletException {
        super.init();
        lostAndFoundService = new LostAndFoundService();
        claimService = new LostAndFoundClaimService();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        String filter = request.getParameter("filter");

        if (pathInfo == null || pathInfo.equals("/")) {

            try {
                List<LostAndFound> allLostAndFounds = lostAndFoundService.findAll();
                List<LostAndFound> myLostAndFounds = currentUser != null ? lostAndFoundService.findByOwner(currentUser) : new ArrayList<>();

                List<LostAndFound> lostAndFounds;
                if ("mine".equals(filter) && currentUser != null) {
                    lostAndFounds = myLostAndFounds;
                    request.setAttribute("filter", "mine");
                } else if ("others".equals(filter) && currentUser != null) {
                    lostAndFounds = allLostAndFounds.stream()
                            .filter(l -> !l.getOwner().getId().equals(currentUser.getId()))
                            .collect(Collectors.toList());
                    request.setAttribute("filter", "others");
                } else {
                    lostAndFounds = allLostAndFounds;
                    request.setAttribute("filter", "all");
                }

                // Compter les réclamations pour chaque objet
                Map<Long, Integer> claimCounts = new HashMap<>();
                for (LostAndFound lostAndFound : lostAndFounds) {
                    int count = claimService.countClaims(lostAndFound.getId());
                    claimCounts.put(lostAndFound.getId(), count);
                }

                request.setAttribute("myLostAndFounds", myLostAndFounds);
                request.setAttribute("lostAndFounds", lostAndFounds);
                request.setAttribute("claimCounts", claimCounts);
                request.getRequestDispatcher("/lostFound.jsp").forward(request, response);
            } catch (Exception e) {
                request.setAttribute("error", "Erreur lors du chargement des objets trouvés: " + e.getMessage());
                request.getRequestDispatcher("/lostFound.jsp").forward(request, response);
            }
            return;
        }

        switch (pathInfo) {
            case "/add":
                if (currentUser == null) {
                    response.sendRedirect(request.getContextPath() + "/login.jsp");
                    return;
                }
                request.getRequestDispatcher("/lostFoundForm.jsp").forward(request, response);
                break;
            case "/claims":
                handleViewClaims(request, response);
                break;
            default:
                if (pathInfo.startsWith("/") && pathInfo.length() > 1) {
                    String[] pathParts = pathInfo.substring(1).split("/");
                    try {
                        Long lostAndFoundId = Long.parseLong(pathParts[0]);

                        if (pathParts.length > 1) {
                            String action = pathParts[1];
                            switch (action) {
                                case "edit":
                                    handleEditLostAndFound(lostAndFoundId, request, response);
                                    break;
                                case "delete":
                                    handleDeleteLostAndFound(lostAndFoundId, request, response);
                                    break;
                                case "claims":
                                    handleViewLostAndFoundClaims(lostAndFoundId, request, response);
                                    break;
                                default:
                                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                                    break;
                            }
                        } else {
                            response.sendError(HttpServletResponse.SC_NOT_FOUND);
                        }
                    } catch (NumberFormatException e) {
                        response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    }
                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                }
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();

        if (pathInfo == null || pathInfo.equals("/")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        switch (pathInfo) {
            case "/add":
                handleAddLostAndFound(request, response);
                break;
            case "/update":
                handleUpdateLostAndFound(request, response);
                break;
            case "/claim":
                handleClaim(request, response);
                break;
            case "/claim/update-status":
                handleUpdateClaimStatus(request, response);
                break;
            default:
                if (pathInfo.startsWith("/") && pathInfo.length() > 1) {
                    String[] pathParts = pathInfo.substring(1).split("/");
                    try {
                        Long.parseLong(pathParts[0]);
                        if (pathParts.length > 1 && "update".equals(pathParts[1])) {
                            handleUpdateLostAndFound(request, response);
                        } else {
                            response.sendError(HttpServletResponse.SC_NOT_FOUND);
                        }
                    } catch (NumberFormatException e) {
                        response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    }
                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                }
                break;
        }
    }

    private void handleAddLostAndFound(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String location = request.getParameter("location");

        if (title == null || description == null || location == null ||
                title.trim().isEmpty() || description.trim().isEmpty() || location.trim().isEmpty()) {
            request.setAttribute("error", "Veuillez remplir tous les champs obligatoires");
            request.getRequestDispatcher("/lostFoundForm.jsp").forward(request, response);
            return;
        }

        try {
            LostAndFound lostAndFound = new LostAndFound();
            lostAndFound.setTitle(title);
            lostAndFound.setDescription(description);
            lostAndFound.setLocation(location);
            lostAndFound.setOwner(currentUser);

            lostAndFoundService.save(lostAndFound);

            response.sendRedirect(request.getContextPath() + "/lostfound?filter=mine");

        } catch (Exception e) {
            request.setAttribute("error", "Une erreur est survenue lors de l'ajout de l'objet");
            request.getRequestDispatcher("/lostFoundForm.jsp").forward(request, response);
        }
    }

    private void handleEditLostAndFound(Long lostAndFoundId, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            LostAndFound lostAndFound = lostAndFoundService.findById(lostAndFoundId);

            if (lostAndFound == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Objet introuvable");
                return;
            }

            // Vérifier les permissions - propriétaire OU admin
            boolean isAdmin = "admin".equalsIgnoreCase(currentUser.getRole());
            boolean isOwner = lostAndFound.getOwner().getId().equals(currentUser.getId());

            if (!isOwner && !isAdmin) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à modifier cet objet");
                return;
            }

            request.setAttribute("lostAndFound", lostAndFound);
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/lostFoundEdit.jsp").forward(request, response);

        } catch (Exception e) {
            request.setAttribute("error", "Erreur lors du chargement de l'objet: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/lostfound");
        }
    }

    private void handleUpdateLostAndFound(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String lostAndFoundIdStr = request.getParameter("lostAndFoundId");
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String location = request.getParameter("location");

        if (lostAndFoundIdStr == null || title == null || description == null || location == null ||
                lostAndFoundIdStr.trim().isEmpty() || title.trim().isEmpty() ||
                description.trim().isEmpty() || location.trim().isEmpty()) {
            request.setAttribute("error", "Veuillez remplir tous les champs obligatoires");
            if (lostAndFoundIdStr != null) {
                response.sendRedirect(request.getContextPath() + "/lostfound/" + lostAndFoundIdStr + "/edit");
            } else {
                response.sendRedirect(request.getContextPath() + "/lostfound");
            }
            return;
        }

        try {
            Long lostAndFoundId = Long.parseLong(lostAndFoundIdStr);
            LostAndFound lostAndFound = lostAndFoundService.findById(lostAndFoundId);

            if (lostAndFound == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Objet introuvable");
                return;
            }

            // Vérifier les permissions - propriétaire OU admin
            boolean isAdmin = "admin".equalsIgnoreCase(currentUser.getRole());
            boolean isOwner = lostAndFound.getOwner().getId().equals(currentUser.getId());

            if (!isOwner && !isAdmin) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à modifier cet objet");
                return;
            }

            lostAndFound.setTitle(title);
            lostAndFound.setDescription(description);
            lostAndFound.setLocation(location);

            lostAndFoundService.update(lostAndFound);

            response.sendRedirect(request.getContextPath() + "/lostfound");

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/lostfound");
        } catch (Exception e) {
            request.setAttribute("error", "Une erreur est survenue lors de la mise à jour: " + e.getMessage());
            if (lostAndFoundIdStr != null) {
                response.sendRedirect(request.getContextPath() + "/lostfound/" + lostAndFoundIdStr + "/edit");
            } else {
                response.sendRedirect(request.getContextPath() + "/lostfound");
            }
        }
    }

    private void handleDeleteLostAndFound(Long lostAndFoundId, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            LostAndFound lostAndFound = lostAndFoundService.findById(lostAndFoundId);

            if (lostAndFound == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Objet introuvable");
                return;
            }

            // Vérifier les permissions - propriétaire OU admin
            boolean isAdmin = "admin".equalsIgnoreCase(currentUser.getRole());
            boolean isOwner = lostAndFound.getOwner().getId().equals(currentUser.getId());

            if (!isOwner && !isAdmin) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à supprimer cet objet");
                return;
            }

            lostAndFoundService.delete(lostAndFoundId);

            response.sendRedirect(request.getContextPath() + "/lostfound");

        } catch (Exception e) {
            request.setAttribute("error", "Une erreur est survenue lors de la suppression: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/lostfound");
        }
    }

    private void handleClaim(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        if (currentUser == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Veuillez vous connecter pour réclamer cet objet\"}");
            return;
        }

        String lostAndFoundIdStr = request.getParameter("lostAndFoundId");
        String message = request.getParameter("message");
        String proofDescription = request.getParameter("proofDescription");

        if (lostAndFoundIdStr == null || lostAndFoundIdStr.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"ID de l'objet manquant\"}");
            return;
        }

        try {
            Long lostAndFoundId = Long.parseLong(lostAndFoundIdStr);
            LostAndFound lostAndFound = lostAndFoundService.findById(lostAndFoundId);

            if (lostAndFound == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"success\": false, \"message\": \"Objet introuvable\"}");
                return;
            }

            if (lostAndFound.getOwner().getId().equals(currentUser.getId())) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"success\": false, \"message\": \"Vous ne pouvez pas réclamer votre propre objet\"}");
                return;
            }

            // Enregistrer la réclamation
            claimService.registerClaim(lostAndFoundId, currentUser.getId(), message, proofDescription);

            response.setStatus(HttpServletResponse.SC_OK);
            String jsonResponse = String.format(
                    "{\"success\": true, " +
                            "\"message\": \"Votre réclamation a été enregistrée ! Le trouveur sera notifié.\", " +
                            "\"lostAndFound\": {\"id\": %d, \"title\": \"%s\"}, " +
                            "\"owner\": {\"name\": \"%s\", \"phone\": \"%s\", \"filiere\": \"%s\"}}",
                    lostAndFoundId,
                    lostAndFound.getTitle().replace("\"", "\\\""),
                    lostAndFound.getOwner().getName().replace("\"", "\\\""),
                    lostAndFound.getOwner().getPhone() != null ? lostAndFound.getOwner().getPhone().replace("\"", "\\\"") : "",
                    lostAndFound.getOwner().getFiliere().replace("\"", "\\\"")
            );

            response.getWriter().write(jsonResponse);

        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"" + e.getMessage() + "\"}");
        }
    }

    private void handleViewLostAndFoundClaims(Long lostAndFoundId, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            LostAndFound lostAndFound = lostAndFoundService.findById(lostAndFoundId);

            if (lostAndFound == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Objet introuvable");
                return;
            }

            // Vérifier les permissions - propriétaire OU admin
            boolean isAdmin = "admin".equalsIgnoreCase(currentUser.getRole());
            boolean isOwner = lostAndFound.getOwner().getId().equals(currentUser.getId());

            if (!isOwner && !isAdmin) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à voir les réclamations de cet objet");
                return;
            }

            List<LostAndFoundClaim> claims = claimService.getClaimsByLostAndFound(lostAndFoundId);

            request.setAttribute("lostAndFound", lostAndFound);
            request.setAttribute("claims", claims);
            request.getRequestDispatcher("/lostFoundClaims.jsp").forward(request, response);

        } catch (Exception e) {
            request.setAttribute("error", "Erreur lors du chargement des réclamations: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/lostfound");
        }
    }

    private void handleViewClaims(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            List<LostAndFound> myLostAndFounds = lostAndFoundService.findByOwner(currentUser);
            Map<Long, List<LostAndFoundClaim>> lostAndFoundClaims = new HashMap<>();
            Map<Long, Integer> claimCounts = new HashMap<>();

            for (LostAndFound lostAndFound : myLostAndFounds) {
                List<LostAndFoundClaim> claims = claimService.getClaimsByLostAndFound(lostAndFound.getId());
                lostAndFoundClaims.put(lostAndFound.getId(), claims);
                claimCounts.put(lostAndFound.getId(), claims.size());
            }

            request.setAttribute("myLostAndFounds", myLostAndFounds);
            request.setAttribute("lostAndFoundClaims", lostAndFoundClaims);
            request.setAttribute("claimCounts", claimCounts);
            request.getRequestDispatcher("/myLostFoundClaims.jsp").forward(request, response);

        } catch (Exception e) {
            request.setAttribute("error", "Erreur lors du chargement des réclamations: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/lostfound");
        }
    }

    private void handleUpdateClaimStatus(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        if (currentUser == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Non autorisé\"}");
            return;
        }

        try {
            Long claimId = Long.parseLong(request.getParameter("claimId"));
            String statusStr = request.getParameter("status");

            LostAndFoundClaim.ClaimStatus status = LostAndFoundClaim.ClaimStatus.valueOf(statusStr);
            claimService.updateClaimStatus(claimId, status);

            response.getWriter().write("{\"success\": true, \"message\": \"Statut mis à jour\"}");

        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"" + e.getMessage() + "\"}");
        }
    }
}