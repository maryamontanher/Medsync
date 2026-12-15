<?php
require_once __DIR__ . '/../app/bootstrap.php';
// esse esqueceu a senha é para quando o usuario ja foi cadastrado mas não lembra da senha,
// ele ira digitar o email para receber um link que leva a alterar_senha.php

$conn = db();

if ($conn->connect_error) {
    die("Erro na conexão: " . $conn->connect_error);
}

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $email = trim($_POST['email']);

    if (empty($email)) {
        echo "<script>alert('Digite seu e-mail!'); window.history.back();</script>";
        exit;
    }

    // Lista de tabelas com email + senha
    $usuarios = [
        "paciente_maior"  => "pmaior_email",
        "paciente_menor"  => "pmenor_email",
        "medicos"         => "medicos_email",
        "farmacia"        => "farmacia_email",
        "clinica"         => "clinica_email",
        "administradores" => "admin_email"
    ];

    $tabela_encontrada = null;
    $coluna_email = null;

    // Procura o e-mail em todas as tabelas
    foreach ($usuarios as $tabela => $coluna) {
        $sql = "SELECT * FROM $tabela WHERE $coluna = ? LIMIT 1";
        $stmt = $conn->prepare($sql);
        $stmt->bind_param("s", $email);
        $stmt->execute();
        $result = $stmt->get_result();

        if ($result && $result->num_rows > 0) {
            $tabela_encontrada = $tabela;
            $coluna_email = $coluna;
            $usuario = $result->fetch_assoc();
            break;
        }
    }

    // Mesma resposta exista ou não o e-mail, para não revelar quem está cadastrado.
    $respostaGenerica = "<script>alert('Se o e-mail estiver cadastrado, você receberá um link de recuperação em instantes.'); window.location='login.php';</script>";

    if ($tabela_encontrada) {
        $token = bin2hex(random_bytes(32));
        $tokenHash = hash('sha256', $token); // só o hash é salvo no banco

        // Atualiza o token na tabela certa (válido por 1 hora)
        $sql = "UPDATE $tabela_encontrada SET token_recuperacao = ?, token_expiracao = DATE_ADD(NOW(), INTERVAL 1 HOUR) WHERE $coluna_email = ?";
        $stmt = $conn->prepare($sql);
        $stmt->bind_param("ss", $tokenHash, $email);
        $stmt->execute();

        // Link para redefinir
        $link = url('alterar_senha.php') . '?token=' . $token;

        try {
            $mail = mailer();
            $mail->addAddress($email);
            $mail->isHTML(true);
            $mail->Subject = "Recuperação de senha - Medsync";
            $mail->Body = "<p>Olá,</p>
                           <p>Recebemos sua solicitação de redefinição de senha.</p>
                           <p><a href='$link'>Clique aqui para redefinir sua senha</a></p>
                           <p>Se você não fez essa solicitação, ignore este e-mail.</p>";
            $mail->AltBody = "Olá,\n\nAcesse o link para redefinir sua senha: $link\n\nSe não foi você, ignore este e-mail.";

            $mail->send();
        } catch (\Throwable $e) {
            error_log('[MedSync] Falha ao enviar e-mail de recuperação: ' . $e->getMessage());
        }
    }
    echo $respostaGenerica;
    exit;
}
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Esqueceu a Senha</title>
    <link rel="stylesheet" href="./assets/css/form.css">
    <link rel="stylesheet" href="assets/css/responsive.css">
</head>
<body>
<div class="container">
    <h1>Recuperar Senha</h1>
    <form method="post">
            <label for="email">E-mail</label>
            <input type="email" id="email" name="email" placeholder="Digite o seu E-mail" autocomplete="email" required>
        <input type="submit" value="Enviar link">
    </form>
</div>
</body>
</html>
