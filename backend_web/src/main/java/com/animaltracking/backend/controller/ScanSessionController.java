package com.animaltracking.backend.controller;

import com.animaltracking.backend.entity.ScanSession;
import com.animaltracking.backend.repository.ScanSessionRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/scan-sessions")
@RequiredArgsConstructor
public class ScanSessionController {

    private final ScanSessionRepository scanSessionRepository;

    @GetMapping
    public List<ScanSession> getAll() {
        return scanSessionRepository.findAll();
    }

    @GetMapping("/{id}")
    public ResponseEntity<ScanSession> getById(@PathVariable Long id) {
        return ResponseEntity.ok(scanSessionRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Session de scan introuvable")));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<ScanSession> create(@RequestBody ScanSession session) {
        return ResponseEntity.ok(scanSessionRepository.save(session));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('Administrator','Inspector')")
    public ResponseEntity<ScanSession> update(@PathVariable Long id, @RequestBody ScanSession payload) {
        ScanSession session = scanSessionRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Session de scan introuvable"));
        session.setController(payload.getController());
        session.setFarm(payload.getFarm());
        session.setTotalScanned(payload.getTotalScanned());
        session.setTotalRegistered(payload.getTotalRegistered());
        session.setIsConsistent(payload.getIsConsistent());
        session.setStatus(payload.getStatus());
        session.setConfirmedAt(payload.getConfirmedAt());
        session.setNotes(payload.getNotes());
        return ResponseEntity.ok(scanSessionRepository.save(session));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('Administrator')")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        scanSessionRepository.deleteById(id);
        return ResponseEntity.noContent().build();
    }
}
