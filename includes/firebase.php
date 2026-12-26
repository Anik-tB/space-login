<?php
/**
 * Checks Firebase ID tokens. Without this check anyone could log in as anyone
 * by sending the email address of another user.
 */
function firebaseCertificates(): array {
    $file = config('FIREBASE_CERTS_FILE');
    if ($file) {
        return json_decode((string)file_get_contents($file), true) ?: [];
    }
    $cache = storagePath('cache') . '/firebase-certs.json';
    if (is_file($cache) && time() - filemtime($cache) < 3600) {
        return json_decode((string)file_get_contents($cache), true) ?: [];
    }
    $json = @file_get_contents('https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com', false,
        stream_context_create(['http' => ['timeout' => 5]]));
    if ($json !== false && json_decode($json, true)) {
        file_put_contents($cache, $json, LOCK_EX);
        return json_decode($json, true);
    }
    return is_file($cache) ? (json_decode((string)file_get_contents($cache), true) ?: []) : [];
}

/** The claims of a valid token, or null. */
function verifyFirebaseToken(string $token, string $projectId, array $certificates, ?int $now = null): ?array {
    $now ??= time();
    $parts = explode('.', $token);
    if (count($parts) !== 3) {
        return null;
    }
    $decode = fn(string $text) => base64_decode(strtr($text, '-_', '+/'), true);
    $header = json_decode((string)$decode($parts[0]), true);
    $claims = json_decode((string)$decode($parts[1]), true);
    $certificate = is_array($header) && is_string($header['kid'] ?? null) ? ($certificates[$header['kid']] ?? null) : null;
    if (!is_array($claims) || ($header['alg'] ?? '') !== 'RS256' || !$certificate) {
        return null;
    }
    $key = openssl_pkey_get_public($certificate);
    if (!$key || openssl_verify("$parts[0].$parts[1]", (string)$decode($parts[2]), $key, OPENSSL_ALGO_SHA256) !== 1) {
        return null;
    }
    $valid = ($claims['aud'] ?? '') === $projectId && ($claims['iss'] ?? '') === "https://securetoken.google.com/$projectId"
        && ($claims['exp'] ?? 0) > $now && ($claims['iat'] ?? PHP_INT_MAX) <= $now + 60 && !empty($claims['sub']);
    return $valid ? $claims : null;
}
