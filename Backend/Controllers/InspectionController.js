const db = require('../config/db');

// POST /api/inspection/declare
exports.declare = async (req, res) => {
  const { description, constatType, result, animalId } = req.body;
  const username = req.user.username;

  if (!description || description.trim() === '')
    return res.status(400).json({ message: 'La description est obligatoire' });

  try {
    const [users]   = await db.query('SELECT id FROM users WHERE username = ?', [username]);
    const inspector = users[0];

    const [ins] = await db.query(
      `INSERT INTO inspections
         (inspector_id, animal_id, description, constat_type, result, status, inspection_date)
       VALUES (?, ?, ?, ?, ?, 'Pending', NOW())`,
      [inspector.id, animalId || null, description, constatType || 'General', result || 'Pending']
    );

    return res.json({ message: 'Inspection déclarée avec succès', inspectionId: ins.insertId });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Erreur serveur' });
  }
};

// GET /api/inspection/list
exports.list = async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT i.*, u.first_name, u.last_name
       FROM inspections i
       JOIN users u ON u.id = i.inspector_id
       ORDER BY i.created_at DESC`
    );
    return res.json(rows);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Erreur serveur' });
  }
};

// GET /api/inspection/my
exports.myInspections = async (req, res) => {
  const username = req.user.username;
  try {
    const [users] = await db.query('SELECT id FROM users WHERE username = ?', [username]);
    const [rows]  = await db.query(
      'SELECT * FROM inspections WHERE inspector_id = ? ORDER BY created_at DESC', [users[0].id]
    );
    return res.json(rows);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Erreur serveur' });
  }
};

// POST /api/inspection/verify-scan
exports.verifyScan = async (req, res) => {
  const { farmId, scannedTags } = req.body;

  if (!farmId || !Array.isArray(scannedTags))
    return res.status(400).json({ message: 'farmId et scannedTags (array) requis' });

  try {
    const [farms] = await db.query('SELECT * FROM farms WHERE id = ?', [farmId]);
    if (farms.length === 0)
      return res.status(404).json({ message: 'Ferme non trouvée' });

    const [animals] = await db.query(
      `SELECT r.rfid_code FROM animals a
       JOIN rfid_tags r ON r.id = a.rfid_tag_id
       WHERE a.farm_id = ?`, [farmId]
    );
    const registeredCodes = animals.map(a => a.rfid_code);
    const unknownTags     = scannedTags.filter(t => !registeredCodes.includes(t));
    const missingTags     = registeredCodes.filter(t => !scannedTags.includes(t));

    return res.json({
      farmName:        farms[0].name,
      registeredCount: registeredCodes.length,
      scannedCount:    scannedTags.length,
      difference:      registeredCodes.length - scannedTags.length,
      unknownTags,
      missingTags,
      isConsistent:    unknownTags.length === 0 && missingTags.length === 0,
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Erreur serveur' });
  }
};

// POST /api/inspection/confirm
exports.confirmCheck = async (req, res) => {
  const { farmId } = req.body;
  const username   = req.user.username;

  if (!farmId)
    return res.status(400).json({ message: 'farmId requis' });

  try {
    const [farms] = await db.query('SELECT * FROM farms WHERE id = ?', [farmId]);
    if (farms.length === 0)
      return res.status(404).json({ message: 'Ferme non trouvée' });

    const [users]   = await db.query('SELECT id FROM users WHERE username = ?', [username]);
    const [animals] = await db.query(
      'SELECT COUNT(*) AS cnt FROM animals WHERE farm_id = ?', [farmId]
    );

    const [result] = await db.query(
      `INSERT INTO inspections
         (inspector_id, description, constat_type, result, status, scanned_count, registered_count, inspection_date)
       VALUES (?, ?, 'Inventaire', 'Conforme', 'Resolved', ?, ?, NOW())`,
      [users[0].id, `Inventaire confirmé — ${farms[0].name}`, animals[0].cnt, animals[0].cnt]
    );

    return res.json({
      message:      'Inventaire confirmé avec succès',
      farmName:     farms[0].name,
      animalCount:  animals[0].cnt,
      inspectionId: result.insertId,
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Erreur serveur' });
  }
};