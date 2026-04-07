import Link from "next/link";
import { LayoutDashboard, ArrowLeft } from "lucide-react";

export default function RequestsPage() {
  return (
    <div className="min-h-screen bg-slate-50 p-8">
      <div className="max-w-6xl mx-auto space-y-8">
        <header className="flex items-center justify-between pb-6 border-b border-slate-200">
          <div className="flex items-center gap-4">
            <Link href="/dashboard" className="p-2 hover:bg-slate-200 rounded-full transition-colors">
              <ArrowLeft className="w-5 h-5 text-slate-600" />
            </Link>
            <div className="flex items-center gap-3">
              <LayoutDashboard className="w-8 h-8 text-purple-600" />
              <h1 className="text-3xl font-bold text-slate-800">Requests</h1>
            </div>
          </div>
          <Link href="/requests/new" className="bg-purple-600 hover:bg-purple-700 text-white px-6 py-2 rounded-lg font-medium shadow-sm transition-all">
            New Request
          </Link>
        </header>

        <div className="bg-white rounded-xl shadow-sm border border-slate-100 p-12 text-center">
          <LayoutDashboard className="w-16 h-16 text-slate-300 mx-auto mb-4" />
          <h2 className="text-xl font-semibold text-slate-700 mb-2">No requests yet</h2>
          <p className="text-slate-500 max-w-md mx-auto">Create a new request to get started.</p>
        </div>
      </div>
    </div>
  );
}
