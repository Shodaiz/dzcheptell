package com.animaltracking.backend.service.impl;

import com.animaltracking.backend.entity.Inspection;
import com.animaltracking.backend.entity.InspectionStatus;
import com.animaltracking.backend.repository.InspectionRepository;
import com.animaltracking.backend.service.InspectionService;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@Transactional
public class InspectionServiceImpl implements InspectionService {

    @Autowired
    private InspectionRepository inspectionRepository;

    @Override
    public Inspection createInspection(Inspection inspection) {
        if (inspection.getImages() != null && !inspection.getImages().isEmpty()) {
            for (var img : inspection.getImages()) {
                img.setInspection(inspection);
            }
        }
        return inspectionRepository.save(inspection);
    }

    @Override
    public List<Inspection> getAllInspections() {
        return inspectionRepository.findAll();
    }

    @Override
    public Inspection updateInspectionStatus(Long id, InspectionStatus newStatus) {
        Inspection inspection = inspectionRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Inspection introuvable"));
        inspection.setStatus(newStatus);
        return inspectionRepository.save(inspection);
    }

    @Override
    public Inspection getInspectionById(Long id) {
        return inspectionRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Contrôle introuvable ID: " + id));
    }

    @Override
    public List<Inspection> getInspectionsByAnimal(Long animalId) {
        return inspectionRepository.findByAnimalId(animalId);
    }

    @Override
    public void deleteInspection(Long id) {
        Inspection inspection = getInspectionById(id);
        inspectionRepository.delete(inspection);
    }

    @Override
    public List<Map<String, Object>> listForApi() {
        return inspectionRepository.findAllFetched().stream().map(this::mapToSafeMap).collect(Collectors.toList());
    }

    @Override
    public Map<String, Object> getForApi(Long id) {
        Inspection inspection = inspectionRepository.findFetchedById(id)
                .orElseThrow(() -> new EntityNotFoundException("Inspection introuvable ID: " + id));
        return mapToSafeMap(inspection);
    }

    @Override
    public List<Map<String, Object>> listByAnimalForApi(Long animalId) {
        return inspectionRepository.findFetchedByAnimalId(animalId).stream().map(this::mapToSafeMap).collect(Collectors.toList());
    }

    private Map<String, Object> mapToSafeMap(Inspection inspection) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", inspection.getId());
        map.put("inspectionDate", inspection.getInspectionDate());
        map.put("result", inspection.getResult());
        map.put("status", inspection.getStatus());
        map.put("constatType", inspection.getConstatType());
        map.put("description", inspection.getDescription());
        map.put("scannedCount", inspection.getScannedCount());
        map.put("registeredCount", inspection.getRegisteredCount());
        map.put("difference", inspection.getDifference());
        map.put("notes", inspection.getNotes());
        map.put("geoLatitude", inspection.getGeoLatitude());
        map.put("geoLongitude", inspection.getGeoLongitude());
        map.put("resolvedAt", inspection.getResolvedAt());
        map.put("createdAt", inspection.getCreatedAt());
        map.put("updatedAt", inspection.getUpdatedAt());

        if (inspection.getInspector() != null) {
            Map<String, Object> inspector = new HashMap<>();
            inspector.put("id", inspection.getInspector().getId());
            inspector.put("name", inspection.getInspector().getLastName() + " " + inspection.getInspector().getFirstName());
            map.put("inspector", inspector);
            map.put("inspectorId", inspection.getInspector().getId());
            map.put("inspectorName", inspection.getInspector().getLastName() + " " + inspection.getInspector().getFirstName());
        }

        if (inspection.getResolvedBy() != null) {
            Map<String, Object> resolvedBy = new HashMap<>();
            resolvedBy.put("id", inspection.getResolvedBy().getId());
            resolvedBy.put("name", inspection.getResolvedBy().getLastName() + " " + inspection.getResolvedBy().getFirstName());
            map.put("resolvedBy", resolvedBy);
        }

        // Farm: prioritize direct farm_id link, fallback to animal's farm
        com.animaltracking.backend.entity.Farm resolvedFarm = null;
        if (inspection.getFarm() != null) {
            resolvedFarm = inspection.getFarm();
        } else if (inspection.getAnimal() != null && inspection.getAnimal().getFarm() != null) {
            resolvedFarm = inspection.getAnimal().getFarm();
        }

        if (resolvedFarm != null) {
            map.put("farmId", resolvedFarm.getId());
            map.put("farmName", resolvedFarm.getName());
            map.put("farmLatitude", resolvedFarm.getLatitude());
            map.put("farmLongitude", resolvedFarm.getLongitude());
            map.put("farmLocation", resolvedFarm.getLocation());
        }

        if (inspection.getAnimal() != null) {
            map.put("animalId", inspection.getAnimal().getId());
        }

        return map;
    }
}