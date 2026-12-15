<?php
/**
 * Registra a utilização (dispensação) de uma receita pela farmácia logada.
 *
 * Regras:
 * - a receita precisa estar com status "valida";
 * - a data atual precisa estar dentro do período de validade;
 * - depois de utilizada, a receita não volta a ficar válida.
 */
require_once __DIR__ . '/../../app/bootstrap.php';
require_role('farmacia');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    exit('Método não permitido');
}

$id = (int) ($_POST['id'] ?? 0);
$acao = $_POST['acao'] ?? '';

if ($id <= 0 || $acao !== 'utilizar') {
    http_response_code(400);
    exit('Parâmetros inválidos');
}

$farmacia_id = (int) $_SESSION['farmacia_id'];
$conn = db();

$stmt = $conn->prepare(
    "UPDATE receita
        SET status_receita = 'utilizada',
            farmacia_utilizacao_id = ?,
            data_utilizacao = NOW()
      WHERE receita_id = ?
        AND status_receita = 'valida'
        AND validade <= CURDATE()
        AND (validade_final IS NULL OR validade_final >= CURDATE())"
);
$stmt->bind_param("ii", $farmacia_id, $id);
$stmt->execute();

if ($stmt->affected_rows === 1) {
    echo "OK";
} else {
    http_response_code(409);
    echo "Esta receita já foi utilizada ou está fora do período de validade.";
}

$stmt->close();
$conn->close();
