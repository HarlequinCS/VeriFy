<?php

// The app isn't a browser and the web pages share the API's address,
// so no other website needs to read answers from this server.
return [
    'paths' => ['api/*'],
    'allowed_methods' => [],
    'allowed_origins' => [],
    'allowed_origins_patterns' => [],
    'allowed_headers' => [],
    'exposed_headers' => [],
    'max_age' => 0,
    'supports_credentials' => false,
];
