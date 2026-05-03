package com.animaltracking.backend.repository;

import com.animaltracking.backend.entity.ScannedTag;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ScannedTagRepository extends JpaRepository<ScannedTag, Long> {
}
