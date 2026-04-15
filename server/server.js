const express  = require('express');
const cors     = require('cors');
const mongoose = require('mongoose');

const app  = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

const MONGODB_URI =
  'mongodb+srv://mooshu:deinma123@mooshuhealth.p2eis8w.mongodb.net/';

// ─── Status helpers ───────────────────────────────────────────────────────────

function determineStatus({
  systolic, diastolic, heartRate, oxygenSaturation, temperature,
  followUpRecommended, age,
}) {
  const elderly     = age != null && age >= 65;
  const veryElderly = age != null && age >= 80;

  const isCritical =
    (systolic         != null && (systolic  >= 180 || systolic  < 90)) ||
    (diastolic        != null &&  diastolic >= 120)                    ||
    (heartRate        != null && (heartRate >= 130 || heartRate < 45)) ||
    (oxygenSaturation != null &&  oxygenSaturation < 90)              ||
    (temperature      != null &&  temperature >= 40.0);

  if (isCritical) return 'Critical';

  const bpSysThreshold = elderly ? 130 : 140;
  const spo2Threshold  = elderly ? 96  : 95;
  const tempThreshold  = elderly ? 37.8 : 38.0;

  const hasAnyVital =
    systolic != null || diastolic != null || heartRate != null ||
    oxygenSaturation != null || temperature != null;

  const needsFollowUp =
    followUpRecommended                                                 ||
    (systolic  != null && systolic  >= bpSysThreshold)                ||
    (diastolic != null && diastolic >= 90)                            ||
    (heartRate != null && (heartRate >= 100 || heartRate < 55))       ||
    (oxygenSaturation != null && oxygenSaturation < spo2Threshold)   ||
    (temperature != null && temperature >= tempThreshold)             ||
    (veryElderly && hasAnyVital);

  if (needsFollowUp) return 'Follow-up';
  return 'Stable';
}

// ─── CHANGED: uses MOST RECENT record only ────────────────────────────────────
//
// Previous behaviour: took the most severe status across ALL records.
//   → A Critical record from last month kept the patient Critical forever.
//
// New behaviour: status = what the most recent record says.
//   → A patient who was Critical last week but has stable vitals today is Stable.
//
// records must be sorted newest-first: .sort({ _id: -1 })
//
function recalculatePatientStatus(records, age) {
  if (!records || records.length === 0) return 'Pending';

  const mostRecent = records[0]; // newest record (highest _id)

  return determineStatus({
    systolic:            mostRecent.bloodPressureSystolic,
    diastolic:           mostRecent.bloodPressureDiastolic,
    heartRate:           mostRecent.heartRate,
    oxygenSaturation:    mostRecent.oxygenSaturation,
    temperature:         mostRecent.temperature,
    followUpRecommended: mostRecent.followUpRecommended,
    age,
  });
}

// ─── Schemas ──────────────────────────────────────────────────────────────────

const patientSchema = new mongoose.Schema({
  id:                       { type: String, required: true, unique: true },
  name:                     { type: String, required: true },
  gender:                   { type: String, required: true },
  age:                      { type: Number, default: 0 },
  phone:                    { type: String, required: true },
  address:                  { type: String, default: '' },
  status:                   { type: String, default: 'Pending' },
  bloodGroup:               { type: String, default: 'Unknown' },
  primaryIssue:             { type: String, default: 'General Checkup' },
  lastVisit:                { type: String, default: 'New Patient' },
  newPatientAlertDismissed: { type: Boolean, default: false },
  statusAlertDismissed:     { type: Boolean, default: true },
});

const medicalRecordSchema = new mongoose.Schema({
  patientId:              { type: String, required: true },
  patientName:            { type: String, default: '' },
  date:                   { type: String, required: true },
  title:                  { type: String, required: true },
  note:                   { type: String, required: true },
  doctor:                 { type: String, required: true },
  recordType:             { type: String, default: 'General Checkup' },
  bloodPressureSystolic:  { type: Number, default: null },
  bloodPressureDiastolic: { type: Number, default: null },
  heartRate:              { type: Number, default: null },
  oxygenSaturation:       { type: Number, default: null },
  temperature:            { type: Number, default: null },
  followUpRecommended:    { type: Boolean, default: false },
  determinedStatus:       { type: String, default: null },
});

