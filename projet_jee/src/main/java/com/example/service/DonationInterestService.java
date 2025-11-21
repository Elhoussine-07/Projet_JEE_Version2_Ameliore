package com.example.service;

import com.example.dao.DonationInterestDAO;
import com.example.model.DonationInterest;

import java.sql.SQLException;
import java.util.List;

public class DonationInterestService {

    private DonationInterestDAO interestDAO;

    public DonationInterestService() {
        this.interestDAO = new DonationInterestDAO();
    }

    /**
     * Enregistrer un intérêt pour un don
     */
    public DonationInterest registerInterest(Long donationId, Long studentId, String message) throws Exception {
        // Vérifier si l'intérêt existe déjà
        if (interestDAO.exists(donationId, studentId)) {
            throw new Exception("Vous avez déjà exprimé votre intérêt pour ce don.");
        }

        DonationInterest interest = new DonationInterest(donationId, studentId);
        interest.setMessage(message);

        return interestDAO.create(interest);
    }

    /**
     * Récupérer tous les intérêts pour un don spécifique
     */
    public List<DonationInterest> getInterestsByDonation(Long donationId) throws SQLException {
        return interestDAO.findByDonation(donationId);
    }

    /**
     * Récupérer tous les intérêts d'un étudiant
     */
    public List<DonationInterest> getInterestsByStudent(Long studentId) throws SQLException {
        return interestDAO.findByStudent(studentId);
    }

    /**
     * Compter le nombre de personnes intéressées par un don
     */
    public int countInterests(Long donationId) throws SQLException {
        return interestDAO.countByDonation(donationId);
    }

    /**
     * Mettre à jour le statut d'un intérêt
     */
    public void updateInterestStatus(Long interestId, DonationInterest.InterestStatus status) throws SQLException {
        interestDAO.updateStatus(interestId, status);
    }

    /**
     * Supprimer un intérêt
     */
    public void deleteInterest(Long interestId) throws SQLException {
        interestDAO.delete(interestId);
    }

    /**
     * Vérifier si un étudiant a déjà exprimé son intérêt
     */
    public boolean hasExpressedInterest(Long donationId, Long studentId) throws SQLException {
        return interestDAO.exists(donationId, studentId);
    }
}