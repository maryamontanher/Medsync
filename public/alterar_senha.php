<?php
require_once __DIR__ . '/../app/bootstrap.php';
$conn = db();

if ($conn->connect_error) {
    die("Erro na conexão: " . $conn->connect_error);
}

// O token é obtido da URL (GET) e é armazenado nesta variável
$token = $_GET['token'] ?? '';
$mensagem = '';

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    // Na submissão (POST), o token é lido do campo oculto do formulário
    $novaSenha = $_POST['senha'] ?? '';
    $confirmarSenha = $_POST['confirmar_senha'] ?? '';
    $token = $_POST['token'] ?? '';

    if (!preg_match('/^[a-f0-9]{64}$/', $token)) {
        $mensagem = "Link inválido ou expirado.";
    } elseif ($novaSenha !== $confirmarSenha) {
        $mensagem = "As senhas não coincidem.";
    } elseif (strlen($novaSenha) < 8) {
        $mensagem = "A senha deve ter pelo menos 8 caracteres.";
    } else {
        $senhaHash = password_hash($novaSenha, PASSWORD_DEFAULT);
        $tokenHash = hash('sha256', $token); // o banco guarda apenas o hash do token

        // Tabelas de todos os tipos de usuário
        $tabelas = [
            ['tabela' => 'clinica', 'campo' => 'clinica_senha', 'coluna_token' => 'token_recuperacao'], 
            ['tabela' => 'paciente_maior', 'campo' => 'pmaior_senha', 'coluna_token' => 'token_recuperacao'],
            ['tabela' => 'paciente_menor', 'campo' => 'pmenor_senha', 'coluna_token' => 'token_recuperacao'],
            ['tabela' => 'medicos', 'campo' => 'medico_senha', 'coluna_token' => 'token_recuperacao'],
            ['tabela' => 'farmacia', 'campo' => 'farmacia_senha', 'coluna_token' => 'token_recuperacao'],
            ['tabela' => 'administradores', 'campo' => 'admin_senha', 'coluna_token' => 'token_recuperacao']
        ];

        $senhaAtualizada = false;

        foreach ($tabelas as $dados) {
            // A query atualiza a senha e define o token como NULL, tornando-o inválido para uso futuro.
            // Só aceita tokens ainda dentro do prazo de validade.
            $sql = "UPDATE {$dados['tabela']} SET {$dados['campo']} = ?, {$dados['coluna_token']} = NULL, token_expiracao = NULL
                    WHERE {$dados['coluna_token']} = ? AND token_expiracao > NOW()";
            $stmt = $conn->prepare($sql);
            $stmt->bind_param("ss", $senhaHash, $tokenHash);
            $stmt->execute();

            if ($stmt->affected_rows > 0) {
                $senhaAtualizada = true;
                break;
            }
        }

        if ($senhaAtualizada) {
            echo "<script>alert('Senha alterada com sucesso!'); window.location.href='login.php';</script>";
            exit;
        } else {
            // Esta mensagem só é exibida se o token não for encontrado em NENHUMA das tabelas
            $mensagem = "Token inválido ou expirado.";
        }
    }
}
?>

<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Medsync - Alterar Senha</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
    <link rel="stylesheet" href="./assets/css/form.css">
    <link rel="shortcut icon" href="assets/images/logo/minilogo_verde.png">
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Roboto:ital,wght@0,100..900;1,100..900&display=swap');
    </style>
    <link rel="stylesheet" href="assets/css/responsive.css">
</head>
<body>
    <div class="container">
        <h1>Altere sua Senha</h1><br><br>
        <form name="f2" method="post">
            <input type="hidden" name="token" value="<?= htmlspecialchars($token) ?>">

            <label for="senha">Nova senha:</label>
            <input type="password" id="senha" name="senha" placeholder="Senha" minlength="8" autocomplete="new-password" required>

            <label for="confirmar_senha">Confirme sua senha:</label>
            <input type="password" id="confirmar_senha" name="confirmar_senha" placeholder="Senha" minlength="8" autocomplete="new-password" required>

            <input type="submit" value="Alterar">
        </form>
    </div>

    <?php if (!empty($mensagem)): ?>
        <script>
            window.addEventListener("DOMContentLoaded", function () {
                alert("<?= $mensagem ?>");
                document.getElementById("senha").value = "";
                document.getElementById("confirmar_senha").value = "";
                document.getElementById("senha").focus();
            });
        </script>
    <?php endif; ?>
</body>
</html>