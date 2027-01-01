'use client';

import { useState } from 'react';
import { format } from 'date-fns';
import { 
  Heart, 
  AlertCircle, 
  Pill, 
  Check,
  ChevronRight,
  X
} from 'lucide-react';
import type { Symptom, Treatment, HealthEntryWithRelations } from '@/lib/types';

interface LogEntryProps {
  symptoms: Symptom[];
  treatments: Treatment[];
  onSubmit: (entry: Omit<HealthEntryWithRelations, 'id' | 'createdAt' | 'updatedAt'>) => void;
}

export default function LogEntry({ symptoms, treatments, onSubmit }: LogEntryProps) {
  const [step, setStep] = useState(1);
  const [wellbeing, setWellbeing] = useState(7);
  const [selectedSymptoms, setSelectedSymptoms] = useState<{ symptomId: string; severity: number }[]>([]);
  const [selectedTreatments, setSelectedTreatments] = useState<{ treatmentId: string; effectiveness: number | null }[]>([]);
  const [notes, setNotes] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);

  const toggleSymptom = (symptomId: string) => {
    setSelectedSymptoms((prev) => {
      const exists = prev.find((s) => s.symptomId === symptomId);
      if (exists) {
        return prev.filter((s) => s.symptomId !== symptomId);
      }
      return [...prev, { symptomId, severity: 5 }];
    });
  };

  const updateSymptomSeverity = (symptomId: string, severity: number) => {
    setSelectedSymptoms((prev) =>
      prev.map((s) => (s.symptomId === symptomId ? { ...s, severity } : s))
    );
  };

  const toggleTreatment = (treatmentId: string) => {
    setSelectedTreatments((prev) => {
      const exists = prev.find((t) => t.treatmentId === treatmentId);
      if (exists) {
        return prev.filter((t) => t.treatmentId !== treatmentId);
      }
      return [...prev, { treatmentId, effectiveness: null }];
    });
  };

  const updateTreatmentEffectiveness = (treatmentId: string, effectiveness: number) => {
    setSelectedTreatments((prev) =>
      prev.map((t) => (t.treatmentId === treatmentId ? { ...t, effectiveness } : t))
    );
  };

  const handleSubmit = async () => {
    setIsSubmitting(true);
    try {
      await onSubmit({
        date: format(new Date(), 'yyyy-MM-dd'),
        overallWellbeing: wellbeing,
        notes,
        symptoms: selectedSymptoms.map((s) => ({
          id: '',
          symptomId: s.symptomId,
          severity: s.severity,
          triggers: [],
        })),
        treatments: selectedTreatments.map((t) => ({
          id: '',
          treatmentId: t.treatmentId,
          dosage: null,
          effectiveness: t.effectiveness,
          takenAt: new Date().toISOString(),
        })),
        hroResponses: [],
      });
    } finally {
      setIsSubmitting(false);
    }
  };

  const getWellbeingColor = (value: number) => {
    if (value <= 3) return 'from-red-400 to-red-500';
    if (value <= 5) return 'from-orange-400 to-orange-500';
    if (value <= 7) return 'from-yellow-400 to-yellow-500';
    return 'from-green-400 to-green-500';
  };

  const getWellbeingLabel = (value: number) => {
    if (value <= 2) return 'Very Poor';
    if (value <= 4) return 'Poor';
    if (value <= 6) return 'Fair';
    if (value <= 8) return 'Good';
    return 'Excellent';
  };

  return (
    <div className="space-y-6">
      {/* Progress Steps */}
      <div className="flex items-center justify-center gap-2 mb-8">
        {[1, 2, 3, 4].map((s) => (
          <button
            key={s}
            onClick={() => setStep(s)}
            className={`w-10 h-10 rounded-full flex items-center justify-center font-medium transition-all ${
              s === step
                ? 'bg-primary-500 text-white scale-110'
                : s < step
                ? 'bg-primary-100 text-primary-600 dark:bg-primary-900 dark:text-primary-400'
                : 'bg-gray-100 text-gray-400 dark:bg-gray-800'
            }`}
          >
            {s < step ? <Check className="w-5 h-5" /> : s}
          </button>
        ))}
      </div>

      {/* Step 1: Wellbeing */}
      {step === 1 && (
        <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-white mb-6 flex items-center gap-2">
            <Heart className="w-5 h-5 text-primary-500" />
            How are you feeling today?
          </h2>
          
          <div className="text-center mb-8">
            <div className={`inline-flex items-center justify-center w-24 h-24 rounded-full bg-gradient-to-br ${getWellbeingColor(wellbeing)} mb-4`}>
              <span className="text-4xl font-bold text-white">{wellbeing}</span>
            </div>
            <p className="text-lg font-medium text-gray-700 dark:text-gray-300">
              {getWellbeingLabel(wellbeing)}
            </p>
          </div>

          <input
            type="range"
            min="1"
            max="10"
            value={wellbeing}
            onChange={(e) => setWellbeing(Number.parseInt(e.target.value))}
            className="w-full h-3 bg-gray-200 dark:bg-gray-700 rounded-full appearance-none cursor-pointer accent-primary-500"
          />
          
          <div className="flex justify-between mt-2 text-sm text-gray-500">
            <span>Very Poor</span>
            <span>Excellent</span>
          </div>

          <button
            onClick={() => setStep(2)}
            className="w-full mt-8 bg-primary-500 hover:bg-primary-600 text-white font-medium py-3 px-6 rounded-xl flex items-center justify-center gap-2 transition-colors"
          >
            Continue
            <ChevronRight className="w-5 h-5" />
          </button>
        </section>
      )}

      {/* Step 2: Symptoms */}
      {step === 2 && (
        <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-white mb-4 flex items-center gap-2">
            <AlertCircle className="w-5 h-5 text-primary-500" />
            Any symptoms today?
          </h2>
          
          <div className="grid grid-cols-2 gap-3 mb-6">
            {symptoms.map((symptom) => {
              const isSelected = selectedSymptoms.find((s) => s.symptomId === symptom.id);
              return (
                <button
                  key={symptom.id}
                  onClick={() => toggleSymptom(symptom.id)}
                  className={`p-4 rounded-xl border-2 text-left transition-all ${
                    isSelected
                      ? 'border-primary-500 bg-primary-50 dark:bg-primary-900/30'
                      : 'border-gray-200 dark:border-gray-700 hover:border-gray-300'
                  }`}
                >
                  <p className={`font-medium ${isSelected ? 'text-primary-700 dark:text-primary-300' : 'text-gray-700 dark:text-gray-300'}`}>
                    {symptom.name}
                  </p>
                  <p className="text-xs text-gray-500 mt-1">{symptom.category}</p>
                </button>
              );
            })}
          </div>

          {selectedSymptoms.length > 0 && (
            <div className="space-y-4 mb-6 pt-4 border-t border-gray-100 dark:border-gray-700">
              <p className="text-sm font-medium text-gray-700 dark:text-gray-300">Rate severity:</p>
              {selectedSymptoms.map((s) => {
                const symptom = symptoms.find((sym) => sym.id === s.symptomId);
                return (
                  <div key={s.symptomId} className="flex items-center gap-4">
                    <span className="text-sm text-gray-600 dark:text-gray-400 w-24 truncate">
                      {symptom?.name}
                    </span>
                    <input
                      type="range"
                      min="1"
                      max="10"
                      value={s.severity}
                      onChange={(e) => updateSymptomSeverity(s.symptomId, Number.parseInt(e.target.value))}
                      className="flex-1 h-2 bg-gray-200 dark:bg-gray-700 rounded-full appearance-none cursor-pointer accent-orange-500"
                    />
                    <span className="text-sm font-medium text-orange-500 w-8">{s.severity}</span>
                  </div>
                );
              })}
            </div>
          )}

          <div className="flex gap-3">
            <button
              onClick={() => setStep(1)}
              className="flex-1 bg-gray-100 hover:bg-gray-200 dark:bg-gray-700 dark:hover:bg-gray-600 text-gray-700 dark:text-gray-300 font-medium py-3 px-6 rounded-xl transition-colors"
            >
              Back
            </button>
            <button
              onClick={() => setStep(3)}
              className="flex-1 bg-primary-500 hover:bg-primary-600 text-white font-medium py-3 px-6 rounded-xl flex items-center justify-center gap-2 transition-colors"
            >
              Continue
              <ChevronRight className="w-5 h-5" />
            </button>
          </div>
        </section>
      )}

      {/* Step 3: Treatments */}
      {step === 3 && (
        <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-white mb-4 flex items-center gap-2">
            <Pill className="w-5 h-5 text-primary-500" />
            Any treatments taken?
          </h2>
          
          <div className="grid grid-cols-2 gap-3 mb-6">
            {treatments.map((treatment) => {
              const isSelected = selectedTreatments.find((t) => t.treatmentId === treatment.id);
              return (
                <button
                  key={treatment.id}
                  onClick={() => toggleTreatment(treatment.id)}
                  className={`p-4 rounded-xl border-2 text-left transition-all ${
                    isSelected
                      ? 'border-primary-500 bg-primary-50 dark:bg-primary-900/30'
                      : 'border-gray-200 dark:border-gray-700 hover:border-gray-300'
                  }`}
                >
                  <p className={`font-medium ${isSelected ? 'text-primary-700 dark:text-primary-300' : 'text-gray-700 dark:text-gray-300'}`}>
                    {treatment.name}
                  </p>
                  <p className="text-xs text-gray-500 mt-1">
                    {treatment.category}
                    {treatment.defaultDosage && ` · ${treatment.defaultDosage}`}
                  </p>
                </button>
              );
            })}
          </div>

          {selectedTreatments.length > 0 && (
            <div className="space-y-4 mb-6 pt-4 border-t border-gray-100 dark:border-gray-700">
              <p className="text-sm font-medium text-gray-700 dark:text-gray-300">Rate effectiveness (optional):</p>
              {selectedTreatments.map((t) => {
                const treatment = treatments.find((tr) => tr.id === t.treatmentId);
                return (
                  <div key={t.treatmentId} className="flex items-center gap-4">
                    <span className="text-sm text-gray-600 dark:text-gray-400 w-24 truncate">
                      {treatment?.name}
                    </span>
                    <input
                      type="range"
                      min="1"
                      max="10"
                      value={t.effectiveness || 5}
                      onChange={(e) => updateTreatmentEffectiveness(t.treatmentId, Number.parseInt(e.target.value))}
                      className="flex-1 h-2 bg-gray-200 dark:bg-gray-700 rounded-full appearance-none cursor-pointer accent-green-500"
                    />
                    <span className="text-sm font-medium text-green-500 w-8">{t.effectiveness || '-'}</span>
                  </div>
                );
              })}
            </div>
          )}

          <div className="flex gap-3">
            <button
              onClick={() => setStep(2)}
              className="flex-1 bg-gray-100 hover:bg-gray-200 dark:bg-gray-700 dark:hover:bg-gray-600 text-gray-700 dark:text-gray-300 font-medium py-3 px-6 rounded-xl transition-colors"
            >
              Back
            </button>
            <button
              onClick={() => setStep(4)}
              className="flex-1 bg-primary-500 hover:bg-primary-600 text-white font-medium py-3 px-6 rounded-xl flex items-center justify-center gap-2 transition-colors"
            >
              Continue
              <ChevronRight className="w-5 h-5" />
            </button>
          </div>
        </section>
      )}

      {/* Step 4: Notes & Submit */}
      {step === 4 && (
        <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-white mb-4">
            Add any notes (optional)
          </h2>
          
          <textarea
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            placeholder="How was your day? Any triggers or observations..."
            className="w-full h-32 p-4 border border-gray-200 dark:border-gray-700 rounded-xl bg-gray-50 dark:bg-gray-900 text-gray-900 dark:text-white placeholder-gray-400 resize-none focus:ring-2 focus:ring-primary-500 focus:border-transparent"
          />

          {/* Summary */}
          <div className="mt-6 p-4 bg-gray-50 dark:bg-gray-900 rounded-xl">
            <h3 className="font-medium text-gray-900 dark:text-white mb-3">Entry Summary</h3>
            <div className="space-y-2 text-sm">
              <div className="flex justify-between">
                <span className="text-gray-500">Wellbeing</span>
                <span className="font-medium text-gray-900 dark:text-white">{wellbeing}/10</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-500">Symptoms</span>
                <span className="font-medium text-gray-900 dark:text-white">{selectedSymptoms.length}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-500">Treatments</span>
                <span className="font-medium text-gray-900 dark:text-white">{selectedTreatments.length}</span>
              </div>
            </div>
          </div>

          <div className="flex gap-3 mt-6">
            <button
              onClick={() => setStep(3)}
              className="flex-1 bg-gray-100 hover:bg-gray-200 dark:bg-gray-700 dark:hover:bg-gray-600 text-gray-700 dark:text-gray-300 font-medium py-3 px-6 rounded-xl transition-colors"
            >
              Back
            </button>
            <button
              onClick={handleSubmit}
              disabled={isSubmitting}
              className="flex-1 bg-primary-500 hover:bg-primary-600 disabled:bg-primary-300 text-white font-medium py-3 px-6 rounded-xl flex items-center justify-center gap-2 transition-colors"
            >
              {isSubmitting ? (
                <div className="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin" />
              ) : (
                <>
                  <Check className="w-5 h-5" />
                  Save Entry
                </>
              )}
            </button>
          </div>
        </section>
      )}
    </div>
  );
}
