-- =============================================================
-- MedSync - Dados de demonstração (100% fictícios)
-- Execute depois de database/schema.sql.
--
-- Todos os usuários abaixo usam a senha:  Demo@1234
-- Nomes, CPFs, CNPJs, telefones e e-mails são inventados
-- (domínio .test é reservado e não recebe e-mails reais).
-- =============================================================

USE `medsync`;
SET NAMES utf8mb4;

SET @senha := '$2y$10$VNLKQEKicDVN0MJaNfCaAuDsjDuE9l8Q9WC2kLJVGvlkRth5ycrJO';

INSERT INTO `administradores` (`admin_id`, `admin_nome`, `admin_email`, `admin_telefone`, `admin_senha`) VALUES
(1, 'Administrador Demo', 'admin@medsync.test', '11900000000', @senha);

INSERT INTO `clinica` (`clinica_id`, `clinica_cnpj`, `clinica_nome_fant`, `clinica_razao_social`, `clinica_inscricao_estadual`, `clinica_inscricao_municipal`, `clinica_telefone`, `clinica_email`, `clinica_endereco`, `clinica_uf`, `clinica_especialidade`, `clinica_senha`) VALUES
(1, '00000000000101', 'Clínica Exemplo', 'Clínica Exemplo Ltda', '000000001', '000001', '1130000001', 'clinica@medsync.test', 'Rua Exemplo, 100 - Centro, São Paulo - SP', 'SP', 'Clínica Geral', @senha);

INSERT INTO `farmacia` (`farmacia_id`, `farmacia_cnpj`, `farmacia_nome_fant`, `farmacia_razao_social`, `farmacia_inscricao_estadual`, `farmacia_inscricao_municipal`, `farmacia_telefone`, `farmacia_email`, `farmacia_endereco`, `farmacia_uf`, `farmacia_cep`, `farmacia_senha`) VALUES
(1, '00000000000202', 'Farmácia Exemplo', 'Farmácia Exemplo Ltda', '000000002', '000000000000002', '1130000002', 'farmacia@medsync.test', 'Av. Exemplo, 200 - Centro', 'SP', '01000000', @senha);

INSERT INTO `medicos` (`medicos_id`, `medicos_crm`, `medicos_uf_crm`, `medicos_nome`, `medicos_cpf`, `medicos_endereco`, `medicos_telefone`, `medicos_email`, `medicos_especialidade`, `medicos_sexo`, `medicos_datanasc`, `medico_senha`) VALUES
(1, '000001', 'SP', 'Ana Exemplo',       '00000000011', 'Rua Fictícia, 10', '11910000001', 'medica@medsync.test', 'Cardiologia', 'Feminino',  '1985-03-10', @senha),
(2, '000002', 'SP', 'Bruno Exemplo',      '00000000012', 'Rua Fictícia, 20', '11910000002', 'medico@medsync.test', 'Pediatria',   'Masculino', '1980-07-22', @senha);

INSERT INTO `paciente_maior` (`pmaior_id`, `pmaior_cpf`, `pmaior_nome`, `pmaior_endereco`, `pmaior_telefone`, `pmaior_email`, `pmaior_sexo`, `pmaior_estadocivil`, `pmaior_datanasc`, `pmaior_senha`) VALUES
(1, '00000000021', 'Carla Exemplo',   'Rua Modelo, 30', '11920000001', 'paciente@medsync.test',  'Feminino',  'Casado',   '1990-05-15', @senha),
(2, '00000000022', 'Daniel Exemplo',  'Rua Modelo, 40', '11920000002', 'paciente2@medsync.test', 'Masculino', 'Solteiro', '1995-11-02', @senha);

-- Paciente menor vinculado à responsável Carla (pmaior_id = 1)
INSERT INTO `paciente_menor` (`pmenor_id`, `pmaior_id`, `pmenor_cpf`, `pmenor_nome`, `pmenor_endereco`, `pmenor_telefone`, `pmenor_email`, `pmenor_sexo`, `pmenor_estadocivil`, `pmenor_datanasc`, `pmenor_senha`) VALUES
(1, 1, '00000000031', 'Lucas Exemplo', 'Rua Modelo, 30', '11930000001', 'menor@medsync.test', 'Masculino', 'Solteiro', '2015-08-10', @senha);

INSERT INTO `consultas_maior` (`medico_id`, `paciente_maior_id`, `data_consulta`, `hora_consulta`, `status`, `observacoes`) VALUES
(1, 1, CURDATE() + INTERVAL 7 DAY,  '09:00:00', 'Agendada',   'Consulta de rotina'),
(1, 1, CURDATE() - INTERVAL 20 DAY, '10:30:00', 'Finalizada', 'Avaliação cardiológica'),
(1, 2, CURDATE() + INTERVAL 3 DAY,  '14:00:00', 'Agendada',   'Dor no peito ao fazer esforço'),
(2, 2, CURDATE() - INTERVAL 5 DAY,  '16:00:00', 'Cancelada',  'Paciente remarcou');

INSERT INTO `consultas_menor` (`medico_id`, `paciente_menor_id`, `responsavel_id`, `data_consulta`, `hora_consulta`, `status`, `observacoes`) VALUES
(2, 1, 1, CURDATE() + INTERVAL 10 DAY, '15:00:00', 'Agendada',  'Check-up pediátrico'),
(2, 1, 1, CURDATE() - INTERVAL 30 DAY, '11:00:00', 'Realizada', 'Quadro gripal');

INSERT INTO `receita` (`paciente_maior_id`, `medico_id`, `data_emissao`, `validade`, `validade_final`, `observacoes`, `paciente_menor_id`, `tipo_paciente`, `status_receita`) VALUES
(1, 1, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 20 DAY, CURDATE() + INTERVAL 70 DAY, 'Medicamento A 50mg - 1 comprimido pela manhã', NULL, 'maior', 'valida'),
(1, 2, CURDATE() - INTERVAL 30 DAY, CURDATE() - INTERVAL 30 DAY, CURDATE() + INTERVAL 60 DAY, 'Medicamento B 200mg/5ml - 5ml a cada 8h por 5 dias', 1, 'menor', 'valida');

INSERT INTO `atestado` (`medico_id`, `paciente_maior_id`, `paciente_menor_id`, `responsavel_id`, `data_emissao`, `dias_afastamento`, `descricao`) VALUES
(1, 1, NULL, NULL, CURDATE() - INTERVAL 20 DAY, 2, 'Atestado de exemplo: afastamento por 2 dias para repouso.'),
(2, NULL, 1, 1,    CURDATE() - INTERVAL 30 DAY, 3, 'Atestado de exemplo: afastamento escolar por 3 dias.');

INSERT INTO `remedios` (`nome_remedio`, `principio_ativo`, `dosagem`, `forma_farmaceutica`, `quantidade`, `registro_anvisa`, `farmacia_id`) VALUES
('Paracetamol 500mg', 'Paracetamol', '500mg', 'Comprimido', 20, '000000001', 1),
('Dipirona 500mg',    'Dipirona',    '500mg', 'Comprimido', 30, '000000002', 1),
('Ibuprofeno 200mg',  'Ibuprofeno',  '200mg', 'Cápsula',    10, '000000003', 1);
