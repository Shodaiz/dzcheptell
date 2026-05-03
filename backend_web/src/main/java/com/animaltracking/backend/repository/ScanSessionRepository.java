package com.animaltracking.backend.repository;

import com.animaltracking.backend.entity.ScanSession;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ScanSessionRepository extends JpaRepository<ScanSession, Long> {
}