const Patient       = mongoose.model('Patient',       patientSchema);
const MedicalRecord = mongoose.model('MedicalRecord', medicalRecordSchema);

// ─── Startup migration ────────────────────────────────────────────────────────
// Runs once on boot. Fixes two things:
//   1. Patients with no records that were saved as 'Stable' → 'Pending'
//   2. Patients whose stored status doesn't match their most recent record
//      (catches anyone affected by the old "most severe" logic)

async function runStartupMigration() {
  try {
    console.log('[Migration] Recalculating patient statuses from most recent record…');
    const patients = await Patient.find();
    let fixed = 0;

    for (const patient of patients) {
      const records = await MedicalRecord
        .find({ patientId: patient.id })
        .sort({ _id: -1 }); // newest first

      const correctStatus = recalculatePatientStatus(records, patient.age);

      if (patient.status !== correctStatus) {
        console.log(`  ${patient.name}: ${patient.status} → ${correctStatus}`);
        patient.status = correctStatus;
        await patient.save();
        fixed++;
      }
    }

    console.log(fixed > 0
      ? `[Migration] Done — updated ${fixed} patient(s).`
      : '[Migration] All statuses already correct.');
  } catch (err) {
    console.error('[Migration] Error:', err.message);
  }
}

// ─── Connect & start ──────────────────────────────────────────────────────────

mongoose
  .connect(MONGODB_URI)
  .then(async () => {
    console.log('✅ Connected to MongoDB Atlas');
    await runStartupMigration();
    app.listen(PORT, '0.0.0.0', () =>
      console.log(`✅ Server v2.2 running on http://0.0.0.0:${PORT}`),
    );
  })
  .catch((err) => console.error('MongoDB connection error:', err));

// ─── Routes ───────────────────────────────────────────────────────────────────

app.get('/', (_req, res) => res.send('MooshuHealth API v2.2'));

app.get('/version', (_req, res) => {
  res.json({
    version: '2.2',
    statusBasis: 'most-recent-record',
    features: ['vitals', 'pending-status', 'stable-alerts', 'edit-delete-records', 'login'],
  });
});

