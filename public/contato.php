<?php
require_once __DIR__ . '/../app/bootstrap.php';

if (!empty($_POST["nome"]) && !empty($_POST["email"]) && !empty($_POST["telefone"]) && isset($_POST["mensagem"])) {
    $nome = trim($_POST["nome"]);
    $email = trim($_POST["email"]);
    $telefone = trim($_POST["telefone"]);
    $mensagem = trim($_POST["mensagem"]);

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        echo "<script>alert('E-mail inválido.'); window.history.back();</script>";
        exit;
    }

    try {
        $mail = mailer();
        $mail->addReplyTo($email, $nome);
        $mail->addAddress(config('mail.contact_to'), 'Recebimento de Mensagens');

        $mail->isHTML(true);
        $mail->Subject = 'Nova mensagem de contato';
        // Escapa o conteúdo digitado no formulário antes de montar o HTML do e-mail
        $mail->Body    = "
            <strong>Nome:</strong> " . e($nome) . "<br>
            <strong>Email:</strong> " . e($email) . "<br>
            <strong>Telefone:</strong> " . e($telefone) . "<br>
            <strong>Mensagem:</strong><br>" . nl2br(e($mensagem)) . "
        ";
        $mail->AltBody = "Nome: $nome\nEmail: $email\nTelefone: $telefone\n\nMensagem:\n$mensagem";

        if ($mail->send()) {
            echo "<script>alert('Email enviado com sucesso!'); window.history.back();</script>";
        } else {
            echo "<script>alert('Falha no envio do email.'); window.history.back();</script>";
        }

    } catch (\Throwable $e) {
        error_log('[MedSync] Falha no formulário de contato: ' . $e->getMessage());
        echo "<script>alert('Não foi possível enviar sua mensagem. Tente novamente mais tarde.'); window.history.back();</script>";
    }
} else {
    echo "<script>alert('Todos os campos obrigatórios devem ser preenchidos.'); window.history.back();</script>";
}
