<?php
/**
 * Controle de acesso por perfil.
 *
 * Perfis (valor de $_SESSION['tipo'], definido no login):
 *   admin | clinica | medico | farmacia | maior (paciente) | menor (paciente menor)
 */

/**
 * Exige que o usuário esteja logado com um dos perfis informados.
 * Caso contrário redireciona para o login (ou responde 401 em requisições JSON/AJAX).
 */
function require_role(string ...$roles): void
{
    $tipo = $_SESSION['tipo'] ?? null;
    if ($tipo !== null && in_array($tipo, $roles, true)) {
        return;
    }

    $accept = $_SERVER['HTTP_ACCEPT'] ?? '';
    $isAjax = strtolower($_SERVER['HTTP_X_REQUESTED_WITH'] ?? '') === 'xmlhttprequest'
        || strpos($accept, 'application/json') !== false;

    if ($isAjax || headers_sent()) {
        http_response_code(401);
        if ($isAjax) {
            header('Content-Type: application/json; charset=utf-8');
            echo json_encode(['erro' => 'Acesso não autorizado.']);
        } else {
            echo 'Acesso não autorizado.';
        }
        exit;
    }

    header('Location: ' . url('login.php'));
    exit;
}

/**
 * Indica se o paciente é atendido pelo médico, ou seja, se tem ou teve consulta com ele.
 * O médico tem acesso ao histórico completo apenas dos próprios pacientes.
 *
 * @param string $tipo 'maior' ou 'menor'
 */
function medico_atende_paciente(mysqli $conn, int $medico_id, int $paciente_id, string $tipo): bool
{
    if ($paciente_id <= 0) {
        return false;
    }
    if ($tipo === 'maior') {
        $sql = "SELECT 1 FROM consultas_maior WHERE medico_id = ? AND paciente_maior_id = ? LIMIT 1";
    } elseif ($tipo === 'menor') {
        $sql = "SELECT 1 FROM consultas_menor WHERE medico_id = ? AND paciente_menor_id = ? LIMIT 1";
    } else {
        return false;
    }
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("ii", $medico_id, $paciente_id);
    $stmt->execute();
    $atende = $stmt->get_result()->num_rows > 0;
    $stmt->close();
    return $atende;
}

/**
 * Encerra a requisição com 403 se o paciente não for atendido pelo médico logado.
 *
 * @param bool $json Responde em JSON (endpoints AJAX) em vez de HTML
 */
function exigir_paciente_do_medico(mysqli $conn, int $paciente_id, string $tipo, bool $json = false): void
{
    if (medico_atende_paciente($conn, (int) ($_SESSION['medico_id'] ?? 0), $paciente_id, $tipo)) {
        return;
    }
    http_response_code(403);
    if ($json) {
        echo json_encode(['erro' => 'Paciente não encontrado entre os seus atendimentos.']);
    } else {
        echo '<div class="alert alert-danger">Paciente não encontrado entre os seus atendimentos.</div>';
    }
    exit;
}

/** Inicia a sessão autenticada evitando fixação de sessão. */
function login_user(array $data): void
{
    session_regenerate_id(true);
    $_SESSION = $data;
}
