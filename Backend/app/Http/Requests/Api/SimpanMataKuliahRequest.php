<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SimpanMataKuliahRequest extends FormRequest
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
        return [
            'kode_mata_kuliah' => ['required', 'string', 'max:20', Rule::unique('mata_kuliah', 'kode_mata_kuliah')->ignore($this->route('id'))],
            'nama_mata_kuliah' => ['required', 'string', 'max:100'],
            'sks' => ['required', 'integer', 'min:1', 'max:255'],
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
        ];
    }
}
