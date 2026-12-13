<?php

namespace App\Http\Requests\Api;

use Illuminate\Database\Query\Builder;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SimpanAbsensiRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        $id = $this->route('id');
        $aturanUnik = Rule::unique('absensi', 'mahasiswa_id')
            ->where(fn (Builder $kueri) => $kueri
                ->where('mata_kuliah_id', $this->input('mata_kuliah_id'))
                ->where('tanggal', $this->input('tanggal'))
                ->where('pertemuan', $this->input('pertemuan')))
            ->ignore($id);

        return [
            'mahasiswa_id' => ['bail', 'required', 'integer', 'exists:mahasiswa,id', $aturanUnik],
            'dosen_id' => ['required', 'integer', 'exists:dosen,id'],
            'mata_kuliah_id' => ['required', 'integer', 'exists:mata_kuliah,id'],
            'tanggal' => ['required', 'date'],
            'pertemuan' => ['required', 'integer', 'min:1', 'max:255'],
            'status' => ['required', Rule::in(['Hadir', 'Izin', 'Sakit', 'Alpa'])],
            'keterangan' => ['nullable', 'string'],
        ];
    }

    /**
     * Get the validation messages.
     *
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'mahasiswa_id.required' => 'Mahasiswa wajib dipilih.',
            'mahasiswa_id.integer' => 'Mahasiswa harus berupa ID yang valid.',
            'mahasiswa_id.exists' => 'Mahasiswa tidak ditemukan.',
            'mahasiswa_id.unique' => 'Absensi mahasiswa untuk mata kuliah, tanggal, dan pertemuan ini sudah ada.',
            'dosen_id.required' => 'Dosen wajib dipilih.',
            'dosen_id.integer' => 'Dosen harus berupa ID yang valid.',
            'dosen_id.exists' => 'Dosen tidak ditemukan.',
            'mata_kuliah_id.required' => 'Mata kuliah wajib dipilih.',
            'mata_kuliah_id.integer' => 'Mata kuliah harus berupa ID yang valid.',
            'mata_kuliah_id.exists' => 'Mata kuliah tidak ditemukan.',
            'tanggal.required' => 'Tanggal wajib diisi.',
            'tanggal.date' => 'Tanggal harus berupa tanggal yang valid.',
            'pertemuan.required' => 'Pertemuan wajib diisi.',
            'pertemuan.integer' => 'Pertemuan harus berupa angka bulat.',
            'pertemuan.min' => 'Pertemuan harus lebih besar dari nol.',
            'pertemuan.max' => 'Pertemuan maksimal 255.',
            'status.required' => 'Status wajib diisi.',
            'status.in' => 'Status harus Hadir, Izin, Sakit, atau Alpa.',
            'keterangan.string' => 'Keterangan harus berupa teks.',
        ];
    }
}
