<?php

namespace App\Http\Controllers\Api;

use App\Http\Requests\Api\SimpanMataKuliahRequest;
use App\Models\MataKuliah;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class MataKuliahController extends BaseApiController
{
    public function index(Request $request): JsonResponse
    {
        return $this->daftar(
            $request,
            MataKuliah::query(),
            ['kode_mata_kuliah', 'nama_mata_kuliah'],
            ['id', 'kode_mata_kuliah', 'nama_mata_kuliah', 'sks'],
            'Daftar mata kuliah berhasil ditemukan.',
        );
    }

    public function store(SimpanMataKuliahRequest $request): JsonResponse
    {
        $mataKuliah = MataKuliah::create($request->validated());

        return response()->json([
            'pesan' => 'Data mata kuliah berhasil dibuat.',
            'data' => $mataKuliah,
        ], Response::HTTP_CREATED);
    }

    public function show(string $id): JsonResponse
    {
        $mataKuliah = MataKuliah::findOrFail($id);

        return response()->json([
            'pesan' => 'Data mata kuliah berhasil ditemukan.',
            'data' => $mataKuliah,
        ]);
    }

    public function update(SimpanMataKuliahRequest $request, string $id): JsonResponse
    {
        $mataKuliah = MataKuliah::findOrFail($id);
        $mataKuliah->update($request->validated());

        return response()->json([
            'pesan' => 'Data mata kuliah berhasil diperbarui.',
            'data' => $mataKuliah->refresh(),
        ]);
    }

    public function destroy(string $id): Response
    {
        return $this->hapus(MataKuliah::findOrFail($id));
    }
}
