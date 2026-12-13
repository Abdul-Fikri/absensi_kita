<?php

use App\Http\Controllers\Api\AbsensiController;
use App\Http\Controllers\Api\DosenController;
use App\Http\Controllers\Api\MahasiswaController;
use App\Http\Controllers\Api\MataKuliahController;
use Illuminate\Support\Facades\Route;

Route::apiResource('mahasiswa', MahasiswaController::class)
    ->parameters(['mahasiswa' => 'id']);

Route::apiResource('dosen', DosenController::class)
    ->parameters(['dosen' => 'id']);

Route::apiResource('mata-kuliah', MataKuliahController::class)
    ->parameters(['mata-kuliah' => 'id']);

Route::apiResource('absensi', AbsensiController::class)
    ->parameters(['absensi' => 'id']);
