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
});

const medicalRecordSchema = new mongoose.Schema({
  patientId: { type: String, required: true },
  patientName: { type: String, default: '' },
  date: { type: String, required: true },
  title: { type: String, required: true },
  note: { type: String, required: true },
  doctor: { type: String, required: true },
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
    const patients = await Patient.find();

    const totalPatients = patients.length;
    const femaleCount = patients.filter((p) => p.gender === 'Female').length;
    const maleCount = patients.filter((p) => p.gender === 'Male').length;
    const criticalCount = patients.filter((p) => p.status === 'Critical').length;
    const followUpCount = patients.filter((p) => p.status === 'Follow-up').length;

    res.json({
      totalPatients,
      femaleCount,
      maleCount,
      criticalCount,
      followUpCount,
      alerts: [
        `${followUpCount} follow-up cases need review`,
        `${criticalCount} critical patients require attention`,
      ],
    });
  } catch (error) {
    res.status(500).json({ message: 'Failed to load dashboard stats' });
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
    res.json(records);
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
      lastVisit: newPatient.lastVisit || 'New Patient',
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

app.post('/seed', async (req, res) => {
  try {
    const patientCount = await Patient.countDocuments();

    if (patientCount > 0) {
      return res.json({ message: 'Database already has data' });
    }

    const seedPatients = [
      {
        id: 'MH-2044',
        name: 'John Doe',
        gender: 'Male',
        age: 34,
        phone: '+1 (416) 555-1111',
        address: '123 Main St, Toronto',
        status: 'Stable',
        bloodGroup: 'A+',
        primaryIssue: 'Routine Checkup',
        lastVisit: 'Mar 13, 2026',
      },
      {
        id: 'MH-1931',
        name: 'Amina Yusuf',
        gender: 'Female',
        age: 29,
        phone: '+1 (416) 555-1082',
        address: '245 Eglinton Ave E, Toronto',
        status: 'Critical',
        bloodGroup: 'O+',
        primaryIssue: 'Hypertension',
        lastVisit: 'Mar 9, 2026',
      },
      {
        id: 'MH-2018',
        name: 'Sarah Smith',
        gender: 'Female',
        age: 41,
        phone: '+1 (416) 555-3321',
        address: '55 King St W, Toronto',
        status: 'Follow-up',
        bloodGroup: 'B+',
        primaryIssue: 'Lab Review',
        lastVisit: 'Feb 18, 2026',
      },
      {
        id: 'MH-1986',
        name: 'Michael Lee',
        gender: 'Male',
        age: 37,
        phone: '+1 (416) 555-8899',
        address: '90 Queen St E, Toronto',
        status: 'Stable',
        bloodGroup: 'AB+',
        primaryIssue: 'Medication Refill',
        lastVisit: 'Jan 26, 2026',
      },
    ];

    const seedRecords = [
      {
        patientId: 'MH-1931',
        patientName: 'Amina Yusuf',
        date: 'Mar 9, 2026',
        title: 'Hypertension follow-up',
        note: 'Blood pressure remains elevated. Medication plan adjusted.',
        doctor: 'Dr. Okafor',
      },
      {
        patientId: 'MH-1931',
        patientName: 'Amina Yusuf',
        date: 'Feb 18, 2026',
        title: 'Laboratory review',
        note: 'CBC and electrolyte results reviewed. No urgent abnormalities.',
        doctor: 'Dr. Chen',
      },
      {
        patientId: 'MH-2044',
        patientName: 'John Doe',
        date: 'Mar 13, 2026',
        title: 'Routine checkup',
        note: 'General health stable. No urgent concerns.',
        doctor: 'Dr. Adams',
      },
      {
        patientId: 'MH-2018',
        patientName: 'Sarah Smith',
        date: 'Feb 18, 2026',
        title: 'Lab review',
        note: 'Follow-up needed for pending lab results.',
        doctor: 'Dr. Chen',
      },
      {
        patientId: 'MH-1986',
        patientName: 'Michael Lee',
        date: 'Jan 26, 2026',
        title: 'Medication refill',
        note: 'Prescription renewed for another 30 days.',
        doctor: 'Dr. Patel',
      },
    ];

    await Patient.insertMany(seedPatients);
    await MedicalRecord.insertMany(seedRecords);

    res.json({ message: 'Seed data inserted successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Failed to seed database' });
  }
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on http://0.0.0.0:${PORT}`);
});