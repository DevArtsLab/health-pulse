export interface Symptom {
  id: string;
  name: string;
  category: string;
  icon: string;
  isCustom: boolean;
}

export interface Treatment {
  id: string;
  name: string;
  category: string;
  icon: string;
  defaultDosage: string | null;
  isCustom: boolean;
}

export interface HROQuestion {
  id: string;
  text: string;
  options: HROOption[];
  category: string;
  isActive: boolean;
  order: number;
}

export interface HROOption {
  id: string;
  text: string;
  value: number;
}

export interface SymptomEntry {
  id: string;
  symptomId: string;
  symptom?: Symptom;
  severity: number;
  triggers: string[];
}

export interface TreatmentEntry {
  id: string;
  treatmentId: string;
  treatment?: Treatment;
  dosage: string | null;
  effectiveness: number | null;
  takenAt: string;
}

export interface HROResponse {
  id: string;
  questionId: string;
  selectedOptionIndex: number;
  answeredAt: string;
}

export interface HealthEntry {
  id: string;
  date: string;
  overallWellbeing: number;
  notes: string;
  createdAt: string;
  updatedAt: string;
}

export interface HealthEntryWithRelations extends HealthEntry {
  symptoms: SymptomEntry[];
  treatments: TreatmentEntry[];
  hroResponses: HROResponse[];
}
