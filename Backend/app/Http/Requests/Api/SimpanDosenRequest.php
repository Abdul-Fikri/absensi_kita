<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SimpanDosenRequest extends FormRequest
{
   
    public function authorize(): bool
    {
        return true;
    }


    public function rules(): array
    {
        return [
            'nidn' => ['nullable', 'string', 'max:20', Rule::unique('dosen', 'nidn')->ignore($this->route('id'))],
            'nama' => ['required', 'string', 'max:100'],
        ];
    }

    
    public function messages(): array
    {
        return [
            'nidn.string' => 'harus berupa teks.',
            'nidn.max' => 'maksimal 20.',
            'nidn.unique' => 'NIDN sudah digunakan.',
            'nama.required' => 'Nama wajib diisi.',
            'nama.string' => 'Nama harus berupa teks.',
            'nama.max' => 'maksimal 100 karakter.',
        ];
    }
}
