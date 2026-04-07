import Link from "next/link";
import { LayoutDashboard, Users, ShoppingBag, MessageSquare, ArrowLeft } from "lucide-react";

export default function DashboardPage() {
  return (
    <div className="min-h-screen bg-slate-50 p-8">
      <div className="max-w-6xl mx-auto space-y-8">
        <header className="flex items-center justify-between bg-white p-6 rounded-2xl shadow-sm border border-slate-100">
          <div className="flex items-center gap-4">
            <div className="bg-blue-600 p-3 rounded-xl">
              <LayoutDashboard className="w-6 h-6 text-white" />
            </div>
            <div>
              <h1 className="text-2xl font-bold text-slate-800">Admin Dashboard</h1>
              <p className="text-slate-500">Welcome back to your Shopbridge control panel</p>
            </div>
          </div>
          <Link href="/" className="flex items-center gap-2 px-4 py-2 text-slate-600 hover:text-blue-600 font-medium transition-colors">
            <ArrowLeft className="w-4 h-4" /> Go to Storefront
          </Link>
        </header>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
          <DashboardCard title="Total Products" value="12" icon={<ShoppingBag />} href="/products" color="bg-emerald-500" />
          <DashboardCard title="Shoppers" value="45" icon={<Users />} href="/shoppers" color="bg-blue-500" />
          <DashboardCard title="Requests" value="8" icon={<LayoutDashboard />} href="/requests" color="bg-purple-500" />
          <DashboardCard title="Messages" value="3" icon={<MessageSquare />} href="/messages" color="bg-amber-500" />
        </div>
      </div>
    </div>
  );
}

function DashboardCard({ title, value, icon, href, color }: { title: string, value: string, icon: React.ReactNode, href: string, color: string }) {
  return (
    <Link href={href} className="group block">
      <div className="bg-white p-6 rounded-2xl shadow-sm border border-slate-100 hover:shadow-md hover:border-blue-200 transition-all">
        <div className="flex items-center justify-between mb-4">
          <div className={`p-3 rounded-xl text-white ${color} group-hover:scale-110 transition-transform`}>
            {icon}
          </div>
        </div>
        <h3 className="text-slate-500 font-medium mb-1">{title}</h3>
        <p className="text-3xl font-bold text-slate-800">{value}</p>
      </div>
    </Link>
  );
}
