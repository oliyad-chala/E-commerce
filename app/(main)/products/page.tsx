import Link from "next/link";
import { Package, ArrowLeft } from "lucide-react";

export default function ProductsPage() {
  return (
    <div className="min-h-screen bg-slate-50 p-8">
      <div className="max-w-6xl mx-auto space-y-8">
        <header className="flex items-center justify-between pb-6 border-b border-slate-200">
          <div className="flex items-center gap-4">
            <Link href="/dashboard" className="p-2 hover:bg-slate-200 rounded-full transition-colors">
              <ArrowLeft className="w-5 h-5 text-slate-600" />
            </Link>
            <div className="flex items-center gap-3">
              <Package className="w-8 h-8 text-emerald-600" />
              <h1 className="text-3xl font-bold text-slate-800">Products</h1>
            </div>
          </div>
          <button className="bg-emerald-600 hover:bg-emerald-700 text-white px-6 py-2 rounded-lg font-medium shadow-sm transition-all">
            Add Product
          </button>
        </header>

        <div className="bg-white rounded-xl shadow-sm border border-slate-100 p-12 text-center">
          <Package className="w-16 h-16 text-slate-300 mx-auto mb-4" />
          <h2 className="text-xl font-semibold text-slate-700 mb-2">No products found</h2>
          <p className="text-slate-500 max-w-md mx-auto">Your products list was reset. Add some new products to see them here.</p>
        </div>
      </div>
    </div>
  );
}
