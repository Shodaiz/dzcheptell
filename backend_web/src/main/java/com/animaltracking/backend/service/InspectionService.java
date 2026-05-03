package com.animaltracking.backend.service;

import com.animaltracking.backend.entity.Inspection;
import com.animaltracking.backend.entity.InspectionStatus;
import java.util.List;

public interface InspectionService {

    // Créer un nouveau rapport de contrôle
    Inspection createInspection(Inspection inspection);

    // Liste de tous les contrôles (pour l'admin)
    List<Inspection> getAllInspections();

    // Récupérer un contrôle par son ID
    Inspection getInspectionById(Long id);

    // Récupérer les contrôles d'un animal
    List<Inspection> getInspectionsByAnimal(Long animalId);

    // Nouvelles méthodes pour l'API (safe Map)
    List<java.util.Map<String, Object>> listForApi();
    java.util.Map<String, Object> getForApi(Long id);
    List<java.util.Map<String, Object>> listByAnimalForApi(Long animalId);

    // Mettre à jour le statut
    Inspection updateInspectionStatus(Long id, InspectionStatus newStatus);

    // Supprimer un rapport (attention, souvent réservé à l'admin en cas d'erreur)
    void deleteInspection(Long id);
}