-- ShopBridge Database Schema for Supabase
-- Run this in the Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- PROFILES
-- ============================================================
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  full_name TEXT,
  avatar_url TEXT,
  phone TEXT,
  city TEXT,
  region TEXT,
  country TEXT DEFAULT 'International',
  role TEXT NOT NULL DEFAULT 'buyer' CHECK (role IN ('buyer', 'shopper', 'admin')),
  trust_score NUMERIC(3,2) DEFAULT 0,
  completed_orders INTEGER DEFAULT 0,
  bio TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public profiles are viewable by everyone" ON profiles FOR SELECT USING (true);
CREATE POLICY "Users can insert own profile" ON profiles FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);

-- ============================================================
-- CATEGORIES
-- ============================================================
CREATE TABLE IF NOT EXISTS categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL UNIQUE,
  slug TEXT NOT NULL UNIQUE,
  icon TEXT,
  description TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Categories are viewable by everyone" ON categories FOR SELECT USING (true);
CREATE POLICY "Admins can manage categories" ON categories FOR ALL USING (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin')
);

-- Insert default categories
INSERT INTO categories (name, slug, icon) VALUES
  ('Electronics', 'electronics', '💻'),
  ('Fashion', 'fashion', '👗'),
  ('Shoes', 'shoes', '👟'),
  ('Beauty', 'beauty', '💄'),
  ('Home & Garden', 'home-garden', '🏡'),
  ('Sports', 'sports', '⚽'),
  ('Toys', 'toys', '🧸'),
  ('Books', 'books', '📚'),
  ('Food', 'food', '🍎'),
  ('Other', 'other', '📦')
ON CONFLICT (slug) DO NOTHING;

-- ============================================================
-- SHOPPER PROFILES
-- ============================================================
CREATE TABLE IF NOT EXISTS shopper_profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL UNIQUE REFERENCES profiles(id) ON DELETE CASCADE,
  import_sources TEXT[] DEFAULT '{}',  -- ['aliexpress','shein','amazon','local']
  categories TEXT[] DEFAULT '{}',
  business_name TEXT,
  bio TEXT,
  gallery_urls TEXT[] DEFAULT '{}',
  verification_status TEXT DEFAULT 'pending' CHECK (verification_status IN ('pending', 'approved', 'rejected', 'unverified')),
  id_document_url TEXT,
  response_time TEXT DEFAULT '24 hours',
  whatsapp TEXT,
  instagram TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE shopper_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Shopper profiles are viewable by everyone" ON shopper_profiles FOR SELECT USING (true);
CREATE POLICY "Users can manage own shopper profile" ON shopper_profiles FOR ALL USING (auth.uid() = user_id);

-- ============================================================
-- PRODUCTS (Shopper listings)
-- ============================================================
CREATE TABLE IF NOT EXISTS products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shopper_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  price NUMERIC(12,2) NOT NULL,
  currency TEXT DEFAULT 'USD',
  category_id UUID REFERENCES categories(id),
  images TEXT[] DEFAULT '{}',
  source TEXT NOT NULL CHECK (source IN ('aliexpress', 'shein', 'amazon', 'local', 'other')),
  city TEXT,
  region TEXT,
  country TEXT,
  is_available BOOLEAN DEFAULT true,
  condition TEXT DEFAULT 'new' CHECK (condition IN ('new', 'used', 'refurbished')),
  tags TEXT[] DEFAULT '{}',
  views INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE products ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Products are viewable by everyone" ON products FOR SELECT USING (true);
CREATE POLICY "Shoppers can manage own products" ON products FOR ALL USING (auth.uid() = shopper_id);

-- ============================================================
-- REQUESTS (Buyer requests)
-- ============================================================
CREATE TABLE IF NOT EXISTS requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  buyer_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  target_shopper_id UUID REFERENCES profiles(id),
  title TEXT NOT NULL,
  description TEXT,
  product_link TEXT,
  category_id UUID REFERENCES categories(id),
  budget_min NUMERIC(12,2),
  budget_max NUMERIC(12,2),
  currency TEXT DEFAULT 'USD',
  status TEXT DEFAULT 'open' CHECK (status IN ('open', 'offered', 'accepted', 'completed', 'cancelled')),
  city TEXT,
  region TEXT,
  deadline DATE,
  source_preference TEXT CHECK (source_preference IN ('aliexpress', 'shein', 'amazon', 'local', 'any')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Open requests are viewable by everyone" ON requests FOR SELECT USING (true);
CREATE POLICY "Buyers can manage own requests" ON requests FOR ALL USING (auth.uid() = buyer_id);

-- ============================================================
-- REQUEST OFFERS (Shopper bids on requests)
-- ============================================================
CREATE TABLE IF NOT EXISTS request_offers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  request_id UUID NOT NULL REFERENCES requests(id) ON DELETE CASCADE,
  shopper_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  price NUMERIC(12,2) NOT NULL,
  currency TEXT DEFAULT 'USD',
  delivery_days INTEGER,
  notes TEXT,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE request_offers ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Offers viewable by request buyer and shopper" ON request_offers FOR SELECT USING (
  auth.uid() = shopper_id OR
  EXISTS (SELECT 1 FROM requests WHERE id = request_id AND buyer_id = auth.uid())
);
CREATE POLICY "Shoppers can create offers" ON request_offers FOR INSERT WITH CHECK (auth.uid() = shopper_id);
CREATE POLICY "Shoppers can update own offers" ON request_offers FOR UPDATE USING (auth.uid() = shopper_id);

