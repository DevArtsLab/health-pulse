"use client"

import { useState, useEffect } from "react"
import {
  LayoutDashboard,
  PlusCircle,
  LineChart,
  Heart,
  Loader2,
} from "lucide-react"
import Dashboard from "@/components/Dashboard"
import LogEntry from "@/components/LogEntry"
import Insights from "@/components/Insights"
import { ThemeToggle } from "@/components/ThemeToggle"
import type { HealthEntryWithRelations, Symptom, Treatment } from "@/lib/types"

type Tab = "dashboard" | "log" | "insights"

export default function Home() {
  const [activeTab, setActiveTab] = useState<Tab>("dashboard")
  const [entries, setEntries] = useState<HealthEntryWithRelations[]>([])
  const [symptoms, setSymptoms] = useState<Symptom[]>([])
  const [treatments, setTreatments] = useState<Treatment[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    void fetchData()
  }, [])

  const fetchData = async () => {
    try {
      const [entriesRes, symptomsRes, treatmentsRes] = await Promise.all([
        fetch("/api/entries"),
        fetch("/api/symptoms"),
        fetch("/api/treatments"),
      ])

      const [entriesData, symptomsData, treatmentsData] = await Promise.all([
        entriesRes.json(),
        symptomsRes.json(),
        treatmentsRes.json(),
      ])

      setEntries(entriesData)
      setSymptoms(symptomsData)
      setTreatments(treatmentsData)
    } catch (error) {
      console.error("Failed to fetch data:", error)
    } finally {
      setLoading(false)
    }
  }

  const addEntry = async (
    entry: Omit<HealthEntryWithRelations, "id" | "createdAt" | "updatedAt">,
  ) => {
    try {
      const res = await fetch("/api/entries", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(entry),
      })
      const newEntry = await res.json()
      setEntries((prev) => [newEntry, ...prev])
      setActiveTab("dashboard")
    } catch (error) {
      console.error("Failed to add entry:", error)
    }
  }

  const renderContent = () => {
    if (loading) {
      return (
        <div className="flex flex-col items-center justify-center h-64 gap-4">
          <Loader2 className="w-12 h-12 text-primary-600 animate-spin" />
          <p className="text-sm text-gray-500 dark:text-gray-400">
            Loading your health data...
          </p>
        </div>
      )
    }

    switch (activeTab) {
      case "dashboard":
        return <Dashboard entries={entries} />
      case "log":
        return (
          <LogEntry
            symptoms={symptoms}
            treatments={treatments}
            onSubmit={addEntry}
          />
        )
      case "insights":
        return <Insights entries={entries} />
      default:
        return <Dashboard entries={entries} />
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      <header className="bg-white dark:bg-gray-800 shadow-sm border-b border-gray-200 dark:border-gray-700">
        <div className="max-w-4xl mx-auto px-4 py-4">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 bg-gradient-to-br from-primary-400 to-primary-600 rounded-xl flex items-center justify-center shadow-lg shadow-primary-500/25">
                <Heart className="w-5 h-5 text-white" fill="white" />
              </div>
              <div>
                <h1 className="text-xl font-bold text-gray-900 dark:text-white">
                  HealthPulse
                </h1>
                <p className="text-xs text-gray-500 dark:text-gray-400">
                  Personal Health Tracking
                </p>
              </div>
            </div>
            <ThemeToggle />
          </div>
        </div>
      </header>

      <main className="max-w-4xl mx-auto px-4 py-6 pb-24">
        {renderContent()}
      </main>

      <nav className="fixed bottom-0 left-0 right-0 bg-white dark:bg-gray-800 border-t border-gray-200 dark:border-gray-700 safe-area-pb">
        <div className="max-w-4xl mx-auto px-4">
          <div className="flex justify-around py-2">
            <NavButton
              icon={<LayoutDashboard className="w-5 h-5" />}
              label="Dashboard"
              isActive={activeTab === "dashboard"}
              onClick={() => setActiveTab("dashboard")}
            />
            <NavButton
              icon={<PlusCircle className="w-5 h-5" />}
              label="Log Entry"
              isActive={activeTab === "log"}
              onClick={() => setActiveTab("log")}
            />
            <NavButton
              icon={<LineChart className="w-5 h-5" />}
              label="Insights"
              isActive={activeTab === "insights"}
              onClick={() => setActiveTab("insights")}
            />
          </div>
        </div>
      </nav>
    </div>
  )
}

interface NavButtonProps {
  icon: React.ReactNode
  label: string
  isActive: boolean
  onClick: () => void
}

function NavButton({ icon, label, isActive, onClick }: NavButtonProps) {
  return (
    <button
      onClick={onClick}
      className={`flex flex-col items-center gap-1 px-6 py-2 rounded-xl transition-all ${
        isActive
          ? "text-primary-600 dark:text-primary-400 bg-primary-50 dark:bg-primary-900/30"
          : "text-gray-500 dark:text-gray-400 hover:text-gray-700 dark:hover:text-gray-300"
      }`}
    >
      {icon}
      <span className="text-xs font-medium">{label}</span>
    </button>
  )
}
