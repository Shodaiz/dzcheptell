const express = require('express');
const router  = express.Router();
const ctrl    = require('../Controllers/InspectionController');
const { authMiddleware, requireRole } = require('../middleware/Auth');

router.use(authMiddleware, requireRole('Inspector'));

/**
 * @swagger
 * tags:
 *   name: Inspection
 *   description: Endpoints réservés aux inspecteurs — scan UHF et gestion des constats
 */

/**
 * @swagger
 * /api/inspection/verify-scan:
 *   post:
 *     summary: Vérifier les animaux scannés via UHF longue portée
 *     description: |
 *       L'inspecteur utilise un lecteur UHF longue portée pour détecter tous les tags
 *       dans un rayon de plusieurs mètres. Cette route compare les tags détectés avec
 *       les animaux enregistrés en base de données pour la ferme concernée.
 *       Retourne : nombre d'animaux détectés, tags inconnus (non déclarés), tags manquants.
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
 *         description: Rapport de vérification UHF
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
 *     summary: Confirmer l'inventaire d'une ferme
 *     description: |
 *       Après vérification UHF, l'inspecteur confirme que le compte est correct.
 *       Crée automatiquement une inspection de type Inventaire avec statut Resolved.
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
 *     summary: Déclarer un constat / inspection
 *     description: |
 *       Crée un constat officiel sur le terrain. Le statut initial est Pending.
 *       Peut être lié à un animal spécifique via animalId.
 *       Types disponibles : General, Sanitaire, Fraude, Inventaire.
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


/**
 * @swagger
 * /api/inspection/my:
 *   get:
 *     summary: Mes inspections (inspecteur connecté)
 *     tags: [Inspection]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Liste des inspections de l'inspecteur connecté
 */
router.get('/my', ctrl.myInspections);

module.exports = router;