<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MataKuliah;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\Response;

class MataKuliahController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json([
            'data' => MataKuliah::all(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'kode_mata_kuliah' => ['required', 'string', 'max:20', Rule::unique('mata_kuliah', 'kode_mata_kuliah')],
            'nama_mata_kuliah' => ['required', 'string', 'max:100'],
            'sks' => ['required', 'integer', 'min:1', 'max:255'],
        ], [
            'kode_mata_kuliah.required' => 'Kode mata kuliah wajib diisi.',
            'kode_mata_kuliah.string' => 'Kode mata kuliah harus berupa teks.',
            'kode_mata_kuliah.max' => 'Kode mata kuliah maksimal 20 karakter.',
            'kode_mata_kuliah.unique' => 'Kode mata kuliah sudah digunakan.',
            'nama_mata_kuliah.required' => 'Nama mata kuliah wajib diisi.',
            'nama_mata_kuliah.string' => 'Nama mata kuliah harus berupa teks.',
            'nama_mata_kuliah.max' => 'Nama mata kuliah maksimal 100 karakter.',
            'sks.required' => 'SKS wajib diisi.',
            'sks.integer' => 'SKS harus berupa angka bulat.',
            'sks.min' => 'SKS harus lebih besar dari nol.',
            'sks.max' => 'SKS maksimal 255.',
        ]);
        $mataKuliah = MataKuliah::create($data);

        return response()->json([
            'pesan' => 'Data mata kuliah berhasil dibuat.',
            'data' => $mataKuliah,
        ], Response::HTTP_CREATED);
    }

    public function show(string $id): JsonResponse
    {
        $mataKuliah = MataKuliah::findOrFail($id);

        return response()->json([
            'data' => $mataKuliah,
        ]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $mataKuliah = MataKuliah::findOrFail($id);
        $data = $request->validate([
            'kode_mata_kuliah' => ['required', 'string', 'max:20', Rule::unique('mata_kuliah', 'kode_mata_kuliah')->ignore($id)],
            'nama_mata_kuliah' => ['required', 'string', 'max:100'],
            'sks' => ['required', 'integer', 'min:1', 'max:255'],
        ], [
            'kode_mata_kuliah.required' => 'Kode mata kuliah wajib diisi.',
            'kode_mata_kuliah.string' => 'Kode mata kuliah harus berupa teks.',
            'kode_mata_kuliah.max' => 'Kode mata kuliah maksimal 20 karakter.',
            'kode_mata_kuliah.unique' => 'Kode mata kuliah sudah digunakan.',
            'nama_mata_kuliah.required' => 'Nama mata kuliah wajib diisi.',
            'nama_mata_kuliah.string' => 'Nama mata kuliah harus berupa teks.',
            'nama_mata_kuliah.max' => 'Nama mata kuliah maksimal 100 karakter.',
            'sks.required' => 'SKS wajib diisi.',
            'sks.integer' => 'SKS harus berupa angka bulat.',
            'sks.min' => 'SKS harus lebih besar dari nol.',
            'sks.max' => 'SKS maksimal 255.',
        ]);
        $mataKuliah->update($data);

        return response()->json([
            'pesan' => 'Data mata kuliah berhasil diperbarui.',
            'data' => $mataKuliah->refresh(),
        ]);
    }

    public function destroy(string $id): Response
    {
        $mataKuliah = MataKuliah::findOrFail($id);
        $mataKuliah->delete();

        return response()->noContent();
    }
}
