package com.animaltracking.backend.repository;

import com.animaltracking.backend.entity.Inspection;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import java.util.List;
import java.util.Optional;

public interface InspectionRepository extends JpaRepository<Inspection, Long> {

    List<Inspection> findByAnimalId(Long animalId);

    @Query("SELECT i FROM Inspection i LEFT JOIN FETCH i.animal a LEFT JOIN FETCH i.inspector LEFT JOIN FETCH i.farm f LEFT JOIN FETCH a.farm af LEFT JOIN FETCH i.resolvedBy")
    List<Inspection> findAllFetched();

    @Query("SELECT i FROM Inspection i LEFT JOIN FETCH i.animal a LEFT JOIN FETCH i.inspector LEFT JOIN FETCH i.farm f LEFT JOIN FETCH a.farm af LEFT JOIN FETCH i.resolvedBy WHERE i.id = :id")
    Optional<Inspection> findFetchedById(Long id);

    @Query("SELECT i FROM Inspection i LEFT JOIN FETCH i.animal a LEFT JOIN FETCH i.inspector LEFT JOIN FETCH i.farm f LEFT JOIN FETCH a.farm af LEFT JOIN FETCH i.resolvedBy WHERE a.id = :animalId")
    List<Inspection> findFetchedByAnimalId(Long animalId);
}