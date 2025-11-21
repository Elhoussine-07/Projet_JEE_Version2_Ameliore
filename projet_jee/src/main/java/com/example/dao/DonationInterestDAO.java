package com.example.dao;

import com.example.model.DonationInterest;
import com.example.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.util.List;

public class DonationInterestDAO {

    // Créer un intérêt
    public DonationInterest create(DonationInterest interest) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.persist(interest); // Hibernate 7.x utilise persist()
            transaction.commit();
            return interest;
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la création de l'intérêt: " + e.getMessage(), e);
        }
    }

    // Vérifier si un intérêt existe déjà
    public boolean exists(Long donationId, Long studentId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "SELECT COUNT(di) FROM DonationInterest di " +
                    "WHERE di.donationId = :donationId AND di.studentId = :studentId";
            Query<Long> query = session.createQuery(hql, Long.class);
            query.setParameter("donationId", donationId);
            query.setParameter("studentId", studentId);
            Long count = query.uniqueResult();
            return count != null && count > 0;
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors de la vérification de l'existence: " + e.getMessage(), e);
        }
    }

    // Récupérer tous les intérêts pour un don
    public List<DonationInterest> findByDonation(Long donationId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "FROM DonationInterest di " +
                    "WHERE di.donationId = :donationId " +
                    "ORDER BY di.createdAt ASC";
            Query<DonationInterest> query = session.createQuery(hql, DonationInterest.class);
            query.setParameter("donationId", donationId);
            return query.getResultList();
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors de la récupération des intérêts: " + e.getMessage(), e);
        }
    }

    // Récupérer les intérêts d'un étudiant
    public List<DonationInterest> findByStudent(Long studentId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "FROM DonationInterest di " +
                    "WHERE di.studentId = :studentId " +
                    "ORDER BY di.createdAt DESC";
            Query<DonationInterest> query = session.createQuery(hql, DonationInterest.class);
            query.setParameter("studentId", studentId);
            return query.getResultList();
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors de la récupération des intérêts: " + e.getMessage(), e);
        }
    }

    // Récupérer un intérêt par son ID
    public DonationInterest findById(Long interestId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.find(DonationInterest.class, interestId); // find() au lieu de HQL
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors de la récupération de l'intérêt: " + e.getMessage(), e);
        }
    }

    // Compter le nombre d'intérêts pour un don
    public int countByDonation(Long donationId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            String hql = "SELECT COUNT(di) FROM DonationInterest di " +
                    "WHERE di.donationId = :donationId";
            Query<Long> query = session.createQuery(hql, Long.class);
            query.setParameter("donationId", donationId);
            Long count = query.uniqueResult();
            return count != null ? count.intValue() : 0;
        } catch (Exception e) {
            throw new RuntimeException("Erreur lors du comptage des intérêts: " + e.getMessage(), e);
        }
    }

    // Mettre à jour le statut d'un intérêt
    public void updateStatus(Long interestId, DonationInterest.InterestStatus status) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();

            String hql = "UPDATE DonationInterest di SET di.status = :status, " +
                    "di.updatedAt = CURRENT_TIMESTAMP WHERE di.id = :id";
            Query<?> query = session.createQuery(hql);
            query.setParameter("status", status);
            query.setParameter("id", interestId);
            query.executeUpdate();

            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la mise à jour du statut: " + e.getMessage(), e);
        }
    }

    // Mettre à jour un intérêt avec merge()
    public DonationInterest update(DonationInterest interest) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            DonationInterest merged = session.merge(interest); // merge() recommandé en Hibernate 7
            transaction.commit();
            return merged;
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la mise à jour de l'intérêt: " + e.getMessage(), e);
        }
    }

    // Supprimer un intérêt par ID
    public void delete(Long interestId) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();

            DonationInterest interest = session.find(DonationInterest.class, interestId);
            if (interest != null) {
                session.remove(interest); // remove() au lieu de delete()
            }

            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la suppression de l'intérêt: " + e.getMessage(), e);
        }
    }

    // Supprimer un intérêt avec objet
    public void deleteByObject(DonationInterest interest) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.remove(interest); // remove() au lieu de delete()
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la suppression de l'intérêt: " + e.getMessage(), e);
        }
    }

    // Supprimer tous les intérêts d'un don
    public void deleteByDonation(Long donationId) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();

            String hql = "DELETE FROM DonationInterest di WHERE di.donationId = :donationId";
            Query<?> query = session.createQuery(hql);
            query.setParameter("donationId", donationId);
            query.executeUpdate();

            transaction.commit();
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Erreur lors de la suppression des intérêts: " + e.getMessage(), e);
        }
    }
}