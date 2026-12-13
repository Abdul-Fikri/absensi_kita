# Dokumentasi REST API Absensi Mahasiswa

## Dasar penggunaan

- Alamat dasar lokal: `http://127.0.0.1:8000/api`
- Format request dan response: JSON (`Content-Type: application/json`)
- API belum menggunakan autentikasi.
- Semua response memakai key Bahasa Indonesia. Field data mengikuti nama kolom database.

## Daftar endpoint

| Entitas | Method | Endpoint | Keterangan |
|---|---|---|---|
| Mahasiswa | GET | `/mahasiswa` | Daftar, pencarian, pengurutan, pagination |
| Mahasiswa | GET | `/mahasiswa/{id}` | Detail |
| Mahasiswa | POST | `/mahasiswa` | Membuat data |
| Mahasiswa | PUT | `/mahasiswa/{id}` | Memperbarui seluruh data |
| Mahasiswa | DELETE | `/mahasiswa/{id}` | Menghapus data |
| Dosen | GET | `/dosen` | Daftar, pencarian, pengurutan, pagination |
| Dosen | GET | `/dosen/{id}` | Detail |
| Dosen | POST | `/dosen` | Membuat data |
| Dosen | PUT | `/dosen/{id}` | Memperbarui seluruh data |
| Dosen | DELETE | `/dosen/{id}` | Menghapus data |
| Mata kuliah | GET | `/mata-kuliah` | Daftar, pencarian, pengurutan, pagination |
| Mata kuliah | GET | `/mata-kuliah/{id}` | Detail |
| Mata kuliah | POST | `/mata-kuliah` | Membuat data |
| Mata kuliah | PUT | `/mata-kuliah/{id}` | Memperbarui seluruh data |
| Mata kuliah | DELETE | `/mata-kuliah/{id}` | Menghapus data |
| Absensi | GET | `/absensi` | Daftar, pencarian, filter, pengurutan, pagination |
| Absensi | GET | `/absensi/{id}` | Detail beserta mahasiswa, dosen, dan mata kuliah |
| Absensi | POST | `/absensi` | Membuat data |
| Absensi | PUT | `/absensi/{id}` | Memperbarui seluruh data |
| Absensi | DELETE | `/absensi/{id}` | Menghapus data |

`PATCH` juga tersedia sebagai alias pembaruan dari routing resource Laravel.

## Parameter daftar

Semua endpoint daftar menerima parameter berikut:

| Parameter | Keterangan |
|---|---|
| `cari` | Pencarian teks. Mahasiswa: NIM/nama/program studi; dosen: NIDN/nama; mata kuliah: kode/nama; absensi: status/tanggal/keterangan. |
| `urutkan` | Kolom pengurutan yang diizinkan untuk entitas terkait. |
| `arah` | `asc` atau `desc`. |
| `per_halaman` | Jumlah data per halaman, 1 sampai 100; bawaan 15. |
| `halaman` | Nomor halaman, mulai dari 1. |

Kolom pengurutan aman:

- Mahasiswa: `id`, `nim`, `nama`, `program_studi`, `angkatan`.
- Dosen: `id`, `nidn`, `nama`.
- Mata kuliah: `id`, `kode_mata_kuliah`, `nama_mata_kuliah`, `sks`.
- Absensi: `id`, `tanggal`, `pertemuan`, `status`, `dibuat_pada`.

Daftar absensi juga menerima filter opsional `tanggal`, `mahasiswa_id`, `dosen_id`, `mata_kuliah_id`, dan `status`.

Contoh:

```text
GET /api/mahasiswa?cari=Informatika&urutkan=nama&arah=asc&per_halaman=10&halaman=1
GET /api/absensi?tanggal=2026-09-01&mahasiswa_id=1&dosen_id=1&mata_kuliah_id=1&status=Hadir&per_halaman=20
```

Response daftar:

```json
{
  "pesan": "Daftar mahasiswa berhasil ditemukan.",
  "data": [],
  "halaman": {
    "halaman_saat_ini": 1,
    "jumlah_halaman": 1,
    "data_per_halaman": 10,
    "jumlah_data": 0
  }
}
```

## Request body

### Mahasiswa

Digunakan untuk `POST /mahasiswa` dan `PUT /mahasiswa/{id}`. Semua field wajib.

```json
{
  "nim": "2024001",
  "nama": "Contoh Mahasiswa",
  "program_studi": "Informatika",
  "angkatan": 2024
}
```

NIM harus unik. Angkatan berupa bilangan tahun 1901–2155.

### Dosen

Digunakan untuk `POST /dosen` dan `PUT /dosen/{id}`. `nama` wajib; `nidn` boleh `null` atau tidak dikirim.

```json
{
  "nidn": "0012345678",
  "nama": "Contoh Dosen"
}
```

NIDN unik jika diisi.

### Mata kuliah

Digunakan untuk `POST /mata-kuliah` dan `PUT /mata-kuliah/{id}`. Semua field wajib.

```json
{
  "kode_mata_kuliah": "IF101",
  "nama_mata_kuliah": "Dasar Pemrograman",
  "sks": 3
}
```

Kode mata kuliah harus unik dan SKS bilangan positif maksimal 255.

### Absensi

Digunakan untuk `POST /absensi` dan `PUT /absensi/{id}`.

```json
{
  "mahasiswa_id": 1,
  "dosen_id": 1,
  "mata_kuliah_id": 1,
  "tanggal": "2026-09-01",
  "pertemuan": 1,
  "status": "Hadir",
  "keterangan": null
}
```

ID relasi harus tersedia. Status yang diterima: `Hadir`, `Izin`, `Sakit`, `Alpa`. Kombinasi mahasiswa, mata kuliah, tanggal, dan pertemuan harus unik. `keterangan` boleh `null`.

## Response sukses dan gagal

Contoh response sukses pembuatan mahasiswa (`201`):

```json
{
  "pesan": "Data mahasiswa berhasil dibuat.",
  "data": {
    "id": 1,
    "nim": "2024001",
    "nama": "Contoh Mahasiswa",
    "program_studi": "Informatika",
    "angkatan": 2024,
    "dibuat_pada": "2026-12-13T07:00:00.000000Z",
    "diperbarui_pada": "2026-12-13T07:00:00.000000Z"
  }
}
```

Contoh validasi gagal (`422`):

```json
{
  "pesan": "Validasi gagal",
  "kesalahan": {
    "nim": ["NIM sudah digunakan."]
  }
}
```

Contoh data tidak ditemukan (`404`):

```json
{
  "pesan": "Data tidak ditemukan"
}
```

Penghapusan data master yang masih dipakai absensi ditolak dengan `409`:

```json
{
  "pesan": "Data tidak dapat dihapus karena masih digunakan oleh absensi."
}
```

## Kode status HTTP

| Kode | Penggunaan |
|---|---|
| `200` | Daftar, detail, dan pembaruan berhasil |
| `201` | Data berhasil dibuat |
| `204` | Data berhasil dihapus; tanpa body |
| `404` | Data atau endpoint tidak ditemukan |
| `409` | Data master masih direferensikan absensi |
| `422` | Validasi gagal |
| `500` | Kesalahan server tak terduga |

## Collection Postman

Import file [`postman/Absensi Mahasiswa.postman_collection.json`](./postman/Absensi%20Mahasiswa.postman_collection.json) ke Postman. Atur variabel `baseUrl` ke alamat server lokal. Collection menyimpan ID dari response pembuatan untuk request detail, pembaruan, absensi, dan penghapusan. Jalankan request secara berurutan; request pembersihan data master berada setelah penghapusan absensi.
