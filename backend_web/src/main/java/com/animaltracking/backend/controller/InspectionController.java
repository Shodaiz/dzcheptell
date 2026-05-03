package com.animaltracking.backend.controller;

import com.animaltracking.backend.entity.Inspection;
import com.animaltracking.backend.entity.InspectionStatus;
import com.animaltracking.backend.repository.InspectionImageRepository;
import com.animaltracking.backend.service.InspectionService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/inspections")
@RequiredArgsConstructor
public class InspectionController {

    private final InspectionService inspectionService;
    private final InspectionImageRepository inspectionImageRepository;

    @GetMapping
    public List<Map<String, Object>> getAllInspections() {
        return inspectionService.listForApi();
    }

    @GetMapping("/{id}")
    public ResponseEntity<Map<String, Object>> getInspectionById(@PathVariable Long id) {
        return ResponseEntity.ok(inspectionService.getForApi(id));
    }

    @GetMapping("/animal/{animalId}")
    public List<Map<String, Object>> getByAnimal(@PathVariable Long animalId) {
        return inspectionService.listByAnimalForApi(animalId);
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<Inspection> create(@RequestBody Inspection inspection) {
        return ResponseEntity.ok(inspectionService.createInspection(inspection));
    }

    @PutMapping("/{id}/status")
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<Inspection> updateStatus(@PathVariable Long id, @RequestBody Map<String, String> body) {
        InspectionStatus status = InspectionStatus.valueOf(body.getOrDefault("status", "Pending"));
        return ResponseEntity.ok(inspectionService.updateInspectionStatus(id, status));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('Administrator')")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        inspectionService.deleteInspection(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/{id}/images")
    public ResponseEntity<?> getInspectionImages(@PathVariable Long id) {
        return ResponseEntity.ok(inspectionImageRepository.findByInspectionId(id));
    }
}