// Dashboard
app.get('/dashboard', async (_req, res) => {
  try {
    const patients = await Patient.find().sort({ name: 1 });

    const totalPatients = patients.length;
    const femaleCount   = patients.filter((p) => p.gender === 'Female').length;
    const maleCount     = patients.filter((p) => p.gender === 'Male').length;
    const criticalCount = patients.filter((p) => p.status === 'Critical').length;
    const followUpCount = patients.filter((p) => p.status === 'Follow-up').length;
    const stableCount   = patients.filter((p) => p.status === 'Stable').length;
    const pendingCount  = patients.filter((p) => p.status === 'Pending').length;

    const buildSummary = (p) => ({
      id: p.id, name: p.name, gender: p.gender, age: p.age,
      phone: p.phone, address: p.address, status: p.status,
      bloodGroup: p.bloodGroup, primaryIssue: p.primaryIssue, lastVisit: p.lastVisit,
    });

    const alerts = [];

    const newPts = patients.filter((p) => p.lastVisit === 'New Patient' && !p.newPatientAlertDismissed);
    if (newPts.length === 1) {
      const p = newPts[0];
      alerts.push({ id: `new-${p.id}`, type: 'new_patient_single',
        title: 'New Patient Registered', message: p.name,
        dismissType: 'new_patient', patientIds: [p.id],
        summaryItems: [{ title: p.name, patient: buildSummary(p) }] });
    } else if (newPts.length > 1) {
      alerts.push({ id: 'new-patient-batch', type: 'new_patient_batch',
        title: `${newPts.length} New Patients Added`,
        message: 'Tap to view newly registered patients',
        dismissType: 'new_patient', patientIds: newPts.map((p) => p.id),
        summaryItems: newPts.map((p) => ({ title: p.name, patient: buildSummary(p) })) });
    }

    const alertPts  = patients.filter((p) => !p.statusAlertDismissed);
    const critPts   = alertPts.filter((p) => p.status === 'Critical');
    const folPts    = alertPts.filter((p) => p.status === 'Follow-up');
    const stablePts = alertPts.filter((p) => p.status === 'Stable');

    if (critPts.length === 1) {
      const p = critPts[0];
      alerts.push({ id: `status-critical-${p.id}`, type: 'status_critical',
        title: 'Patient Status: Critical', message: `${p.name} requires immediate attention.`,
        dismissType: 'status_change', patientIds: [p.id],
        summaryItems: [{ title: p.name, patient: buildSummary(p) }] });
    } else if (critPts.length > 1) {
      alerts.push({ id: 'status-critical-batch', type: 'status_critical',
        title: `${critPts.length} Patients Are Critical`,
        message: 'These patients require immediate attention.',
        dismissType: 'status_change', patientIds: critPts.map((p) => p.id),
        summaryItems: critPts.map((p) => ({ title: p.name, patient: buildSummary(p) })) });
    }

    if (folPts.length === 1) {
      const p = folPts[0];
      alerts.push({ id: `status-followup-${p.id}`, type: 'status_followup',
        title: 'Follow-up Required', message: `${p.name} has been scheduled for a follow-up.`,
        dismissType: 'status_change', patientIds: [p.id],
        summaryItems: [{ title: p.name, patient: buildSummary(p) }] });
    } else if (folPts.length > 1) {
      alerts.push({ id: 'status-followup-batch', type: 'status_followup',
        title: `${folPts.length} Patients Need Follow-up`,
        message: 'Tap to review patients scheduled for follow-up.',
        dismissType: 'status_change', patientIds: folPts.map((p) => p.id),
        summaryItems: folPts.map((p) => ({ title: p.name, patient: buildSummary(p) })) });
    }

    if (stablePts.length === 1) {
      const p = stablePts[0];
      alerts.push({ id: `status-stable-${p.id}`, type: 'status_stable',
        title: 'Assessment Complete: Stable',
        message: `${p.name} has been assessed. All vitals are within normal range.`,
        dismissType: 'status_change', patientIds: [p.id],
        summaryItems: [{ title: p.name, patient: buildSummary(p) }] });
    } else if (stablePts.length > 1) {
      alerts.push({ id: 'status-stable-batch', type: 'status_stable',
        title: `${stablePts.length} Patients Assessed as Stable`,
        message: 'All recent assessments show normal vital signs.',
        dismissType: 'status_change', patientIds: stablePts.map((p) => p.id),
        summaryItems: stablePts.map((p) => ({ title: p.name, patient: buildSummary(p) })) });
    }

    res.json({ totalPatients, femaleCount, maleCount,
      criticalCount, followUpCount, stableCount, pendingCount, alerts });
  } catch (err) {
    res.status(500).json({ message: 'Failed to load dashboard stats' });
  }
});

app.post('/alerts/dismiss', async (req, res) => {
  try {
    const { patientIds, dismissType } = req.body;
    if (!Array.isArray(patientIds) || patientIds.length === 0) {
      return res.status(400).json({ message: 'Invalid payload' });
    }
    const field = dismissType === 'status_change'
      ? 'statusAlertDismissed' : 'newPatientAlertDismissed';
    await Patient.updateMany({ id: { $in: patientIds } }, { $set: { [field]: true } });
    res.json({ message: 'Dismissed' });
  } catch (err) {
    res.status(500).json({ message: 'Failed to dismiss alert' });
  }
});

app.get('/patients', async (_req, res) => {
  try {
    res.json(await Patient.find().sort({ name: 1 }));
  } catch (err) {
    res.status(500).json({ message: 'Failed to load patients' });
  }
});

app.get('/patients/:id', async (req, res) => {
  try {
    const p = await Patient.findOne({ id: req.params.id });
    if (!p) return res.status(404).json({ message: 'Patient not found' });
    res.json(p);
  } catch (err) {
    res.status(500).json({ message: 'Failed to load patient' });
  }
});

