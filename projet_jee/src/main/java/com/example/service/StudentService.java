package com.example.service;

import com.example.dao.StudentDao;
import com.example.model.Student;
import com.example.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Hibernate;

public class StudentService {

    private StudentDao studentDao;

    public StudentService() {
        this.studentDao = new StudentDao();
    }

    public void save(Student student) {
        Session session = HibernateUtil.getSessionFactory().openSession();
        try {
            session.beginTransaction();
            studentDao.save(student, session);
            session.getTransaction().commit();
        } catch (Exception e) {
            session.getTransaction().rollback();
            throw e;
        } finally {
            session.close();
        }
    }

    public Student findByEmail(String email) {
        Session session = HibernateUtil.getSessionFactory().openSession();
        try {
            return studentDao.findByEmail(email, session);
        } finally {
            session.close();
        }
    }

    public Student findById(Long id) {
        return studentDao.findById(id);
    }

    public void update(Student student) {
        studentDao.update(student);
    }

    public void delete(Long id) {
        studentDao.delete(id);
    }

    /**
     * Charge un étudiant avec toutes ses collections (products, donations, lostAndFounds)
     * pour l'affichage du profil
     */
    public Student findByIdWithProducts(Long id) {
        Session session = HibernateUtil.getSessionFactory().openSession();
        try {
            // Charger l'étudiant
            Student student = session.createQuery(
                    "SELECT DISTINCT s FROM Student s " +
                            "LEFT JOIN FETCH s.products " +
                            "WHERE s.id = :id",
                    Student.class
            ).setParameter("id", id).uniqueResult();

            if (student != null) {
                // Initialiser les autres collections
                Hibernate.initialize(student.getDonations());
                Hibernate.initialize(student.getLostAndFounds());
            }

            return student;
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors du chargement du profil: " + e.getMessage(), e);
        } finally {
            session.close();
        }
    }
}