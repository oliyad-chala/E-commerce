export type UserRole = "buyer" | "shopper" | "admin";
export type VerificationStatus = "pending" | "approved" | "rejected" | "unverified";
export type OrderStatus = "pending" | "confirmed" | "shipped" | "delivered" | "completed" | "cancelled" | "disputed";
export type RequestStatus = "open" | "offered" | "accepted" | "completed" | "cancelled";
export type ProductSource = "aliexpress" | "shein" | "amazon" | "local" | "other";
export type ImportSource = "aliexpress" | "shein" | "amazon" | "local";

export interface Profile {
  id: string;
  email: string;
  full_name: string | null;
  avatar_url: string | null;
  phone: string | null;
  city: string | null;
  region: string | null;
  country: string | null;
  role: UserRole;
  trust_score: number;
  completed_orders: number;
  bio: string | null;
  created_at: string;
  updated_at: string;
}

export interface ShopperProfile {
  id: string;
  user_id: string;
  import_sources: ImportSource[];
  categories: string[];
  business_name: string | null;
  bio: string | null;
  gallery_urls: string[];
  verification_status: VerificationStatus;
  id_document_url: string | null;
  response_time: string;
  whatsapp: string | null;
  instagram: string | null;
  is_active: boolean;
  created_at: string;
  updated_at: string;
  profile?: Profile;
}

export interface Category {
  id: string;
  name: string;
  slug: string;
  icon: string | null;
  description: string | null;
  created_at: string;
}

export interface Product {
  id: string;
  shopper_id: string;
  title: string;
  description: string | null;
  price: number;
  currency: string;
  category_id: string | null;
  images: string[];
  source: ProductSource;
  city: string | null;
  region: string | null;
  country: string | null;
  is_available: boolean;
  condition: "new" | "used" | "refurbished";
  tags: string[];
  views: number;
  created_at: string;
  updated_at: string;
  category?: Category;
  shopper?: Profile;
  shopper_profile?: ShopperProfile;
}

export interface Request {
  id: string;
  buyer_id: string;
  target_shopper_id: string | null;
  title: string;
  description: string | null;
  product_link: string | null;
  category_id: string | null;
  budget_min: number | null;
  budget_max: number | null;
  currency: string;
  status: RequestStatus;
  city: string | null;
  region: string | null;
  deadline: string | null;
  source_preference: string | null;
  created_at: string;
  updated_at: string;
  category?: Category;
  buyer?: Profile;
  offers?: RequestOffer[];
}

export interface RequestOffer {
  id: string;
  request_id: string;
  shopper_id: string;
  price: number;
  currency: string;
  delivery_days: number | null;
  notes: string | null;
  status: "pending" | "accepted" | "rejected";
  created_at: string;
  shopper?: Profile;
  shopper_profile?: ShopperProfile;
}

export interface Order {
  id: string;
  buyer_id: string;
  shopper_id: string;
  product_id: string | null;
  request_id: string | null;
  offer_id: string | null;
  title: string;
  amount: number;
  currency: string;
  status: OrderStatus;
  payment_method: string;
  payment_status: string;
  notes: string | null;
  delivery_address: string | null;
  estimated_delivery: string | null;
  created_at: string;
  updated_at: string;
  buyer?: Profile;
  shopper?: Profile;
  product?: Product;
}

export interface Review {
  id: string;
  reviewer_id: string;
  reviewed_id: string;
  order_id: string | null;
  rating: number;
  comment: string | null;
  created_at: string;
  reviewer?: Profile;
}

export interface Message {
  id: string;
  sender_id: string;
  receiver_id: string;
  order_id: string | null;
  request_id: string | null;
  content: string;
  is_read: boolean;
  created_at: string;
  sender?: Profile;
  receiver?: Profile;
}

export interface Verification {
  id: string;
  user_id: string;
  document_url: string;
  document_type: string;
  status: "pending" | "approved" | "rejected";
  admin_notes: string | null;
  reviewed_by: string | null;
  reviewed_at: string | null;
  created_at: string;
  user?: Profile;
}

export interface FilterState {
  search: string;
  category: string;
  source: string;
  location: string;
  priceMin: number | null;
  priceMax: number | null;
  verifiedOnly: boolean;
  sortBy: string;
}
