-- Create schema for account tracking
CREATE SCHEMA IF NOT EXISTS fleet_management;

-- Enable Row Level Security
ALTER TABLE IF EXISTS fleet_management.drivers ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS fleet_management.cars ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS fleet_management.account_owners ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS fleet_management.account_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS fleet_management.toyou_reports ENABLE ROW LEVEL SECURITY;

-- Create enum types
CREATE TYPE fleet_management.user_role AS ENUM ('admin', 'manager', 'accountant', 'supervisor', 'user');
CREATE TYPE fleet_management.car_status AS ENUM ('active', 'maintenance', 'inactive');
CREATE TYPE fleet_management.driver_status AS ENUM ('active', 'inactive', 'vacation', 'sick_leave');

-- Create drivers table
CREATE TABLE IF NOT EXISTS fleet_management.drivers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  email TEXT,
  license_number TEXT NOT NULL,
  license_expiry DATE NOT NULL,
  birth_date DATE,
  city TEXT NOT NULL,
  status fleet_management.driver_status DEFAULT 'active',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create cars table
CREATE TABLE IF NOT EXISTS fleet_management.cars (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  plate_number TEXT NOT NULL UNIQUE,
  model TEXT NOT NULL,
  year INTEGER NOT NULL,
  color TEXT,
  driver_id UUID REFERENCES fleet_management.drivers(id),
  status fleet_management.car_status DEFAULT 'active',
  insurance_expiry DATE NOT NULL,
  city TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create account owners table
CREATE TABLE IF NOT EXISTS fleet_management.account_owners (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  account_id TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  city TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create account users table
CREATE TABLE IF NOT EXISTS fleet_management.account_users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  account_id TEXT NOT NULL REFERENCES fleet_management.account_owners(account_id),
  user_name TEXT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE,
  city TEXT NOT NULL,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create toyou reports table
CREATE TABLE IF NOT EXISTS fleet_management.toyou_reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  report_date DATE NOT NULL,
  account_id TEXT NOT NULL REFERENCES fleet_management.account_owners(account_id),
  complete_order INTEGER NOT NULL,
  auto_accept_duration NUMERIC,
  city TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create users table
CREATE TABLE IF NOT EXISTS fleet_management.users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  role fleet_management.user_role DEFAULT 'user',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_drivers_city ON fleet_management.drivers(city);
CREATE INDEX IF NOT EXISTS idx_cars_city ON fleet_management.cars(city);
CREATE INDEX IF NOT EXISTS idx_account_owners_city ON fleet_management.account_owners(city);
CREATE INDEX IF NOT EXISTS idx_account_users_city ON fleet_management.account_users(city);
CREATE INDEX IF NOT EXISTS idx_toyou_reports_city ON fleet_management.toyou_reports(city);
CREATE INDEX IF NOT EXISTS idx_account_users_account_id ON fleet_management.account_users(account_id);
CREATE INDEX IF NOT EXISTS idx_toyou_reports_account_id ON fleet_management.toyou_reports(account_id);
CREATE INDEX IF NOT EXISTS idx_toyou_reports_report_date ON fleet_management.toyou_reports(report_date);

-- Create function to get active account user for a specific date
CREATE OR REPLACE FUNCTION fleet_management.get_active_account_user(account_id TEXT, report_date DATE)
RETURNS TEXT AS $$
DECLARE
  user_name TEXT;
BEGIN
  SELECT au.user_name INTO user_name
  FROM fleet_management.account_users au
  WHERE au.account_id = $1
    AND au.start_date <= $2
    AND (au.end_date IS NULL OR au.end_date >= $2)
    AND au.is_active = TRUE
  ORDER BY au.start_date DESC
  LIMIT 1;
  
  RETURN user_name;
END;
$$ LANGUAGE plpgsql;

-- Create function to update timestamps
CREATE OR REPLACE FUNCTION fleet_management.update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for timestamp updates
CREATE TRIGGER update_drivers_timestamp
BEFORE UPDATE ON fleet_management.drivers
FOR EACH ROW EXECUTE FUNCTION fleet_management.update_timestamp();

CREATE TRIGGER update_cars_timestamp
BEFORE UPDATE ON fleet_management.cars
FOR EACH ROW EXECUTE FUNCTION fleet_management.update_timestamp();

CREATE TRIGGER update_account_owners_timestamp
BEFORE UPDATE ON fleet_management.account_owners
FOR EACH ROW EXECUTE FUNCTION fleet_management.update_timestamp();

CREATE TRIGGER update_account_users_timestamp
BEFORE UPDATE ON fleet_management.account_users
FOR EACH ROW EXECUTE FUNCTION fleet_management.update_timestamp();

CREATE TRIGGER update_toyou_reports_timestamp
BEFORE UPDATE ON fleet_management.toyou_reports
FOR EACH ROW EXECUTE FUNCTION fleet_management.update_timestamp();

CREATE TRIGGER update_users_timestamp
BEFORE UPDATE ON fleet_management.users
FOR EACH ROW EXECUTE FUNCTION fleet_management.update_timestamp();

-- Create RLS policies
-- Drivers policies
CREATE POLICY drivers_select_policy ON fleet_management.drivers
  FOR SELECT USING (TRUE);

CREATE POLICY drivers_insert_policy ON fleet_management.drivers
  FOR INSERT WITH CHECK (TRUE);

CREATE POLICY drivers_update_policy ON fleet_management.drivers
  FOR UPDATE USING (TRUE);

CREATE POLICY drivers_delete_policy ON fleet_management.drivers
  FOR DELETE USING (TRUE);

-- Cars policies
CREATE POLICY cars_select_policy ON fleet_management.cars
  FOR SELECT USING (TRUE);

CREATE POLICY cars_insert_policy ON fleet_management.cars
  FOR INSERT WITH CHECK (TRUE);

CREATE POLICY cars_update_policy ON fleet_management.cars
  FOR UPDATE USING (TRUE);

CREATE POLICY cars_delete_policy ON fleet_management.cars
  FOR DELETE USING (TRUE);

-- Account owners policies
CREATE POLICY account_owners_select_policy ON fleet_management.account_owners
  FOR SELECT USING (TRUE);

CREATE POLICY account_owners_insert_policy ON fleet_management.account_owners
  FOR INSERT WITH CHECK (TRUE);

CREATE POLICY account_owners_update_policy ON fleet_management.account_owners
  FOR UPDATE USING (TRUE);

CREATE POLICY account_owners_delete_policy ON fleet_management.account_owners
  FOR DELETE USING (TRUE);

-- Account users policies
CREATE POLICY account_users_select_policy ON fleet_management.account_users
  FOR SELECT USING (TRUE);

CREATE POLICY account_users_insert_policy ON fleet_management.account_users
  FOR INSERT WITH CHECK (TRUE);

CREATE POLICY account_users_update_policy ON fleet_management.account_users
  FOR UPDATE USING (TRUE);

CREATE POLICY account_users_delete_policy ON fleet_management.account_users
  FOR DELETE USING (TRUE);

-- ToYou reports policies
CREATE POLICY toyou_reports_select_policy ON fleet_management.toyou_reports
  FOR SELECT USING (TRUE);

CREATE POLICY toyou_reports_insert_policy ON fleet_management.toyou_reports
  FOR INSERT WITH CHECK (TRUE);

CREATE POLICY toyou_reports_update_policy ON fleet_management.toyou_reports
  FOR UPDATE USING (TRUE);

CREATE POLICY toyou_reports_delete_policy ON fleet_management.toyou_reports
  FOR DELETE USING (TRUE);

-- Users policies
CREATE POLICY users_select_policy ON fleet_management.users
  FOR SELECT USING (TRUE);

CREATE POLICY users_insert_policy ON fleet_management.users
  FOR INSERT WITH CHECK (TRUE);

CREATE POLICY users_update_policy ON fleet_management.users
  FOR UPDATE USING (TRUE);

CREATE POLICY users_delete_policy ON fleet_management.users
  FOR DELETE USING (TRUE);

-- Insert demo data
INSERT INTO fleet_management.users (email, name, role)
VALUES 
  ('admin@example.com', 'مدير النظام', 'admin'),
  ('manager@example.com', 'المدير العام', 'manager'),
  ('accountant@example.com', 'المحاسب', 'accountant'),
  ('supervisor@example.com', 'المشرف', 'supervisor'),
  ('user@example.com', 'مستخدم عادي', 'user');

-- Insert demo drivers
INSERT INTO fleet_management.drivers (name, phone, email, license_number, license_expiry, birth_date, city, status)
VALUES 
  ('محمد أحمد', '0501234567', 'mohammed@example.com', 'DL12345', '2026-05-15', '1990-03-10', 'الرياض', 'active'),
  ('عبدالله محمد', '0502345678', 'abdullah@example.com', 'DL23456', '2025-08-20', '1988-07-22', 'جدة', 'active'),
  ('خالد عبدالرحمن', '0503456789', 'khalid@example.com', 'DL34567', '2024-11-30', '1992-11-05', 'الدمام', 'active'),
  ('فهد سعود', '0504567890', 'fahad@example.com', 'DL45678', '2026-02-10', '1995-04-18', 'الرياض', 'inactive'),
  ('سعد علي', '0505678901', 'saad@example.com', 'DL56789', '2025-06-25', '1991-09-30', 'جدة', 'vacation');

-- Insert demo cars
INSERT INTO fleet_management.cars (plate_number, model, year, color, driver_id, status, insurance_expiry, city)
VALUES 
  ('أ ب ج 1234', 'تويوتا كامري', 2022, 'أبيض', (SELECT id FROM fleet_management.drivers WHERE name = 'محمد أحمد'), 'active', '2026-03-15', 'الرياض'),
  ('د هـ و 5678', 'هوندا أكورد', 2021, 'أسود', (SELECT id FROM fleet_management.drivers WHERE name = 'عبدالله محمد'), 'active', '2025-07-20', 'جدة'),
  ('ز ح ط 9012', 'نيسان التيما', 2023, 'فضي', (SELECT id FROM fleet_management.drivers WHERE name = 'خالد عبدالرحمن'), 'active', '2026-01-10', 'الدمام'),
  ('ي ك ل 3456', 'هيونداي سوناتا', 2022, 'أزرق', (SELECT id FROM fleet_management.drivers WHERE name = 'فهد سعود'), 'maintenance', '2025-05-25', 'الرياض'),
  ('م ن س 7890', 'كيا K5', 2023, 'أحمر', (SELECT id FROM fleet_management.drivers WHERE name = 'سعد علي'), 'active', '2026-04-30', 'جدة');

-- Insert demo account owners
INSERT INTO fleet_management.account_owners (account_id, name, email, phone, city)
VALUES 
  ('31552', 'عبدالسلام محمد', 'abdulsalam@example.com', '0551234567', 'الرياض'),
  ('42663', 'فيصل عبدالعزيز', 'faisal@example.com', '0552345678', 'جدة'),
  ('53774', 'عمر خالد', 'omar@example.com', '0553456789', 'الدمام'),
  ('64885', 'ناصر سعد', 'nasser@example.com', '0554567890', 'الرياض'),
  ('75996', 'طارق أحمد', 'tariq@example.com', '0555678901', 'جدة');

-- Insert demo account users
INSERT INTO fleet_management.account_users (account_id, user_name, start_date, end_date, city, is_active)
VALUES 
  ('31552', 'محمد رحمن محمد', '2023-01-01', '2023-06-30', 'الرياض', FALSE),
  ('31552', 'أحمد عبدالله', '2023-07-01', NULL, 'الرياض', TRUE),
  ('42663', 'سعود فهد', '2023-01-01', NULL, 'جدة', TRUE),
  ('53774', 'عبدالرحمن خالد', '2023-03-15', '2023-09-30', 'الدمام', FALSE),
  ('53774', 'يوسف عمر', '2023-10-01', NULL, 'الدمام', TRUE),
  ('64885', 'فهد ناصر', '2023-01-01', NULL, 'الرياض', TRUE),
  ('75996', 'خالد طارق', '2023-05-01', NULL, 'جدة', TRUE);

-- Insert demo ToYou reports
INSERT INTO fleet_management.toyou_reports (report_date, account_id, complete_order, auto_accept_duration, city)
VALUES 
  ('2023-09-01', '31552', 45, 2.5, 'الرياض'),
  ('2023-09-02', '31552', 52, 2.3, 'الرياض'),
  ('2023-09-03', '31552', 48, 2.7, 'الرياض'),
  ('2023-09-01', '42663', 38, 3.1, 'جدة'),
  ('2023-09-02', '42663', 42, 2.9, 'جدة'),
  ('2023-09-03', '42663', 40, 3.0, 'جدة'),
  ('2023-09-01', '53774', 35, 3.5, 'الدمام'),
  ('2023-09-02', '53774', 37, 3.3, 'الدمام'),
  ('2023-09-03', '53774', 39, 3.2, 'الدمام'),
  ('2023-09-01', '64885', 44, 2.6, 'الرياض'),
  ('2023-09-02', '64885', 46, 2.5, 'الرياض'),
  ('2023-09-03', '64885', 43, 2.8, 'الرياض'),
  ('2023-09-01', '75996', 41, 2.9, 'جدة'),
  ('2023-09-02', '75996', 43, 2.7, 'جدة'),
  ('2023-09-03', '75996', 45, 2.6, 'جدة');
