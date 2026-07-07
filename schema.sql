-- =============================================
-- TABEL USERS
-- =============================================
CREATE TABLE users (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,  -- simpan hash, bukan plain text
  role TEXT NOT NULL CHECK (role IN ('user', 'helpdesk', 'admin')),
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABEL TICKETS
-- =============================================
CREATE TABLE tickets (
  id TEXT PRIMARY KEY,  -- format T-001, T-002 dst
  title TEXT NOT NULL,
  description TEXT,
  category TEXT NOT NULL CHECK (category IN ('hardware', 'software', 'network', 'other')),
  priority TEXT NOT NULL CHECK (priority IN ('low', 'medium', 'high')),
  status TEXT NOT NULL CHECK (status IN ('open', 'inProgress', 'resolved', 'closed')),
  created_by UUID REFERENCES users(id),
  assigned_to UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABEL COMMENTS
-- =============================================
CREATE TABLE comments (
  id TEXT PRIMARY KEY,
  ticket_id TEXT REFERENCES tickets(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id),
  user_name TEXT NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABEL TICKET HISTORY
-- =============================================
CREATE TABLE ticket_history (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  ticket_id TEXT REFERENCES tickets(id) ON DELETE CASCADE,
  status TEXT NOT NULL,
  changed_at TIMESTAMPTZ DEFAULT NOW(),
  note TEXT
);

-- =============================================
-- TABEL NOTIFICATIONS
-- =============================================
CREATE TABLE notifications (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  ticket_id TEXT REFERENCES tickets(id),
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- TABEL TICKET ATTACHMENTS (untuk Modul 8 - Assets)
-- =============================================
CREATE TABLE ticket_attachments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  ticket_id TEXT REFERENCES tickets(id) ON DELETE CASCADE,
  file_url TEXT NOT NULL,
  file_name TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- ROW LEVEL SECURITY
-- =============================================
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE ticket_attachments ENABLE ROW LEVEL SECURITY;

-- Policy: izinkan semua akses (untuk development, bisa diperketat nanti)
CREATE POLICY "Allow all" ON users FOR ALL USING (true);
CREATE POLICY "Allow all" ON tickets FOR ALL USING (true);
CREATE POLICY "Allow all" ON comments FOR ALL USING (true);
CREATE POLICY "Allow all" ON ticket_history FOR ALL USING (true);
CREATE POLICY "Allow all" ON notifications FOR ALL USING (true);
CREATE POLICY "Allow all" ON ticket_attachments FOR ALL USING (true);


-- =============================================
-- INSERT USERS (3 role berbeda)
-- =============================================
INSERT INTO users (id, name, email, password, role, avatar_url, created_at) VALUES
  ('11111111-0000-0000-0000-000000000001', 'Azzam',       'azzam@example.com',    '123', 'user',     NULL, '2024-01-10 00:00:00+00'),
  ('22222222-0000-0000-0000-000000000002', 'Abdullah',    'abdullah@example.com', '123', 'helpdesk', NULL, '2024-01-05 00:00:00+00'),
  ('33333333-0000-0000-0000-000000000003', 'Admin Sistem','admin@example.com',    '123', 'admin',    NULL, '2024-01-01 00:00:00+00');

-- =============================================
-- INSERT TICKETS
-- =============================================
INSERT INTO tickets (id, title, description, category, priority, status, created_by, assigned_to, created_at, updated_at) VALUES
  ('T-001', 'Komputer tidak bisa menyala',
   'Laptop saya tiba-tiba mati dan tidak bisa dinyalakan kembali sejak kemarin pagi.',
   'hardware', 'high', 'inProgress',
   '11111111-0000-0000-0000-000000000001',
   '22222222-0000-0000-0000-000000000002',
   '2025-06-01 09:00:00+00', '2025-06-02 10:30:00+00'),

  ('T-002', 'Tidak bisa akses email kantor',
   'Saya tidak bisa login ke email kantor sejak ganti password kemarin.',
   'software', 'medium', 'open',
   '11111111-0000-0000-0000-000000000001',
   NULL,
   '2025-06-03 08:00:00+00', '2025-06-03 08:00:00+00'),

  ('T-003', 'Printer lantai 2 error',
   'Printer di ruang meeting lantai 2 menampilkan error Paper Jam padahal tidak ada kertas yang nyangkut.',
   'hardware', 'low', 'resolved',
   '11111111-0000-0000-0000-000000000001',
   '22222222-0000-0000-0000-000000000002',
   '2025-05-28 14:00:00+00', '2025-05-29 16:00:00+00'),

  ('T-004', 'Koneksi internet lambat di ruang server',
   'Internet di ruang server sangat lambat sejak 3 hari lalu, menghambat pekerjaan.',
   'network', 'high', 'open',
   '11111111-0000-0000-0000-000000000001',
   NULL,
   '2025-06-04 07:30:00+00', '2025-06-04 07:30:00+00'),

  ('T-005', 'Request install software Figma',
   'Mohon diinstallkan Figma di laptop saya untuk keperluan desain UI project baru.',
   'software', 'low', 'closed',
   '11111111-0000-0000-0000-000000000001',
   '22222222-0000-0000-0000-000000000002',
   '2025-05-20 10:00:00+00', '2025-05-21 11:00:00+00');

-- =============================================
-- INSERT COMMENTS
-- =============================================
INSERT INTO comments (id, ticket_id, user_id, user_name, content, created_at) VALUES
  ('c1', 'T-001',
   '22222222-0000-0000-0000-000000000002', 'Abdullah',
   'Sudah dicek, kemungkinan masalah di baterai. Akan segera ditangani.',
   '2025-06-02 10:30:00+00'),

  ('c2', 'T-003',
   '22222222-0000-0000-0000-000000000002', 'Abdullah',
   'Sudah diperbaiki. Ada sensor yang kotor, sudah dibersihkan.',
   '2025-05-29 16:00:00+00'),

  ('c3', 'T-005',
   '22222222-0000-0000-0000-000000000002', 'Abdullah',
   'Figma sudah diinstall. Silakan dicek.',
   '2025-05-21 11:00:00+00');

-- =============================================
-- INSERT TICKET HISTORY
-- =============================================
INSERT INTO ticket_history (ticket_id, status, changed_at, note) VALUES
  ('T-001', 'open',       '2025-06-01 09:00:00+00', 'Tiket dibuat'),
  ('T-001', 'inProgress', '2025-06-02 10:30:00+00', 'Sedang ditangani oleh Abdullah'),

  ('T-002', 'open',       '2025-06-03 08:00:00+00', 'Tiket dibuat'),

  ('T-003', 'open',       '2025-05-28 14:00:00+00', 'Tiket dibuat'),
  ('T-003', 'inProgress', '2025-05-29 09:00:00+00', 'Mulai ditangani'),
  ('T-003', 'resolved',   '2025-05-29 16:00:00+00', 'Masalah teratasi'),

  ('T-004', 'open',       '2025-06-04 07:30:00+00', 'Tiket dibuat'),

  ('T-005', 'open',       '2025-05-20 10:00:00+00', 'Tiket dibuat'),
  ('T-005', 'resolved',   '2025-05-21 11:00:00+00', 'Software terinstall'),
  ('T-005', 'closed',     '2025-05-21 11:30:00+00', 'Tiket ditutup');

-- =============================================
-- INSERT NOTIFICATIONS
-- =============================================
INSERT INTO notifications (id, title, message, ticket_id, is_read, created_at) VALUES
  ('n1', 'Tiket T-001 Diperbarui',
   'Status tiket Komputer tidak bisa menyala berubah menjadi In Progress.',
   'T-001', false, '2025-06-02 10:30:00+00'),

  ('n2', 'Komentar Baru di T-001',
   'Abdullah menambahkan komentar pada tiket Anda.',
   'T-001', false, '2025-06-02 10:32:00+00'),

  ('n3', 'Tiket T-003 Selesai',
   'Tiket Printer lantai 2 error telah diselesaikan.',
   'T-003', true, '2025-05-29 16:00:00+00'),

  ('n4', 'Tiket T-005 Ditutup',
   'Tiket Request install software Figma telah ditutup.',
   'T-005', true, '2025-05-21 11:30:00+00');

   ALTER TABLE users ADD COLUMN is_active BOOLEAN DEFAULT TRUE;

   ALTER TABLE users ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE;


---update user
UPDATE users SET email = 'azzam@gmail.com'     WHERE id = '11111111-0000-0000-0000-000000000001';
UPDATE users SET email = 'helpdesk1@gmail.com' WHERE id = '22222222-0000-0000-0000-000000000002';
UPDATE users SET email = 'admin@gmail.com'     WHERE id = '33333333-0000-0000-0000-000000000003';


ALTER TABLE users ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE;