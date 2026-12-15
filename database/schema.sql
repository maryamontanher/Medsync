-- =============================================================
-- MedSync - Estrutura do banco de dados (MySQL 8 / MariaDB 10.4+)
-- Contém apenas a estrutura. Dados de exemplo: database/seed.sql
-- =============================================================

CREATE DATABASE IF NOT EXISTS `medsync` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `medsync`;

SET NAMES utf8mb4;
SET time_zone = "+00:00";
SET FOREIGN_KEY_CHECKS = 0;

-- -------------------------------------------------------------
-- Tabelas
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `administradores` (
  `admin_id` int(11) NOT NULL,
  `admin_nome` varchar(100) NOT NULL,
  `admin_email` varchar(100) NOT NULL,
  `admin_telefone` varchar(20) DEFAULT NULL,
  `admin_senha` varchar(255) NOT NULL,
  `token_recuperacao` char(64) DEFAULT NULL COMMENT 'SHA-256 do token enviado por e-mail',
  `token_expiracao` datetime DEFAULT NULL,
  `data_criacao` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `anamnese` (
  `id` int(11) NOT NULL,
  `paciente_maior_id` int(11) DEFAULT NULL,
  `paciente_menor_id` int(11) DEFAULT NULL,
  `medico_id` int(11) NOT NULL,
  `data_registro` datetime NOT NULL DEFAULT current_timestamp(),
  `peso` decimal(5,2) DEFAULT NULL,
  `altura` decimal(4,2) DEFAULT NULL,
  `pressao_arterial` varchar(20) DEFAULT NULL,
  `temperatura` decimal(4,2) DEFAULT NULL,
  `frequencia_cardiaca` int(11) DEFAULT NULL,
  `queixa_principal` text DEFAULT NULL,
  `antecedentes_pessoal` text DEFAULT NULL,
  `antecedentes_familiares` text DEFAULT NULL,
  `uso_medicamentos` text DEFAULT NULL,
  `alergias` text DEFAULT NULL,
  `observacoes_gerais` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `atestado` (
  `atestado_id` int(11) NOT NULL,
  `medico_id` int(11) NOT NULL,
  `paciente_maior_id` int(11) DEFAULT NULL,
  `paciente_menor_id` int(11) DEFAULT NULL,
  `responsavel_id` int(11) DEFAULT NULL,
  `data_emissao` date NOT NULL,
  `dias_afastamento` int(11) NOT NULL,
  `descricao` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `clinica` (
  `clinica_id` int(11) NOT NULL,
  `clinica_cnpj` varchar(14) NOT NULL,
  `clinica_nome_fant` varchar(100) NOT NULL,
  `clinica_razao_social` varchar(100) NOT NULL,
  `clinica_inscricao_estadual` varchar(20) DEFAULT NULL,
  `clinica_inscricao_municipal` varchar(20) DEFAULT NULL,
  `clinica_telefone` varchar(15) NOT NULL,
  `clinica_email` varchar(100) NOT NULL,
  `clinica_endereco` varchar(200) NOT NULL,
  `clinica_uf` char(2) NOT NULL,
  `clinica_especialidade` varchar(100) NOT NULL,
  `clinica_senha` varchar(255) NOT NULL,
  `token_recuperacao` char(64) DEFAULT NULL COMMENT 'SHA-256 do token enviado por e-mail',
  `token_expiracao` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `consultas_maior` (
  `consulta_id` int(11) NOT NULL,
  `medico_id` int(11) NOT NULL,
  `paciente_maior_id` int(11) NOT NULL,
  `data_consulta` date NOT NULL,
  `hora_consulta` time NOT NULL,
  `status` enum('Agendada','Finalizada','Cancelada') NOT NULL DEFAULT 'Agendada',
  `observacoes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `consultas_menor` (
  `consulta_id` int(11) NOT NULL,
  `medico_id` int(11) NOT NULL,
  `paciente_menor_id` int(11) NOT NULL,
  `responsavel_id` int(11) NOT NULL,
  `data_consulta` date NOT NULL,
  `hora_consulta` time NOT NULL,
  `status` enum('Agendada','Realizada','Cancelada') NOT NULL DEFAULT 'Agendada',
  `observacoes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `farmacia` (
  `farmacia_id` int(11) NOT NULL,
  `farmacia_cnpj` char(14) NOT NULL,
  `farmacia_nome_fant` varchar(80) NOT NULL,
  `farmacia_razao_social` varchar(45) NOT NULL,
  `farmacia_inscricao_estadual` char(9) NOT NULL,
  `farmacia_inscricao_municipal` char(15) NOT NULL,
  `farmacia_telefone` varchar(20) NOT NULL,
  `farmacia_email` varchar(100) NOT NULL,
  `farmacia_endereco` varchar(255) NOT NULL,
  `farmacia_uf` varchar(2) NOT NULL,
  `farmacia_cep` varchar(10) NOT NULL,
  `farmacia_senha` varchar(255) NOT NULL,
  `token_recuperacao` char(64) DEFAULT NULL COMMENT 'SHA-256 do token enviado por e-mail',
  `token_expiracao` datetime DEFAULT NULL,
  `farmacia_foto` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `medicos` (
  `medicos_id` int(11) NOT NULL,
  `medicos_crm` char(6) NOT NULL,
  `medicos_uf_crm` varchar(2) NOT NULL,
  `medicos_nome` varchar(100) NOT NULL,
  `medicos_cpf` char(11) NOT NULL,
  `medicos_endereco` varchar(256) NOT NULL,
  `medicos_telefone` varchar(20) NOT NULL,
  `medicos_email` varchar(100) NOT NULL,
  `medicos_especialidade` varchar(100) NOT NULL,
  `medicos_sexo` enum('Masculino','Feminino','Outro') NOT NULL,
  `medicos_datanasc` date NOT NULL,
  `data_cadastro` timestamp NOT NULL DEFAULT current_timestamp(),
  `medico_senha` varchar(255) NOT NULL,
  `medicos_foto` varchar(255) DEFAULT NULL,
  `token_recuperacao` char(64) DEFAULT NULL COMMENT 'SHA-256 do token enviado por e-mail',
  `token_expiracao` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `notificacoes` (
  `id` int(11) NOT NULL,
  `medicos_id` int(11) NOT NULL,
  `tipo` varchar(50) DEFAULT NULL,
  `titulo` varchar(100) DEFAULT NULL,
  `mensagem` text DEFAULT NULL,
  `lida` tinyint(1) DEFAULT 0,
  `data` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `paciente_maior` (
  `pmaior_id` int(11) NOT NULL,
  `pmaior_foto` varchar(255) DEFAULT NULL,
  `pmaior_cpf` char(11) NOT NULL,
  `pmaior_nome` varchar(100) NOT NULL,
  `pmaior_endereco` varchar(220) NOT NULL,
  `pmaior_telefone` varchar(20) NOT NULL,
  `pmaior_email` varchar(100) NOT NULL,
  `pmaior_sexo` enum('Masculino','Feminino','Outro') NOT NULL,
  `pmaior_estadocivil` varchar(30) NOT NULL,
  `pmaior_datanasc` date NOT NULL,
  `pmaior_senha` varchar(255) NOT NULL,
  `token_recuperacao` char(64) DEFAULT NULL COMMENT 'SHA-256 do token enviado por e-mail',
  `token_expiracao` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `paciente_menor` (
  `pmenor_id` int(11) NOT NULL,
  `pmaior_id` int(11) NOT NULL,
  `pmenor_cpf` char(11) NOT NULL,
  `pmenor_nome` varchar(100) NOT NULL,
  `pmenor_endereco` varchar(220) NOT NULL,
  `pmenor_telefone` varchar(20) NOT NULL,
  `pmenor_email` varchar(100) NOT NULL,
  `pmenor_sexo` enum('Masculino','Feminino','Outro') NOT NULL,
  `pmenor_estadocivil` varchar(30) NOT NULL,
  `pmenor_datanasc` date NOT NULL,
  `pmenor_foto` varchar(255) DEFAULT NULL,
  `pmenor_senha` varchar(255) NOT NULL,
  `token_recuperacao` char(64) DEFAULT NULL COMMENT 'SHA-256 do token enviado por e-mail',
  `token_expiracao` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `receita` (
  `receita_id` int(11) NOT NULL,
  `paciente_maior_id` int(11) NOT NULL,
  `medico_id` int(11) NOT NULL,
  `data_emissao` date NOT NULL,
  `validade` date NOT NULL,
  `validade_final` date DEFAULT NULL,
  `observacoes` text DEFAULT NULL,
  `paciente_menor_id` int(11) DEFAULT NULL,
  `tipo_paciente` enum('maior','menor') DEFAULT 'maior',
  `status_receita` varchar(20) DEFAULT 'valida' COMMENT 'valida | utilizada',
  `farmacia_utilizacao_id` int(11) DEFAULT NULL,
  `data_utilizacao` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `remedios` (
  `id_remedio` int(11) NOT NULL,
  `nome_remedio` varchar(100) NOT NULL,
  `principio_ativo` varchar(100) NOT NULL,
  `dosagem` varchar(50) DEFAULT NULL,
  `forma_farmaceutica` varchar(50) DEFAULT NULL,
  `quantidade` int(11) NOT NULL,
  `registro_anvisa` varchar(20) DEFAULT NULL,
  `farmacia_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- -------------------------------------------------------------
-- Índices
-- -------------------------------------------------------------
ALTER TABLE `administradores`
  ADD PRIMARY KEY (`admin_id`),
  ADD UNIQUE KEY `admin_email` (`admin_email`);

ALTER TABLE `atestado`
  ADD PRIMARY KEY (`atestado_id`),
  ADD KEY `atestado_medico_fk` (`medico_id`),
  ADD KEY `atestado_pmaior_fk` (`paciente_maior_id`),
  ADD KEY `atestado_pmenor_fk` (`paciente_menor_id`,`responsavel_id`);

ALTER TABLE `clinica`
  ADD PRIMARY KEY (`clinica_id`),
  ADD UNIQUE KEY `clinica_cnpj` (`clinica_cnpj`);

ALTER TABLE `consultas_maior`
  ADD PRIMARY KEY (`consulta_id`),
  ADD KEY `consultas_maior_medico_fk` (`medico_id`),
  ADD KEY `consultas_maior_paciente_fk` (`paciente_maior_id`);

ALTER TABLE `consultas_menor`
  ADD PRIMARY KEY (`consulta_id`),
  ADD KEY `consultas_menor_medico_fk` (`medico_id`),
  ADD KEY `consultas_menor_paciente_menor_fk` (`paciente_menor_id`,`responsavel_id`);

ALTER TABLE `farmacia`
  ADD PRIMARY KEY (`farmacia_id`),
  ADD UNIQUE KEY `farmacia_email_UNIQUE` (`farmacia_email`),
  ADD UNIQUE KEY `farmacia_telefone_UNIQUE` (`farmacia_telefone`),
  ADD UNIQUE KEY `farmacia_inscricao_municipal_UNIQUE` (`farmacia_inscricao_municipal`),
  ADD UNIQUE KEY `farmacia_inscricao_estadual_UNIQUE` (`farmacia_inscricao_estadual`),
  ADD UNIQUE KEY `farmacia_cnpj_UNIQUE` (`farmacia_cnpj`);

ALTER TABLE `medicos`
  ADD PRIMARY KEY (`medicos_id`),
  ADD UNIQUE KEY `medicos_crm_UNIQUE` (`medicos_crm`),
  ADD UNIQUE KEY `medicos_telefone_UNIQUE` (`medicos_telefone`),
  ADD UNIQUE KEY `medicos_cpf_UNIQUE` (`medicos_cpf`),
  ADD UNIQUE KEY `medicos_email_UNIQUE` (`medicos_email`);

ALTER TABLE `paciente_maior`
  ADD PRIMARY KEY (`pmaior_id`),
  ADD UNIQUE KEY `pmaior_cpf_UNIQUE` (`pmaior_cpf`),
  ADD UNIQUE KEY `pmaior_telefone_UNIQUE` (`pmaior_telefone`),
  ADD UNIQUE KEY `pmaior_email_UNIQUE` (`pmaior_email`);

ALTER TABLE `paciente_menor`
  ADD PRIMARY KEY (`pmenor_id`,`pmaior_id`),
  ADD UNIQUE KEY `pmenor_cpf_UNIQUE` (`pmenor_cpf`),
  ADD UNIQUE KEY `pmenor_telefone_UNIQUE` (`pmenor_telefone`),
  ADD UNIQUE KEY `pmenor_email_UNIQUE` (`pmenor_email`),
  ADD KEY `fk_paciente_menor_paciente_maior_idx` (`pmaior_id`);

ALTER TABLE `receita`
  ADD PRIMARY KEY (`receita_id`),
  ADD KEY `paciente_maior_id` (`paciente_maior_id`),
  ADD KEY `medico_id` (`medico_id`),
  ADD KEY `fk_receita_menor` (`paciente_menor_id`),
  ADD KEY `fk_receita_farmacia` (`farmacia_utilizacao_id`);

ALTER TABLE `anamnese`
  ADD PRIMARY KEY (`id`),
  ADD KEY `anamnese_medico_idx` (`medico_id`),
  ADD KEY `anamnese_pmaior_idx` (`paciente_maior_id`),
  ADD KEY `anamnese_pmenor_idx` (`paciente_menor_id`);

ALTER TABLE `notificacoes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `notificacoes_medico_idx` (`medicos_id`);

ALTER TABLE `remedios`
  ADD PRIMARY KEY (`id_remedio`),
  ADD KEY `remedios_farmacia_idx` (`farmacia_id`);

ALTER TABLE `clinica`
  ADD UNIQUE KEY `clinica_email_UNIQUE` (`clinica_email`);

-- -------------------------------------------------------------
-- AUTO_INCREMENT
-- -------------------------------------------------------------
ALTER TABLE `administradores`
  MODIFY `admin_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `atestado`
  MODIFY `atestado_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `clinica`
  MODIFY `clinica_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `consultas_maior`
  MODIFY `consulta_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `consultas_menor`
  MODIFY `consulta_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `farmacia`
  MODIFY `farmacia_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `medicos`
  MODIFY `medicos_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `paciente_maior`
  MODIFY `pmaior_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `paciente_menor`
  MODIFY `pmenor_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `receita`
  MODIFY `receita_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `anamnese`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `notificacoes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `remedios`
  MODIFY `id_remedio` int(11) NOT NULL AUTO_INCREMENT;

-- -------------------------------------------------------------
-- Chaves estrangeiras
-- -------------------------------------------------------------
ALTER TABLE `atestado`
  ADD CONSTRAINT `atestado_medico_fk` FOREIGN KEY (`medico_id`) REFERENCES `medicos` (`medicos_id`),
  ADD CONSTRAINT `atestado_pmaior_fk` FOREIGN KEY (`paciente_maior_id`) REFERENCES `paciente_maior` (`pmaior_id`),
  ADD CONSTRAINT `atestado_pmenor_fk` FOREIGN KEY (`paciente_menor_id`,`responsavel_id`) REFERENCES `paciente_menor` (`pmenor_id`, `pmaior_id`);

ALTER TABLE `consultas_maior`
  ADD CONSTRAINT `consultas_maior_medico_fk` FOREIGN KEY (`medico_id`) REFERENCES `medicos` (`medicos_id`),
  ADD CONSTRAINT `consultas_maior_paciente_fk` FOREIGN KEY (`paciente_maior_id`) REFERENCES `paciente_maior` (`pmaior_id`);

ALTER TABLE `consultas_menor`
  ADD CONSTRAINT `consultas_menor_medico_fk` FOREIGN KEY (`medico_id`) REFERENCES `medicos` (`medicos_id`),
  ADD CONSTRAINT `consultas_menor_paciente_menor_fk` FOREIGN KEY (`paciente_menor_id`,`responsavel_id`) REFERENCES `paciente_menor` (`pmenor_id`, `pmaior_id`);

ALTER TABLE `paciente_menor`
  ADD CONSTRAINT `fk_paciente_menor_paciente_maior` FOREIGN KEY (`pmaior_id`) REFERENCES `paciente_maior` (`pmaior_id`);

ALTER TABLE `receita`
  ADD CONSTRAINT `fk_receita_menor` FOREIGN KEY (`paciente_menor_id`) REFERENCES `paciente_menor` (`pmenor_id`),
  ADD CONSTRAINT `receita_ibfk_1` FOREIGN KEY (`paciente_maior_id`) REFERENCES `paciente_maior` (`pmaior_id`),
  ADD CONSTRAINT `receita_ibfk_2` FOREIGN KEY (`medico_id`) REFERENCES `medicos` (`medicos_id`),
  ADD CONSTRAINT `fk_receita_farmacia` FOREIGN KEY (`farmacia_utilizacao_id`) REFERENCES `farmacia` (`farmacia_id`);

SET FOREIGN_KEY_CHECKS = 1;
