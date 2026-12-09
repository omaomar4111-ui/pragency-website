-- Migration 0011: Missing Core Tables for Fresh D1 Initialization
-- Ensures portal_clients, contacts, faqs, testimonials, case_studies, and email_queue exist

CREATE TABLE IF NOT EXISTS portal_clients (
  id TEXT PRIMARY KEY,
  company_name TEXT NOT NULL,
  contact_name TEXT,
  email TEXT UNIQUE NOT NULL,
  phone TEXT,
  password_hash TEXT,
  brand_color TEXT DEFAULT '#8b5cf6',
  active INTEGER DEFAULT 1,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS contacts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT,
  business TEXT,
  budget TEXT,
  message TEXT,
  ip TEXT,
  user_agent TEXT,
  utm_source TEXT,
  utm_medium TEXT,
  utm_campaign TEXT,
  utm_content TEXT,
  lead_source TEXT,
  meta_lead_id TEXT,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS faqs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  question_ar TEXT NOT NULL,
  answer_ar TEXT NOT NULL,
  question_en TEXT,
  answer_en TEXT,
  sort_order INTEGER DEFAULT 0,
  active INTEGER DEFAULT 1
);

CREATE TABLE IF NOT EXISTS testimonials (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  client_name TEXT NOT NULL,
  company TEXT,
  quote_ar TEXT NOT NULL,
  quote_en TEXT,
  rating INTEGER DEFAULT 5,
  active INTEGER DEFAULT 1
);

CREATE TABLE IF NOT EXISTS case_studies (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  slug TEXT UNIQUE NOT NULL,
  title_ar TEXT NOT NULL,
  title_en TEXT,
  summary_ar TEXT,
  results_json TEXT,
  cover_image TEXT,
  active INTEGER DEFAULT 1,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS email_queue (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  lead_id TEXT,
  email TEXT NOT NULL,
  template TEXT NOT NULL,
  send_at TEXT NOT NULL,
  status TEXT DEFAULT 'pending',
  sent_at TEXT
);
