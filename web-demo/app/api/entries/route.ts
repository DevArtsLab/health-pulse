import { NextRequest, NextResponse } from 'next/server';
import { db, healthEntries, symptomEntries, treatmentEntries, hroResponses, symptoms, treatments } from '@/lib/db';
import { eq, desc } from 'drizzle-orm';

function generateId() {
  return crypto.randomUUID();
}

export async function GET() {
  try {
    const entries = await db
      .select()
      .from(healthEntries)
      .orderBy(desc(healthEntries.date))
      .limit(30);

    const entriesWithRelations = await Promise.all(
      entries.map(async (entry) => {
        const [entrySymptoms, entryTreatments, entryHroResponses] = await Promise.all([
          db
            .select({
              id: symptomEntries.id,
              symptomId: symptomEntries.symptomId,
              severity: symptomEntries.severity,
              triggers: symptomEntries.triggers,
              symptom: symptoms,
            })
            .from(symptomEntries)
            .leftJoin(symptoms, eq(symptomEntries.symptomId, symptoms.id))
            .where(eq(symptomEntries.entryId, entry.id)),
          db
            .select({
              id: treatmentEntries.id,
              treatmentId: treatmentEntries.treatmentId,
              dosage: treatmentEntries.dosage,
              effectiveness: treatmentEntries.effectiveness,
              takenAt: treatmentEntries.takenAt,
              treatment: treatments,
            })
            .from(treatmentEntries)
            .leftJoin(treatments, eq(treatmentEntries.treatmentId, treatments.id))
            .where(eq(treatmentEntries.entryId, entry.id)),
          db
            .select()
            .from(hroResponses)
            .where(eq(hroResponses.entryId, entry.id)),
        ]);

        return {
          ...entry,
          symptoms: entrySymptoms.map((s) => ({
            ...s,
            triggers: JSON.parse(s.triggers || '[]'),
          })),
          treatments: entryTreatments,
          hroResponses: entryHroResponses,
        };
      })
    );

    return NextResponse.json(entriesWithRelations);
  } catch (error) {
    console.error('Failed to fetch entries:', error);
    return NextResponse.json({ error: 'Failed to fetch entries' }, { status: 500 });
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const now = new Date().toISOString();
    const entryId = generateId();

    await db.insert(healthEntries).values({
      id: entryId,
      date: body.date || now.split('T')[0],
      overallWellbeing: body.overallWellbeing,
      notes: body.notes || '',
      createdAt: now,
      updatedAt: now,
    });

    if (body.symptoms?.length) {
      await db.insert(symptomEntries).values(
        body.symptoms.map((s: any) => ({
          id: generateId(),
          entryId,
          symptomId: s.symptomId,
          severity: s.severity,
          triggers: JSON.stringify(s.triggers || []),
        }))
      );
    }

    if (body.treatments?.length) {
      await db.insert(treatmentEntries).values(
        body.treatments.map((t: any) => ({
          id: generateId(),
          entryId,
          treatmentId: t.treatmentId,
          dosage: t.dosage,
          effectiveness: t.effectiveness,
          takenAt: t.takenAt || now,
        }))
      );
    }

    if (body.hroResponses?.length) {
      await db.insert(hroResponses).values(
        body.hroResponses.map((r: any) => ({
          id: generateId(),
          entryId,
          questionId: r.questionId,
          selectedOptionIndex: r.selectedOptionIndex,
          answeredAt: r.answeredAt || now,
        }))
      );
    }

    const [newEntry] = await db
      .select()
      .from(healthEntries)
      .where(eq(healthEntries.id, entryId));

    return NextResponse.json({
      ...newEntry,
      symptoms: body.symptoms || [],
      treatments: body.treatments || [],
      hroResponses: body.hroResponses || [],
    });
  } catch (error) {
    console.error('Failed to create entry:', error);
    return NextResponse.json({ error: 'Failed to create entry' }, { status: 500 });
  }
}
