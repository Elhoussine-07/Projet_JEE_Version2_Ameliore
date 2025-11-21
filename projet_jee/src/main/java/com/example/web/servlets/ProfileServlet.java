package com.example.web.servlets;

import com.example.model.Student;
import com.example.service.StudentService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/profile/*")
public class ProfileServlet extends HttpServlet {

    private StudentService studentService;

    @Override
    public void init() throws ServletException {
        super.init();
        studentService = new StudentService();
        System.out.println("ProfileServlet initialisé");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        // Log pour debug
        System.out.println("ProfileServlet doGet - User: " + (currentUser != null ? currentUser.getName() : "null"));

        if (currentUser == null) {
            System.out.println("Pas d'utilisateur en session, redirection vers login");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String pathInfo = request.getPathInfo();
        System.out.println("PathInfo: " + pathInfo);

        if (pathInfo == null || pathInfo.equals("/")) {
            // Afficher le profil
            try {
                Student fullUser = studentService.findByIdWithProducts(currentUser.getId());

                if (fullUser == null) {
                    System.out.println("Utilisateur non trouvé dans la base");
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Utilisateur non trouvé");
                    return;
                }

                System.out.println("Profil chargé pour: " + fullUser.getName());
                System.out.println("Products: " + (fullUser.getProducts() != null ? fullUser.getProducts().size() : 0));
                System.out.println("Donations: " + (fullUser.getDonations() != null ? fullUser.getDonations().size() : 0));
                System.out.println("LostAndFounds: " + (fullUser.getLostAndFounds() != null ? fullUser.getLostAndFounds().size() : 0));

                request.setAttribute("currentUser", fullUser);
                request.getRequestDispatcher("/profile.jsp").forward(request, response);

            } catch (Exception e) {
                System.err.println("Erreur lors du chargement du profil: " + e.getMessage());
                e.printStackTrace();
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                        "Erreur lors du chargement du profil: " + e.getMessage());
            }

        } else if (pathInfo.equals("/edit")) {
            // Afficher le formulaire de modification
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/profileEdit.jsp").forward(request, response);

        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String pathInfo = request.getPathInfo();

        if (pathInfo != null && pathInfo.equals("/update")) {
            handleUpdateProfile(request, response, currentUser);
        } else if (pathInfo != null && pathInfo.equals("/change-password")) {
            handleChangePassword(request, response, currentUser);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void handleUpdateProfile(HttpServletRequest request, HttpServletResponse response, Student currentUser)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String filiere = request.getParameter("filiere");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");

        // Validation
        if (name == null || name.trim().isEmpty() ||
                email == null || email.trim().isEmpty()) {
            request.setAttribute("error", "Le nom et l'email sont obligatoires");
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/profileEdit.jsp").forward(request, response);
            return;
        }

        try {
            // Vérifier si l'email est déjà utilisé par un autre utilisateur
            if (!email.equals(currentUser.getEmail())) {
                Student existingStudent = studentService.findByEmail(email);
                if (existingStudent != null) {
                    request.setAttribute("error", "Cet email est déjà utilisé par un autre compte");
                    request.setAttribute("currentUser", currentUser);
                    request.getRequestDispatcher("/profileEdit.jsp").forward(request, response);
                    return;
                }
            }

            // Mettre à jour les informations
            currentUser.setName(name.trim());
            currentUser.setFiliere(filiere != null ? filiere.trim() : null);
            currentUser.setPhone(phone != null ? phone.trim() : null);
            currentUser.setEmail(email.trim());

            studentService.update(currentUser);

            // Mettre à jour la session
            request.getSession().setAttribute("user", currentUser);

            // Rediriger avec message de succès
            request.getSession().setAttribute("successMessage", "Profil mis à jour avec succès !");
            response.sendRedirect(request.getContextPath() + "/profile");

        } catch (Exception e) {
            System.err.println("Erreur mise à jour profil: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("error", "Une erreur est survenue lors de la mise à jour : " + e.getMessage());
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/profileEdit.jsp").forward(request, response);
        }
    }

    private void handleChangePassword(HttpServletRequest request, HttpServletResponse response, Student currentUser)
            throws ServletException, IOException {

        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        // Validation
        if (currentPassword == null || currentPassword.trim().isEmpty() ||
                newPassword == null || newPassword.trim().isEmpty() ||
                confirmPassword == null || confirmPassword.trim().isEmpty()) {
            request.setAttribute("passwordError", "Tous les champs sont obligatoires");
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/profileEdit.jsp").forward(request, response);
            return;
        }

        // Vérifier que l'ancien mot de passe est correct
        if (!currentUser.getPassword().equals(currentPassword)) {
            request.setAttribute("passwordError", "Le mot de passe actuel est incorrect");
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/profileEdit.jsp").forward(request, response);
            return;
        }

        // Vérifier que les nouveaux mots de passe correspondent
        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("passwordError", "Les nouveaux mots de passe ne correspondent pas");
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/profileEdit.jsp").forward(request, response);
            return;
        }

        // Vérifier la longueur du mot de passe
        if (newPassword.length() < 6) {
            request.setAttribute("passwordError", "Le mot de passe doit contenir au moins 6 caractères");
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/profileEdit.jsp").forward(request, response);
            return;
        }

        try {
            // Mettre à jour le mot de passe
            currentUser.setPassword(newPassword);
            studentService.update(currentUser);

            // Mettre à jour la session
            request.getSession().setAttribute("user", currentUser);

            // Rediriger avec message de succès
            request.getSession().setAttribute("successMessage", "Mot de passe modifié avec succès !");
            response.sendRedirect(request.getContextPath() + "/profile/edit");

        } catch (Exception e) {
            System.err.println("Erreur changement mot de passe: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("passwordError", "Une erreur est survenue : " + e.getMessage());
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/profileEdit.jsp").forward(request, response);
        }
    }
}