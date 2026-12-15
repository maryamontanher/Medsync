<?php
/**
 * Conexão com o banco de dados (MySQL/MariaDB via mysqli).
 * Os dados de acesso vêm das variáveis de ambiente (.env) — nunca do código.
 */
function db(): mysqli
{
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    try {
        $conn = new mysqli(
            (string) config('db.host', 'db'),
            (string) config('db.user', 'medsync'),
            (string) config('db.pass', ''),
            (string) config('db.name', 'medsync'),
            (int) config('db.port', 3306)
        );
        $conn->set_charset('utf8mb4');
        // As páginas tratam erros pelo retorno das funções do mysqli (false),
        // por isso as exceções ficam desativadas após a conexão.
        mysqli_report(MYSQLI_REPORT_OFF);
        return $conn;
    } catch (mysqli_sql_exception $e) {
        error_log('[MedSync] Falha ao conectar ao banco: ' . $e->getMessage());
        http_response_code(500);
        exit('Não foi possível conectar ao banco de dados. Tente novamente mais tarde.');
    }
}
