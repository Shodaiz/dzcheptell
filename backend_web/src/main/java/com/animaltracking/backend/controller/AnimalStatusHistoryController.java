package com.animaltracking.backend.controller;

import com.animaltracking.backend.entity.AnimalStatusHistory;
import com.animaltracking.backend.repository.AnimalStatusHistoryRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/animal-status-history")
@RequiredArgsConstructor
public class AnimalStatusHistoryController {

    private final AnimalStatusHistoryRepository animalStatusHistoryRepository;

    @GetMapping
    public List<AnimalStatusHistory> getAll() {
        return animalStatusHistoryRepository.findAll();
    }

    @GetMapping("/animal/{animalId}")
    public List<AnimalStatusHistory> getByAnimal(@PathVariable Long animalId) {
        return animalStatusHistoryRepository.findByAnimalIdOrderByChangedAtDesc(animalId);
    }
}
