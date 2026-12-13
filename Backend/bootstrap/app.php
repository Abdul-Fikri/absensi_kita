<?php

use App\Http\Middleware\HandleAppearance;
use App\Http\Middleware\HandleInertiaRequests;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Middleware\AddLinkHeadersForPreloadedAssets;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->encryptCookies(except: ['appearance', 'sidebar_state']);

        $middleware->web(append: [
            HandleAppearance::class,
            HandleInertiaRequests::class,
            AddLinkHeadersForPreloadedAssets::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );

        $exceptions->render(function (ValidationException $exception, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            return response()->json([
                'pesan' => 'Validasi gagal',
                'kesalahan' => $exception->errors(),
            ], 422);
        });

        $exceptions->render(function (HttpExceptionInterface $exception, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            return response()->json([
                'pesan' => $exception->getStatusCode() === 404
                    ? 'Data tidak ditemukan'
                    : 'Permintaan API gagal',
            ], $exception->getStatusCode());
        });

        $exceptions->render(function (QueryException $exception, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            $infoKesalahan = $exception->errorInfo ?? [];
            $kodeKesalahan = $infoKesalahan[1] ?? null;
            $pesanKesalahan = $infoKesalahan[2] ?? '';

            if (
                $kodeKesalahan === 1451
                || ($kodeKesalahan === 19 && str_contains($pesanKesalahan, 'FOREIGN KEY constraint failed'))
            ) {
                return response()->json([
                    'pesan' => 'Data tidak dapat dihapus karena masih digunakan oleh absensi.',
                ], 409);
            }

            return response()->json([
                'pesan' => 'Terjadi kesalahan server',
            ], 500);
        });

        $exceptions->render(function (Throwable $exception, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            return response()->json([
                'pesan' => 'Terjadi kesalahan server',
            ], 500);
        });
    })->create();
