<?php

namespace Tests\Feature\Api;

use App\Models\Absensi;
use App\Models\Dosen;
use App\Models\Mahasiswa;
use App\Models\MataKuliah;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ApiAbsensiTest extends TestCase
{
    use RefreshDatabase;

    public function test_api_mahasiswa_mendukung_daftar_detail_crud_dan_pencarian(): void
    {
        $mahasiswa = $this->buatMahasiswa('M001', 'Alya Putri');
        $this->buatMahasiswa('M003', 'Alma Putri');

        $responsDaftar = $this->getJson('/api/mahasiswa?cari=Al&urutkan=nama&arah=asc&per_halaman=1')
            ->assertOk()
            ->assertJsonPath('data.0.nim', 'M003')
            ->assertJsonPath('halaman.jumlah_data', 2)
            ->assertJsonPath('halaman.data_per_halaman', 1);
        $this->assertSame(2024, $responsDaftar->json('data.0.angkatan'));

        $this->postJson('/api/mahasiswa', [])
            ->assertUnprocessable()
            ->assertJsonPath('kesalahan.nim.0', 'NIM wajib diisi.');

        $this->getJson("/api/mahasiswa/{$mahasiswa->id}")
            ->assertOk()
            ->assertJsonPath('data.nama', 'Alya Putri');

        $this->postJson('/api/mahasiswa', [
            'nim' => 'M001',
            'nama' => 'Nama Duplikat',
            'program_studi' => 'Informatika',
            'angkatan' => 2024,
        ])
            ->assertUnprocessable()
            ->assertJsonPath('pesan', 'Validasi gagal')
            ->assertJsonPath('kesalahan.nim.0', 'NIM sudah digunakan.');

        $responsDibuat = $this->postJson('/api/mahasiswa', [
            'nim' => 'M002',
            'nama' => 'Bima Pratama',
            'program_studi' => 'Sistem Informasi',
            'angkatan' => 2024,
        ])->assertCreated();

        $idBaru = $responsDibuat->json('data.id');

        $this->putJson("/api/mahasiswa/{$idBaru}", [
            'nim' => 'M002',
            'nama' => 'Bima Diperbarui',
            'program_studi' => 'Informatika',
            'angkatan' => 2024,
        ])
            ->assertOk()
            ->assertJsonPath('data.nama', 'Bima Diperbarui');

        $this->deleteJson("/api/mahasiswa/{$idBaru}")->assertNoContent();
        $this->getJson("/api/mahasiswa/{$idBaru}")
            ->assertNotFound()
            ->assertJsonPath('pesan', 'Data tidak ditemukan');
    }

    public function test_api_dosen_mendukung_nidn_kosong_dan_validasi_nidn_unik(): void
    {
        $this->postJson('/api/dosen', [])
            ->assertUnprocessable()
            ->assertJsonPath('kesalahan.nama.0', 'Nama dosen wajib diisi.');

        $respons = $this->postJson('/api/dosen', [
            'nidn' => null,
            'nama' => 'Dosen Pertama',
        ])->assertCreated();

        $idDosen = $respons->json('data.id');

        $this->putJson("/api/dosen/{$idDosen}", [
            'nidn' => null,
            'nama' => 'Dosen Diperbarui',
        ])
            ->assertOk()
            ->assertJsonPath('data.nama', 'Dosen Diperbarui');

        $this->postJson('/api/dosen', [
            'nidn' => null,
            'nama' => 'Dosen Kedua',
        ])->assertCreated();

        $this->getJson('/api/dosen')
            ->assertOk()
            ->assertJsonPath('halaman.jumlah_data', 2);

        $dosenTerdaftar = $this->buatDosen('1234567890', 'Dosen Terdaftar');

        $this->putJson("/api/dosen/{$dosenTerdaftar->id}", [
            'nidn' => '1234567890',
            'nama' => 'Dosen Terdaftar Diperbarui',
        ])->assertOk();

        $this->postJson('/api/dosen', [
            'nidn' => '1234567890',
            'nama' => 'Dosen Duplikat',
        ])
            ->assertUnprocessable()
            ->assertJsonPath('kesalahan.nidn.0', 'NIDN sudah digunakan.');

        $this->getJson("/api/dosen/{$idDosen}")
            ->assertOk()
            ->assertJsonPath('data.nidn', null);

        $this->deleteJson("/api/dosen/{$idDosen}")->assertNoContent();
    }

    public function test_api_mata_kuliah_mendukung_crud_dan_validasi_sks(): void
    {
        $this->postJson('/api/mata-kuliah', [])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['kode_mata_kuliah', 'nama_mata_kuliah', 'sks'], 'kesalahan');

        $mataKuliah = $this->buatMataKuliah('IF101', 'Dasar Pemrograman');

        $this->getJson('/api/mata-kuliah?urutkan=id&arah=asc&per_halaman=10&halaman=1')
            ->assertOk()
            ->assertJsonPath('data.0.kode_mata_kuliah', 'IF101');

        $this->getJson("/api/mata-kuliah/{$mataKuliah->id}")
            ->assertOk()
            ->assertJsonPath('data.nama_mata_kuliah', 'Dasar Pemrograman');

        $this->postJson('/api/mata-kuliah', [
            'kode_mata_kuliah' => 'IF101',
            'nama_mata_kuliah' => 'Nama Duplikat',
            'sks' => 3,
        ])
            ->assertUnprocessable()
            ->assertJsonPath('kesalahan.kode_mata_kuliah.0', 'Kode mata kuliah sudah digunakan.');

        $this->postJson('/api/mata-kuliah', [
            'kode_mata_kuliah' => 'IF102',
            'nama_mata_kuliah' => 'Sks Tidak Valid',
            'sks' => 0,
        ])
            ->assertUnprocessable()
            ->assertJsonPath('kesalahan.sks.0', 'SKS harus lebih besar dari nol.');

        $this->putJson("/api/mata-kuliah/{$mataKuliah->id}", [
            'kode_mata_kuliah' => 'IF101',
            'nama_mata_kuliah' => 'Dasar Pemrograman Diperbarui',
            'sks' => 4,
        ])
            ->assertOk()
            ->assertJsonPath('data.sks', 4);

        $this->deleteJson("/api/mata-kuliah/{$mataKuliah->id}")->assertNoContent();
    }

    public function test_api_absensi_mendukung_crud_filter_validasi_duplikasi_dan_relasi(): void
    {
        $this->postJson('/api/absensi', [])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(
                ['mahasiswa_id', 'dosen_id', 'mata_kuliah_id', 'tanggal', 'pertemuan', 'status'],
                'kesalahan',
            );

        $mahasiswa = $this->buatMahasiswa('M001');
        $dosen = $this->buatDosen('1234567890');
        $mataKuliah = $this->buatMataKuliah('IF101');
        $dataAbsensi = [
            'mahasiswa_id' => $mahasiswa->id,
            'dosen_id' => $dosen->id,
            'mata_kuliah_id' => $mataKuliah->id,
            'tanggal' => '2026-09-01',
            'pertemuan' => 1,
            'status' => 'Hadir',
            'keterangan' => null,
        ];

        $respons = $this->postJson('/api/absensi', $dataAbsensi)->assertCreated();
        $idAbsensi = $respons->json('data.id');

        $respons
            ->assertJsonPath('data.mahasiswa.nim', 'M001')
            ->assertJsonPath('data.dosen.nidn', '1234567890')
            ->assertJsonPath('data.mata_kuliah.kode_mata_kuliah', 'IF101');

        $this->getJson("/api/absensi/{$idAbsensi}")
            ->assertOk()
            ->assertJsonPath('data.status', 'Hadir');

        $this->getJson('/api/absensi?status=Hadir&mahasiswa_id='.$mahasiswa->id.'&dosen_id='.$dosen->id.'&mata_kuliah_id='.$mataKuliah->id.'&tanggal=2026-09-01')
            ->assertOk()
            ->assertJsonPath('halaman.jumlah_data', 1);

        $this->postJson('/api/absensi', $dataAbsensi)
            ->assertUnprocessable()
            ->assertJsonPath(
                'kesalahan.mahasiswa_id.0',
                'Absensi mahasiswa untuk mata kuliah, tanggal, dan pertemuan ini sudah ada.',
            );

        $this->putJson("/api/absensi/{$idAbsensi}", array_merge($dataAbsensi, ['status' => 'Izin']))
            ->assertOk()
            ->assertJsonPath('data.status', 'Izin');

        $this->postJson('/api/absensi', array_merge($dataAbsensi, [
            'mahasiswa_id' => 999999,
            'status' => 'Tidak Hadir',
        ]))
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['mahasiswa_id', 'status'], 'kesalahan');

        $this->deleteJson("/api/absensi/{$idAbsensi}")->assertNoContent();
    }

    public function test_api_mengembalikan_json_bahasa_indonesia_untuk_route_yang_tidak_ditemukan(): void
    {
        $this->getJson('/api/mahasiswa/999999')
            ->assertNotFound()
            ->assertExactJson(['pesan' => 'Data tidak ditemukan']);
    }

    public function test_api_menolak_penghapusan_data_master_yang_direferensikan_absensi(): void
    {
        $mahasiswa = $this->buatMahasiswa('M001');
        $dosen = $this->buatDosen('1234567890');
        $mataKuliah = $this->buatMataKuliah('IF101');
        $absensi = Absensi::create([
            'mahasiswa_id' => $mahasiswa->id,
            'dosen_id' => $dosen->id,
            'mata_kuliah_id' => $mataKuliah->id,
            'tanggal' => '2026-09-01',
            'pertemuan' => 1,
            'status' => 'Hadir',
        ]);

        foreach ([
            "/api/mahasiswa/{$mahasiswa->id}",
            "/api/dosen/{$dosen->id}",
            "/api/mata-kuliah/{$mataKuliah->id}",
        ] as $alamat) {
            $this->deleteJson($alamat)
                ->assertStatus(409)
                ->assertExactJson([
                    'pesan' => 'Data tidak dapat dihapus karena masih digunakan oleh absensi.',
                ]);
        }

        $this->deleteJson("/api/absensi/{$absensi->id}")->assertNoContent();
        $this->deleteJson("/api/mahasiswa/{$mahasiswa->id}")->assertNoContent();
        $this->deleteJson("/api/dosen/{$dosen->id}")->assertNoContent();
        $this->deleteJson("/api/mata-kuliah/{$mataKuliah->id}")->assertNoContent();
    }

    private function buatMahasiswa(string $nim, string $nama = 'Contoh Mahasiswa'): Mahasiswa
    {
        return Mahasiswa::create([
            'nim' => $nim,
            'nama' => $nama,
            'program_studi' => 'Informatika',
            'angkatan' => 2024,
        ]);
    }

    private function buatDosen(string $nidn, string $nama = 'Contoh Dosen'): Dosen
    {
        return Dosen::create([
            'nidn' => $nidn,
            'nama' => $nama,
        ]);
    }

    private function buatMataKuliah(string $kode, string $nama = 'Contoh Mata Kuliah'): MataKuliah
    {
        return MataKuliah::create([
            'kode_mata_kuliah' => $kode,
            'nama_mata_kuliah' => $nama,
            'sks' => 3,
        ]);
    }
}
