# BACKEND FIX — Categories user_id

## Masalah
POST /api/categories → user_id = null
GET /api/categories → return kosong (filter by user)

## Root Cause
1. Tabel categories TIDAK ADA column user_id
2. Backend tidak extract user_id dari JWT token
3. Backend tidak simpan user_id saat create

## Fix yang Diperlukan

### 1. Tambah column user_id ke tabel categories

```sql
ALTER TABLE categories ADD COLUMN user_id UUID REFERENCES users(id);
```

### 2. Update backend route POST /api/categories

```javascript
// SEBELUM:
router.post('/categories', async (req, res) => {
  const { nama, tipe, icon } = req.body;
  const result = await db.query(
    'INSERT INTO categories (nama, tipe, icon) VALUES ($1, $2, $3) RETURNING *',
    [nama, tipe, icon]
  );
  res.json({ success: true, data: result.rows[0] });
});

// SESUDAH:
router.post('/categories', authMiddleware, async (req, res) => {
  const { nama, tipe, icon } = req.body;
  const user_id = req.user.id; // dari JWT
  const result = await db.query(
    'INSERT INTO categories (nama, tipe, icon, user_id) VALUES ($1, $2, $3, $4) RETURNING *',
    [nama, tipe, icon, user_id]
  );
  res.json({ success: true, data: result.rows[0] });
});
```

### 3. Update backend route GET /api/categories

```javascript
// SEBELUM:
router.get('/categories', async (req, res) => {
  const result = await db.query('SELECT * FROM categories');
  res.json({ success: true, data: result.rows });
});

// SESUDAH:
router.get('/categories', authMiddleware, async (req, res) => {
  const user_id = req.user.id;
  const result = await db.query(
    'SELECT * FROM categories WHERE user_id = $1 OR user_id IS NULL',
    [user_id]
  );
  res.json({ success: true, data: result.rows });
});
```

### 4. Update backend route PUT /api/categories/:id

```javascript
router.put('/categories/:id', authMiddleware, async (req, res) => {
  const { id } = req.params;
  const { nama, tipe, icon } = req.body;
  const user_id = req.user.id;
  const result = await db.query(
    'UPDATE categories SET nama=$1, tipe=$2, icon=$3 WHERE id=$4 AND user_id=$5 RETURNING *',
    [nama, tipe, icon, id, user_id]
  );
  if (result.rows.length === 0) {
    return res.status(404).json({ success: false, error: 'Kategori tidak ditemukan' });
  }
  res.json({ success: true, data: result.rows[0] });
});
```

### 5. Update backend route DELETE /api/categories/:id

```javascript
router.delete('/categories/:id', authMiddleware, async (req, res) => {
  const { id } = req.params;
  const user_id = req.user.id;
  const result = await db.query(
    'DELETE FROM categories WHERE id=$1 AND user_id=$2 RETURNING *',
    [id, user_id]
  );
  if (result.rows.length === 0) {
    return res.status(404).json({ success: false, error: 'Kategori tidak ditemukan' });
  }
  res.json({ success: true, data: result.rows[0] });
});
```

## Lokasi Backend
- VPS: 51.79.145.27
- Path: /home/ubuntu/catatuang-api/
- Database: PostgreSQL catatuang_db

## Status
BELUM DITERAPKAN — tidak ada akses SSH ke VPS
