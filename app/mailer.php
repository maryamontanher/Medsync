<?php
/**
 * Envio de e-mail com PHPMailer (instalado via Composer).
 * Credenciais SMTP vêm das variáveis de ambiente (.env).
 */

use PHPMailer\PHPMailer\PHPMailer;

/** Retorna uma instância do PHPMailer já configurada com o SMTP do projeto. */
function mailer(): PHPMailer
{
    if (!class_exists(PHPMailer::class)) {
        throw new RuntimeException('PHPMailer não instalado. Rode "composer install" na raiz do projeto.');
    }

    $mail = new PHPMailer(true);
    $mail->isSMTP();
    $mail->Host       = (string) config('mail.host');
    $mail->SMTPAuth   = true;
    $mail->Username   = (string) config('mail.username');
    $mail->Password   = (string) config('mail.password');
    $mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
    $mail->Port       = (int) config('mail.port', 587);
    $mail->CharSet    = 'UTF-8';
    $mail->setFrom((string) config('mail.from_email'), (string) config('mail.from_name', 'MedSync'));

    return $mail;
}
