import './globals.css'
import { ReactNode } from 'react'

export const metadata = {
  title: 'Omnichannel Banking Admin',
}

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body className="bg-gray-100 flex h-screen text-gray-900">
        <aside className="w-64 bg-slate-900 text-white p-6">
          <h2 className="text-2xl font-bold mb-8">OmniBank AI</h2>
          <nav className="flex flex-col gap-4">
            <a href="/" className="hover:text-blue-400">Dashboard</a>
            <a href="/sessions" className="hover:text-blue-400">Live Sessions</a>
            <a href="/fraud" className="hover:text-blue-400">Fraud Center</a>
            <a href="/agents" className="hover:text-blue-400">Agent Console</a>
          </nav>
        </aside>
        <main className="flex-1 overflow-auto p-8 border-l border-gray-200">
          {children}
        </main>
      </body>
    </html>
  )
}
