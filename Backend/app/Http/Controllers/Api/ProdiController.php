<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Prodi;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\Response;

class ProdiController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json([
            'data' => Prodi::all(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'prodi' => ['required', 'string', 'max:100', Rule::unique('prodi', 'prodi')],
            'kode' => ['required', 'string', 'max:10', Rule::unique('prodi', 'kode')],
        ], [
            'prodi.required' => 'Nama prodi wajib diisi.',
            'prodi.string' => 'Nama prodi harus berupa teks.',
            'prodi.max' => 'Nama prodi maksimal 100 karakter.',
            'prodi.unique' => 'Nama prodi sudah terdaftar.',
            'kode.required' => 'Kode prodi wajib diisi.',
            'kode.string' => 'Kode prodi harus berupa teks.',
            'kode.max' => 'Kode prodi maksimal 10 karakter.',
            'kode.unique' => 'Kode prodi sudah digunakan.',
        ]);

        $prodi = Prodi::create($data);

        return response()->json([
            'pesan' => 'Data prodi berhasil dibuat.',
            'data' => $prodi,
        ], Response::HTTP_CREATED);
    }

    public function show(string $id): JsonResponse
    {
        $prodi = Prodi::findOrFail($id);

        return response()->json([
            'data' => $prodi,
        ]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $prodi = Prodi::findOrFail($id);

        $data = $request->validate([
            'prodi' => ['required', 'string', 'max:100', Rule::unique('prodi', 'prodi')->ignore($prodi->id)],
            'kode' => ['required', 'string', 'max:10', Rule::unique('prodi', 'kode')->ignore($prodi->id)],
        ], [
            'prodi.required' => 'Nama prodi wajib diisi.',
            'prodi.string' => 'Nama prodi harus berupa teks.',
            'prodi.max' => 'Nama prodi maksimal 100 karakter.',
            'prodi.unique' => 'Nama prodi sudah terdaftar.',
            'kode.required' => 'Kode prodi wajib diisi.',
            'kode.string' => 'Kode prodi harus berupa teks.',
            'kode.max' => 'Kode prodi maksimal 10 karakter.',
            'kode.unique' => 'Kode prodi sudah digunakan.',
        ]);

        $prodi->update($data);

        return response()->json([
            'pesan' => 'Data prodi berhasil diperbarui.',
            'data' => $prodi->refresh(),
        ]);
    }

    public function destroy(string $id): Response
    {
        $prodi = Prodi::findOrFail($id);
        $prodi->delete();

        return response()->noContent();
    }
}
