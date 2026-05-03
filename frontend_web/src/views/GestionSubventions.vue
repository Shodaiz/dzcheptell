<template>
  <div class="main-content">
    <div class="page-header">
      <div>
        <h1>Portail des Subventions & Aides Financières</h1>
        <p class="subtitle">Pilotage budgétaire et suivi des versements aux exploitants</p>
      </div>
      <button class="btn btn-secondary" @click="exportData">
        <i class="fas fa-download"></i> Exporter Rapport
      </button>
    </div>

    <p v-if="loadError" class="api-error-banner">{{ loadError }}</p>

    <div class="top-stats-grid">
      <div class="stat-card border-blue">
        <div class="stat-header">
          <div class="stat-icon-bg bg-light-blue"><i class="fas fa-wallet"></i></div>
        </div>
        <div class="stat-body">
          <span class="stat-label">Budget Total Alloué</span>
          <span class="stat-value">{{ formatCurrency(totalBudget) }}</span>
        </div>
      </div>

      <div class="stat-card border-gray">
        <div class="stat-header">
          <div class="stat-icon-bg bg-light-gray"><i class="fas fa-clock"></i></div>
        </div>
        <div class="stat-body">
          <span class="stat-label">Demandes en Attente</span>
          <span class="stat-value">{{ pendingCount }}</span>
        </div>
      </div>

      <div class="stat-card border-green">
        <div class="stat-header">
          <div class="stat-icon-bg bg-light-green"><i class="fas fa-check-circle"></i></div>
        </div>
        <div class="stat-body">
          <span class="stat-label">Taux de Paiement</span>
          <span class="stat-value">{{ paymentRate }}%</span>
        </div>
      </div>

      <div class="stat-card border-red">
        <div class="stat-header">
          <div class="stat-icon-bg bg-light-red"><i class="fas fa-exclamation-triangle"></i></div>
        </div>
        <div class="stat-body">
          <span class="stat-label">Alertes Conformité</span>
          <span class="stat-value">{{ alertsCount }} suspects</span>
        </div>
      </div>
    </div>

    <div class="main-list-section">
      <div class="filters-bar">
        <div class="search-box">
          <i class="fas fa-search"></i>
          <input type="text" v-model="searchQuery" placeholder="Rechercher...">
        </div>
        <div class="filter-actions">
          <select v-model="statusFilter" class="filter-select">
            <option value="">Tous les Statuts</option>
            <option value="Pending">Pending</option>
            <option value="Approved">Approved</option>
            <option value="Paid">Paid</option>
            <option value="Rejected">Rejected</option>
          </select>
          <select v-model="typeFilter" class="filter-select">
            <option value="">Tous les Types</option>
            <option value="Aide Bio">Aide Bio</option>
            <option value="Bien-être animal">Bien-être animal</option>
            <option value="Modernisation">Modernisation</option>
          </select>
        </div>
      </div>

      <div class="table-wrapper">
        <table class="data-table">
          <thead>
          <tr>
            <th>ID SUBVENTION</th>
            <th>ID ANIMAL / EXPLOITANT</th>
            <th>TYPE</th>
            <th>MONTANT (DZD)</th>
            <th>STATUT</th>
            <th>DATE DEMANDE</th>
            <th>DATE PAIEMENT</th>
            <th>ACTIONS</th>
          </tr>
          </thead>
          <tbody>
          <tr v-if="isLoading">
            <td colspan="8" style="text-align: center; padding: 40px;">Chargement des données...</td>
          </tr>
          <tr v-else-if="filteredSubsidies.length === 0">
            <td colspan="8" style="text-align: center; padding: 40px;">Aucune subvention trouvée.</td>
          </tr>
          <tr v-for="sub in filteredSubsidies" :key="sub.id">
            <td class="id-sub">#SUB-{{ sub.requestDate ? sub.requestDate.split('-')[0] : '2026' }}-{{ sub.id }}</td>
            <td class="id-entity">
              <span class="entity-id">ANI-{{ sub.animal?.id || '--' }}</span>
              <span class="entity-name">{{ sub.approvedBy?.username || 'Non assigné' }}</span>
            </td>
            <td>{{ sub.type }}</td>
            <td class="amount-cell">{{ formatNumber(sub.amount) }}</td>
            <td>
                <span :class="['badge', getSubsidyStatusClass(sub.status)]">
                  {{ sub.status }}
                </span>
            </td>
            <td>{{ formatDate(sub.requestDate) }}</td>
            <td>{{ sub.paidDate ? formatDate(sub.paidDate) : '—' }}</td>
            <td class="actions-cell">
              <button class="btn btn-secondary btn-icon-only btn-sm" title="Détails" @click="openDetails(sub)">
                <i class="fas fa-eye"></i>
              </button>
            </td>
          </tr>
          </tbody>
        </table>

        <div class="pagination-bar">
          <span class="pagination-info">Affichage de {{ filteredSubsidies.length }} sur {{ totalCount }} aides</span>
          <div class="pagination-controls">
            <button class="page-btn active">1</button>
          </div>
        </div>
      </div>
    </div>

    <!-- Modal Détails Subvention -->
    <div class="modal-overlay" v-if="showModal" @click.self="closeModal">
      <div class="modal-card modal-lg">
        <div class="modal-header">
          <h2>Détails de la Subvention #SUB-{{ selectedSubsidy.id }}</h2>
          <button class="modal-close" @click="closeModal"><i class="fas fa-times"></i></button>
        </div>
        <div class="modal-body">
          <div class="info-grid">
            <div class="info-item">
              <label>Exploitant (Demandeur)</label>
              <p>{{ selectedSubsidy.approvedBy?.username || 'Non assigné' }}</p>
            </div>
            <div class="info-item">
              <label>Animal concerné</label>
              <p>ANI-{{ selectedSubsidy.animal?.id || 'Aucun' }}</p>
            </div>
            <div class="info-item">
              <label>Type de subvention</label>
              <p>{{ selectedSubsidy.type || selectedSubsidy.subsidyType }}</p>
            </div>
            <div class="info-item">
              <label>Montant</label>
              <p class="amount">{{ formatCurrency(selectedSubsidy.amount) }}</p>
            </div>
            <div class="info-item">
              <label>Date de demande</label>
              <p>{{ formatDate(selectedSubsidy.requestDate) }}</p>
            </div>
            <div class="info-item">
              <label>Date d'approbation</label>
              <p>{{ selectedSubsidy.approvedDate ? formatDate(selectedSubsidy.approvedDate) : 'Non approuvé' }}</p>
            </div>
            <div class="info-item">
              <label>Date de paiement</label>
              <p>{{ selectedSubsidy.paidDate ? formatDate(selectedSubsidy.paidDate) : 'Non payé' }}</p>
            </div>
            <div class="info-item full-width">
              <label>Notes & Commentaires</label>
              <p class="notes-text">{{ selectedSubsidy.notes || 'Aucun commentaire.' }}</p>
            </div>
          </div>

          <div class="status-manager">
            <h3>Modifier le Statut</h3>
            <div class="status-options">
              <button class="btn-status pending" :class="{ active: selectedSubsidy.status === 'Pending' }" @click="updateStatus('Pending')">En attente</button>
              <button class="btn-status approved" :class="{ active: selectedSubsidy.status === 'Approved' }" @click="updateStatus('Approved')">Approuver</button>
              <button class="btn-status paid" :class="{ active: selectedSubsidy.status === 'Paid' }" @click="updateStatus('Paid')">Payée</button>
              <button class="btn-status rejected" :class="{ active: selectedSubsidy.status === 'Rejected' }" @click="updateStatus('Rejected')">Rejeter</button>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';

