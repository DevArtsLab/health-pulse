import { NextResponse } from 'next/server';
import { db, symptoms, treatments, hroQuestions, healthEntries, symptomEntries, treatmentEntries } from '@/lib/db';

const defaultSymptoms = [
  { id: 'sym-1', name: 'Headache', category: 'Pain', icon: 'Brain', isCustom: false },
  { id: 'sym-2', name: 'Joint Pain', category: 'Pain', icon: 'Bone', isCustom: false },
  { id: 'sym-3', name: 'Fatigue', category: 'Fatigue', icon: 'Battery', isCustom: false },
  { id: 'sym-4', name: 'Brain Fog', category: 'Neurological', icon: 'Cloud', isCustom: false },
  { id: 'sym-5', name: 'Nausea', category: 'Digestive', icon: 'Frown', isCustom: false },
  { id: 'sym-6', name: 'Anxiety', category: 'Mood', icon: 'AlertTriangle', isCustom: false },
  { id: 'sym-7', name: 'Insomnia', category: 'Sleep', icon: 'Moon', isCustom: false },
  { id: 'sym-8', name: 'Back Pain', category: 'Pain', icon: 'Activity', isCustom: false },
];

const defaultTreatments = [
  { id: 'treat-1', name: 'Ibuprofen', category: 'Medication', icon: 'Pill', defaultDosage: '400mg', isCustom: false },
  { id: 'treat-2', name: 'Acetaminophen', category: 'Medication', icon: 'Pill', defaultDosage: '500mg', isCustom: false },
  { id: 'treat-3', name: 'Vitamin D', category: 'Supplement', icon: 'Sun', defaultDosage: '2000 IU', isCustom: false },
  { id: 'treat-4', name: 'Magnesium', category: 'Supplement', icon: 'Leaf', defaultDosage: '400mg', isCustom: false },
  { id: 'treat-5', name: 'Meditation', category: 'Lifestyle', icon: 'Brain', defaultDosage: null, isCustom: false },
  { id: 'treat-6', name: 'Yoga', category: 'Exercise', icon: 'Heart', defaultDosage: null, isCustom: false },
  { id: 'treat-7', name: 'Walking', category: 'Exercise', icon: 'Footprints', defaultDosage: null, isCustom: false },
  { id: 'treat-8', name: 'Physical Therapy', category: 'Therapy', icon: 'Users', defaultDosage: null, isCustom: false },
];

const defaultHROQuestions = [
  {
    id: 'hro-1',
    text: 'How would you rate your overall health today?',
    options: JSON.stringify([
      { id: '1a', text: 'Very Poor', value: 1 },
      { id: '1b', text: 'Poor', value: 2 },
      { id: '1c', text: 'Fair', value: 3 },
      { id: '1d', text: 'Good', value: 4 },
      { id: '1e', text: 'Excellent', value: 5 },
    ]),
    category: 'Quality of Life',
    isActive: true,
    order: 1,
  },
  {
    id: 'hro-2',
    text: 'Compared to yesterday, how are your symptoms?',
    options: JSON.stringify([
      { id: '2a', text: 'Much Worse', value: 1 },
      { id: '2b', text: 'Somewhat Worse', value: 2 },
      { id: '2c', text: 'About the Same', value: 3 },
      { id: '2d', text: 'Somewhat Better', value: 4 },
      { id: '2e', text: 'Much Better', value: 5 },
    ]),
    category: 'Symptoms',
    isActive: true,
    order: 2,
  },
  {
    id: 'hro-3',
    text: 'How much did symptoms interfere with daily activities?',
    options: JSON.stringify([
      { id: '3a', text: 'Completely', value: 1 },
      { id: '3b', text: 'Quite a Bit', value: 2 },
      { id: '3c', text: 'Moderately', value: 3 },
      { id: '3d', text: 'A Little Bit', value: 4 },
      { id: '3e', text: 'Not at All', value: 5 },
    ]),
    category: 'Functioning',
    isActive: true,
    order: 3,
  },
  {
    id: 'hro-4',
    text: 'How well did your treatments work today?',
    options: JSON.stringify([
      { id: '4a', text: 'Not at All', value: 1 },
      { id: '4b', text: 'Slightly', value: 2 },
      { id: '4c', text: 'Moderately', value: 3 },
      { id: '4d', text: 'Very Well', value: 4 },
      { id: '4e', text: 'Extremely Well', value: 5 },
    ]),
    category: 'Treatment Response',
    isActive: true,
    order: 4,
  },
];

function generateSampleEntries() {
  const entries = [];
  const now = new Date();

  for (let i = 0; i < 14; i++) {
    const date = new Date(now);
    date.setDate(date.getDate() - i);
    const dateStr = date.toISOString().split('T')[0];
    const entryId = `entry-${i}`;

    entries.push({
      entry: {
        id: entryId,
        date: dateStr,
        overallWellbeing: Math.floor(Math.random() * 4) + 5,
        notes: '',
        createdAt: date.toISOString(),
        updatedAt: date.toISOString(),
      },
      symptom: Math.random() > 0.4 ? {
        id: `sym-entry-${i}`,
        entryId,
        symptomId: defaultSymptoms[Math.floor(Math.random() * defaultSymptoms.length)].id,
        severity: Math.floor(Math.random() * 4) + 3,
        triggers: '[]',
      } : null,
      treatment: Math.random() > 0.3 ? {
        id: `treat-entry-${i}`,
        entryId,
        treatmentId: defaultTreatments[Math.floor(Math.random() * defaultTreatments.length)].id,
        dosage: null,
        effectiveness: Math.floor(Math.random() * 3) + 6,
        takenAt: date.toISOString(),
      } : null,
    });
  }

  return entries;
}

export async function POST() {
  try {
    await db.insert(symptoms).values(defaultSymptoms).onConflictDoNothing();
    await db.insert(treatments).values(defaultTreatments).onConflictDoNothing();
    await db.insert(hroQuestions).values(defaultHROQuestions).onConflictDoNothing();

    const sampleData = generateSampleEntries();
    
    for (const data of sampleData) {
      await db.insert(healthEntries).values(data.entry).onConflictDoNothing();
      if (data.symptom) {
        await db.insert(symptomEntries).values(data.symptom).onConflictDoNothing();
      }
      if (data.treatment) {
        await db.insert(treatmentEntries).values(data.treatment).onConflictDoNothing();
      }
    }

    return NextResponse.json({ success: true, message: 'Database seeded successfully' });
  } catch (error) {
    console.error('Failed to seed database:', error);
    return NextResponse.json({ error: 'Failed to seed database' }, { status: 500 });
  }
}
