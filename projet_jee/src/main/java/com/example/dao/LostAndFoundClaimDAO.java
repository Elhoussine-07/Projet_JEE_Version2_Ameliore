package com.example.dao;

import com.example.model.LostAndFoundClaim;
import com.example.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.util.List;

public class LostAndFoundClaimDAO {

    // Créer une réclamation
    public LostAndFoundClaim create(LostAndFoundClaim claim) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.persist(claim);
            transaction.commit();
            return claim;
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la création de la réclamation: " + e.getMessage(), e);
        }
    }

    // Vérifier si une réclamation existe déjà
    public boolean exists(Long lostAndFoundId, Long studentId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "SELECT COUNT(c) FROM LostAndFoundClaim c " +
                    "WHERE c.lostAndFoundId = :lostAndFoundId AND c.studentId = :studentId";
            Query<Long> query = session.createQuery(hql, Long.class);
            query.setParameter("lostAndFoundId", lostAndFoundId);
            query.setParameter("studentId", studentId);
            Long count = query.uniqueResult();
            return count != null && count > 0;
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors de la vérification: " + e.getMessage(), e);
        }
    }

    // Récupérer toutes les réclamations pour un objet trouvé
    public List<LostAndFoundClaim> findByLostAndFound(Long lostAndFoundId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "FROM LostAndFoundClaim c " +
                    "WHERE c.lostAndFoundId = :lostAndFoundId " +
                    "ORDER BY c.createdAt ASC";
            Query<LostAndFoundClaim> query = session.createQuery(hql, LostAndFoundClaim.class);
            query.setParameter("lostAndFoundId", lostAndFoundId);
            return query.getResultList();
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors de la récupération des réclamations: " + e.getMessage(), e);
        }
    }

    // Récupérer les réclamations d'un étudiant
    public List<LostAndFoundClaim> findByStudent(Long studentId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "FROM LostAndFoundClaim c " +
                    "WHERE c.studentId = :studentId " +
                    "ORDER BY c.createdAt DESC";
            Query<LostAndFoundClaim> query = session.createQuery(hql, LostAndFoundClaim.class);
            query.setParameter("studentId", studentId);
            return query.getResultList();
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors de la récupération des réclamations: " + e.getMessage(), e);
        }
    }

    // Récupérer une réclamation par son ID
    public LostAndFoundClaim findById(Long claimId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "FROM LostAndFoundClaim c WHERE c.id = :id";
            Query<LostAndFoundClaim> query = session.createQuery(hql, LostAndFoundClaim.class);
            query.setParameter("id", claimId);
            return query.uniqueResult();
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors de la récupération de la réclamation: " + e.getMessage(), e);
        }
    }

    // Compter le nombre de réclamations pour un objet
    public int countByLostAndFound(Long lostAndFoundId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "SELECT COUNT(c) FROM LostAndFoundClaim c " +
                    "WHERE c.lostAndFoundId = :lostAndFoundId";
            Query<Long> query = session.createQuery(hql, Long.class);
            query.setParameter("lostAndFoundId", lostAndFoundId);
            Long count = query.uniqueResult();
            return count != null ? count.intValue() : 0;
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors du comptage: " + e.getMessage(), e);
        }
    }

    // Mettre à jour le statut d'une réclamation
    public void updateStatus(Long claimId, LostAndFoundClaim.ClaimStatus status) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();

            String hql = "UPDATE LostAndFoundClaim c SET c.status = :status, " +
                    "c.updatedAt = CURRENT_TIMESTAMP WHERE c.id = :id";
            Query<?> query = session.createQuery(hql);
            query.setParameter("status", status);
            query.setParameter("id", claimId);
            query.executeUpdate();

            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la mise à jour du statut: " + e.getMessage(), e);
        }
    }

    // Mettre à jour une réclamation
    public void update(LostAndFoundClaim claim) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.merge(claim);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la mise à jour: " + e.getMessage(), e);
        }
    }

    // Supprimer une réclamation
    public void delete(Long claimId) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();

            String hql = "DELETE FROM LostAndFoundClaim c WHERE c.id = :id";
            Query<?> query = session.createQuery(hql);
            query.setParameter("id", claimId);
            query.executeUpdate();

            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la suppression: " + e.getMessage(), e);
        }
    }

    // Supprimer toutes les réclamations d'un objet
    public void deleteByLostAndFound(Long lostAndFoundId) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();

            String hql = "DELETE FROM LostAndFoundClaim c WHERE c.lostAndFoundId = :lostAndFoundId";
            Query<?> query = session.createQuery(hql);
            query.setParameter("lostAndFoundId", lostAndFoundId);
            query.executeUpdate();

            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la suppression: " + e.getMessage(), e);
        }
    }
}