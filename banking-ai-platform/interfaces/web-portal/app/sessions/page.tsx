'use client'
import React, { useState } from 'react'

export default function SessionsPage() {
    const [sessions, setSessions] = useState([
        { id: 'sess_991', channel: 'kiosk', intent: 'balance_enquiry', emotion: 'calm' },
        { id: 'sess_992', channel: 'ivr', intent: 'card_block', emotion: 'panic' }
    ]);

    return (
        <div>
            <h1 className="text-3xl font-bold mb-6">Session Monitor</h1>
            <div className="bg-white rounded shadow overflow-hidden">
                <table className="w-full text-left border-collapse">
                    <thead className="bg-gray-50 border-b">
                        <tr>
                            <th className="p-4">Session ID</th>
                            <th className="p-4">Channel</th>
                            <th className="p-4">Intent</th>
                            <th className="p-4">Emotion</th>
                            <th className="p-4">Action</th>
                        </tr>
                    </thead>
                    <tbody className="divide-y">
                        {sessions.map(s => (
                            <tr key={s.id} className="hover:bg-blue-50">
                                <td className="p-4 text-sm">{s.id}</td>
                                <td className="p-4"><span className="px-2 py-1 bg-gray-100 rounded text-xs uppercase">{s.channel}</span></td>
                                <td className="p-4 text-sm">{s.intent}</td>
                                <td className="p-4">
                                    <span className={`px-2 py-1 rounded text-xs ${s.emotion === 'panic' ? 'bg-red-100 text-red-600' : 'bg-green-100 text-green-600'}`}>
                                        {s.emotion}
                                    </span>
                                </td>
                                <td className="p-4"><button className="text-blue-600 text-sm hover:underline">View Transcript</button></td>
                            </tr>
                        ))}
                    </tbody>
                </table>
            </div>
        </div>
    )
}
