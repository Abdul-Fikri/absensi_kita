<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\Response;

abstract class BaseApiController extends Controller
{
    /**
     * Menyusun daftar data dengan pencarian, pengurutan aman, dan pagination.
     *
     * @template TModel of Model
     *
     * @param  Builder<TModel>  $kueri
     * @param  array<int, string>  $kolomPencarian
     * @param  array<int, string>  $kolomPengurutan
     */
    protected function daftar(
        Request $request,
        Builder $kueri,
        array $kolomPencarian,
        array $kolomPengurutan,
        string $pesan,
    ): JsonResponse {
        $parameter = $request->validate([
            'cari' => ['sometimes', 'string', 'max:100'],
            'urutkan' => ['sometimes', Rule::in($kolomPengurutan)],
            'arah' => ['sometimes', Rule::in(['asc', 'desc'])],
            'per_halaman' => ['sometimes', 'integer', 'min:1', 'max:100'],
            'halaman' => ['sometimes', 'integer', 'min:1'],
        ], [
            'cari.string' => 'Pencarian harus berupa teks.',
            'cari.max' => 'Pencarian maksimal 100 karakter.',
            'urutkan.in' => 'Kolom pengurutan tidak diizinkan.',
            'arah.in' => 'Arah pengurutan harus asc atau desc.',
            'per_halaman.integer' => 'Jumlah data per halaman harus berupa angka.',
            'per_halaman.min' => 'Jumlah data per halaman minimal 1.',
            'per_halaman.max' => 'Jumlah data per halaman maksimal 100.',
            'halaman.integer' => 'Nomor halaman harus berupa angka.',
            'halaman.min' => 'Nomor halaman minimal 1.',
        ]);

        if (isset($parameter['cari']) && $parameter['cari'] !== '') {
            $pencarian = $parameter['cari'];
            $kueri->where(function (Builder $subkueri) use ($kolomPencarian, $pencarian): void {
                foreach ($kolomPencarian as $indeks => $kolom) {
                    $metode = $indeks === 0 ? 'where' : 'orWhere';
                    $subkueri->{$metode}($kolom, 'like', "%{$pencarian}%");
                }
            });
        }

        $kolom = $parameter['urutkan'] ?? 'id';
        $arah = $parameter['arah'] ?? 'asc';
        $data = $kueri
            ->orderBy($kolom, $arah)
            ->paginate(
                (int) ($parameter['per_halaman'] ?? 15),
                ['*'],
                'halaman',
                (int) ($parameter['halaman'] ?? 1),
            );

        return response()->json([
            'pesan' => $pesan,
            'data' => $data->items(),
            'halaman' => [
                'halaman_saat_ini' => $data->currentPage(),
                'jumlah_halaman' => $data->lastPage(),
                'data_per_halaman' => $data->perPage(),
                'jumlah_data' => $data->total(),
            ],
        ]);
    }

    protected function hapus(Model $data): Response
    {
        $data->delete();

        return response()->noContent();
    }
}
