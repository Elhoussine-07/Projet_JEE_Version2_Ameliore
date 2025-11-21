package com.example.web.servlets;

import com.example.model.Product;
import com.example.model.Student;
import com.example.service.ProductService;
import com.example.util.AuthUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/products/*")
public class ProductServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(ProductServlet.class.getName());
    private ProductService productService;
    
    @Override
    public void init() throws ServletException {
        super.init();
        productService = new ProductService();
        LOGGER.info("ProductServlet initialisé avec succès.");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();
        LOGGER.log(Level.INFO, "doGet appelé avec pathInfo: {0}", pathInfo);

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");
        
        String filter = request.getParameter("filter"); // "mine" ou "others"
        String searchQuery = request.getParameter("search"); // Recherche

        if (pathInfo == null || pathInfo.equals("/")) {
            try {
                List<Product> allProducts = productService.findAll();
                

                if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                    String searchLower = searchQuery.toLowerCase();
                    allProducts = allProducts.stream()
                            .filter(p -> p.getName().toLowerCase().contains(searchLower) ||
                                        (p.getDescription() != null && p.getDescription().toLowerCase().contains(searchLower)))
                            .collect(Collectors.toList());
                }
                
                List<Product> myProducts = currentUser != null ? productService.findByOwner(currentUser) : new ArrayList<>();
                
                List<Product> products;
                if ("mine".equals(filter) && currentUser != null) {
                    products = myProducts;

                    if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                        String searchLower = searchQuery.toLowerCase();
                        products = products.stream()
                                .filter(p -> p.getName().toLowerCase().contains(searchLower) ||
                                            (p.getDescription() != null && p.getDescription().toLowerCase().contains(searchLower)))
                                .collect(Collectors.toList());
                    }
                    request.setAttribute("filter", "mine");
                } else if ("others".equals(filter) && currentUser != null) {
                    products = allProducts.stream()
                            .filter(p -> !p.getOwner().getId().equals(currentUser.getId()))
                            .collect(Collectors.toList());

                    if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                        String searchLower = searchQuery.toLowerCase();
                        products = products.stream()
                                .filter(p -> p.getName().toLowerCase().contains(searchLower) ||
                                            (p.getDescription() != null && p.getDescription().toLowerCase().contains(searchLower)))
                                .collect(Collectors.toList());
                    }
                    request.setAttribute("filter", "others");
                } else {
                    products = allProducts;
                    request.setAttribute("filter", "all");
                }
                
                request.setAttribute("myProducts", myProducts);
                request.setAttribute("products", products);
                request.setAttribute("searchQuery", searchQuery != null ? searchQuery : "");
                request.getRequestDispatcher("/products.jsp").forward(request, response);
            } catch (Exception e) {
                LOGGER.log(Level.SEVERE, "Erreur lors de la récupération des produits", e);
                request.setAttribute("error", "Erreur lors du chargement des produits: " + e.getMessage());
                request.getRequestDispatcher("/products.jsp").forward(request, response);
            }
            return;
        }

        switch (pathInfo) {
            case "/add":

                if (currentUser == null) {
                    response.sendRedirect(request.getContextPath() + "/login.jsp");
                    return;
                }
                request.getRequestDispatcher("/productForm.jsp").forward(request, response);
                break;
            case "/edit":

                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                break;
            case "/delete":

                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                break;
            default:
                if (pathInfo.startsWith("/") && pathInfo.length() > 1) {
                    String[] pathParts = pathInfo.substring(1).split("/");
                    try {
                        Long productId = Long.parseLong(pathParts[0]);
                        
                        if (pathParts.length > 1) {
                            String action = pathParts[1];
                            switch (action) {
                                case "edit":
                                    handleEditProduct(productId, request, response);
                                    break;
                                case "delete":
                                    handleDeleteProduct(productId, request, response);
                                    break;
                                default:
                                    handleProductDetails(productId, request, response);
                                    break;
                            }
                        } else {
                            handleProductDetails(productId, request, response);
                        }
                    } catch (NumberFormatException e) {
                        LOGGER.log(Level.WARNING, "PathInfo non valide: {0}", pathInfo);
                        response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    }
                } else {
                    LOGGER.log(Level.WARNING, "PathInfo non trouvé: {0}", pathInfo);
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                }
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();
        LOGGER.log(Level.INFO, "doPost appelé avec pathInfo: {0}", pathInfo);

        if (pathInfo == null || pathInfo.equals("/")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        switch (pathInfo) {
            case "/add":
                handleAddProduct(request, response);
                break;
            case "/update":
                handleUpdateProduct(request, response);
                break;
            default:
                if (pathInfo.startsWith("/") && pathInfo.length() > 1) {
                    String[] pathParts = pathInfo.substring(1).split("/");
                    try {
                        Long.parseLong(pathParts[0]);
                        if (pathParts.length > 1 && "update".equals(pathParts[1])) {
                            handleUpdateProduct(request, response);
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

    private void handleAddProduct(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");

        if (currentUser == null) {
            LOGGER.warning("Tentative d'ajout de produit sans connexion");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String name = request.getParameter("name");
        String description = request.getParameter("description");
        String priceStr = request.getParameter("price");

        LOGGER.log(Level.INFO, "Tentative d'ajout produit: nom={0}, description={1}, prix={2}",
                new Object[]{name, description, priceStr});

        if (name == null || description == null || priceStr == null ||
                name.trim().isEmpty() || description.trim().isEmpty() || priceStr.trim().isEmpty()) {
            request.setAttribute("error", "Veuillez remplir tous les champs obligatoires");
            request.getRequestDispatcher("/productForm.jsp").forward(request, response);
            return;
        }

        try {
            double price = Double.parseDouble(priceStr);

            if (price <= 0) {
                request.setAttribute("error", "Le prix doit être supérieur à 0");
                request.getRequestDispatcher("/productForm.jsp").forward(request, response);
                return;
            }

            Product product = new Product();
            product.setName(name);
            product.setDescription(description);
            product.setPrice(price);
            product.setOwner(currentUser);

            productService.save(product);

            LOGGER.log(Level.INFO, "Produit ajouté avec succès: {0}", product.getName());

            // Rediriger vers la liste des produits après ajout
            response.sendRedirect(request.getContextPath() + "/products?filter=mine");

        } catch (NumberFormatException e) {
            LOGGER.log(Level.WARNING, "Prix invalide: {0}", priceStr);
            request.setAttribute("error", "Le prix doit être un nombre valide");
            request.getRequestDispatcher("/productForm.jsp").forward(request, response);
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Erreur lors de l'ajout du produit", e);
            request.setAttribute("error", "Une erreur est survenue lors de l'ajout du produit: " + e.getMessage());
            request.getRequestDispatcher("/productForm.jsp").forward(request, response);
        }
    }
    
    private void handleProductDetails(Long productId, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        try {
            Product product = productService.findById(productId);
            
            if (product == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Produit introuvable");
                return;
            }
            
            HttpSession session = request.getSession();
            Student currentUser = (Student) session.getAttribute("user");
            

            boolean canModify = AuthUtil.canModify(currentUser, product.getOwner().getId());
            
            request.setAttribute("product", product);
            request.setAttribute("isOwner", canModify);
            request.setAttribute("currentUser", currentUser);
            
            request.getRequestDispatcher("/productDetails.jsp").forward(request, response);
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Erreur lors de la récupération des détails du produit", e);
            request.setAttribute("error", "Erreur lors du chargement des détails du produit: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/products");
        }
    }
    
    private void handleEditProduct(Long productId, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");
        
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        try {
            Product product = productService.findById(productId);
            
            if (product == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Produit introuvable");
                return;
            }
            
            if (!AuthUtil.canModify(currentUser, product.getOwner().getId())) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à modifier ce produit");
                return;
            }
            
            request.setAttribute("product", product);
            request.setAttribute("currentUser", currentUser);
            request.getRequestDispatcher("/productEdit.jsp").forward(request, response);
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Erreur lors de la récupération du produit pour édition", e);
            request.setAttribute("error", "Erreur lors du chargement du produit: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/products");
        }
    }
    
    private void handleUpdateProduct(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");
        
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String productIdStr = request.getParameter("productId");
        String name = request.getParameter("name");
        String description = request.getParameter("description");
        String priceStr = request.getParameter("price");
        
        if (productIdStr == null || name == null || description == null || priceStr == null ||
                productIdStr.trim().isEmpty() || name.trim().isEmpty() || 
                description.trim().isEmpty() || priceStr.trim().isEmpty()) {
            request.setAttribute("error", "Veuillez remplir tous les champs obligatoires");
            if (productIdStr != null) {
                response.sendRedirect(request.getContextPath() + "/products/" + productIdStr + "/edit");
            } else {
                response.sendRedirect(request.getContextPath() + "/products");
            }
            return;
        }
        
        try {
            Long productId = Long.parseLong(productIdStr);
            Product product = productService.findById(productId);
            
            if (product == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Produit introuvable");
                return;
            }
            
            if (!AuthUtil.canModify(currentUser, product.getOwner().getId())) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à modifier ce produit");
                return;
            }
            
            double price = Double.parseDouble(priceStr);
            if (price <= 0) {
                request.setAttribute("error", "Le prix doit être supérieur à 0");
                response.sendRedirect(request.getContextPath() + "/products/" + productId + "/edit");
                return;
            }
            
            // Mettre à jour le produit
            product.setName(name);
            product.setDescription(description);
            product.setPrice(price);
            
            productService.update(product);
            
            LOGGER.log(Level.INFO, "Produit mis à jour avec succès: {0}", product.getName());
            response.sendRedirect(request.getContextPath() + "/products/" + productId);
            
        } catch (NumberFormatException e) {
            LOGGER.log(Level.WARNING, "ID ou prix invalide");
            if (productIdStr != null) {
                response.sendRedirect(request.getContextPath() + "/products/" + productIdStr + "/edit");
            } else {
                response.sendRedirect(request.getContextPath() + "/products");
            }
            return;
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Erreur lors de la mise à jour du produit", e);
            if (productIdStr != null) {
                response.sendRedirect(request.getContextPath() + "/products/" + productIdStr + "/edit");
            } else {
                response.sendRedirect(request.getContextPath() + "/products");
            }
            return;
        }
    }
    
    private void handleDeleteProduct(Long productId, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Student currentUser = (Student) session.getAttribute("user");
        
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        try {
            Product product = productService.findById(productId);
            
            if (product == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Produit introuvable");
                return;
            }
            
            if (!AuthUtil.canModify(currentUser, product.getOwner().getId())) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Vous n'êtes pas autorisé à supprimer ce produit");
                return;
            }

            productService.delete(productId);
            
            LOGGER.log(Level.INFO, "Produit supprimé avec succès: ID={0}", productId);
            response.sendRedirect(request.getContextPath() + "/products?filter=mine");
            
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Erreur lors de la suppression du produit", e);
            request.setAttribute("error", "Une erreur est survenue lors de la suppression: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/products/" + productId);
        }
    }
    
}