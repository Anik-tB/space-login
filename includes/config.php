<?php
/**
 * Settings. Values come from the environment, or from a .env file next to
 * index.html (see .env.example). The environment wins.
 */
if (!function_exists('config')) {
    function config(string $key, ?string $default = null): ?string {
        static $file = null;
        $value = getenv($key);
        if ($value !== false && $value !== '') {
            return $value;
        }
        if ($file === null) {
            $file = [];
            $path = dirname(__DIR__) . '/.env';
            foreach (is_readable($path) ? file($path, FILE_IGNORE_NEW_LINES) : [] as $line) {
                $line = trim(preg_replace('/^\xEF\xBB\xBF/', '', $line));
                if ($line === '' || $line[0] === '#' || !str_contains($line, '=')) {
                    continue;
                }
                [$name, $text] = explode('=', $line, 2);
                $file[trim($name)] = trim(trim($text), "\"'");
            }
        }
        return isset($file[$key]) && $file[$key] !== '' ? $file[$key] : $default;
    }

    /** A private folder for files the web server must not hand out. */
    function storagePath(string $sub = ''): string {
        $dir = rtrim(config('STORAGE_DIR', dirname(__DIR__) . '/storage'), '/\\') . ($sub !== '' ? '/' . $sub : '');
        if (!is_dir($dir)) {
            @mkdir($dir, 0750, true);
        }
        return $dir;
    }

    /** The address of the site, without a slash at the end. Never taken from the Host header. */
    function appUrl(): string {
        return rtrim(config('APP_URL', 'http://localhost/space-login'), '/');
    }
}
