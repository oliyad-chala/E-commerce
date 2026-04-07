import Link from "next/link";
import { CopyPlus, ArrowLeft } from "lucide-react";

export default function NewRequestPage() {
  return (
    <div className="min-h-screen bg-slate-50 p-8">
      <div className="max-w-3xl mx-auto space-y-8">
        <header className="flex items-center justify-between pb-6 border-b border-slate-200">
          <div className="flex items-center gap-4">
            <Link href="/requests" className="p-2 hover:bg-slate-200 rounded-full transition-colors">
              <ArrowLeft className="w-5 h-5 text-slate-600" />
            </Link>
            <div className="flex items-center gap-3">
              <CopyPlus className="w-8 h-8 text-purple-600" />
              <h1 className="text-3xl font-bold text-slate-800">Create Request</h1>
            </div>
          </div>
        </header>

        <div className="bg-white rounded-xl shadow-sm border border-slate-100 p-8">
          <form className="space-y-6">
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1">Request Title</label>
              <input type="text" className="w-full px-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-purple-500 outline-none transition-all" placeholder="Enter request title" />
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1">Description</label>
              <textarea className="w-full px-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-purple-500 outline-none transition-all h-32" placeholder="Describe your request..." />
            </div>
            <button type="button" className="w-full bg-purple-600 text-white font-semibold py-3 rounded-lg hover:bg-purple-700 transition-colors shadow-sm">
              Submit Request
            </button>
          </form>
        </div>
      </div>
    </div>
  );
}
