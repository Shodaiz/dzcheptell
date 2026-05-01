const express = require('express');
const router  = express.Router();
const ctrl    = require('../Controllers/InspectionController');
const { authMiddleware, requireRole } = require('../middleware/Auth');

router.use(authMiddleware, requireRole('Inspector'));

/**
 * @swagger
 * tags:
 *   name: Inspection
 *   description: Endpoints réservés aux inspecteurs
 */

/**
 * @swagger
 * /api/inspection/verify-scan:
 *   post:
 *     summary: Vérifier les tags UHF scannés contre la base de données
 *     description: Compare la liste des tags scannés sur le terrain avec les tags enregistrés dans la ferme. Retourne les tags inconnus et les tags manquants.
 *     tags: [Inspection]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             $ref: '#/components/schemas/VerifyScanRequest'
 *     responses:
 *       200:
 *         description: Rapport de vérification
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/VerifyScanResponse'
 *       400:
 *         description: farmId ou scannedTags manquant
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       404:
 *         description: Ferme non trouvée
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 */
router.post('/verify-scan', ctrl.verifyScan);

/**
 * @swagger
 * /api/inspection/confirm:
 *   post:
 *     summary: Confirmer un inventaire de ferme
 *     description: Crée une inspection de type Inventaire avec statut Resolved. Utilisé après que l'inspecteur valide que le comptage est correct.
 *     tags: [Inspection]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [farmId]
 *             properties:
 *               farmId:
 *                 type: integer
 *                 description: ID de la ferme à confirmer
 *                 example: 1
 *     responses:
 *       200:
 *         description: Inventaire confirmé avec succès
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 message:      { type: string }
 *                 farmName:     { type: string }
 *                 animalCount:  { type: integer }
 *                 inspectionId: { type: integer }
 *       400:
 *         description: farmId manquant
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 *       404:
 *         description: Ferme non trouvée
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 */
router.post('/confirm', ctrl.confirmCheck);

/**
 * @swagger
 * /api/inspection/declare:
 *   post:
 *     summary: Déclarer une inspection / constat
 *     description: Crée une nouvelle inspection avec statut Pending. Peut être liée à un animal spécifique via animalId.
 *     tags: [Inspection]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             $ref: '#/components/schemas/InspectionRequest'
 *     responses:
 *       200:
 *         description: Inspection déclarée avec succès
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 message:      { type: string }
 *                 inspectionId: { type: integer }
 *       400:
 *         description: Description manquante
 *         content:
 *           application/json:
 *             schema:
 *               $ref: '#/components/schemas/Error'
 */
router.post('/declare', ctrl.declare);

module.exports = router;