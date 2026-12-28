<?php

return [
    'firebase' => [
        'project_id' => env('FIREBASE_PROJECT_ID'),
        // Local testing only, for example 127.0.0.1:9099 and 127.0.0.1:8080.
        'auth_emulator' => env('FIREBASE_AUTH_EMULATOR_HOST'),
        'firestore_emulator' => env('FIRESTORE_EMULATOR_HOST'),
        // Public identifier used by the account deletion web page. Not a secret.
        'web_api_key' => env('FIREBASE_WEB_API_KEY'),
    ],
    'deepseek' => [
        'key' => env('DEEPSEEK_API_KEY'),
        'model' => env('DEEPSEEK_MODEL', 'deepseek-flash'),
        'url' => 'https://api.deepseek.com/chat/completions',
    ],
    'safe_browsing' => [
        'key' => env('SAFE_BROWSING_API_KEY'),
        'url' => 'https://safebrowsing.googleapis.com/v4/threatMatches:find',
    ],

    // Makes it harder to dodge the daily limits with extra accounts.
    'require_verified_email' => (bool) env('REQUIRE_VERIFIED_EMAIL', true),

    'contact_email' => env('CONTACT_EMAIL', 'verify@scanwithveritas.tech'),
    'download_url' => 'https://github.com/HarlequinCS/VeriFy/releases/latest',

    'avatars' => ['shield', 'cat', 'rocket', 'leaf', 'star', 'music', 'book', 'football'],

    // Checks each account can make per day. These protect the DeepSeek credit.
    'daily_scan_limits' => [
        'message' => (int) env('DAILY_MESSAGE_LIMIT', 10),
        'link' => (int) env('DAILY_LINK_LIMIT', 10),
        'image' => (int) env('DAILY_IMAGE_LIMIT', 5),
    ],
    'daily_report_limit' => 20,

    // Paid AI requests for everyone together. After this, checks use the other methods only.
    'daily_ai_limit' => (int) env('DAILY_AI_LIMIT', 500),

    'requests_per_minute' => 60,

    // Different users who must report a domain before it affects a score.
    'report_threshold' => 3,

    'thresholds' => ['scam' => 70, 'suspicious' => 35],

    'scam_types' => [
        'phishing', 'impersonation', 'parcel', 'prize', 'job', 'loan',
        'investment', 'family_emergency', 'malicious_app', 'other', 'none',
    ],

    'official_domains' => [
        'gov.my', 'edu.my', 'maybank2u.com.my', 'maybank.com', 'cimbclicks.com.my', 'cimb.com.my',
        'pbebank.com', 'rhbgroup.com', 'hlb.com.my', 'bankislam.com', 'bankislam.com.my',
        'mybsn.com.my', 'bsn.com.my', 'ambank.com.my', 'touchngo.com.my', 'tngdigital.com.my',
        'pos.com.my', 'poslaju.com.my', 'jtexpress.my', 'dhl.com', 'shopee.com.my', 'lazada.com.my',
        'grab.com', 'google.com', 'facebook.com', 'whatsapp.com', 'microsoft.com', 'apple.com',
        'netflix.com', 'paypal.com', 'maxis.com.my', 'celcomdigi.com', 'tnb.com.my', 'airasia.com',
    ],

    'brands' => [
        'maybank', 'cimb', 'publicbank', 'pbebank', 'rhb', 'hongleong', 'bankislam', 'ambank',
        'touchngo', 'tngdigital', 'poslaju', 'posmalaysia', 'jtexpress', 'dhl', 'shopee', 'lazada',
        'grab', 'google', 'facebook', 'whatsapp', 'microsoft', 'netflix', 'paypal', 'lhdn', 'kwsp',
        'perkeso', 'pdrm', 'mysejahtera', 'celcomdigi', 'airasia',
    ],

    'shorteners' => [
        'bit.ly', 'tinyurl.com', 't.co', 'goo.gl', 'is.gd', 'cutt.ly', 'rb.gy', 'ow.ly',
        's.id', 'shorturl.at', 'tiny.cc', 'rebrand.ly',
    ],

    'risky_tlds' => ['xyz', 'top', 'click', 'icu', 'buzz', 'cyou', 'cfd', 'sbs', 'rest', 'vip', 'loan', 'win'],
];
