import { NextResponse } from 'next/server';
import { db, symptoms } from '@/lib/db';

export async function GET() {
  try {
    const allSymptoms = await db.select().from(symptoms);
    return NextResponse.json(allSymptoms);
  } catch (error) {
    console.error('Failed to fetch symptoms:', error);
    return NextResponse.json({ error: 'Failed to fetch symptoms' }, { status: 500 });
  }
}
