package com.animaltracking.backend.controller;

import com.animaltracking.backend.entity.ApprovalStatus;
import com.animaltracking.backend.entity.Movement;
import com.animaltracking.backend.entity.User;
import com.animaltracking.backend.repository.MovementRepository;
import com.animaltracking.backend.repository.UserRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/movements")
@RequiredArgsConstructor
public class MovementController {

    private final MovementRepository movementRepository;
    private final UserRepository userRepository;
    private final com.animaltracking.backend.service.MovementService movementService;

    @GetMapping
    public List<Map<String, Object>> getAll() {
        return movementService.listForApi();
    }

    @GetMapping("/{id}")
    public ResponseEntity<Map<String, Object>> getById(@PathVariable Long id) {
        return ResponseEntity.ok(movementService.getForApi(id));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<Movement> create(@RequestBody Movement movement) {
        return ResponseEntity.ok(movementRepository.save(movement));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<Movement> update(@PathVariable Long id, @RequestBody Movement payload) {
        Movement movement = movementRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Mouvement non trouve"));
        movement.setReason(payload.getReason());
        movement.setNotes(payload.getNotes());
        movement.setFromFarm(payload.getFromFarm());
        movement.setToFarm(payload.getToFarm());
        movement.setAnimal(payload.getAnimal());
        movement.setApprovalStatus(payload.getApprovalStatus());
        movement.setApprovedBy(payload.getApprovedBy());
        return ResponseEntity.ok(movementRepository.save(movement));
    }

    @PutMapping("/{id}/approve")
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<Movement> approve(@PathVariable Long id, @RequestBody Map<String, Long> body) {
        Movement movement = movementRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Mouvement non trouve"));

        Long approvedById = body.get("approvedById");
        if (approvedById != null) {
            User approver = userRepository.findById(approvedById)
                    .orElseThrow(() -> new EntityNotFoundException("Utilisateur approbateur introuvable"));
            movement.setApprovedBy(approver);
        }
        movement.setApprovalStatus(ApprovalStatus.Approved);
        return ResponseEntity.ok(movementRepository.save(movement));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('Administrator')")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        movementRepository.deleteById(id);
        return ResponseEntity.noContent().build();
    }
}
