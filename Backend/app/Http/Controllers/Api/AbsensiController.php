<?php

namespace App\Http\Controllers\Api;

use App\Http\Requests\Api\SimpanAbsensiRequest;
use App\Models\Absensi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class AbsensiController extends BaseApiController
{
    public function index(Request $request): JsonResponse
    {
        $kueri = Absensi::query()->with(['mahasiswa', 'dosen', 'mataKuliah']);

        return $this->daftar(
            $request,
            $kueri,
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
