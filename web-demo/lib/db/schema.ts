import { sqliteTable, text, integer, real } from 'drizzle-orm/sqlite-core';

export const healthEntries = sqliteTable('health_entries', {
  id: text('id').primaryKey(),
  date: text('date').notNull(),
  overallWellbeing: integer('overall_wellbeing').notNull(),
  notes: text('notes').default(''),
  createdAt: text('created_at').notNull(),
  updatedAt: text('updated_at').notNull(),
});

export const symptomEntries = sqliteTable('symptom_entries', {
  id: text('id').primaryKey(),
  entryId: text('entry_id').notNull().references(() => healthEntries.id, { onDelete: 'cascade' }),
  symptomId: text('symptom_id').notNull().references(() => symptoms.id),
  severity: integer('severity').notNull(),
  triggers: text('triggers').default('[]'),
});

export const treatmentEntries = sqliteTable('treatment_entries', {
  id: text('id').primaryKey(),
  entryId: text('entry_id').notNull().references(() => healthEntries.id, { onDelete: 'cascade' }),
  treatmentId: text('treatment_id').notNull().references(() => treatments.id),
  dosage: text('dosage'),
  effectiveness: integer('effectiveness'),
  takenAt: text('taken_at').notNull(),
});

export const hroResponses = sqliteTable('hro_responses', {
  id: text('id').primaryKey(),
  entryId: text('entry_id').notNull().references(() => healthEntries.id, { onDelete: 'cascade' }),
  questionId: text('question_id').notNull().references(() => hroQuestions.id),
  selectedOptionIndex: integer('selected_option_index').notNull(),
  answeredAt: text('answered_at').notNull(),
});

export const symptoms = sqliteTable('symptoms', {
  id: text('id').primaryKey(),
  name: text('name').notNull(),
  category: text('category').notNull(),
  icon: text('icon').notNull(),
  isCustom: integer('is_custom', { mode: 'boolean' }).default(false),
});

export const treatments = sqliteTable('treatments', {
  id: text('id').primaryKey(),
  name: text('name').notNull(),
  category: text('category').notNull(),
  icon: text('icon').notNull(),
  defaultDosage: text('default_dosage'),
  isCustom: integer('is_custom', { mode: 'boolean' }).default(false),
});

export const hroQuestions = sqliteTable('hro_questions', {
  id: text('id').primaryKey(),
  text: text('text').notNull(),
  options: text('options').notNull(),
  category: text('category').notNull(),
  isActive: integer('is_active', { mode: 'boolean' }).default(true),
  order: integer('order').notNull(),
});

export type HealthEntry = typeof healthEntries.$inferSelect;
export type NewHealthEntry = typeof healthEntries.$inferInsert;
export type Symptom = typeof symptoms.$inferSelect;
export type Treatment = typeof treatments.$inferSelect;
export type HROQuestion = typeof hroQuestions.$inferSelect;
