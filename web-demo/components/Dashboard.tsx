'use client';

import { format, subDays, isToday, parseISO } from 'date-fns';
import { 
  Activity, 
  TrendingUp, 
  TrendingDown, 
  Minus,
  Calendar,
  Pill,
  AlertCircle
} from 'lucide-react';
import { LineChart, Line, XAxis, YAxis, ResponsiveContainer, Tooltip } from 'recharts';
import type { HealthEntryWithRelations } from '@/lib/types';

interface DashboardProps {
  entries: HealthEntryWithRelations[];
}

export default function Dashboard({ entries }: DashboardProps) {
  const todayEntry = entries.find((e) => {
    const entryDate = typeof e.date === 'string' ? parseISO(e.date) : e.date;
    return isToday(entryDate);
  });

  const weeklyEntries = entries.filter((e) => {
    const entryDate = typeof e.date === 'string' ? parseISO(e.date) : e.date;
    const weekAgo = subDays(new Date(), 7);
    return entryDate >= weekAgo;
  });

  const averageWellbeing = weeklyEntries.length > 0
    ? weeklyEntries.reduce((sum, e) => sum + e.overallWellbeing, 0) / weeklyEntries.length
    : 0;

  const chartData = [...Array(7)].map((_, i) => {
    const date = subDays(new Date(), 6 - i);
    const dateStr = format(date, 'yyyy-MM-dd');
    const entry = entries.find((e) => {
      const entryDateStr = typeof e.date === 'string' ? e.date.split('T')[0] : format(e.date, 'yyyy-MM-dd');
      return entryDateStr === dateStr;
    });
    return {
      date: format(date, 'EEE'),
      wellbeing: entry?.overallWellbeing || null,
      fullDate: format(date, 'MMM d'),
    };
  });

  const trend = weeklyEntries.length >= 2
    ? weeklyEntries[0].overallWellbeing - weeklyEntries[weeklyEntries.length - 1].overallWellbeing
    : 0;

  const recentSymptoms = entries
    .slice(0, 7)
    .flatMap((e) => e.symptoms)
    .reduce((acc, s) => {
      if (s.symptom) {
        const name = s.symptom.name;
        acc[name] = (acc[name] || 0) + 1;
      }
      return acc;
    }, {} as Record<string, number>);

  const topSymptoms = Object.entries(recentSymptoms)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 3);

  return (
    <div className="space-y-6">
      {/* Today's Summary */}
      <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
        <h2 className="text-lg font-semibold text-gray-900 dark:text-white mb-4 flex items-center gap-2">
          <Calendar className="w-5 h-5 text-primary-500" />
          Today's Summary
        </h2>
        
        {todayEntry ? (
          <div className="space-y-4">
            <div className="flex items-center justify-between">
              <span className="text-gray-600 dark:text-gray-400">Overall Wellbeing</span>
              <div className="flex items-center gap-2">
                <div className="w-32 h-2 bg-gray-200 dark:bg-gray-700 rounded-full overflow-hidden">
                  <div 
                    className="h-full bg-gradient-to-r from-primary-400 to-primary-600 rounded-full transition-all"
                    style={{ width: `${todayEntry.overallWellbeing * 10}%` }}
                  />
                </div>
                <span className="font-bold text-primary-600 dark:text-primary-400 w-8">
                  {todayEntry.overallWellbeing}
                </span>
              </div>
            </div>
            
            <div className="grid grid-cols-2 gap-4">
              <div className="bg-gray-50 dark:bg-gray-700/50 rounded-xl p-3">
                <div className="flex items-center gap-2 text-gray-600 dark:text-gray-400 text-sm mb-1">
                  <AlertCircle className="w-4 h-4" />
                  Symptoms
                </div>
                <p className="font-semibold text-gray-900 dark:text-white">
                  {todayEntry.symptoms.length || 'None logged'}
                </p>
              </div>
              <div className="bg-gray-50 dark:bg-gray-700/50 rounded-xl p-3">
                <div className="flex items-center gap-2 text-gray-600 dark:text-gray-400 text-sm mb-1">
                  <Pill className="w-4 h-4" />
                  Treatments
                </div>
                <p className="font-semibold text-gray-900 dark:text-white">
                  {todayEntry.treatments.length || 'None logged'}
                </p>
              </div>
            </div>
          </div>
        ) : (
          <div className="text-center py-8">
            <div className="w-16 h-16 bg-primary-100 dark:bg-primary-900/30 rounded-full flex items-center justify-center mx-auto mb-3">
              <Activity className="w-8 h-8 text-primary-500" />
            </div>
            <p className="text-gray-600 dark:text-gray-400 mb-2">No entry logged today</p>
            <p className="text-sm text-gray-500 dark:text-gray-500">
              Tap "Log Entry" to record how you're feeling
            </p>
          </div>
        )}
      </section>

      {/* Weekly Trend */}
      <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-white flex items-center gap-2">
            <Activity className="w-5 h-5 text-primary-500" />
            Weekly Trend
          </h2>
          <div className="flex items-center gap-1">
            {trend > 0 ? (
              <TrendingUp className="w-5 h-5 text-green-500" />
            ) : trend < 0 ? (
              <TrendingDown className="w-5 h-5 text-red-500" />
            ) : (
              <Minus className="w-5 h-5 text-gray-400" />
            )}
            <span className={`text-sm font-medium ${
              trend > 0 ? 'text-green-500' : trend < 0 ? 'text-red-500' : 'text-gray-400'
            }`}>
              {trend > 0 ? '+' : ''}{trend.toFixed(1)}
            </span>
          </div>
        </div>

        <div className="h-40">
          <ResponsiveContainer width="100%" height="100%">
            <LineChart data={chartData}>
              <XAxis 
                dataKey="date" 
                axisLine={false} 
                tickLine={false}
                tick={{ fontSize: 12, fill: '#9ca3af' }}
              />
              <YAxis 
                domain={[0, 10]} 
                hide 
              />
              <Tooltip 
                content={({ active, payload }) => {
                  if (active && payload?.[0]) {
                    const data = payload[0].payload;
                    return (
                      <div className="bg-white dark:bg-gray-800 shadow-lg rounded-lg px-3 py-2 border border-gray-200 dark:border-gray-700">
                        <p className="text-xs text-gray-500">{data.fullDate}</p>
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
                strokeWidth={3}
                dot={{ fill: '#14b8a6', strokeWidth: 0, r: 4 }}
                activeDot={{ r: 6, fill: '#0d9488' }}
                connectNulls
              />
            </LineChart>
          </ResponsiveContainer>
        </div>

        <div className="flex justify-between mt-4 pt-4 border-t border-gray-100 dark:border-gray-700">
          <div>
            <p className="text-sm text-gray-500 dark:text-gray-400">7-day average</p>
            <p className="text-2xl font-bold text-gray-900 dark:text-white">
              {averageWellbeing.toFixed(1)}
            </p>
          </div>
          <div className="text-right">
            <p className="text-sm text-gray-500 dark:text-gray-400">Entries this week</p>
            <p className="text-2xl font-bold text-gray-900 dark:text-white">
              {weeklyEntries.length}
            </p>
          </div>
        </div>
      </section>

      {/* Top Symptoms */}
      {topSymptoms.length > 0 && (
        <section className="bg-white dark:bg-gray-800 rounded-2xl p-6 shadow-sm border border-gray-100 dark:border-gray-700">
          <h2 className="text-lg font-semibold text-gray-900 dark:text-white mb-4 flex items-center gap-2">
            <AlertCircle className="w-5 h-5 text-primary-500" />
            Most Common Symptoms (7 days)
          </h2>
          <div className="space-y-3">
            {topSymptoms.map(([name, count]) => (
              <div key={name} className="flex items-center justify-between">
                <span className="text-gray-700 dark:text-gray-300">{name}</span>
                <div className="flex items-center gap-2">
                  <div className="w-24 h-2 bg-gray-200 dark:bg-gray-700 rounded-full overflow-hidden">
                    <div 
                      className="h-full bg-orange-400 rounded-full"
                      style={{ width: `${(count / 7) * 100}%` }}
                    />
                  </div>
                  <span className="text-sm text-gray-500 w-12">{count}x</span>
                </div>
              </div>
            ))}
          </div>
        </section>
      )}
    </div>
  );
}
