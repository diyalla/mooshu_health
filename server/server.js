// 
const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

const MONGODB_URI = 'mongodb+srv://mooshu:deinma123@mooshuhealth.p2eis8w.mongodb.net/';

mongoose
  .connect(MONGODB_URI)
  .then(() => {
    console.log('Connected to MongoDB Atlas');
  })
  .catch((error) => {
    console.error('MongoDB connection error:', error);
  });

const patientSchema = new mongoose.Schema({
  id: { type: String, required: true, unique: true },
  name: { type: String, required: true },
  gender: { type: String, required: true },
  age: { type: Number, default: 0 },
  phone: { type: String, required: true },
  address: { type: String, default: '' },
  status: { type: String, default: 'Stable' },
  bloodGroup: { type: String, default: 'Unknown' },
  primaryIssue: { type: String, default: 'General Checkup' },
  lastVisit: { type: String, default: 'New Patient' },
  newPatientAlertDismissed: { type: Boolean, default: false },
  criticalAlertDismissed: { type: Boolean, default: false },
});

const medicalRecordSchema = new mongoose.Schema({
  patientId: { type: String, required: true },
  patientName: { type: String, default: '' },
  date: { type: String, required: true },
  title: { type: String, required: true },
  note: { type: String, required: true },
  doctor: { type: String, required: true },
  alertDismissed: { type: Boolean, default: false },
});

const Patient = mongoose.model('Patient', patientSchema);
const MedicalRecord = mongoose.model('MedicalRecord', medicalRecordSchema);

app.get('/', (req, res) => {
  res.send('MooshuHealth API is running with MongoDB');
});

app.get('/patients', async (req, res) => {
  try {
    const patients = await Patient.find().sort({ name: 1 });
    res.json(patients);
  } catch (error) {
    res.status(500).json({ message: 'Failed to load patients' });
  }
});

app.get('/dashboard', async (req, res) => {
  try {
    const patients = await Patient.find().sort({ name: 1 });
    const recentRecords = await MedicalRecord.find({ alertDismissed: false })
      .sort({ _id: -1 })
      .limit(5);

    const totalPatients = patients.length;
    const femaleCount = patients.filter((p) => p.gender === 'Female').length;
    const maleCount = patients.filter((p) => p.gender === 'Male').length;
    const criticalCount = patients.filter((p) => p.status === 'Critical').length;
    const stableCount = patients.filter((p) => p.status === 'Stable').length;
    const followUpCount = patients.filter((p) => p.status === 'Follow-up').length;

    const alerts = [];

    const newPatients = patients.filter(
      (p) => p.lastVisit === 'New Patient' && p.newPatientAlertDismissed !== true,
    );

    if (newPatients.length === 1) {
      const patient = newPatients[0];
      alerts.push({
        id: `new-${patient.id}`,
        type: 'new_patient_single',
        title: 'New Patient Registered',
        message: patient.name,
        dismissType: 'new_patient',
        patientIds: [patient.id],
        recordIds: [],
        summaryItems: [
          {
            title: patient.name,
            patient: {
              id: patient.id,
              name: patient.name,
              gender: patient.gender,
              age: patient.age,
              phone: patient.phone,
              address: patient.address,
              status: patient.status,
              bloodGroup: patient.bloodGroup,
              primaryIssue: patient.primaryIssue,
              lastVisit: patient.lastVisit,
            },
          },
        ],
      });
    } else if (newPatients.length > 1) {
      alerts.push({
        id: 'new-patient-batch',
        type: 'new_patient_batch',
        title: `${newPatients.length} New Patients Added`,
        message: 'Tap to view newly registered patients',
        dismissType: 'new_patient',
        patientIds: newPatients.map((p) => p.id),
        recordIds: [],
        summaryItems: newPatients.map((patient) => ({
          title: patient.name,
          patient: {
            id: patient.id,
            name: patient.name,
            gender: patient.gender,
            age: patient.age,
            phone: patient.phone,
            address: patient.address,
            status: patient.status,
            bloodGroup: patient.bloodGroup,
            primaryIssue: patient.primaryIssue,
            lastVisit: patient.lastVisit,
          },
        })),
      });
    }

    const criticalPatients = patients.filter(
      (p) => p.status === 'Critical' && p.criticalAlertDismissed !== true,
    );

    for (const patient of criticalPatients) {
      alerts.push({
        id: `critical-${patient.id}`,
        type: 'critical_patient',
        title: 'Critical Patient Record Updated',
        message: patient.name,
        dismissType: 'critical_patient',
        patientIds: [patient.id],
        recordIds: [],
        summaryItems: [
          {
            title: patient.name,
            patient: {
              id: patient.id,
              name: patient.name,
              gender: patient.gender,
              age: patient.age,
              phone: patient.phone,
              address: patient.address,
              status: patient.status,
              bloodGroup: patient.bloodGroup,
              primaryIssue: patient.primaryIssue,
              lastVisit: patient.lastVisit,
            },
          },
        ],
      });
    }

    for (const record of recentRecords) {
      const matchedPatient = patients.find((p) => p.id === record.patientId);

      alerts.push({
        id: `record-${record._id}`,
        type: 'record_update',
        title: 'Medical Record Updated',
        message: record.patientName,
        dismissType: 'record_update',
        patientIds: [record.patientId],
        recordIds: [record._id.toString()],
        summaryItems: [
          {
            title: record.patientName,
            patient: matchedPatient
              ? {
                  id: matchedPatient.id,
                  name: matchedPatient.name,
                  gender: matchedPatient.gender,
                  age: matchedPatient.age,
                  phone: matchedPatient.phone,
                  address: matchedPatient.address,
                  status: matchedPatient.status,
                  bloodGroup: matchedPatient.bloodGroup,
                  primaryIssue: matchedPatient.primaryIssue,
                  lastVisit: matchedPatient.lastVisit,
                }
              : null,
            record: {
              date: record.date,
              title: record.title,
              doctor: record.doctor,
              note: record.note,
            },
          },
        ],
      });
    }

    res.json({
      totalPatients,
      femaleCount,
      maleCount,
      criticalCount,
      stableCount,
      followUpCount,
      alerts: alerts.slice(0, 8),
    });
  } catch (error) {
    res.status(500).json({ message: 'Failed to load dashboard stats' });
  }
});