app.post('/patients', async (req, res) => {
  try {
    const { name, gender, phone, age, address, bloodGroup, primaryIssue } = req.body;
    if (!name || !gender || !phone) {
      return res.status(400).json({ message: 'Name, gender, and phone are required.' });
    }
    const patient = new Patient({
      id: `MH-${Date.now().toString().slice(-6)}`,
      name, gender, phone,
      age: age || 0,
      address: address || '',
      bloodGroup: bloodGroup || 'Unknown',
      primaryIssue: primaryIssue || 'General Checkup',
      status: 'Pending',
      lastVisit: 'New Patient',
      newPatientAlertDismissed: false,
      statusAlertDismissed: true,
    });
    await patient.save();
    console.log(`[Patient Created] ${patient.name} → Pending`);
    res.status(201).json(patient);
  } catch (err) {
    res.status(500).json({ message: 'Failed to add patient' });
  }
});

app.delete('/patients/:id', async (req, res) => {
  try {
    const deleted = await Patient.findOneAndDelete({ id: req.params.id });
    if (!deleted) return res.status(404).json({ message: 'Patient not found' });
    await MedicalRecord.deleteMany({ patientId: req.params.id });
    res.json({ message: 'Patient deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Failed to delete patient' });
  }
});

app.get('/patients/:id/records', async (req, res) => {
  try {
    res.json(await MedicalRecord.find({ patientId: req.params.id }).sort({ _id: -1 }));
  } catch (err) {
    res.status(500).json({ message: 'Failed to load records' });
  }
});

// Add record — status = this new record's vitals (it becomes the most recent)
app.post('/patients/:id/records', async (req, res) => {
  try {
    const {
      date, title, note, doctor, recordType,
      bloodPressureSystolic, bloodPressureDiastolic,
      heartRate, oxygenSaturation, temperature, followUpRecommended,
    } = req.body;

    if (!date || !title || !note || !doctor) {
      return res.status(400).json({ message: 'Date, title, note, and doctor are required.' });
    }

    const patient = await Patient.findOne({ id: req.params.id });
    if (!patient) return res.status(404).json({ message: 'Patient not found' });

    console.log(`\n[Add Record] ${patient.name}`);

    // The new record IS the most recent — determine status from its vitals directly
    const newStatus = determineStatus({
      systolic:         bloodPressureSystolic  != null ? Number(bloodPressureSystolic)  : null,
      diastolic:        bloodPressureDiastolic != null ? Number(bloodPressureDiastolic) : null,
      heartRate:        heartRate              != null ? Number(heartRate)              : null,
      oxygenSaturation: oxygenSaturation       != null ? Number(oxygenSaturation)       : null,
      temperature:      temperature            != null ? Number(temperature)            : null,
      followUpRecommended: followUpRecommended ?? false,
      age: patient.age,
    });

    console.log(`  → Determined: ${newStatus} (from this record's vitals)`);

    const oldStatus     = patient.status;
    const statusChanged = newStatus !== oldStatus;

    const record = new MedicalRecord({
      patientId: patient.id, patientName: patient.name,
      date, title, note, doctor,
      recordType: recordType || 'General Checkup',
      bloodPressureSystolic:  bloodPressureSystolic  != null ? Number(bloodPressureSystolic)  : null,
      bloodPressureDiastolic: bloodPressureDiastolic != null ? Number(bloodPressureDiastolic) : null,
      heartRate:        heartRate        != null ? Number(heartRate)        : null,
      oxygenSaturation: oxygenSaturation != null ? Number(oxygenSaturation) : null,
      temperature:      temperature      != null ? Number(temperature)      : null,
      followUpRecommended: followUpRecommended ?? false,
      determinedStatus: newStatus,
    });
    await record.save();

    patient.lastVisit            = date;
    patient.status               = newStatus;
    patient.statusAlertDismissed = (newStatus === 'Pending');
    await patient.save();

    console.log(`  → Patient: ${oldStatus} → ${newStatus}\n`);
    res.status(201).json({ record, updatedStatus: newStatus, statusChanged });
  } catch (err) {
    console.error('[Add Record Error]', err);
    res.status(500).json({ message: 'Failed to add medical record' });
  }
});

