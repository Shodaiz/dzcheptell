package com.animaltracking.backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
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
@Table(name = "scanned_tags")
@Getter
@Setter
@NoArgsConstructor
public class ScannedTag {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @ManyToOne
    @JoinColumn(name = "scan_session_id", nullable = false)
    private ScanSession scanSession;

    @ManyToOne
    @JoinColumn(name = "tag_id", nullable = false)
    private RfidTag tag;

    @Column(name = "scanned_at", insertable = false, updatable = false)
    private LocalDateTime scannedAt;
}