app.post('/alerts/dismiss', async (req, res) => {
  try {
    const { dismissType, patientIds, recordIds } = req.body;

    if (!dismissType) {
      return res.status(400).json({ message: 'Invalid dismiss payload' });
    }

    if (dismissType === 'new_patient' && Array.isArray(patientIds) && patientIds.length > 0) {
      await Patient.updateMany(
        { id: { $in: patientIds } },
        { $set: { newPatientAlertDismissed: true } },
      );
    }

    if (dismissType === 'critical_patient' && Array.isArray(patientIds) && patientIds.length > 0) {
      await Patient.updateMany(
        { id: { $in: patientIds } },
        { $set: { criticalAlertDismissed: true } },
      );
    }

    if (dismissType === 'record_update' && Array.isArray(recordIds) && recordIds.length > 0) {
      await MedicalRecord.updateMany(
        { _id: { $in: recordIds } },
        { $set: { alertDismissed: true } },
      );
    }

    res.json({ message: 'Alert dismissed successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Failed to dismiss alert' });
  }
});

app.get('/patients/:id/records', async (req, res) => {
  try {
    const records = await MedicalRecord.find({ patientId: req.params.id }).sort({ _id: -1 });
    res.json(records);
  } catch (error) {
    res.status(500).json({ message: 'Failed to load medical records' });
  }
});

app.get('/records/recent', async (req, res) => {
  try {
    const records = await MedicalRecord.find().sort({ _id: -1 });
    const patients = await Patient.find();

    const patientStatusMap = {};
    for (const patient of patients) {
      patientStatusMap[patient.id] = patient.status;
    }

    const mappedRecords = records.map((record) => ({
      _id: record._id,
      patientId: record.patientId,
      patientName: record.patientName,
      patientStatus: patientStatusMap[record.patientId] || 'Stable',
      date: record.date,
      title: record.title,
      note: record.note,
      doctor: record.doctor,
    }));

    res.json(mappedRecords);
  } catch (error) {
    res.status(500).json({ message: 'Failed to load recent records' });
  }
});

app.post('/patients', async (req, res) => {
  try {
    const newPatient = req.body;

    if (!newPatient.name || !newPatient.gender || !newPatient.phone) {
      return res.status(400).json({
        message: 'Name, gender, and phone are required.',
      });
    }

    const patientToAdd = new Patient({
      id: `MH-${Date.now().toString().slice(-4)}`,
      name: newPatient.name,
      gender: newPatient.gender,
      age: newPatient.age || 0,
      phone: newPatient.phone,
      address: newPatient.address || '',
      status: newPatient.status || 'Stable',
      bloodGroup: newPatient.bloodGroup || 'Unknown',
      primaryIssue: newPatient.primaryIssue || 'General Checkup',
      lastVisit: 'New Patient',
      newPatientAlertDismissed: false,
      criticalAlertDismissed: newPatient.status === 'Critical' ? false : true,
    });

    await patientToAdd.save();
    res.status(201).json(patientToAdd);
  } catch (error) {
    res.status(500).json({ message: 'Failed to add patient' });
  }
});

app.post('/patients/:id/records', async (req, res) => {
  try {
    const patientId = req.params.id;
    const { date, title, note, doctor } = req.body;

    if (!date || !title || !note || !doctor) {
      return res.status(400).json({
        message: 'Date, title, note, and doctor are required.',
      });
    }

    const patient = await Patient.findOne({ id: patientId });

    if (!patient) {
      return res.status(404).json({ message: 'Patient not found' });
    }

    const newRecord = new MedicalRecord({
      patientId: patient.id,
      patientName: patient.name,
      date,
      title,
      note,
      doctor,
      alertDismissed: false,
    });

    await newRecord.save();

    patient.lastVisit = date;
    await patient.save();

    res.status(201).json(newRecord);
  } catch (error) {
    res.status(500).json({ message: 'Failed to add medical record' });
  }
});

app.delete('/patients/:id', async (req, res) => {
  try {
    const patientId = req.params.id;

    const deletedPatient = await Patient.findOneAndDelete({ id: patientId });

    if (!deletedPatient) {
      return res.status(404).json({ message: 'Patient not found' });
    }

    await MedicalRecord.deleteMany({ patientId });

    res.json({ message: 'Patient deleted successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Failed to delete patient' });
  }
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on http://0.0.0.0:${PORT}`);
});