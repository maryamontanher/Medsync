# MedSync

Sistema web para gestão de saúde que conecta **clínicas, médicos, farmácias e pacientes** em um só lugar: agendamento de consultas, prontuário (anamnese), emissão de receitas e atestados, validação de receitas pela farmácia e controle de estoque de remédios.

> Projeto acadêmico desenvolvido em PHP puro + MySQL.

## Funcionalidades por perfil

| Perfil | O que pode fazer |
|---|---|
| **Administrador** | Cadastrar, editar e remover clínicas e farmácias |
| **Clínica** | Cadastrar médicos, pacientes e pacientes menores de idade |
| **Médico** | Ver agenda e consultas, registrar anamnese, emitir receitas e atestados, ver relatórios e o histórico dos pacientes que atende |
| **Farmácia** | Registrar a utilização de receitas (uso único, dentro da validade), gerenciar o estoque de remédios |
| **Paciente** | Agendar consultas, buscar médicos, ver receitas e atestados (próprios e dos dependentes) |
| **Paciente menor** | Ver suas consultas, receitas e atestados |

## Telas

![Página inicial](docs/screenshots/inicio.png)

| Painel do médico | Consultas do médico |
|---|---|
| ![Painel do médico](docs/screenshots/medico-painel.png) | ![Consultas agendadas](docs/screenshots/medico-consultas.png) |
| **Perfil do paciente (visão do médico)** | **Relatórios do médico** |
| ![Perfil do paciente](docs/screenshots/medico-perfil-paciente.png) | ![Relatórios](docs/screenshots/medico-relatorio.png) |
| **Painel do paciente** | **Receitas do paciente** |
| ![Painel do paciente](docs/screenshots/paciente-painel.png) | ![Receitas do paciente](docs/screenshots/paciente-receitas.png) |
| **Receitas na farmácia** | **Área da clínica** |
| ![Receitas na farmácia](docs/screenshots/farmacia-receitas.png) | ![Área da clínica](docs/screenshots/clinica-painel.png) |

Telas se adaptam ao celular:

![Telas no celular](docs/screenshots/mobile.png)

## Modelo de dados

```mermaid
erDiagram
    paciente_maior ||--o{ paciente_menor : "é responsável por"
    medicos ||--o{ consultas_maior : atende
    medicos ||--o{ consultas_menor : atende
    paciente_maior ||--o{ consultas_maior : agenda
    paciente_menor ||--o{ consultas_menor : "tem"
    medicos ||--o{ receita : emite
    medicos ||--o{ atestado : emite
    medicos ||--o{ anamnese : registra
    paciente_maior ||--o{ receita : recebe
    paciente_menor ||--o{ receita : recebe
    paciente_maior ||--o{ atestado : recebe
    paciente_menor ||--o{ atestado : recebe
    paciente_maior ||--o{ anamnese : possui
    paciente_menor ||--o{ anamnese : possui
    farmacia ||--o{ receita : utiliza
    farmacia ||--o{ remedios : "mantém em estoque"

    receita {
        int receita_id PK
        int medico_id FK
        int paciente_maior_id FK
        int paciente_menor_id FK
        date data_emissao
        date validade
        date validade_final
        varchar status_receita
        int farmacia_utilizacao_id FK
        datetime data_utilizacao
    }
```

Além dessas, `administradores` e `clinica` guardam os acessos do administrador e das clínicas.

## Tecnologias

- PHP 8.2 + Apache
- MariaDB 10.11
- [PHPMailer](https://github.com/PHPMailer/PHPMailer) (via Composer) para envio de e-mails
- HTML, CSS, JavaScript, Bootstrap 5
- Docker e Docker Compose

## Estrutura de pastas

```
medsync/
├── app/                 # Código compartilhado (não acessível pelo navegador)
│   ├── bootstrap.php    # Carregado por todas as páginas: configuração, sessão, helpers
│   ├── database.php     # Conexão com o banco
│   ├── auth.php         # Controle de acesso por perfil
│   ├── mailer.php       # Configuração do PHPMailer
│   └── upload.php       # Upload seguro de fotos
├── database/
│   ├── schema.sql       # Estrutura do banco
│   └── seed.sql         # Dados fictícios para demonstração
├── docs/screenshots/    # Capturas de tela usadas neste README
├── public/              # Única pasta que deve ficar exposta na web
│   ├── assets/          # CSS (incluindo responsive.css) e imagens
│   ├── admin/           # Área do administrador
│   ├── clinica/         # Área da clínica
│   ├── medico/          # Área do médico
│   ├── farmacia/        # Área da farmácia
│   ├── paciente/        # Área do paciente
│   ├── paciente-menor/  # Área do paciente menor de idade
│   ├── uploads/         # Fotos de perfil enviadas (fora do Git)
│   ├── index.html       # Página inicial
│   └── login.php ...    # Login, recuperação de senha, contato
├── .env.example         # Modelo de configuração (copie para .env)
├── composer.json
├── docker-compose.yml   # Servidor web, banco de dados e phpMyAdmin
└── Dockerfile
```

## Como rodar

Pré-requisito: [Docker Desktop](https://www.docker.com/products/docker-desktop/) instalado e aberto.

1. **Clone** o projeto:
   ```bash
   git clone https://github.com/maryamontanher/Medsync.git
   cd Medsync
   ```
2. **Configure**: copie `.env.example` para `.env`. Para o envio de e-mails funcionar, preencha as variáveis `MAIL_*`
   (para Gmail, use uma [senha de app](https://myaccount.google.com/apppasswords)).
   ```bash
   cp .env.example .env
   ```
3. **Suba os containers**:
   ```bash
   docker compose up -d --build
   ```
   Na primeira execução o banco é criado com `database/schema.sql` e `database/seed.sql`,
   e as dependências do Composer são instaladas automaticamente.
4. Acesse:
   - Sistema: **http://localhost**
   - phpMyAdmin: **http://localhost:8081** (usuário e senha definidos em `DB_USER` / `DB_PASS`)

Comandos úteis:

```bash
docker compose logs -f web    # acompanhar os logs da aplicação
docker compose down           # parar os containers
docker compose down -v        # parar e apagar o banco (recriado do zero no próximo "up")
```

### Usuários de demonstração

Todos com a senha **`Demo@1234`** (criados pelo `seed.sql`, dados fictícios):

| Perfil | E-mail |
|---|---|
| Administrador | `admin@medsync.test` |
| Clínica | `clinica@medsync.test` |
| Farmácia | `farmacia@medsync.test` |
| Médica (Cardiologia) | `medica@medsync.test` |
| Médico (Pediatria) | `medico@medsync.test` |
| Paciente (responsável) | `paciente@medsync.test` |
| Paciente menor | `menor@medsync.test` |

## Segurança

- Senhas armazenadas com `password_hash` (bcrypt).
- Credenciais fora do código, no arquivo `.env` (ignorado pelo Git).
- Controle de acesso por perfil em todas as páginas internas.
- Médicos acessam prontuários, receitas e atestados apenas dos pacientes que atendem.
- Consultas ao banco com *prepared statements* ou entradas validadas.
- Links de recuperação de senha com token aleatório, salvo apenas como hash SHA-256 e com validade (1h na recuperação, 48h no primeiro acesso).
- Upload de fotos validado pelo conteúdo real do arquivo (JPG, PNG, WEBP, GIF; máx. 2 MB) e pasta `uploads/` sem execução de scripts.
- Sessão regenerada no login e cookies `HttpOnly` / `SameSite`.
