import Link from "next/link";
import { Users, ArrowLeft } from "lucide-react";

export default function ShoppersPage() {
  return (
    <div className="min-h-screen bg-slate-50 p-8">
      <div className="max-w-6xl mx-auto space-y-8">
        <header className="flex items-center justify-between pb-6 border-b border-slate-200">
          <div className="flex items-center gap-4">
            <Link href="/dashboard" className="p-2 hover:bg-slate-200 rounded-full transition-colors">
              <ArrowLeft className="w-5 h-5 text-slate-600" />
            </Link>
            <div className="flex items-center gap-3">
              <Users className="w-8 h-8 text-blue-600" />
              <h1 className="text-3xl font-bold text-slate-800">Shoppers</h1>
            </div>
          </div>
        </header>

        <div className="bg-white rounded-xl shadow-sm border border-slate-100 p-12 text-center">
          <Users className="w-16 h-16 text-slate-300 mx-auto mb-4" />
          <h2 className="text-xl font-semibold text-slate-700 mb-2">No shoppers found</h2>
          <p className="text-slate-500 max-w-md mx-auto">Your system was reset. New shoppers will appear here when they register.</p>
        </div>
      </div>
    </div>
  );
}
