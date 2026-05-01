require('dotenv').config();
const express     = require('express');
const cors        = require('cors');
const path        = require('path');
const swaggerUi   = require('swagger-ui-express');
const swaggerSpec = require('./Config/Swagger');

const app = express();

// ─── Middlewares globaux ──────────────────────────────────────────────────────
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// ─── Swagger ──────────────────────────────────────────────────────────────────
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec, {
  customSiteTitle: 'DZCheptel API Docs',
}));
app.use((req, res, next) => {
  console.log(`URL appelée : ${req.method} ${req.originalUrl}`);
  next();
});

// ─── Routes ──────────────────────────────────────────────────────────────────
app.use('/api/auth',       require('./Routes/auth'));
app.use('/api/farmer',     require('./Routes/farmer'));
app.use('/api/vet',        require('./Routes/vet'));
app.use('/api/inspection', require('./Routes/inspection'));

app.use('/api/inspection/:inspectionId/images', require('./Routes/inspectionimage'));

// ─── Health check ─────────────────────────────────────────────────────────────
app.get('/health', (req, res) => res.json({ status: 'ok', timestamp: new Date() }));

// ─── 404 ──────────────────────────────────────────────────────────────────────
app.use((req, res) => res.status(404).json({ message: `Route non trouvée : ${req.path}` }));

// ─── Erreur globale ───────────────────────────────────────────────────────────
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ message: err.message || 'Erreur interne du serveur' });
});

module.exports = app;