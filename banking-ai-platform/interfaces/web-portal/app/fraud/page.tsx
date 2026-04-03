'use client'
import React from 'react'

export default function FraudCommandCenter() {
    return (
        <div>
            <h1 className="text-3xl font-bold mb-6 text-red-600">Fraud Command Center</h1>
            <div className="bg-white rounded shadow p-6 border-l-4 border-red-500 mb-4">
               <div className="flex justify-between items-start">
                   <div>
                       <h2 className="text-xl font-semibold mb-2">TXN-902341 (Suspicious Transfer)</h2>
                       <p className="text-gray-600 mb-1">Customer ID: CUST_8832</p>
                       <p className="text-gray-600 mb-1">Amount: <span className="font-bold">₹5,00,000</span></p>
                       <p className="text-gray-600 mt-4 text-sm font-medium">Triggered Rules (XAI):</p>
                       <ul className="list-disc pl-5 text-sm text-gray-700 mt-2">
                           <li>Impossible travel detected (Location Anomaly)</li>
                           <li>Amount severely deviates from 90-day history</li>
                       </ul>
                   </div>
                   <div className="flex flex-col gap-3">
                       <button className="bg-red-600 text-white px-4 py-2 rounded shadow hover:bg-red-700">HARD BLOCK</button>
                       <button className="bg-yellow-500 text-white px-4 py-2 rounded shadow hover:bg-yellow-600">REQUIRE OTP</button>
                       <button className="bg-gray-200 text-gray-800 px-4 py-2 rounded shadow hover:bg-gray-300">IGNORE</button>
                   </div>
               </div>
            </div>
        </div>
    )
}
