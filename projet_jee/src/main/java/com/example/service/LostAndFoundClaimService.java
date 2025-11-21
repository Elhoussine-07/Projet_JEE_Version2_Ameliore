package com.example.service;

import com.example.dao.LostAndFoundClaimDAO;
import com.example.model.LostAndFoundClaim;

import java.util.List;

public class LostAndFoundClaimService {

    private LostAndFoundClaimDAO claimDAO;

    public LostAndFoundClaimService() {
        this.claimDAO = new LostAndFoundClaimDAO();
    }

    /**
     * Enregistrer une réclamation pour un objet trouvé
     */
    public LostAndFoundClaim registerClaim(Long lostAndFoundId, Long studentId, String message, String proofDescription) throws Exception {
        // Vérifier si la réclamation existe déjà
        if (claimDAO.exists(lostAndFoundId, studentId)) {
            throw new Exception("Vous avez déjà réclamé cet objet.");
        }

        LostAndFoundClaim claim = new LostAndFoundClaim(lostAndFoundId, studentId);
        claim.setMessage(message);
        claim.setProofDescription(proofDescription);

        return claimDAO.create(claim);
    }

    /**
     * Récupérer toutes les réclamations pour un objet trouvé
     */
    public List<LostAndFoundClaim> getClaimsByLostAndFound(Long lostAndFoundId) {
        return claimDAO.findByLostAndFound(lostAndFoundId);
    }

    /**
     * Récupérer toutes les réclamations d'un étudiant
     */
    public List<LostAndFoundClaim> getClaimsByStudent(Long studentId) {
        return claimDAO.findByStudent(studentId);
    }

    /**
     * Récupérer une réclamation par son ID
     */
    public LostAndFoundClaim getClaimById(Long claimId) {
        return claimDAO.findById(claimId);
    }

    /**
     * Compter le nombre de réclamations pour un objet
     */
    public int countClaims(Long lostAndFoundId) {
        return claimDAO.countByLostAndFound(lostAndFoundId);
    }

    /**
     * Mettre à jour le statut d'une réclamation
     */
    public void updateClaimStatus(Long claimId, LostAndFoundClaim.ClaimStatus status) {
        claimDAO.updateStatus(claimId, status);
    }

    /**
     * Mettre à jour une réclamation
     */
    public void updateClaim(LostAndFoundClaim claim) {
        claimDAO.update(claim);
    }

    /**
     * Supprimer une réclamation
     */
    public void deleteClaim(Long claimId) {
        claimDAO.delete(claimId);
    }

    /**
     * Vérifier si un étudiant a déjà réclamé un objet
     */
    public boolean hasClaimedObject(Long lostAndFoundId, Long studentId) {
        return claimDAO.exists(lostAndFoundId, studentId);
    }
}