const express = require('express');
const cors = require('cors');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

let patients = [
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

let medicalRecords = {
  'MH-1931': [
    {
      date: 'Mar 9, 2026',
      title: 'Hypertension follow-up',
      note: 'Blood pressure remains elevated. Medication plan adjusted.',
      doctor: 'Dr. Okafor',
    },
    {
      date: 'Feb 18, 2026',
      title: 'Laboratory review',
      note: 'CBC and electrolyte results reviewed. No urgent abnormalities.',
      doctor: 'Dr. Chen',
    },
    {
      date: 'Jan 26, 2026',
      title: 'Initial assessment',
      note: 'Patient reported dizziness and headaches. ECG requested.',
      doctor: 'Dr. Okafor',
    },
  ],
  'MH-2044': [
    {
      date: 'Mar 13, 2026',
      title: 'Routine checkup',
      note: 'General health stable. No urgent concerns.',
      doctor: 'Dr. Adams',
    },
  ],
  'MH-2018': [
    {
      date: 'Feb 18, 2026',
      title: 'Lab review',
      note: 'Follow-up needed for pending lab results.',
      doctor: 'Dr. Chen',
    },
  ],
  'MH-1986': [
    {
      date: 'Jan 26, 2026',
      title: 'Medication refill',
      note: 'Prescription renewed for another 30 days.',
      doctor: 'Dr. Patel',
    },
  ],
};

app.get('/', (req, res) => {
  res.send('MooshuHealth API is running');
});

app.get('/patients', (req, res) => {
  res.json(patients);
});

app.get('/dashboard', (req, res) => {
  const totalPatients = patients.length;
  const femaleCount = patients.filter((p) => p.gender === 'Female').length;
  const maleCount = patients.filter((p) => p.gender === 'Male').length;
  const criticalCount = patients.filter((p) => p.status === 'Critical').length;

  res.json({
    totalPatients,
    femaleCount,
    maleCount,
    criticalCount,
  });
});

app.get('/patients/:id/records', (req, res) => {
  const patientId = req.params.id;
  const records = medicalRecords[patientId] || [];
  res.json(records);
});

app.post('/patients', (req, res) => {
  const newPatient = req.body;

  if (!newPatient.name || !newPatient.gender || !newPatient.phone) {
    return res.status(400).json({
      message: 'Name, gender, and phone are required.',
    });
  }

  const patientToAdd = {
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
  };

  patients.push(patientToAdd);
  medicalRecords[patientToAdd.id] = [];

  res.status(201).json(patientToAdd);
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on http://0.0.0.0:${PORT}`);
});