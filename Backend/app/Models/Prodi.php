<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'kode_prodi',
    'nama_prodi',
    'jenjang',
])]
class Prodi extends Model
{
    public const CREATED_AT = 'dibuat_pada';
    public const UPDATED_AT = 'diperbarui_pada';

    protected $table = 'prodi';

    public function mahasiswa(): HasMany
{
    return $this->hasMany(Mahasiswa::class);
}
}