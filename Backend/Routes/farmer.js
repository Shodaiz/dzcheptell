const express = require('express');
const router  = express.Router();
const ctrl    = require('../Controllers/FarmerController');
const { authMiddleware, requireRole } = require('../middleware/Auth');

router.use(authMiddleware, requireRole('Farmer'));

/**
 * @swagger
 * tags:
 *   name: Farmer
 *   description: Endpoints réservés aux agriculteurs
 */

/**
 * @swagger
 * /api/farmer/scan/{rfidCode}:
 *   get:
 *     summary: Scanner un animal via son tag RFID
 *     tags: [Farmer]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: rfidCode
 *         required: true
 *         schema:
 *           type: string
 *         example: DZ-0007
 *     responses:
 *       200:
 *         description: Informations de l'animal
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/AnimalResponse'
 *       403:
 *         description: Cet animal ne vous appartient pas
 *       404:
 *         description: Animal non trouvé
 */
router.get('/scan/:rfidCode', ctrl.scanAnimal);

/**
 * @swagger
 * /api/farmer/animals:
 *   get:
 *     summary: Liste tous les animaux du farmer connecté
 *     tags: [Farmer]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Liste des animaux
 *         content:
 *           application/json:
 *             schema:
 *               type: array
 *               items:
 *                 $ref: '#/components/schemas/AnimalResponse'
 */
router.get('/animals', ctrl.getMyAnimals);

/**
 * @swagger
 * /api/farmer/animals:
 *   post:
 *     summary: Créer un nouvel animal
 *     tags: [Farmer]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             $ref: '#/components/schemas/AnimalInput'
 *     responses:
 *       201:
 *         description: Animal créé avec succès
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 message:  { type: string }
 *                 animalId: { type: integer }
 *       400:
 *         description: species manquant ou ferme introuvable
 */
router.post('/animals', ctrl.createAnimal);

/**
 * @swagger
 * /api/farmer/animals/{id}:
 *   put:
 *     summary: Modifier un animal existant
 *     tags: [Farmer]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *     requestBody:
 *       content:
 *         application/json:
 *           schema:
 *             $ref: '#/components/schemas/AnimalInput'
 *     responses:
 *       200:
 *         description: Animal modifié avec succès
 *       404:
 *         description: Animal non trouvé ou accès refusé
 */
router.put('/animals/:id', ctrl.updateAnimal);

/**
 * @swagger
 * /api/farmer/animals/{id}:
 *   delete:
 *     summary: Supprimer un animal
 *     tags: [Farmer]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *     responses:
 *       200:
 *         description: Animal supprimé avec succès
 *       404:
 *         description: Animal non trouvé ou accès refusé
 */
router.delete('/animals/:id', ctrl.deleteAnimal);

module.exports = router;