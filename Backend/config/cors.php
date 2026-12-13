<?php

$lingkunganLokal = env('APP_ENV') === 'local';

return [
    'paths' => ['api/*', 'sanctum/csrf-cookie'],

    'allowed_methods' => $lingkunganLokal
        ? ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS']
        : ['*'],

    'allowed_origins' => $lingkunganLokal ? [] : ['*'],

    'allowed_origins_patterns' => $lingkunganLokal
        ? ['#^http://(?:localhost|127\.0\.0\.1)(?::[0-9]{1,5})?$#']
        : [],

    'allowed_headers' => $lingkunganLokal ? ['Accept', 'Content-Type'] : ['*'],

    'exposed_headers' => [],

    'max_age' => 0,

    'supports_credentials' => false,
];
