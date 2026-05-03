package com.animaltracking.backend.service;

import com.animaltracking.backend.entity.Animal;

import java.util.List;

public interface AnimalService {
    List<Animal> getAllAnimals();

    /** Liste pour l'API (JSON stable, sans entités JPA). */
    List<java.util.Map<String, Object>> listAnimalsForApi();

    /** Détail pour l'API (JSON stable). */
    java.util.Map<String, Object> getAnimalForApi(Long id);

    Animal getAnimalById(Long id);
    Animal createAnimal(Animal animal);
    Animal updateAnimal(Long id, Animal animalDetails);
    void deleteAnimal(Long id);
}