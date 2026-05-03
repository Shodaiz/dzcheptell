package com.animaltracking.backend.repository;

import com.animaltracking.backend.entity.AnimalStatusHistory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AnimalStatusHistoryRepository extends JpaRepository<AnimalStatusHistory, Long> {
    List<AnimalStatusHistory> findByAnimalIdOrderByChangedAtDesc(Long animalId);
}
