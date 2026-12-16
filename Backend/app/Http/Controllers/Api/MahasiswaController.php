<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Mahasiswa;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\Response;

class MahasiswaController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json([
            'data' => Mahasiswa::with('prodi')->get(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'nim' => ['required', 'string', 'max:20', Rule::unique('mahasiswa', 'nim')],
            'nama' => ['required', 'string', 'max:100'],
            'prodi_id' => ['required', 'integer', 'exists:prodi,id'],
            'angkatan' => ['required', 'integer', 'between:1901,2155'],
        ]);
        $mahasiswa = Mahasiswa::create($data)->load('prodi');

        return response()->json([
            'pesan' => 'Data mahasiswa berhasil dibuat.',
            'data' => $mahasiswa,
        ], Response::HTTP_CREATED);
    }

    public function show(string $id): JsonResponse
    {
        $mahasiswa = Mahasiswa::with('prodi')->findOrFail($id);

        return response()->json([
            'data' => $mahasiswa,
        ]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $mahasiswa = Mahasiswa::findOrFail($id);
        $data = $request->validate([
            'nim' => ['required', 'string', 'max:20', Rule::unique('mahasiswa', 'nim')->ignore($id)],
            'nama' => ['required', 'string', 'max:100'],
            'prodi_id' => ['required', 'integer', 'exists:prodi,id'],
            'angkatan' => ['required', 'integer', 'between:1901,2155'],
        ]);
        $mahasiswa->update($data);

        return response()->json([
            'pesan' => 'Data mahasiswa berhasil diperbarui.',
            'data' => $mahasiswa->refresh()->load('prodi'),
        ]);
    }

    public function destroy(string $id): Response
    {
        $mahasiswa = Mahasiswa::findOrFail($id);
        $mahasiswa->delete();

        return response()->noContent();
    }
}
