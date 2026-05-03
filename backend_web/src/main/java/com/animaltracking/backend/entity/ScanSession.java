package com.animaltracking.backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "scan_sessions")
@Getter
@Setter
@NoArgsConstructor
public class ScanSession {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @ManyToOne
    @JoinColumn(name = "controller_id", nullable = false)
    private User controller;

    @ManyToOne
    @JoinColumn(name = "farm_id", nullable = false)
    private Farm farm;

    @Column(name = "session_date", insertable = false, updatable = false)
    private LocalDateTime sessionDate;

    @Column(name = "total_scanned")
    private Integer totalScanned;

    @Column(name = "total_registered")
    private Integer totalRegistered;

    @Column(name = "difference", insertable = false, updatable = false)
    private Integer difference;

    @Column(name = "is_consistent")
    private Boolean isConsistent;

    @Enumerated(EnumType.STRING)
    @Column(name = "status")
    private ScanSessionStatus status;

    @Column(name = "confirmed_at")
    private LocalDateTime confirmedAt;

    @Column(name = "notes", columnDefinition = "TEXT")
    private String notes;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;
}
