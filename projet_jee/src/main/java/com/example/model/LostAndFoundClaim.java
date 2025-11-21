package com.example.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "lostfound_claims",
        uniqueConstraints = @UniqueConstraint(columnNames = {"lostfound_id", "student_id"}))
public class LostAndFoundClaim {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "lostfound_id", nullable = false)
    private Long lostAndFoundId;

    @Column(name = "student_id", nullable = false)
    private Long studentId;

    @Column(columnDefinition = "TEXT")
    private String message;

    @Column(columnDefinition = "TEXT")
    private String proofDescription; // Description de la preuve que c'est bien son objet

    @Enumerated(EnumType.STRING)
    @Column(length = 20, nullable = false)
    private ClaimStatus status = ClaimStatus.PENDING;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    // Relations
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "lostfound_id", insertable = false, updatable = false)
    private LostAndFound lostAndFound;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "student_id", insertable = false, updatable = false)
    private Student student;

    // Enum pour le statut
    public enum ClaimStatus {
        PENDING("En attente"),
        VERIFIED("Vérifié"),
        APPROVED("Approuvé"),
        REJECTED("Rejeté"),
        RETURNED("Objet rendu");

        private final String label;

        ClaimStatus(String label) {
            this.label = label;
        }

        public String getLabel() {
            return label;
        }
    }

    // Constructeurs
    public LostAndFoundClaim() {
        this.status = ClaimStatus.PENDING;
    }

    public LostAndFoundClaim(Long lostAndFoundId, Long studentId) {
        this();
        this.lostAndFoundId = lostAndFoundId;
        this.studentId = studentId;
    }

    // Callbacks Hibernate
    @PrePersist
    protected void onCreate() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        this.updatedAt = LocalDateTime.now();
    }

    // Getters et Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getLostAndFoundId() {
        return lostAndFoundId;
    }

    public void setLostAndFoundId(Long lostAndFoundId) {
        this.lostAndFoundId = lostAndFoundId;
    }

    public Long getStudentId() {
        return studentId;
    }

    public void setStudentId(Long studentId) {
        this.studentId = studentId;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public String getProofDescription() {
        return proofDescription;
    }

    public void setProofDescription(String proofDescription) {
        this.proofDescription = proofDescription;
    }

    public ClaimStatus getStatus() {
        return status;
    }

    public void setStatus(ClaimStatus status) {
        this.status = status;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    public LostAndFound getLostAndFound() {
        return lostAndFound;
    }

    public void setLostAndFound(LostAndFound lostAndFound) {
        this.lostAndFound = lostAndFound;
        if (lostAndFound != null) {
            this.lostAndFoundId = lostAndFound.getId();
        }
    }

    public Student getStudent() {
        return student;
    }

    public void setStudent(Student student) {
        this.student = student;
        if (student != null) {
            this.studentId = student.getId();
        }
    }

    @Override
    public String toString() {
        return "LostAndFoundClaim{" +
                "id=" + id +
                ", lostAndFoundId=" + lostAndFoundId +
                ", studentId=" + studentId +
                ", status=" + status +
                ", createdAt=" + createdAt +
                '}';
    }
}