-- ============================================================
-- ORDERS
-- ============================================================
CREATE TABLE IF NOT EXISTS orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  buyer_id UUID NOT NULL REFERENCES profiles(id),
  shopper_id UUID NOT NULL REFERENCES profiles(id),
  product_id UUID REFERENCES products(id),
  request_id UUID REFERENCES requests(id),
  offer_id UUID REFERENCES request_offers(id),
  title TEXT NOT NULL,
  amount NUMERIC(12,2) NOT NULL,
  currency TEXT DEFAULT 'USD',
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'shipped', 'delivered', 'completed', 'cancelled', 'disputed')),
  payment_method TEXT DEFAULT 'cash',
  payment_status TEXT DEFAULT 'unpaid' CHECK (payment_status IN ('unpaid', 'paid', 'refunded', 'escrowed')),
  notes TEXT,
  delivery_address TEXT,
  estimated_delivery DATE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Orders viewable by involved parties" ON orders FOR SELECT USING (
  auth.uid() = buyer_id OR auth.uid() = shopper_id
);
CREATE POLICY "Buyers can create orders" ON orders FOR INSERT WITH CHECK (auth.uid() = buyer_id);
CREATE POLICY "Involved parties can update orders" ON orders FOR UPDATE USING (
  auth.uid() = buyer_id OR auth.uid() = shopper_id
);

-- ============================================================
-- REVIEWS
-- ============================================================
CREATE TABLE IF NOT EXISTS reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reviewer_id UUID NOT NULL REFERENCES profiles(id),
  reviewed_id UUID NOT NULL REFERENCES profiles(id),
  order_id UUID REFERENCES orders(id),
  rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Reviews are viewable by everyone" ON reviews FOR SELECT USING (true);
CREATE POLICY "Users can create reviews" ON reviews FOR INSERT WITH CHECK (auth.uid() = reviewer_id);

-- ============================================================
-- MESSAGES
-- ============================================================
CREATE TABLE IF NOT EXISTS messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  sender_id UUID NOT NULL REFERENCES profiles(id),
  receiver_id UUID NOT NULL REFERENCES profiles(id),
  order_id UUID REFERENCES orders(id),
  request_id UUID REFERENCES requests(id),
  content TEXT NOT NULL,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own messages" ON messages FOR SELECT USING (
  auth.uid() = sender_id OR auth.uid() = receiver_id
);
CREATE POLICY "Users can send messages" ON messages FOR INSERT WITH CHECK (auth.uid() = sender_id);
CREATE POLICY "Users can mark messages as read" ON messages FOR UPDATE USING (auth.uid() = receiver_id);

-- ============================================================
-- VERIFICATIONS
-- ============================================================
CREATE TABLE IF NOT EXISTS verifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  document_url TEXT NOT NULL,
  document_type TEXT DEFAULT 'national_id',
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  admin_notes TEXT,
  reviewed_by UUID REFERENCES profiles(id),
  reviewed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE verifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own verifications" ON verifications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Admins can view all verifications" ON verifications FOR SELECT USING (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin')
);
CREATE POLICY "Users can submit verifications" ON verifications FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Admins can update verifications" ON verifications FOR UPDATE USING (
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin')
);

-- ============================================================
-- FUNCTIONS & TRIGGERS
-- ============================================================

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NULLIF(NEW.raw_user_meta_data->>'full_name', ''), split_part(NEW.email, '@', 1)),
    COALESCE(NULLIF(NEW.raw_user_meta_data->>'role', ''), 'buyer')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Update trust_score when a review is added
CREATE OR REPLACE FUNCTION update_trust_score()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE profiles SET
    trust_score = (SELECT AVG(rating) FROM reviews WHERE reviewed_id = NEW.reviewed_id),
    updated_at = NOW()
  WHERE id = NEW.reviewed_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_review_created ON reviews;
CREATE TRIGGER on_review_created
  AFTER INSERT ON reviews
  FOR EACH ROW EXECUTE FUNCTION update_trust_score();

-- Update completed_orders count
CREATE OR REPLACE FUNCTION update_completed_orders()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
    UPDATE profiles SET completed_orders = completed_orders + 1 WHERE id = NEW.shopper_id;
    UPDATE profiles SET completed_orders = completed_orders + 1 WHERE id = NEW.buyer_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_order_completed ON orders;
CREATE TRIGGER on_order_completed
  AFTER UPDATE ON orders
  FOR EACH ROW EXECUTE FUNCTION update_completed_orders();

-- Enable realtime for messages
ALTER PUBLICATION supabase_realtime ADD TABLE messages;
ALTER PUBLICATION supabase_realtime ADD TABLE orders;
ALTER PUBLICATION supabase_realtime ADD TABLE request_offers;
