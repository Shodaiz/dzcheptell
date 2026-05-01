const swaggerJsdoc = require('swagger-jsdoc');

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'DZCheptel API',
      version: '1.0.0',
      description: 'API de traçabilité animale — DZCheptel',
    },
    servers: [{ url: 'http://localhost:8000', description: 'Serveur local' }],
    components: {
      securitySchemes: {
        bearerAuth: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' },
      },
      schemas: {

        // ── Auth ─────────────────────────────────────────────────────────────
        LoginRequest: {
          type: 'object',
          required: ['username', 'password'],
          properties: {
            username: { type: 'string', example: 'fermier1' },
            password: { type: 'string', example: 'password123' },
          },
        },
        LoginResponse: {
          type: 'object',
          properties: {
            token:    { type: 'string' },
            role:     { type: 'string', enum: ['Farmer', 'Veterinarian', 'Inspector'] },
            username: { type: 'string' },
            userId:   { type: 'integer' },
            fullName: { type: 'string' },
            farmId:   { type: 'integer', nullable: true, description: 'Rempli seulement si rôle Farmer' },
            farmName: { type: 'string',  nullable: true },
          },
        },
        RegisterRequest: {
          type: 'object',
          required: ['username', 'password', 'email'],
          properties: {
            username:  { type: 'string', example: 'ahmed123' },
            password:  { type: 'string', minLength: 6, example: 'monMotDePasse' },
            email:     { type: 'string', format: 'email', example: 'ahmed@email.com' },
            firstName: { type: 'string', example: 'Ahmed' },
            lastName:  { type: 'string', example: 'Benali' },
            fullName:  { type: 'string', example: 'Ahmed Benali', description: 'Alternatif à firstName+lastName (Flutter)' },
            role:      { type: 'string', enum: ['Farmer', 'Veterinarian', 'Inspector'], default: 'Farmer' },
            phone:     { type: 'string', example: '0555000000' },
          },
        },

        // ── Animal ────────────────────────────────────────────────────────────
        AnimalResponse: {
          type: 'object',
          description: 'Données d\'un animal retournées par l\'API',
          properties: {
            id:           { type: 'integer' },
            rfidCode:     { type: 'string', nullable: true, description: 'Code du tag RFID UHF (null si pas de tag)' },
            species:      { type: 'string', example: 'Ovin' },
            breed:        { type: 'string', nullable: true },
            gender:       { type: 'string', enum: ['Male', 'Female', 'Unknown'] },
            birthDate:    { type: 'string', format: 'date', nullable: true },
            weight:       { type: 'number', nullable: true, example: 45.5 },
            notes:        { type: 'string', nullable: true },
            lifeStatus:   { type: 'string', enum: ['Active', 'Sold', 'Dead', 'Lost', 'Quarantined'] },
            healthStatus: { type: 'string', enum: ['Healthy', 'Sick', 'Injured', 'Recovering'] },
            farmName:     { type: 'string' },
            farmLocation: { type: 'string', nullable: true },
          },
        },
        CreateAnimalRequest: {
          type: 'object',
          required: ['species'],
          description: 'Un farmer n\'a qu\'une seule ferme — farmId est inutile et ignoré',
          properties: {
            rfidCode:  { type: 'string', example: 'DZ-2026-0001', description: 'Optionnel — un tag est créé si fourni' },
            species:   { type: 'string', example: 'Ovin', description: 'Obligatoire' },
            gender:    { type: 'string', enum: ['Male', 'Female', 'Unknown'], default: 'Unknown' },
            birthDate: { type: 'string', format: 'date', example: '2024-03-15', nullable: true },
            weight:    { type: 'number', example: 32.5, nullable: true },
            notes:     { type: 'string', example: 'Agneau né en mars', nullable: true },
          },
        },
        CreateAnimalResponse: {
          type: 'object',
          properties: {
            message: { type: 'string', example: 'Animal créé avec succès' },
            animal: {
              type: 'object',
              properties: {
                id:        { type: 'integer', example: 12 },
                rfidCode:  { type: 'string', nullable: true, example: 'DZ-2026-0001' },
                species:   { type: 'string', example: 'Ovin' },
                gender:    { type: 'string', example: 'Male' },
                birthDate: { type: 'string', nullable: true, example: '2024-03-15' },
                weight:    { type: 'number', nullable: true, example: 32.5 },
                notes:     { type: 'string', nullable: true },
              },
            },
          },
        },
        UpdateAnimalRequest: {
          type: 'object',
          description: 'Tous les champs sont optionnels — seuls ceux fournis seront mis à jour',
          properties: {
            species:      { type: 'string' },
            breed:        { type: 'string' },
            gender:       { type: 'string', enum: ['Male', 'Female', 'Unknown'] },
            birthDate:    { type: 'string', format: 'date' },
            weight:       { type: 'number' },
            notes:        { type: 'string' },
            lifeStatus:   { type: 'string', enum: ['Active', 'Sold', 'Dead', 'Lost', 'Quarantined'] },
            healthStatus: { type: 'string', enum: ['Healthy', 'Sick', 'Injured', 'Recovering'] },
          },
        },

        // ── Health Record ─────────────────────────────────────────────────────
        HealthRecordRequest: {
          type: 'object',
          required: ['rfidCode', 'recordType'],
          properties: {
            rfidCode:      { type: 'string', example: 'DZ-0007', description: 'Aussi accepté sous le nom rfidTag (compatibilité Flutter)' },
            rfidTag:       { type: 'string', description: 'Alias de rfidCode' },
            recordType:    { type: 'string', enum: ['Vaccination', 'Disease', 'Injury', 'Checkup', 'Surgery'], example: 'Vaccination' },
            diagnosis:     { type: 'string', nullable: true },
            treatmentPlan: { type: 'string', nullable: true, description: 'Aussi accepté sous le nom treatment (compatibilité Flutter)' },
            treatment:     { type: 'string', description: 'Alias de treatmentPlan' },
          },
        },

        // ── Inspection ────────────────────────────────────────────────────────
        InspectionRequest: {
          type: 'object',
          required: ['description'],
          description: 'Déclaration d\'un constat sur le terrain',
          properties: {
            description: { type: 'string', example: 'Suspicion de brucellose sur 3 animaux' },
            constatType: { type: 'string', enum: ['General', 'Sanitaire', 'Fraude', 'Inventaire'], default: 'General' },
            result:      { type: 'string', enum: ['Pending', 'Conforme', 'NonConforme'], default: 'Pending' },
            animalId:    { type: 'integer', nullable: true, description: 'ID d\'un animal spécifique si le constat le concerne' },
          },
        },
        VerifyScanRequest: {
          type: 'object',
          required: ['farmId', 'scannedTags'],
          description: 'Résultats d\'un scan UHF longue portée sur une ferme',
          properties: {
            farmId:      { type: 'integer', example: 1 },
            scannedTags: {
              type: 'array',
              items: { type: 'string' },
              example: ['DZ-0007', 'DZ-0008', 'DZ-0009'],
              description: 'Liste des codes RFID détectés par le lecteur UHF',
            },
          },
        },
        VerifyScanResponse: {
          type: 'object',
          properties: {
            farmName:        { type: 'string' },
            registeredCount: { type: 'integer', description: 'Animaux enregistrés en base de données' },
            scannedCount:    { type: 'integer', description: 'Animaux détectés par le scan UHF' },
            difference:      { type: 'integer', description: 'registeredCount - scannedCount (positif = des animaux manquent)' },
            unknownTags:     { type: 'array', items: { type: 'string' }, description: 'Tags scannés mais non enregistrés en BD (animaux non déclarés)' },
            missingTags:     { type: 'array', items: { type: 'string' }, description: 'Tags en BD mais non scannés (animaux absents ou morts)' },
            isConsistent:    { type: 'boolean', description: 'true si aucune anomalie détectée' },
          },
        },

        // ── Erreur ───────────────────────────────────────────────────────────
        Error: {
          type: 'object',
          properties: { message: { type: 'string' } },
        },
      },
    },
    security: [{ bearerAuth: [] }],
  },
  apis: ['./Routes/*.js'],
};

module.exports = swaggerJsdoc(options);