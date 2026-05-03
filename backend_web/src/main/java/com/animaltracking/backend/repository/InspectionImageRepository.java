package com.animaltracking.backend.repository;

import com.animaltracking.backend.entity.InspectionImage;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface InspectionImageRepository extends JpaRepository<InspectionImage, Long> {
    List<InspectionImage> findByInspectionId(Long inspectionId);
}
