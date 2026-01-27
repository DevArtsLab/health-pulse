import { NextResponse } from 'next/server';
import { db, treatments } from '@/lib/db';

export async function GET() {
  try {
    const allTreatments = await db.select().from(treatments);
    return NextResponse.json(allTreatments);
  } catch (error) {
    console.error('Failed to fetch treatments:', error);
    return NextResponse.json({ error: 'Failed to fetch treatments' }, { status: 500 });
  }
}
