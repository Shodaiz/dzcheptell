package com.animaltracking.backend.repository;

import com.animaltracking.backend.entity.InspectionMissingTag;
import org.springframework.data.jpa.repository.JpaRepository;

public interface InspectionMissingTagRepository extends JpaRepository<InspectionMissingTag, Long> {
}
