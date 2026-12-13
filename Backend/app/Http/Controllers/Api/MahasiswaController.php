<?php

namespace App\Http\Controllers\Api;

use App\Http\Requests\Api\SimpanMahasiswaRequest;
use App\Models\Mahasiswa;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class MahasiswaController extends BaseApiController
{
    public function index(Request $request): JsonResponse
    {
        return $this->daftar(
            $request,
            Mahasiswa::query(),
            ['nim', 'nama', 'program_studi'],
            ['id', 'nim', 'nama', 'program_studi', 'angkatan'],
            'Daftar mahasiswa berhasil ditemukan.',
        );
    }

    public function store(SimpanMahasiswaRequest $request): JsonResponse
    {
        $mahasiswa = Mahasiswa::create($request->validated());

        return response()->json([
            'pesan' => 'Data mahasiswa berhasil dibuat.',
            'data' => $mahasiswa,
        ], Response::HTTP_CREATED);
    }

    public function show(string $id): JsonResponse
    {
        $mahasiswa = Mahasiswa::findOrFail($id);

        return response()->json([
            'pesan' => 'Data mahasiswa berhasil ditemukan.',
            'data' => $mahasiswa,
        ]);
    }

    public function update(SimpanMahasiswaRequest $request, string $id): JsonResponse
    {
        $mahasiswa = Mahasiswa::findOrFail($id);
        $mahasiswa->update($request->validated());

        return response()->json([
            'pesan' => 'Data mahasiswa berhasil diperbarui.',
            'data' => $mahasiswa->refresh(),
        ]);
    }

    public function destroy(string $id): Response
    {
        return $this->hapus(Mahasiswa::findOrFail($id));
    }
}
