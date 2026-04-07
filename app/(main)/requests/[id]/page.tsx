import Link from "next/link";
import { LayoutDashboard, ArrowLeft } from "lucide-react";

export default function RequestDetailsPage({ params }: { params: { id: string } }) {
  return (
    <div className="min-h-screen bg-slate-50 p-8">
      <div className="max-w-6xl mx-auto space-y-8">
        <header className="flex items-center justify-between pb-6 border-b border-slate-200">
          <div className="flex items-center gap-4">
            <Link href="/requests" className="p-2 hover:bg-slate-200 rounded-full transition-colors">
              <ArrowLeft className="w-5 h-5 text-slate-600" />
            </Link>
            <div className="flex items-center gap-3">
              <LayoutDashboard className="w-8 h-8 text-purple-600" />
              <h1 className="text-3xl font-bold text-slate-800">Request {params.id}</h1>
            </div>
          </div>
        </header>

        <div className="bg-white rounded-xl shadow-sm border border-slate-100 p-8">
           <p className="text-slate-600">Request information goes here.</p>
        </div>
      </div>
    </div>
  );
}
