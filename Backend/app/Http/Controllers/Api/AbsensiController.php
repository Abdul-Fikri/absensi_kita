<?php

namespace App\Http\Controllers\Api;

use App\Http\Requests\Api\SimpanAbsensiRequest;
use App\Models\Absensi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\Response;

class AbsensiController extends BaseApiController
{
    public function index(Request $request): JsonResponse
    {
        $request->validate([
            'tanggal' => ['sometimes', 'date'],
            'mahasiswa_id' => ['sometimes', 'integer', 'exists:mahasiswa,id'],
            'dosen_id' => ['sometimes', 'integer', 'exists:dosen,id'],
            'mata_kuliah_id' => ['sometimes', 'integer', 'exists:mata_kuliah,id'],
            'status' => ['sometimes', Rule::in(['Hadir', 'Izin', 'Sakit', 'Alpa'])],
        ], [
            'tanggal.date' => 'Filter tanggal harus berupa tanggal yang valid.',
            'mahasiswa_id.integer' => 'Filter mahasiswa harus berupa ID yang valid.',
            'mahasiswa_id.exists' => 'Mahasiswa pada filter tidak ditemukan.',
            'dosen_id.integer' => 'Filter dosen harus berupa ID yang valid.',
            'dosen_id.exists' => 'Dosen pada filter tidak ditemukan.',
            'mata_kuliah_id.integer' => 'Filter mata kuliah harus berupa ID yang valid.',
            'mata_kuliah_id.exists' => 'Mata kuliah pada filter tidak ditemukan.',
            'status.in' => 'Filter status harus Hadir, Izin, Sakit, atau Alpa.',
        ]);

        $kueri = Absensi::query()->with(['mahasiswa', 'dosen', 'mataKuliah']);

        foreach (['mahasiswa_id', 'dosen_id', 'mata_kuliah_id', 'status'] as $kolom) {
            if ($request->filled($kolom)) {
                $kueri->where($kolom, $request->query($kolom));
            }
        }

        if ($request->filled('tanggal')) {
            $kueri->whereDate('tanggal', $request->query('tanggal'));
        }

        return $this->daftar(
            $request,
            $kueri,
            ['status', 'tanggal', 'keterangan'],
            ['id', 'tanggal', 'pertemuan', 'status', 'dibuat_pada'],
            'Daftar absensi berhasil ditemukan.',
        );
    }

    public function store(SimpanAbsensiRequest $request): JsonResponse
    {
        $absensi = Absensi::create($request->validated())->load(['mahasiswa', 'dosen', 'mataKuliah']);

        return response()->json([
            'pesan' => 'Data absensi berhasil dibuat.',
            'data' => $absensi,
        ], Response::HTTP_CREATED);
    }

    public function show(string $id): JsonResponse
    {
        $absensi = Absensi::with(['mahasiswa', 'dosen', 'mataKuliah'])->findOrFail($id);

        return response()->json([
            'pesan' => 'Data absensi berhasil ditemukan.',
            'data' => $absensi,
        ]);
    }

    public function update(SimpanAbsensiRequest $request, string $id): JsonResponse
    {
        $absensi = Absensi::findOrFail($id);
        $absensi->update($request->validated());
        $absensi->load(['mahasiswa', 'dosen', 'mataKuliah']);

        return response()->json([
            'pesan' => 'Data absensi berhasil diperbarui.',
            'data' => $absensi,
        ]);
    }

    public function destroy(string $id): Response
    {
        return $this->hapus(Absensi::findOrFail($id));
    }
}
