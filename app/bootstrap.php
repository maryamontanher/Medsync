<?php
/**
 * Ponto de entrada comum de todas as páginas.
 *
 * Uso (a partir de public/ ou de uma subpasta de public/):
 *   require_once __DIR__ . '/../app/bootstrap.php';      // public/*.php
 *   require_once __DIR__ . '/../../app/bootstrap.php';   // public/<modulo>/*.php
 */

define('BASE_PATH', dirname(__DIR__));
define('PUBLIC_PATH', BASE_PATH . '/public');
define('UPLOADS_PATH', PUBLIC_PATH . '/uploads');

// ---------------------------------------------------------------------------
// Configuração
// ---------------------------------------------------------------------------

/**
 * Lê um valor de configuração das variáveis de ambiente (arquivo .env do Docker).
 * A chave usa notação de ponto: config('db.host') lê DB_HOST,
 * config('mail.from_email') lê MAIL_FROM_EMAIL.
 */
function config(string $key, $default = null)
{
    $value = getenv(strtoupper(str_replace('.', '_', $key)));
    return ($value === false || $value === '') ? $default : $value;
}

/** Monta uma URL absoluta a partir da pasta public, ex.: url('login.php'). */
function url(string $path = ''): string
{
    return rtrim((string) config('app.url', 'http://localhost'), '/') . '/' . ltrim($path, '/');
}

/** Atalho para escapar saída HTML. */
function e($value): string
{
    return htmlspecialchars((string) $value, ENT_QUOTES, 'UTF-8');
}

// ---------------------------------------------------------------------------
// Erros: nunca exibir detalhes em produção
// ---------------------------------------------------------------------------
$debug = filter_var(config('app.debug', false), FILTER_VALIDATE_BOOLEAN);
ini_set('display_errors', $debug ? '1' : '0');
ini_set('log_errors', '1');
error_reporting(E_ALL);

// ---------------------------------------------------------------------------
// Dependências (Composer)
// ---------------------------------------------------------------------------
if (is_file(BASE_PATH . '/vendor/autoload.php')) {
    require_once BASE_PATH . '/vendor/autoload.php';
}

require_once __DIR__ . '/database.php';
require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/mailer.php';
require_once __DIR__ . '/upload.php';

// ---------------------------------------------------------------------------
// Sessão com cookies seguros
// ---------------------------------------------------------------------------
if (session_status() === PHP_SESSION_NONE) {
    $https = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off');
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'secure'   => $https,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    ini_set('session.use_strict_mode', '1');
    session_start();
}
