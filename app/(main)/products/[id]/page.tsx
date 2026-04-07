import Link from "next/link";
import { Package, ArrowLeft } from "lucide-react";

export default function ProductDetailsPage({ params }: { params: { id: string } }) {
  return (
    <div className="min-h-screen bg-slate-50 p-8">
      <div className="max-w-6xl mx-auto space-y-8">
        <header className="flex items-center justify-between pb-6 border-b border-slate-200">
          <div className="flex items-center gap-4">
            <Link href="/products" className="p-2 hover:bg-slate-200 rounded-full transition-colors">
              <ArrowLeft className="w-5 h-5 text-slate-600" />
            </Link>
            <div className="flex items-center gap-3">
              <Package className="w-8 h-8 text-emerald-600" />
              <h1 className="text-3xl font-bold text-slate-800">Product Details {params.id}</h1>
            </div>
          </div>
        </header>

        <div className="bg-white rounded-xl shadow-sm border border-slate-100 p-8">
           <p className="text-slate-600">Product details goes here.</p>
        </div>
      </div>
    </div>
  );
}
