<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Absensi;
use Illuminate\Database\Query\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\Response;

class AbsensiController extends Controller
{
    public function index(): JsonResponse
    {
        return response()->json([
            'data' => Absensi::with(['mahasiswa', 'dosen', 'mataKuliah'])->get(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'mahasiswa_id' => [
                'bail',
                'required',
                'integer',
                'exists:mahasiswa,id',
                Rule::unique('absensi', 'mahasiswa_id')
                    ->where(fn (Builder $kueri) => $kueri
                        ->where('mata_kuliah_id', $request->input('mata_kuliah_id'))
                        ->where('tanggal', $request->input('tanggal'))
                        ->where('pertemuan', $request->input('pertemuan'))),
            ],
            'dosen_id' => ['required', 'integer', 'exists:dosen,id'],
            'mata_kuliah_id' => ['required', 'integer', 'exists:mata_kuliah,id'],
            'tanggal' => ['required', 'date'],
            'pertemuan' => ['required', 'integer', 'min:1', 'max:255'],
            'status' => ['required', Rule::in(['Hadir', 'Izin', 'Sakit', 'Alpa'])],
            'keterangan' => ['nullable', 'string'],
        ]);
        $absensi = Absensi::create($data)->load(['mahasiswa', 'dosen', 'mataKuliah']);

        return response()->json([
            'pesan' => 'Data absensi berhasil dibuat.',
            'data' => $absensi,
        ], Response::HTTP_CREATED);
    }

    public function show(string $id): JsonResponse
    {
        $absensi = Absensi::with(['mahasiswa', 'dosen', 'mataKuliah'])->findOrFail($id);

        return response()->json([
            'data' => $absensi,
        ]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $absensi = Absensi::findOrFail($id);
        $data = $request->validate([
            'mahasiswa_id' => [
                'bail',
                'required',
                'integer',
                'exists:mahasiswa,id',
                Rule::unique('absensi', 'mahasiswa_id')
                    ->where(fn (Builder $kueri) => $kueri
                        ->where('mata_kuliah_id', $request->input('mata_kuliah_id'))
                        ->where('tanggal', $request->input('tanggal'))
                        ->where('pertemuan', $request->input('pertemuan')))
                    ->ignore($id),
            ],
            'dosen_id' => ['required', 'integer', 'exists:dosen,id'],
            'mata_kuliah_id' => ['required', 'integer', 'exists:mata_kuliah,id'],
            'tanggal' => ['required', 'date'],
            'pertemuan' => ['required', 'integer', 'min:1', 'max:255'],
            'status' => ['required', Rule::in(['Hadir', 'Izin', 'Sakit', 'Alpa'])],
            'keterangan' => ['nullable', 'string'],
        ]);
        $absensi->update($data);
        $absensi->load(['mahasiswa', 'dosen', 'mataKuliah']);

        return response()->json([
            'pesan' => 'Data absensi berhasil diperbarui.',
            'data' => $absensi,
        ]);
    }

    public function destroy(string $id): Response
    {
        $absensi = Absensi::findOrFail($id);
        $absensi->delete();

        return response()->noContent();
    }
}
