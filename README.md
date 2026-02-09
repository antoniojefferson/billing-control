# Controle de faturamento


## Objetivo do projeto
Projeto simples que simule um sistema de pagamento, que possa receber novos metodos de pagamentos inplantados como plugins acoplados ao projeto sem precisar parar ou reiniciar o sistema, a ideia é adicionar e remover metodos de pagamento instantaneamente sem afetar o sistema principal.

### Principais requisitos

- Suportar vários meios de pagamento para receber dos clientes. Eles podem pagar por boleto, por cartão de crédito, por depósito e amanhã podem surgir novas formas como Pix.
- Cada cliente pode escolher como quer fazer o pagamento. Essa escolha deve ficar registrada no sistema e levada em consideração toda vez que um faturamento for gerado para o cliente.
- O faturamento deverá ser executado uma vez por mês no dia de vencimento escolhido pelo cliente e utilizar a forma de pagamento escolhida por ele.
- CRUD de clientes onde possa selecionar a forma de pagamento de cada cliente. As formas de pagamento devem ser carregadas dinamicamente sem que o CRUD conheça as formas disponíveis.
- O processo de faturamento não pode "conhecer" os métodos de pagamento disponíveis, ele deve tratar todos de forma genérica.
- Para adicionar ou remover novas formas de pagamento, não é permitido modificar nenhum código do app, apenas remover ou adicionar novas classes.
- O processo de faturamento deverá faturar diariamente os clientes com vencimento no dia.
- O processo de faturamento deverá ter garantias de que o mesmo cliente não será faturado mais de uma vez dentro do mesmo mês e em caso de erros (sistema de pagamento indisponível por exemplo), deverá logar o erro ou gerar um relatório e fazer novas tentativas automaticamente.

### Ruby on Rails

Esta aplicação requer:

- ruby 3.3.0

### Database

> Esta aplicação usa SQLite

### Diagrama do banco de dados
Este projeto tem a seguintes estrtura de banco de dados, criado no [dbdiagram.io](http://dbdiagram.io):

```
Project test_ruby_antonio {
  database_type: "SQLite"
  note: 'Sistema de gerenciamento de faturas'
}

Table clients {
  id integer [pk, increment]
  name string
  due_day integer
  payment_method_key string
  payment_method_settings json [not null, default: '{}']
  active bool [note: 'Default value => true']
}

Table invoices {
  id integer [pk, increment]
  client_id integer [not null]
  billing_month date [not null]
  status ENUM('pending', 'processing', 'success', 'failure') [not null, default: 'pending']
  amount_cents integer
  last_error text
  
  Indexes {
    (client_id, billing_month) [unique, name: 'idx_invoices_on_client_id_and_billing_month_unique']
  }
}

Table payment_attempts {
  id integer [pk, increment]
  invoice_id integer [not null]
  attempt_number integer [not null, default: 1]
  status ENUM('processing', 'success', 'failure') [not null, default: 'processing']
  error_message text
  performed_at datetime
}

Ref: invoices.client_id > clients.id
Ref: payment_attempts.invoice_id > invoices.id
```


<img src="https://github.com/monde-testes/teste-ruby-antonio/blob/main/app/assets/images/svgs/diagram.svg" alt="Logo do Projeto" width="650" height="650">

## Executando projeto com docker
Você precisa do seguinte:
- Docker instalado

Saiba mais sobre [Configuração do Docker](https://docs.docker.com/desktop/)


Crie e/ou atualize o contêiner Docker.

```bash
docker compose build
docker compose up -d
```

Abra no navegador.

- [`http://localhost:3000/`](http://localhost:3000/)

Para parar, no console onde o `docker-compose` está sendo executado, pressione `Ctrl + C` e aguarde.

## Instalar ruby localmente com RVM

```bash
rvm install 3.3.0
```

Saiba mais sobre a instalação do [RVM](https://rvm.io/rvm/install)

### Instalar dependências

Usando [Bundler](https://github.com/bundler/bundler)

```bash
gem install bundler && bundle install
```

### Definir variáveis ​​de ambiente

```bash
cp env.local.sample .env
```
Este arquivo contém as seguintes variáveis:

```text
BANK_SLIP_ENABLED=true
CREDIT_CARD_ENABLED=true
PIX_ENABLED=true
```

Estas variáveis são responsaveis por ativar e/ou desativar as classes de pagamento sem precisar remove-las;

### Execute o comando abaixo para preparar o banco

```bash
rails db:create db:migrate
```

### Inicie o projeto em modo desenvolvimento com o comando

```bash
bin/dev
```

### Testes automatizados

#### Rubocop
Para testar a integridade do código, execute o comando abaixo.

```bash
rubocop
```

#### RSpec
Para testar a funcionalidade do sistema em todos os seus fluxos, execute o comando abaixo.

```bash
bundle exec rspec
```

#### Brakeman
Para verificar vulnerabilidades de segurança no Common Rails usando análise estática, execute o comando abaixo.

```bash
bundle exec brakeman --no-pager
```
