package com.animaltracking.backend.controller;

import com.animaltracking.backend.entity.Subsidy;
import com.animaltracking.backend.repository.SubsidyRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/subsidies")
@RequiredArgsConstructor
public class SubsidyController {

    private final SubsidyRepository subsidyRepository;
    private final com.animaltracking.backend.service.SubsidyService subsidyService;

    @GetMapping
    public List<Map<String, Object>> getAll() {
        return subsidyService.listForApi();
    }

    @GetMapping("/{id}")
    public ResponseEntity<Map<String, Object>> getById(@PathVariable Long id) {
        return ResponseEntity.ok(subsidyService.getForApi(id));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<Subsidy> create(@RequestBody Subsidy subsidy) {
        return ResponseEntity.ok(subsidyRepository.save(subsidy));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<Subsidy> update(@PathVariable Long id, @RequestBody Subsidy payload) {
        Subsidy subsidy = subsidyRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Subvention introuvable"));
        subsidy.setAnimal(payload.getAnimal());
        subsidy.setAmount(payload.getAmount());
        subsidy.setType(payload.getType());
        subsidy.setStatus(payload.getStatus());
        subsidy.setRequestDate(payload.getRequestDate());
        subsidy.setApprovedDate(payload.getApprovedDate());
        subsidy.setPaidDate(payload.getPaidDate());
        subsidy.setApprovedBy(payload.getApprovedBy());
        subsidy.setNotes(payload.getNotes());
        return ResponseEntity.ok(subsidyRepository.save(subsidy));
    }

    @PutMapping("/{id}/status")
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<Map<String, Object>> updateStatus(@PathVariable Long id, @RequestBody Map<String, String> payload) {
        Subsidy subsidy = subsidyRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Subvention introuvable"));
        
        String newStatus = payload.get("status");
        if (newStatus != null) {
            subsidy.setStatus(com.animaltracking.backend.entity.SubsidyStatus.valueOf(newStatus));
            
            if ("Approved".equals(newStatus) && subsidy.getApprovedDate() == null) {
                subsidy.setApprovedDate(java.time.LocalDate.now());
            }
            if ("Paid".equals(newStatus) && subsidy.getPaidDate() == null) {
                subsidy.setPaidDate(java.time.LocalDate.now());
            }
        }
        
        subsidyRepository.save(subsidy);
        return ResponseEntity.ok(subsidyService.getForApi(id));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('Administrator')")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        subsidyRepository.deleteById(id);
        return ResponseEntity.noContent().build();
    }
}
