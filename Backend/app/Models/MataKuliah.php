<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable(['kode_mata_kuliah', 'nama_mata_kuliah', 'sks'])]
class MataKuliah extends Model
{
    public const CREATED_AT = 'dibuat_pada';

    public const UPDATED_AT = 'diperbarui_pada';

    protected $table = 'mata_kuliah';

    /**
     * @return HasMany<Absensi, $this>
     */
    public function absensi(): HasMany
    {
        return $this->hasMany(Absensi::class);
    }
}
