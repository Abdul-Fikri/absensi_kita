<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SimpanDosenRequest extends FormRequest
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
            'nidn' => ['nullable', 'string', 'max:20', Rule::unique('dosen', 'nidn')->ignore($this->route('id'))],
            'nama' => ['required', 'string', 'max:100'],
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
            'nidn.string' => 'NIDN harus berupa teks.',
            'nidn.max' => 'NIDN maksimal 20 karakter.',
            'nidn.unique' => 'NIDN sudah digunakan.',
            'nama.required' => 'Nama dosen wajib diisi.',
            'nama.string' => 'Nama dosen harus berupa teks.',
            'nama.max' => 'Nama dosen maksimal 100 karakter.',
        ];
    }
}