const getSubsidyStatusClass = (status) => {
  const map = { 'Pending': 'badge-yellow', 'Approved': 'badge-blue', 'Paid': 'badge-green', 'Rejected': 'badge-red' };
  return map[status] || 'badge-gray';
};
import api from '../services/api';

// --- États Réactifs pour la BDD ---
const subsidies = ref([]);
const isLoading = ref(true);
const loadError = ref('');

// --- États du Modal ---
const showModal = ref(false);
const selectedSubsidy = ref(null);

// --- Filtres ---
const searchQuery = ref('');
const statusFilter = ref('');
const typeFilter = ref('');

// --- Stats Calculées ---
const totalBudget = ref(0);
const totalCount = ref(0);
const paymentRate = ref(0);
const alertsCount = ref(0);

const pendingCount = computed(() =>
    subsidies.value.filter(s => s.status === 'Pending').length
);

// --- Logique de filtrage ---
const filteredSubsidies = computed(() => {
  const q = searchQuery.value.trim().toLowerCase();
  return subsidies.value.filter(s => {
    const matchesSearch = !q ||
        (s.approvedBy?.username && s.approvedBy.username.toLowerCase().includes(q)) ||
        (s.id != null && String(s.id).includes(q)) ||
        (s.animal?.id != null && String(s.animal.id).includes(q));

    const matchesStatus = !statusFilter.value || s.status === statusFilter.value;
    const matchesType = !typeFilter.value || s.type === typeFilter.value;

    return matchesSearch && matchesStatus && matchesType;
  });
});

