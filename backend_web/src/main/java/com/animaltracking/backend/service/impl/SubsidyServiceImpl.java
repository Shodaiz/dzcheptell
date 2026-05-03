package com.animaltracking.backend.service.impl;

import com.animaltracking.backend.entity.Subsidy;
import com.animaltracking.backend.repository.SubsidyRepository;
import com.animaltracking.backend.service.SubsidyService;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SubsidyServiceImpl implements SubsidyService {

    private final SubsidyRepository subsidyRepository;

    @Override
    public List<Map<String, Object>> listForApi() {
        return subsidyRepository.findAllFetched().stream()
                .map(this::mapToSafeMap)
                .collect(Collectors.toList());
    }

    @Override
    public Map<String, Object> getForApi(Long id) {
        Subsidy subsidy = subsidyRepository.findFetchedById(id)
                .orElseThrow(() -> new EntityNotFoundException("Subvention introuvable"));
        return mapToSafeMap(subsidy);
    }

    private Map<String, Object> mapToSafeMap(Subsidy s) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", s.getId());
        map.put("amount", s.getAmount());
        map.put("type", s.getType());
        map.put("status", s.getStatus());
        map.put("requestDate", s.getRequestDate());
        map.put("approvedDate", s.getApprovedDate());
        map.put("paidDate", s.getPaidDate());
        map.put("notes", s.getNotes());
        map.put("createdAt", s.getCreatedAt());
        map.put("updatedAt", s.getUpdatedAt());

        if (s.getAnimal() != null) {
            Map<String, Object> animal = new HashMap<>();
            animal.put("id", s.getAnimal().getId());
            animal.put("species", s.getAnimal().getSpecies());
            if (s.getAnimal().getRfidTag() != null) {
                animal.put("rfidCode", s.getAnimal().getRfidTag().getRfidCode());
            }
            map.put("animal", animal);
        }

        if (s.getApprovedBy() != null) {
            Map<String, Object> approvedBy = new HashMap<>();
            approvedBy.put("id", s.getApprovedBy().getId());
            approvedBy.put("username", s.getApprovedBy().getUsername());
            approvedBy.put("firstName", s.getApprovedBy().getFirstName());
            approvedBy.put("lastName", s.getApprovedBy().getLastName());
            map.put("approvedBy", approvedBy);
        }

        return map;
    }
}
