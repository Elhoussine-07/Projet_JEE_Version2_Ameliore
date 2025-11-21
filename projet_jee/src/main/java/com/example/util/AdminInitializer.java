package com.example.util;

import com.example.dao.StudentDao;
import com.example.model.Student;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.logging.Logger;

@WebListener
public class AdminInitializer implements ServletContextListener {
    
    private static final Logger LOGGER = Logger.getLogger(AdminInitializer.class.getName());
    private static final String ADMIN_EMAIL = "admin@projetjee.com";
    private static final String ADMIN_PASSWORD = "1234";
    
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        LOGGER.info("Initialisation du compte administrateur...");
        
        Session session = null;
        Transaction transaction = null;
        
        try {
            session = HibernateUtil.getSessionFactory().openSession();
            transaction = session.beginTransaction();
            
            StudentDao studentDao = new StudentDao();
            Student admin = studentDao.findByEmail(ADMIN_EMAIL, session);
            
            if (admin == null) {

                admin = new Student();
                admin.setName("admin");
                admin.setEmail(ADMIN_EMAIL);
                admin.setPassword(ADMIN_PASSWORD);
                admin.setFiliere("Administration");
                admin.setRole("admin");
                admin.setPhone("");
                
                studentDao.save(admin, session);
                LOGGER.info("Compte administrateur créé: " + ADMIN_EMAIL);
            } else {

                admin.setRole("admin");
                admin.setPassword(ADMIN_PASSWORD);
                session.merge(admin);
                LOGGER.info("Compte administrateur mis à jour: " + ADMIN_EMAIL);
            }
            
            transaction.commit();
            
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            LOGGER.severe("Erreur lors de l'initialisation du compte administrateur: " + e.getMessage());
        } finally {
            if (session != null) {
                session.close();
            }
        }
    }
    
    @Override
    public void contextDestroyed(ServletContextEvent sce) {

    }
}