// --- Fonctions API (À connecter à ton Backend) ---
const fetchSubsidies = async () => {
  loadError.value = '';
  isLoading.value = true;
  try {
    const response = await api.get('/subsidies');
    const rows = response.data;
    subsidies.value = Array.isArray(rows) ? rows : [];
    if (!Array.isArray(rows)) {
      loadError.value = 'Réponse API inattendue pour /subsidies (tableau attendu).';
    }
    totalCount.value = subsidies.value.length;
    totalBudget.value = subsidies.value.reduce((acc, s) => acc + (Number(s.amount) || 0), 0);
    const paidCount = subsidies.value.filter(s => s.status === 'Paid').length;
    paymentRate.value = totalCount.value ? Number(((paidCount / totalCount.value) * 100).toFixed(1)) : 0;
    alertsCount.value = subsidies.value.filter(s => s.status === 'Rejected').length;

  } catch (error) {
    console.error("Erreur lors de la récupération des données", error);
    subsidies.value = [];
    totalBudget.value = 0;
    totalCount.value = 0;
    paymentRate.value = 0;
    alertsCount.value = 0;
    const msg = error.response?.data;
    loadError.value =
        typeof msg === 'string' ? msg
        : msg?.message || error.message || 'Impossible de charger les subventions.';
  } finally {
    isLoading.value = false;
  }
};

onMounted(() => {
  fetchSubsidies();
});

// --- Gestion du Modal et du Statut ---
const openDetails = (sub) => {
  selectedSubsidy.value = { ...sub };
  showModal.value = true;
};

const closeModal = () => {
  showModal.value = false;
  selectedSubsidy.value = null;
};

const updateStatus = async (newStatus) => {
  if (!selectedSubsidy.value) return;
  
  if (selectedSubsidy.value.status === newStatus) return; // Pas de changement
  
  if (!confirm(`Êtes-vous sûr de vouloir changer le statut de cette subvention à "${newStatus}" ?`)) {
    return;
  }

  try {
    await api.put(`/subsidies/${selectedSubsidy.value.id}/status`, { status: newStatus });
    
    selectedSubsidy.value.status = newStatus;
    if (newStatus === 'Approved') selectedSubsidy.value.approvedDate = new Date().toISOString().split('T')[0];
    if (newStatus === 'Paid') selectedSubsidy.value.paidDate = new Date().toISOString().split('T')[0];
    
    await fetchSubsidies();
  } catch (error) {
    console.error('Erreur lors de la mise à jour du statut', error);
    alert('Une erreur est survenue lors de la mise à jour du statut.');
  }
};

// --- Utilitaires de formatage ---
const formatNumber = (num) => {
  if (!num) return "0,00";
  return new Intl.NumberFormat('fr-FR', { minimumFractionDigits: 2 }).format(num);
};

const formatCurrency = (num) => {
  return new Intl.NumberFormat('fr-FR', { style: 'currency', currency: 'DZD' }).format(num);
};

const formatDate = (dateStr) => {
  if (!dateStr) return "—";
  return new Intl.DateTimeFormat('fr-FR', { day: '2-digit', month: 'short', year: 'numeric' }).format(new Date(dateStr));
};

