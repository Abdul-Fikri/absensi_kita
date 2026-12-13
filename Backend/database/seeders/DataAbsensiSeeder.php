<?php

namespace Database\Seeders;

use App\Models\Absensi;
use App\Models\Dosen;
use App\Models\Mahasiswa;
use App\Models\MataKuliah;
use Illuminate\Database\Seeder;

class DataAbsensiSeeder extends Seeder
{
    /**
     * Mengisi data contoh aplikasi ke database.
     */
    public function run(): void
    {
        $daftarMahasiswa = [];
        $dataMahasiswa = [
            ['nim' => '2024001', 'nama' => 'Alya Putri', 'program_studi' => 'Informatika', 'angkatan' => 2024],
            ['nim' => '2024002', 'nama' => 'Bima Pratama', 'program_studi' => 'Sistem Informasi', 'angkatan' => 2024],
            ['nim' => '2023001', 'nama' => 'Citra Lestari', 'program_studi' => 'Informatika', 'angkatan' => 2023],
            ['nim' => '2023002', 'nama' => 'Danu Saputra', 'program_studi' => 'Manajemen Informatika', 'angkatan' => 2023],
            ['nim' => '2022001', 'nama' => 'Eka Wulandari', 'program_studi' => 'Sistem Informasi', 'angkatan' => 2022],
        ];

        foreach ($dataMahasiswa as $data) {
            $daftarMahasiswa[$data['nim']] = Mahasiswa::updateOrCreate(
                ['nim' => $data['nim']],
                [
                    'nama' => $data['nama'],
                    'program_studi' => $data['program_studi'],
                    'angkatan' => $data['angkatan'],
                ],
            );
        }

        $daftarDosen = [];
        $dataDosen = [
            ['nidn' => '0012345678', 'nama' => 'Dr. Farah Anindya'],
            ['nidn' => '0098765432', 'nama' => 'Rudi Hartono, M.Kom.'],
        ];

        foreach ($dataDosen as $data) {
            $daftarDosen[$data['nidn']] = Dosen::updateOrCreate(
                ['nidn' => $data['nidn']],
                ['nama' => $data['nama']],
            );
        }

        $daftarMataKuliah = [];
        $dataMataKuliah = [
            ['kode_mata_kuliah' => 'IF101', 'nama_mata_kuliah' => 'Dasar Pemrograman', 'sks' => 3],
            ['kode_mata_kuliah' => 'SI201', 'nama_mata_kuliah' => 'Basis Data', 'sks' => 3],
            ['kode_mata_kuliah' => 'IF202', 'nama_mata_kuliah' => 'Struktur Data', 'sks' => 4],
        ];

        foreach ($dataMataKuliah as $data) {
            $daftarMataKuliah[$data['kode_mata_kuliah']] = MataKuliah::updateOrCreate(
                ['kode_mata_kuliah' => $data['kode_mata_kuliah']],
                [
                    'nama_mata_kuliah' => $data['nama_mata_kuliah'],
                    'sks' => $data['sks'],
                ],
            );
        }

        $dataAbsensi = [
            ['nim' => '2024001', 'kode_mata_kuliah' => 'IF101', 'nidn' => '0012345678', 'tanggal' => '2026-09-01', 'pertemuan' => 1, 'status' => 'Hadir', 'keterangan' => null],
            ['nim' => '2024002', 'kode_mata_kuliah' => 'IF101', 'nidn' => '0012345678', 'tanggal' => '2026-09-01', 'pertemuan' => 1, 'status' => 'Izin', 'keterangan' => 'Keperluan keluarga'],
            ['nim' => '2023001', 'kode_mata_kuliah' => 'SI201', 'nidn' => '0098765432', 'tanggal' => '2026-09-02', 'pertemuan' => 1, 'status' => 'Sakit', 'keterangan' => 'Surat keterangan dokter'],
            ['nim' => '2023002', 'kode_mata_kuliah' => 'SI201', 'nidn' => '0098765432', 'tanggal' => '2026-09-02', 'pertemuan' => 1, 'status' => 'Alpa', 'keterangan' => null],
            ['nim' => '2022001', 'kode_mata_kuliah' => 'IF202', 'nidn' => '0012345678', 'tanggal' => '2026-09-03', 'pertemuan' => 1, 'status' => 'Hadir', 'keterangan' => null],
        ];

        foreach ($dataAbsensi as $data) {
            Absensi::updateOrCreate(
                [
                    'mahasiswa_id' => $daftarMahasiswa[$data['nim']]->id,
                    'mata_kuliah_id' => $daftarMataKuliah[$data['kode_mata_kuliah']]->id,
                    'tanggal' => $data['tanggal'],
                    'pertemuan' => $data['pertemuan'],
                ],
                [
                    'dosen_id' => $daftarDosen[$data['nidn']]->id,
                    'status' => $data['status'],
                    'keterangan' => $data['keterangan'],
                ],
            );
        }
    }
}
