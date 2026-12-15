<?php
/**
 * Upload seguro de fotos de perfil.
 * Valida o conteúdo real do arquivo (não confia na extensão enviada pelo usuário).
 */

const UPLOAD_MAX_BYTES = 2 * 1024 * 1024; // 2 MB

const UPLOAD_TIPOS_PERMITIDOS = [
    'image/jpeg' => 'jpg',
    'image/png'  => 'png',
    'image/webp' => 'webp',
    'image/gif'  => 'gif',
];

/**
 * Salva a foto enviada em public/uploads/<pasta>/ e retorna o nome do arquivo gerado.
 *
 * @param array  $file   Item de $_FILES (ex.: $_FILES['foto'])
 * @param string $pasta  Subpasta dentro de uploads (farmacias, medicos, pacientes, pacientes-menores)
 * @param string $prefixo Prefixo do nome do arquivo (ex.: "medico_3")
 * @throws RuntimeException com mensagem amigável em caso de erro
 */
function salvar_foto(array $file, string $pasta, string $prefixo): string
{
    if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK || !is_uploaded_file($file['tmp_name'])) {
        throw new RuntimeException('Falha no envio da foto.');
    }
    if ($file['size'] > UPLOAD_MAX_BYTES) {
        throw new RuntimeException('A foto deve ter no máximo 2 MB.');
    }

    $mime = (new finfo(FILEINFO_MIME_TYPE))->file($file['tmp_name']);
    if (!isset(UPLOAD_TIPOS_PERMITIDOS[$mime]) || @getimagesize($file['tmp_name']) === false) {
        throw new RuntimeException('Formato inválido. Envie uma imagem JPG, PNG, WEBP ou GIF.');
    }

    $pasta = preg_replace('/[^a-z0-9_-]/i', '', $pasta);
    $destino = UPLOADS_PATH . '/' . $pasta;
    if (!is_dir($destino) && !mkdir($destino, 0755, true)) {
        throw new RuntimeException('Não foi possível salvar a foto.');
    }

    $nome = preg_replace('/[^a-z0-9_-]/i', '', $prefixo) . '_' . time() . '_' . bin2hex(random_bytes(4))
        . '.' . UPLOAD_TIPOS_PERMITIDOS[$mime];

    if (!move_uploaded_file($file['tmp_name'], $destino . '/' . $nome)) {
        throw new RuntimeException('Falha ao salvar a foto de perfil.');
    }
    return $nome;
}