const exportData = () => {
  console.log("Exportation des données en cours...");
};
</script>
<style scoped>
/* --- STYLES DE BASE --- */
.main-content { padding: 30px; background-color: #f8fafc; min-height: 100vh; font-family: 'Inter', sans-serif; color: #1f2937; }
.page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; }
h1 { font-size: 24px; font-weight: 800; margin: 0; color: #111827; }
.subtitle { font-size: 14px; color: #6b7280; margin-top: 5px; }

.btn { display: inline-flex; align-items: center; gap: 8px; padding: 10px 20px; border: none; border-radius: 8px; font-weight: 600; cursor: pointer; transition: 0.2s; }
.btn-secondary { background: #f3f4f6; color: #374151; border: 1px solid #e5e7eb; }
.btn-secondary:hover { background: #e5e7eb; }

/* Stats grid */
.top-stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 20px; margin-bottom: 24px; }
.stat-card { background: white; padding: 20px; border-radius: 12px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); border-top: 4px solid #e5e7eb; display: flex; flex-direction: column; align-items: flex-start; }
.border-blue { border-top-color: #3b82f6; }
.border-green { border-top-color: #10b981; }
.border-red { border-top-color: #ef4444; }
.border-gray { border-top-color: #9ca3af; }

.stat-header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 10px; width: 100%; }
.stat-icon-bg { width: 40px; height: 40px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 18px; }
.bg-light-blue { background: #eff6ff; color: #3b82f6; }
.bg-light-gray { background: #f1f5f9; color: #64748b; }
.bg-light-green { background: #f0fdf4; color: #10b981; }
.bg-light-red { background: #fef2f2; color: #ef4444; }
.stat-body { width: 100%; }
.stat-label { display: block; color: #6b7280; font-size: 13px; font-weight: 600; margin-bottom: 4px; }
.stat-value { display: block; font-size: 26px; font-weight: 900; color: #111827; }

/* Filters */
.main-list-section { display: flex; flex-direction: column; gap: 0; }
.filters-bar { display: flex; justify-content: space-between; align-items: center; background: white; padding: 15px; border-radius: 12px 12px 0 0; box-shadow: 0 1px 3px rgba(0,0,0,0.05); margin-bottom: 0; flex-wrap: wrap; gap: 15px; border-bottom: none; }
.search-box { display: flex; align-items: center; background: #f3f4f6; padding: 8px 15px; border-radius: 8px; width: 350px; }
.search-box i { color: #9ca3af; margin-right: 10px; }
.search-box input { border: none; background: transparent; width: 100%; outline: none; font-size: 14px; }

.filter-actions { display: flex; align-items: center; gap: 10px; }
.filter-select { padding: 8px 15px; border: 1px solid #e5e7eb; border-radius: 8px; outline: none; background: white; color: #374151; font-size: 14px; cursor: pointer; }

/* Tableau */
.table-wrapper { background: white; border-radius: 0 0 12px 12px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); overflow: hidden; }
table { width: 100%; border-collapse: collapse; }
th { text-align: left; padding: 15px 20px; font-size: 12px; font-weight: 700; color: #6b7280; text-transform: uppercase; border-bottom: 1px solid #f3f4f6; }
td { padding: 15px 20px; border-bottom: 1px solid #f3f4f6; font-size: 14px; vertical-align: middle; }

.id-sub { font-family: monospace; font-weight: 700; color: #3b82f6; }
.entity-id { display: block; font-weight: 800; color: #111827; }
.entity-name { display: block; font-size: 12px; color: #6b7280; }
.amount-cell { font-weight: 800; color: #111827; }

.badge { padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; }
.badge-yellow { background: #fef3c7; color: #d97706; }
.badge-blue { background: #dbeafe; color: #1e40af; }
.badge-green { background: #d1fae5; color: #047857; }
.badge-red { background: #fee2e2; color: #b91c1c; }
.badge-gray { background: #e5e7eb; color: #374151; }

/* Pagination & Chart */
.pagination-bar { display: flex; justify-content: space-between; align-items: center; padding: 15px 20px; color: #6b7280; font-size: 13px; background: white; border-bottom: 1px solid #f3f4f6; }
.pagination-info { font-weight: 500; }
.pagination-controls { display: flex; gap: 5px; }
.page-btn { width: 30px; height: 30px; border: 1px solid #e5e7eb; background: white; border-radius: 6px; cursor: pointer; color: #374151; font-weight: 600; }
.page-btn:hover { background: #f3f4f6; }
.page-btn.active { background: #22c55e; color: white; border-color: #22c55e; }

.chart-section { background: white; border-radius: 12px; padding: 25px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); margin-top: 24px; }
.chart-header { display: flex; align-items: center; gap: 10px; margin-bottom: 20px; }
.chart-header h3 { margin: 0; font-size: 16px; font-weight: 800; color: #111827; }
.chart-header i { color: #22c55e; }
.chart-placeholder { height: 250px; display: flex; align-items: flex-end; padding: 20px; background: #fcfcfd; border-radius: 8px; }
.bar-chart { display: flex; align-items: flex-end; gap: 50px; height: 100%; width: 100%; justify-content: center; }
.bar-item { display: flex; flex-direction: column; align-items: center; width: 60px; }
.bar { width: 100%; background: linear-gradient(to top, #3b82f6, #60a5fa); border-radius: 6px 6px 0 0; transition: height 0.5s cubic-bezier(0.4, 0, 0.2, 1); min-height: 5px; }
.bar-label { margin-top: 12px; font-size: 11px; font-weight: 700; color: #6b7280; }

/* Modal */
.modal-overlay { position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background: rgba(0, 0, 0, 0.5); display: flex; justify-content: center; align-items: center; z-index: 1000; backdrop-filter: blur(4px); }
.modal-card { background: white; width: 100%; max-width: 600px; border-radius: 12px; padding: 25px; box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1); animation: modalFadeIn 0.3s ease-out; max-height: 90vh; overflow-y: auto; }
@keyframes modalFadeIn { from { opacity: 0; transform: translateY(-20px); } to { opacity: 1; transform: translateY(0); } }
.modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; border-bottom: 1px solid #f3f4f6; padding-bottom: 15px; }
.modal-header h2 { margin: 0; font-size: 18px; color: #111827; }
.modal-close { background: none; border: none; font-size: 18px; color: #9ca3af; cursor: pointer; transition: color 0.2s; }
.modal-close:hover { color: #ef4444; }

.modal-body { padding: 24px; }
.info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 18px; margin-bottom: 24px; }
.info-item { display: flex; flex-direction: column; gap: 5px; }
.info-item.full-width { grid-column: span 2; }
.info-item label { font-size: 11px; font-weight: 700; color: #6b7280; text-transform: uppercase; letter-spacing: 0.5px; }
.info-item p { margin: 0; font-size: 14px; font-weight: 600; color: #111827; }
.info-item p.amount { font-size: 18px; font-weight: 900; color: #3b82f6; }
.notes-text { background: #f8fafc; padding: 12px; border-radius: 8px; border: 1px solid #e2e8f0; font-style: italic; color: #475569; font-weight: 500 !important; }

.status-manager { border-top: 1px dashed #cbd5e1; padding-top: 20px; }
.status-manager h3 { margin: 0 0 14px 0; font-size: 14px; font-weight: 800; color: #111827; }
.status-options { display: flex; gap: 10px; flex-wrap: wrap; }
.btn-status { padding: 9px 16px; border-radius: 8px; font-size: 13px; font-weight: 600; cursor: pointer; transition: 0.2s; border: 1.5px solid #e2e8f0; background: white; color: #6b7280; font-family: 'Inter', sans-serif; }
.btn-status:hover { background: #f8fafc; color: #111827; }
.btn-status.pending.active { background: #fef9c3; color: #854d0e; border-color: #fde68a; }
.btn-status.approved.active { background: #dbeafe; color: #1e40af; border-color: #93c5fd; }
.btn-status.paid.active { background: #dcfce7; color: #15803d; border-color: #86efac; }
.btn-status.rejected.active { background: #fee2e2; color: #b91c1c; border-color: #fca5a5; }
</style>