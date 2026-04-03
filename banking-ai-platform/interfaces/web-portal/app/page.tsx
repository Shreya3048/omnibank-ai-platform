'use client'
import React from 'react'

export default function DashboardPage() {
  return (
    <div>
      <h1 className="text-3xl font-bold mb-6">Real-time Operations Center</h1>
      <div className="grid grid-cols-3 gap-6 mb-8">
         <div className="bg-white p-6 rounded shadow">
             <h3 className="text-gray-500 text-sm">Active Sessions</h3>
             <p className="text-4xl font-semibold text-blue-600 mt-2">1,245</p>
         </div>
         <div className="bg-white p-6 rounded shadow">
             <h3 className="text-gray-500 text-sm">Escalation Rate</h3>
             <p className="text-4xl font-semibold text-red-500 mt-2">4.2%</p>
         </div>
         <div className="bg-white p-6 rounded shadow">
             <h3 className="text-gray-500 text-sm">Fraud Blocks Today</h3>
             <p className="text-4xl font-semibold text-orange-500 mt-2">89</p>
         </div>
      </div>
      <div className="bg-white p-6 rounded shadow h-96 flex items-center justify-center">
         <p className="text-gray-400">[ Chart Area: AI Session Traffic and Intent Distribution ]</p>
      </div>
    </div>
  )
}
