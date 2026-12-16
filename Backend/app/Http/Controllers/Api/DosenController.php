<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Dosen;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\Response;

class DosenController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json([
            'data' => Dosen::all(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'nidn' => ['nullable', 'string', 'max:20', Rule::unique('dosen', 'nidn')],
            'nama' => ['required', 'string', 'max:100'],
        ], [
            'nidn.string' => 'NIDN harus berupa teks.',
            'nidn.max' => 'NIDN maksimal 20 karakter.',
            'nidn.unique' => 'NIDN sudah digunakan.',
            'nama.required' => 'Nama dosen wajib diisi.',
            'nama.string' => 'Nama dosen harus berupa teks.',
            'nama.max' => 'Nama dosen maksimal 100 karakter.',
        ]);
        $dosen = Dosen::create($data);

        return response()->json([
            'pesan' => 'Data dosen berhasil dibuat.',
            'data' => $dosen,
        ], Response::HTTP_CREATED);
    }

    public function show(string $id): JsonResponse
    {
        $dosen = Dosen::findOrFail($id);

        return response()->json([
            'data' => $dosen,
        ]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $dosen = Dosen::findOrFail($id);
        $data = $request->validate([
            'nidn' => ['nullable', 'string', 'max:20', Rule::unique('dosen', 'nidn')->ignore($id)],
            'nama' => ['required', 'string', 'max:100'],
        ]);
        $dosen->update($data);

        return response()->json([
            'pesan' => 'Data dosen berhasil diperbarui.',
            'data' => $dosen->refresh(),
        ]);
    }

    public function destroy(string $id): Response
    {
        $dosen = Dosen::findOrFail($id);
        $dosen->delete();
        return response()->noContent();
    }
}