// Edit record — recalculate from the most recent record after saving
app.put('/patients/:patientId/records/:recordId', async (req, res) => {
  try {
    const {
      date, title, note, doctor, recordType,
      bloodPressureSystolic, bloodPressureDiastolic,
      heartRate, oxygenSaturation, temperature, followUpRecommended,
    } = req.body;

    const record = await MedicalRecord.findById(req.params.recordId);
    if (!record) return res.status(404).json({ message: 'Record not found' });

    const patient = await Patient.findOne({ id: req.params.patientId });
    if (!patient) return res.status(404).json({ message: 'Patient not found' });

    if (date)       record.date       = date;
    if (title)      record.title      = title;
    if (note)       record.note       = note;
    if (doctor)     record.doctor     = doctor;
    if (recordType) record.recordType = recordType;

    record.bloodPressureSystolic  = bloodPressureSystolic  != null ? Number(bloodPressureSystolic)  : null;
    record.bloodPressureDiastolic = bloodPressureDiastolic != null ? Number(bloodPressureDiastolic) : null;
    record.heartRate        = heartRate        != null ? Number(heartRate)        : null;
    record.oxygenSaturation = oxygenSaturation != null ? Number(oxygenSaturation) : null;
    record.temperature      = temperature      != null ? Number(temperature)      : null;
    record.followUpRecommended = followUpRecommended ?? false;

    // Re-determine this individual record's status
    record.determinedStatus = determineStatus({
      systolic: record.bloodPressureSystolic, diastolic: record.bloodPressureDiastolic,
      heartRate: record.heartRate, oxygenSaturation: record.oxygenSaturation,
      temperature: record.temperature, followUpRecommended: record.followUpRecommended,
      age: patient.age,
    });
    await record.save();

    // Recalculate patient status from most recent record
    const allRecords    = await MedicalRecord.find({ patientId: patient.id }).sort({ _id: -1 });
    const newStatus     = recalculatePatientStatus(allRecords, patient.age);
    const statusChanged = newStatus !== patient.status;

    patient.status               = newStatus;
    patient.statusAlertDismissed = (newStatus === 'Pending');
    await patient.save();

    res.json({ record, updatedStatus: newStatus, statusChanged });
  } catch (err) {
    console.error('[Edit Record Error]', err);
    res.status(500).json({ message: 'Failed to update record' });
  }
});

// Delete record — recalculate from the new most recent record
app.delete('/patients/:patientId/records/:recordId', async (req, res) => {
  try {
    const record = await MedicalRecord.findById(req.params.recordId);
    if (!record) return res.status(404).json({ message: 'Record not found' });

    const patient = await Patient.findOne({ id: req.params.patientId });
    if (!patient) return res.status(404).json({ message: 'Patient not found' });

    await MedicalRecord.findByIdAndDelete(req.params.recordId);

    // After deletion, the next record in the list becomes the most recent
    const remaining = await MedicalRecord.find({ patientId: patient.id }).sort({ _id: -1 });
    const newStatus = recalculatePatientStatus(remaining, patient.age);

    patient.status               = newStatus;
    patient.lastVisit            = remaining.length > 0 ? remaining[0].date : 'New Patient';
    patient.statusAlertDismissed = true; // no alert on delete
    await patient.save();

    res.json({ message: 'Record deleted', updatedStatus: newStatus });
  } catch (err) {
    console.error('[Delete Record Error]', err);
    res.status(500).json({ message: 'Failed to delete record' });
  }
});

// Recent records
app.get('/records/recent', async (_req, res) => {
  try {
    const records  = await MedicalRecord.find().sort({ _id: -1 });
    const patients = await Patient.find();
    const statusMap = Object.fromEntries(patients.map((p) => [p.id, p.status]));

    res.json(records.map((r) => ({
      _id: r._id,
      patientId: r.patientId, patientName: r.patientName,
      patientStatus: statusMap[r.patientId] || 'Pending',
      date: r.date, title: r.title, note: r.note, doctor: r.doctor,
      recordType: r.recordType,
      bloodPressureSystolic:  r.bloodPressureSystolic,
      bloodPressureDiastolic: r.bloodPressureDiastolic,
      heartRate: r.heartRate, oxygenSaturation: r.oxygenSaturation,
      temperature: r.temperature, determinedStatus: r.determinedStatus,
      followUpRecommended: r.followUpRecommended,
    })));
  } catch (err) {
    res.status(500).json({ message: 'Failed to load recent records' });
  }
});
