package com.example.web.servlets;

import com.example.model.Donation;
import com.example.model.DonationInterest;
import com.example.model.Student;
import com.example.service.DonationInterestService;
import com.example.service.DonationService;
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

@WebServlet("/donations/*")
public class DonationServlet extends HttpServlet {

    private DonationService donationService;
    private DonationInterestService interestService;

    @Override
    public void init() throws ServletException {
        super.init();
        donationService = new DonationService();
        interestService = new DonationInterestService();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();
        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");
        String filter = request.getParameter("filter");

        // CAS 1: Liste des dons (/donations)
        if (pathInfo == null || pathInfo.equals("/")) {
            try {
                List<Donation> allDonations = donationService.findAll();
                List<Donation> myDonations = currentUser != null ? donationService.findByOwner(currentUser) : new ArrayList<>();

                List<Donation> donations;
                if ("mine".equals(filter) && currentUser != null) {
                    donations = myDonations;
                    request.setAttribute("filter", "mine");
                } else if ("others".equals(filter) && currentUser != null) {
                    donations = allDonations.stream()
                            .filter(d -> !d.getOwner().getId().equals(currentUser.getId()))
                            .collect(Collectors.toList());
                    request.setAttribute("filter", "others");
                } else {
                    donations = allDonations;
                    request.setAttribute("filter", "all");
                }

                // Compter les intérêts pour chaque don
                Map<Long, Integer> interestCounts = new HashMap<>();
                for (Donation donation : donations) {
                    int count = interestService.countInterests(donation.getId());
                    interestCounts.put(donation.getId(), count);
                }

                request.setAttribute("myDonations", myDonations);
                request.setAttribute("donations", donations);
                request.setAttribute("interestCounts", interestCounts);
                request.getRequestDispatcher("/donations.jsp").forward(request, response);
            } catch (Exception e) {
                request.setAttribute("error", "Erreur lors du chargement des dons: " + e.getMessage());
                request.getRequestDispatcher("/donations.jsp").forward(request, response);
            }
            return;
        }

        // CAS 2: Chemins avec ID numérique (/donations/123/...)
        if (pathInfo.startsWith("/") && pathInfo.length() > 1) {
            String[] pathParts = pathInfo.substring(1).split("/");

            try {
                Long donationId = Long.parseLong(pathParts[0]);

                // On a un ID valide, maintenant vérifier l'action
                if (pathParts.length > 1) {
                    String action = pathParts[1];
                    switch (action) {
                        case "edit":
                            handleEditDonation(donationId, request, response);
                            return;
                        case "delete":
                            handleDeleteDonation(donationId, request, response);
                            return;
                        case "interests":
                            handleViewDonationInterests(donationId, request, response);
                            return;
                        default:
                            response.sendError(HttpServletResponse.SC_NOT_FOUND);
                            return;
                    }
                } else {
                    // Juste /donations/123 sans action
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
            } catch (NumberFormatException e) {
                // Ce n'est pas un ID numérique, continuer avec les chemins textuels
            }
        }

        // CAS 3: Chemins textuels (/donations/add, /donations/interests)
        switch (pathInfo) {
            case "/add":
                if (currentUser == null) {
                    response.sendRedirect(request.getContextPath() + "/login.jsp");
                    return;
                }
                request.getRequestDispatcher("/donationForm.jsp").forward(request, response);
                break;

            case "/interests":
                handleViewInterests(request, response);
                break;

            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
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
                handleAddDonation(request, response);
                break;
            case "/update":
                handleUpdateDonation(request, response);
                break;
            case "/interest":
                handleInterest(request, response);
                break;
            case "/interest/update-status":
                handleUpdateInterestStatus(request, response);
                break;
            default:
                if (pathInfo.startsWith("/") && pathInfo.length() > 1) {
                    String[] pathParts = pathInfo.substring(1).split("/");
                    try {
                        Long.parseLong(pathParts[0]);
                        if (pathParts.length > 1 && "update".equals(pathParts[1])) {
                            handleUpdateDonation(request, response);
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

    private void handleAddDonation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String title = request.getParameter("title");
        String description = request.getParameter("description");

        if (title == null || description == null ||
                title.trim().isEmpty() || description.trim().isEmpty()) {
            request.setAttribute("error", "Veuillez remplir tous les champs obligatoires");
            request.getRequestDispatcher("/donationForm.jsp").forward(request, response);
            return;
        }

        try {
            Donation donation = new Donation();
            donation.setTitle(title);
            donation.setDescription(description);
            donation.setOwner(currentUser);

            donationService.save(donation);

            response.sendRedirect(request.getContextPath() + "/donations?filter=mine");

        } catch (Exception e) {
            request.setAttribute("error", "Une erreur est survenue lors de l'ajout du don");
            request.getRequestDispatcher("/donationForm.jsp").forward(request, response);
        }
    }

    private void handleEditDonation(Long donationId, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            Donation donation = donationService.findById(donationId);

            if (donation == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Don introuvable");
                return;
            }

            // Vérifier les permissions - propriétaire OU admin
            boolean isAdmin = "admin".equalsIgnoreCase(currentUser.getRole());
            boolean isOwner = donation.getOwner().getId().equals(currentUser.getId());

            if (!isOwner && !isAdmin) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à modifier ce don");
                return;
            }

            request.setAttribute("donation", donation);
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/donationEdit.jsp").forward(request, response);

        } catch (Exception e) {
            request.setAttribute("error", "Erreur lors du chargement du don: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/donations");
        }
    }

    private void handleUpdateDonation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String donationIdStr = request.getParameter("donationId");
        String title = request.getParameter("title");
        String description = request.getParameter("description");

        if (donationIdStr == null || title == null || description == null ||
                donationIdStr.trim().isEmpty() || title.trim().isEmpty() || description.trim().isEmpty()) {
            request.setAttribute("error", "Veuillez remplir tous les champs obligatoires");
            if (donationIdStr != null) {
                response.sendRedirect(request.getContextPath() + "/donations/" + donationIdStr + "/edit");
            } else {
                response.sendRedirect(request.getContextPath() + "/donations");
            }
            return;
        }

        try {
            Long donationId = Long.parseLong(donationIdStr);
            Donation donation = donationService.findById(donationId);

            if (donation == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Don introuvable");
                return;
            }

            // Vérifier les permissions - propriétaire OU admin
            boolean isAdmin = "admin".equalsIgnoreCase(currentUser.getRole());
            boolean isOwner = donation.getOwner().getId().equals(currentUser.getId());

            if (!isOwner && !isAdmin) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à modifier ce don");
                return;
            }

            donation.setTitle(title);
            donation.setDescription(description);

            donationService.update(donation);

            response.sendRedirect(request.getContextPath() + "/donations");

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/donations");
        } catch (Exception e) {
            request.setAttribute("error", "Une erreur est survenue lors de la mise à jour: " + e.getMessage());
            if (donationIdStr != null) {
                response.sendRedirect(request.getContextPath() + "/donations/" + donationIdStr + "/edit");
            } else {
                response.sendRedirect(request.getContextPath() + "/donations");
            }
        }
    }

    private void handleDeleteDonation(Long donationId, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            Donation donation = donationService.findById(donationId);

            if (donation == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Don introuvable");
                return;
            }

            // Vérifier les permissions - propriétaire OU admin
            boolean isAdmin = "admin".equalsIgnoreCase(currentUser.getRole());
            boolean isOwner = donation.getOwner().getId().equals(currentUser.getId());

            if (!isOwner && !isAdmin) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à supprimer ce don");
                return;
            }

            donationService.delete(donationId);

            response.sendRedirect(request.getContextPath() + "/donations");

        } catch (Exception e) {
            request.setAttribute("error", "Une erreur est survenue lors de la suppression: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/donations");
        }
    }

    private void handleInterest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        if (currentUser == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\": false, \"message\": \"Veuillez vous connecter pour exprimer votre intérêt\"}");
            return;
        }

        String donationIdStr = request.getParameter("donationId");
        String message = request.getParameter("message");

        if (donationIdStr == null || donationIdStr.trim().isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\": false, \"message\": \"ID du don manquant\"}");
            return;
        }

        try {
            Long donationId = Long.parseLong(donationIdStr);
            Donation donation = donationService.findById(donationId);

            if (donation == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("{\"success\": false, \"message\": \"Don introuvable\"}");
                return;
            }

            if (donation.getOwner().getId().equals(currentUser.getId())) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"success\": false, \"message\": \"Vous ne pouvez pas exprimer d'intérêt pour votre propre don\"}");
                return;
            }

            // Enregistrer l'intérêt dans la base de données
            interestService.registerInterest(donationId, currentUser.getId(), message);

            response.setStatus(HttpServletResponse.SC_OK);
            String jsonResponse = String.format(
                    "{\"success\": true, " +
                            "\"message\": \"Votre intérêt a été enregistré ! Le donateur sera notifié.\", " +
                            "\"donation\": {\"id\": %d, \"title\": \"%s\"}, " +
                            "\"owner\": {\"name\": \"%s\", \"email\": \"%s\", \"phone\": \"%s\", \"filiere\": \"%s\"}}",
                    donationId,
                    donation.getTitle().replace("\"", "\\\""),
                    donation.getOwner().getName().replace("\"", "\\\""),
                    donation.getOwner().getEmail().replace("\"", "\\\""),
                    donation.getOwner().getPhone() != null ? donation.getOwner().getPhone().replace("\"", "\\\"") : "",
                    donation.getOwner().getFiliere().replace("\"", "\\\"")
            );

            response.getWriter().write(jsonResponse);

        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"" + e.getMessage() + "\"}");
        }
    }

    private void handleViewDonationInterests(Long donationId, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            Donation donation = donationService.findById(donationId);

            if (donation == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Don introuvable");
                return;
            }

            // Vérifier les permissions - propriétaire OU admin
            boolean isAdmin = "admin".equalsIgnoreCase(currentUser.getRole());
            boolean isOwner = donation.getOwner().getId().equals(currentUser.getId());

            if (!isOwner && !isAdmin) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à voir les intérêts de ce don");
                return;
            }

            List<DonationInterest> interests = interestService.getInterestsByDonation(donationId);

            request.setAttribute("donation", donation);
            request.setAttribute("interests", interests);
            request.getRequestDispatcher("/donationInterests.jsp").forward(request, response);

        } catch (Exception e) {
            request.setAttribute("error", "Erreur lors du chargement des intérêts: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/donations");
        }
    }

    private void handleViewInterests(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            List<Donation> myDonations = donationService.findByOwner(currentUser);
            Map<Long, List<DonationInterest>> donationInterests = new HashMap<>();
            Map<Long, Integer> interestCounts = new HashMap<>();

            for (Donation donation : myDonations) {
                List<DonationInterest> interests = interestService.getInterestsByDonation(donation.getId());
                donationInterests.put(donation.getId(), interests);
                interestCounts.put(donation.getId(), interests.size());
            }

            request.setAttribute("myDonations", myDonations);
            request.setAttribute("donationInterests", donationInterests);
            request.setAttribute("interestCounts", interestCounts);
            request.getRequestDispatcher("/myDonationInterests.jsp").forward(request, response);

        } catch (Exception e) {
            request.setAttribute("error", "Erreur lors du chargement des intérêts: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/donations");
        }
    }

    private void handleUpdateInterestStatus(HttpServletRequest request, HttpServletResponse response)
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
            Long interestId = Long.parseLong(request.getParameter("interestId"));
            String statusStr = request.getParameter("status");

            DonationInterest.InterestStatus status = DonationInterest.InterestStatus.valueOf(statusStr);
            interestService.updateInterestStatus(interestId, status);

            response.getWriter().write("{\"success\": true, \"message\": \"Statut mis à jour\"}");

        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\": false, \"message\": \"" + e.getMessage() + "\"}");
        }
    }
}