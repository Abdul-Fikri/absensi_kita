<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {

    public function up(): void
    {
        Schema::create('mahasiswa', function (Blueprint $table) {
            $table->id();
            $table->string('nim', 20)->unique();
            $table->string('nama', 100);

            $table->foreignId('prodi_id')
                ->constrained('prodi')
                ->restrictOnDelete()
                ->restrictOnUpdate();

            $table->year('angkatan');
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diperbarui_pada')->nullable();
        });

        Schema::create('dosen', function (Blueprint $table) {
            $table->id();
            $table->string('nidn', 20)->nullable()->unique();
            $table->string('nama', 100);
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diperbarui_pada')->nullable();
        });

        Schema::create('mata_kuliah', function (Blueprint $table) {
            $table->id();
            $table->string('kode_mata_kuliah', 20)->unique();
            $table->string('nama_mata_kuliah', 100);
            $table->unsignedTinyInteger('sks');
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diperbarui_pada')->nullable();
        });

        Schema::create('absensi', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mahasiswa_id')->constrained('mahasiswa')->restrictOnDelete()->restrictOnUpdate();
            $table->foreignId('dosen_id')->constrained('dosen')->restrictOnDelete()->restrictOnUpdate();
            $table->foreignId('mata_kuliah_id')->constrained('mata_kuliah')->restrictOnDelete()->restrictOnUpdate();
            $table->date('tanggal');
            $table->unsignedTinyInteger('pertemuan');
            $table->string('status', 10);
            $table->text('keterangan')->nullable();
            $table->timestamp('dibuat_pada')->nullable();
            $table->timestamp('diperbarui_pada')->nullable();
            $table->unique(
                ['mahasiswa_id', 'mata_kuliah_id', 'tanggal', 'pertemuan'],
                'absensi_mahasiswa_mk_tanggal_pertemuan_unique',
            );
        });

        if (DB::getDriverName() === 'mysql') {
            DB::statement(
                "ALTER TABLE absensi ADD CONSTRAINT absensi_status_check CHECK (BINARY status IN ('Hadir', 'Izin', 'Sakit', 'Alpa'))"
            );
        }
    }


    public function down(): void
    {
        Schema::dropIfExists('absensi');
        Schema::dropIfExists('mata_kuliah');
        Schema::dropIfExists('dosen');
        Schema::dropIfExists('mahasiswa');
    }
};
