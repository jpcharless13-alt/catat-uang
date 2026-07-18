# BACKEND FIXED — Categories CRUD

**Tanggal:** 18 Juli 2026, 01:47 WIB

## Bug yang Ditemukan

JWT token berisi `{ userId: user.id }`, tapi route handler pakai `req.user.id`.

```javascript
// JWT payload: { userId: "09367487-..." }
// Route: req.user.id → undefined!
// Result: user_id = null di database
```

## Fix yang Diterapkan

File: `/home/ubuntu/catatuang-api/middleware/auth.js`

```javascript
// SEBELUM:
req.user = decoded;

// SESUDAH:
req.user = {
  ...decoded,
  id: decoded.userId || decoded.id
};
```

## Hasil

### CREATE
```json
{
  "success": true,
  "data": {
    "id": "1511d7f2-...",
    "user_id": "09367487-...",
    "nama": "BACKEND FIXED TEST",
    "tipe": "pengeluaran"
  }
}
```

### READ
```json
{
  "success": true,
  "data": [
    {
      "id": "1511d7f2-...",
      "user_id": "09367487-...",
      "nama": "BACKEND FIXED TEST"
    }
  ]
}
```

## Status

| Item | Status |
|------|--------|
| Backend fix | ✅ APPLIED |
| PM2 restart | ✅ DONE |
| API test CREATE | ✅ PASS (user_id terisi) |
| API test READ | ✅ PASS (return data) |
| User isolation | ✅ PASS (filter by user_id) |

---

**Dibuat oleh:** Hermes Agent via SSH
