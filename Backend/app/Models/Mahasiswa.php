<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable(['nim', 'nama', 'program_studi', 'angkatan'])]
class Mahasiswa extends Model
{
    public const CREATED_AT = 'dibuat_pada';

    public const UPDATED_AT = 'diperbarui_pada';

    protected $table = 'mahasiswa';

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'angkatan' => 'integer',
        ];
    }

    /**
     * @return HasMany<Absensi, $this>
     */
    public function absensi(): HasMany
    {
        return $this->hasMany(Absensi::class);
    }
}
