<?php

namespace App\Http\Controllers\Api;

use App\Http\Requests\Api\SimpanDosenRequest;
use App\Models\Dosen;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class DosenController extends BaseApiController
{
    public function index(Request $request): JsonResponse
    {
        return $this->daftar(
            $request,
            Dosen::query(),
            ['nidn', 'nama'],
            ['id', 'nidn', 'nama'],
            'Daftar dosen berhasil ditemukan.',
        );
    }

    public function store(SimpanDosenRequest $request): JsonResponse
    {
        $dosen = Dosen::create($request->validated());

        return response()->json([
            'pesan' => 'Data dosen berhasil dibuat.',
            'data' => $dosen,
        ], Response::HTTP_CREATED);
    }

    public function show(string $id): JsonResponse
    {
        $dosen = Dosen::findOrFail($id);

        return response()->json([
            'pesan' => 'Data dosen berhasil ditemukan.',
            'data' => $dosen,
        ]);
    }

    public function update(SimpanDosenRequest $request, string $id): JsonResponse
    {
        $dosen = Dosen::findOrFail($id);
        $dosen->update($request->validated());

        return response()->json([
            'pesan' => 'Data dosen berhasil diperbarui.',
            'data' => $dosen->refresh(),
        ]);
    }

    public function destroy(string $id): Response
    {
        return $this->hapus(Dosen::findOrFail($id));
    }
}
