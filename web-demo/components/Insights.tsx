'use client';

import { useMemo } from 'react';
import { format, subDays, parseISO } from 'date-fns';
import { 
  TrendingUp, 
  TrendingDown, 
  Activity,
  AlertCircle,
  Pill,
  Calendar,
  Target
} from 'lucide-react';
import { 
  LineChart, 
  Line, 
  BarChart, 
  Bar, 
  XAxis, 
  YAxis, 
  ResponsiveContainer, 
  Tooltip,
  Cell
} from 'recharts';
import type { HealthEntryWithRelations } from '@/lib/types';

interface InsightsProps {
  entries: HealthEntryWithRelations[];
}

export default function Insights({ entries }: InsightsProps) {
  const stats = useMemo(() => {
    const last30Days = entries.filter((e) => {
      const entryDate = typeof e.date === 'string' ? parseISO(e.date) : e.date;
      const thirtyDaysAgo = subDays(new Date(), 30);
      return entryDate >= thirtyDaysAgo;
    });

    const avgWellbeing = last30Days.length > 0
      ? last30Days.reduce((sum, e) => sum + e.overallWellbeing, 0) / last30Days.length
      : 0;

    const totalSymptoms = last30Days.reduce((sum, e) => sum + e.symptoms.length, 0);
    const totalTreatments = last30Days.reduce((sum, e) => sum + e.treatments.length, 0);

    const symptomCounts: Record<string, number> = {};
    const treatmentCounts: Record<string, { count: number; totalEffectiveness: number }> = {};

    last30Days.forEach((entry) => {
      entry.symptoms.forEach((s) => {
        const name = s.symptom?.name || 'Unknown';
        symptomCounts[name] = (symptomCounts[name] || 0) + 1;
      });

      entry.treatments.forEach((t) => {
        const name = t.treatment?.name || 'Unknown';
        if (!treatmentCounts[name]) {
          treatmentCounts[name] = { count: 0, totalEffectiveness: 0 };
        }
        treatmentCounts[name].count++;
        if (t.effectiveness) {
          treatmentCounts[name].totalEffectiveness += t.effectiveness;
        }
      });
    });

    return {
      avgWellbeing,
      totalSymptoms,
      totalTreatments,
      entriesCount: last30Days.length,
      symptomCounts,
      treatmentCounts,
    };
  }, [entries]);

  const wellbeingTrend = useMemo(() => {
    return [...Array(14)].map((_, i) => {
      const date = subDays(new Date(), 13 - i);
      const dateStr = format(date, 'yyyy-MM-dd');
      const entry = entries.find((e) => {
        const entryDateStr = typeof e.date === 'string' ? e.date.split('T')[0] : format(e.date, 'yyyy-MM-dd');
        return entryDateStr === dateStr;
      });
      return {
        date: format(date, 'MMM d'),
        shortDate: format(date, 'd'),
        wellbeing: entry?.overallWellbeing || null,
      };
    });
  }, [entries]);

  const symptomData = useMemo(() => {
    return Object.entries(stats.symptomCounts)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 5)
      .map(([name, count]) => ({ name, count }));
  }, [stats.symptomCounts]);

  const treatmentData = useMemo(() => {
    return Object.entries(stats.treatmentCounts)
      .map(([name, data]) => ({
        name,
        count: data.count,
        avgEffectiveness: data.totalEffectiveness > 0 
          ? (data.totalEffectiveness / data.count).toFixed(1)
          : 'N/A',
      }))
      .sort((a, b) => b.count - a.count)
      .slice(0, 5);
  }, [stats.treatmentCounts]);

  const colors = ['#14b8a6', '#0d9488', '#0f766e', '#115e59', '#134e4a'];

  return (
    <div className="space-y-6">
      {/* Stats Overview */}
      <section className="grid grid-cols-2 gap-4">
        <div className="bg-white dark:bg-gray-800 rounded-2xl p-4 shadow-sm border border-gray-100 dark:border-gray-700">
          <div className="flex items-center gap-2 text-gray-500 dark:text-gray-400 text-sm mb-1">
            <Activity className="w-4 h-4" />
            Avg. Wellbeing
          </div>
          <p className="text-2xl font-bold text-primary-600 dark:text-primary-400">
            {stats.avgWellbeing.toFixed(1)}
          </p>
          <p className="text-xs text-gray-500 mt-1">Last 30 days</p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-2xl p-4 shadow-sm border border-gray-100 dark:border-gray-700">
          <div className="flex items-center gap-2 text-gray-500 dark:text-gray-400 text-sm mb-1">
            <Calendar className="w-4 h-4" />
            Entries
          </div>
          <p className="text-2xl font-bold text-gray-900 dark:text-white">
            {stats.entriesCount}
          </p>
          <p className="text-xs text-gray-500 mt-1">Last 30 days</p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-2xl p-4 shadow-sm border border-gray-100 dark:border-gray-700">
          <div className="flex items-center gap-2 text-gray-500 dark:text-gray-400 text-sm mb-1">
            <AlertCircle className="w-4 h-4" />
            Symptoms
          </div>
          <p className="text-2xl font-bold text-orange-500">
            {stats.totalSymptoms}
          </p>
          <p className="text-xs text-gray-500 mt-1">Total logged</p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-2xl p-4 shadow-sm border border-gray-100 dark:border-gray-700">
          <div className="flex items-center gap-2 text-gray-500 dark:text-gray-400 text-sm mb-1">
            <Pill className="w-4 h-4" />
            Treatments
          </div>
          <p className="text-2xl font-bold text-blue-500">
            {stats.totalTreatments}
          </p>
          <p className="text-xs text-gray-500 mt-1">Total logged</p>
        </div>
      </section>

      {/* Wellbeing Trend */}
      <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
        <h2 className="text-lg font-semibold text-gray-900 dark:text-white mb-4 flex items-center gap-2">
          <TrendingUp className="w-5 h-5 text-primary-500" />
          14-Day Wellbeing Trend
        </h2>
        
        <div className="h-48">
          <ResponsiveContainer width="100%" height="100%">
            <LineChart data={wellbeingTrend}>
              <XAxis 
                dataKey="shortDate" 
                axisLine={false} 
                tickLine={false}
                tick={{ fontSize: 11, fill: '#9ca3af' }}
                interval={1}
              />
              <YAxis 
                domain={[0, 10]} 
                axisLine={false}
                tickLine={false}
                tick={{ fontSize: 11, fill: '#9ca3af' }}
                width={25}
              />
              <Tooltip 
                content={({ active, payload }) => {
                  if (active && payload?.[0]) {
                    const data = payload[0].payload;
                    return (
                      <div className="bg-white dark:bg-gray-800 shadow-lg rounded-lg px-3 py-2 border border-gray-200 dark:border-gray-700">
                        <p className="text-xs text-gray-500">{data.date}</p>
                        <p className="font-semibold text-primary-600">
                          {data.wellbeing !== null ? `${data.wellbeing}/10` : 'No data'}
                        </p>
                      </div>
                    );
                  }
                  return null;
                }}
              />
              <Line 
                type="monotone" 
                dataKey="wellbeing" 
                stroke="#14b8a6" 
                strokeWidth={2}
                dot={{ fill: '#14b8a6', strokeWidth: 0, r: 3 }}
                activeDot={{ r: 5, fill: '#0d9488' }}
                connectNulls
              />
            </LineChart>
          </ResponsiveContainer>
        </div>
      </section>

      {/* Top Symptoms */}
      {symptomData.length > 0 && (
        <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-white mb-4 flex items-center gap-2">
            <AlertCircle className="w-5 h-5 text-orange-500" />
            Top Symptoms (30 days)
          </h2>
          
          <div className="h-48">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={symptomData} layout="vertical">
                <XAxis type="number" hide />
                <YAxis 
                  dataKey="name" 
                  type="category" 
                  axisLine={false}
                  tickLine={false}
                  tick={{ fontSize: 12, fill: '#6b7280' }}
                  width={100}
                />
                <Tooltip 
                  content={({ active, payload }) => {
                    if (active && payload?.[0]) {
                      return (
                        <div className="bg-white dark:bg-gray-800 shadow-lg rounded-lg px-3 py-2 border border-gray-200 dark:border-gray-700">
                          <p className="font-semibold text-orange-500">
                            {payload[0].value} occurrences
                          </p>
                        </div>
                      );
                    }
                    return null;
                  }}
                />
                <Bar dataKey="count" radius={[0, 4, 4, 0]}>
                  {symptomData.map((_, index) => (
                    <Cell key={`cell-${index}`} fill={`hsl(30, 85%, ${55 + index * 5}%)`} />
                  ))}
                </Bar>
              </BarChart>
            </ResponsiveContainer>
          </div>
        </section>
      )}

      {/* Treatment Effectiveness */}
      {treatmentData.length > 0 && (
        <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-white mb-4 flex items-center gap-2">
            <Target className="w-5 h-5 text-blue-500" />
            Treatment Usage (30 days)
          </h2>
          
          <div className="space-y-4">
            {treatmentData.map((treatment, index) => (
              <div key={treatment.name} className="flex items-center justify-between">
                <div className="flex-1">
                  <div className="flex items-center justify-between mb-1">
                    <span className="text-sm font-medium text-gray-700 dark:text-gray-300">
                      {treatment.name}
                    </span>
                    <span className="text-xs text-gray-500">
                      {treatment.count}x used
                    </span>
                  </div>
                  <div className="w-full h-2 bg-gray-200 dark:bg-gray-700 rounded-full overflow-hidden">
                    <div 
                      className="h-full rounded-full transition-all"
                      style={{ 
                        width: `${(treatment.count / treatmentData[0].count) * 100}%`,
                        backgroundColor: colors[index % colors.length]
                      }}
                    />
                  </div>
                </div>
                {treatment.avgEffectiveness !== 'N/A' && (
                  <div className="ml-4 text-right">
                    <span className="text-xs text-gray-500">Avg. Eff.</span>
                    <p className="text-sm font-semibold text-green-500">{treatment.avgEffectiveness}/10</p>
                  </div>
                )}
              </div>
            ))}
          </div>
        </section>
      )}

      {/* No Data State */}
      {entries.length === 0 && (
        <section className="bg-white dark:bg-gray-800 rounded-2xl p-8 shadow-sm border border-gray-100 dark:border-gray-700 text-center">
          <div className="w-16 h-16 bg-gray-100 dark:bg-gray-700 rounded-full flex items-center justify-center mx-auto mb-4">
            <Activity className="w-8 h-8 text-gray-400" />
          </div>
          <h3 className="text-lg font-semibold text-gray-900 dark:text-white mb-2">
            No Data Yet
          </h3>
          <p className="text-gray-500 dark:text-gray-400">
            Start logging your health entries to see insights and trends here.
          </p>
        </section>
      )}
    </div>
  );
}
