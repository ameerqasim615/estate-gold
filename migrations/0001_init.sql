-- Estate Gold schema (Cloudflare D1 / SQLite)
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS eg_users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL CHECK (length(name) BETWEEN 2 AND 80),
  email TEXT NOT NULL UNIQUE CHECK (email LIKE '%@%.%'),
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('admin','agent','user')),
  phone TEXT,
  avatar_url TEXT,
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0,1)),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS eg_properties (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  slug TEXT NOT NULL UNIQUE,
  title TEXT NOT NULL CHECK (length(title) BETWEEN 5 AND 140),
  description TEXT NOT NULL DEFAULT '',
  listing_type TEXT NOT NULL CHECK (listing_type IN ('buy','rent')),
  property_type TEXT NOT NULL CHECK (property_type IN ('house','apartment','villa','townhouse','penthouse','plot','office')),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','rejected','sold','rented')),
  price INTEGER NOT NULL CHECK (price > 0),
  city TEXT NOT NULL,
  area TEXT NOT NULL DEFAULT '',
  address TEXT NOT NULL DEFAULT '',
  bedrooms INTEGER NOT NULL DEFAULT 0 CHECK (bedrooms BETWEEN 0 AND 30),
  bathrooms INTEGER NOT NULL DEFAULT 0 CHECK (bathrooms BETWEEN 0 AND 30),
  area_sqft INTEGER NOT NULL DEFAULT 0 CHECK (area_sqft >= 0),
  featured INTEGER NOT NULL DEFAULT 0 CHECK (featured IN (0,1)),
  owner_id INTEGER NOT NULL REFERENCES eg_users(id) ON DELETE CASCADE,
  agent_id INTEGER REFERENCES eg_users(id) ON DELETE SET NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS eg_property_images (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  property_id INTEGER NOT NULL REFERENCES eg_properties(id) ON DELETE CASCADE,
  url TEXT NOT NULL,
  alt TEXT NOT NULL DEFAULT '',
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS eg_property_features (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  property_id INTEGER NOT NULL REFERENCES eg_properties(id) ON DELETE CASCADE,
  feature TEXT NOT NULL,
  UNIQUE(property_id, feature)
);

CREATE TABLE IF NOT EXISTS eg_favorites (
  user_id INTEGER NOT NULL REFERENCES eg_users(id) ON DELETE CASCADE,
  property_id INTEGER NOT NULL REFERENCES eg_properties(id) ON DELETE CASCADE,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, property_id)
);

CREATE TABLE IF NOT EXISTS eg_inquiries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  property_id INTEGER REFERENCES eg_properties(id) ON DELETE SET NULL,
  user_id INTEGER REFERENCES eg_users(id) ON DELETE SET NULL,
  name TEXT NOT NULL CHECK (length(name) BETWEEN 2 AND 80),
  email TEXT NOT NULL CHECK (email LIKE '%@%.%'),
  phone TEXT,
  message TEXT NOT NULL CHECK (length(message) BETWEEN 5 AND 2000),
  status TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new','contacted','closed')),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS eg_activity_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER REFERENCES eg_users(id) ON DELETE SET NULL,
  action TEXT NOT NULL,
  entity TEXT NOT NULL DEFAULT '',
  entity_id INTEGER,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_eg_properties_status ON eg_properties(status);
CREATE INDEX IF NOT EXISTS idx_eg_properties_city ON eg_properties(city);
CREATE INDEX IF NOT EXISTS idx_eg_properties_listing ON eg_properties(listing_type, property_type);
CREATE INDEX IF NOT EXISTS idx_eg_properties_price ON eg_properties(price);
CREATE INDEX IF NOT EXISTS idx_eg_properties_owner ON eg_properties(owner_id);
CREATE INDEX IF NOT EXISTS idx_eg_images_property ON eg_property_images(property_id, sort_order);
CREATE INDEX IF NOT EXISTS idx_eg_inquiries_status ON eg_inquiries(status);
CREATE INDEX IF NOT EXISTS idx_eg_users_role ON eg_users(role);
