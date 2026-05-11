# ExBot

ExBot é um projeto acadêmico em Elixir que implementa um bot para Discord usando OTP e a biblioteca Nostrum.

## Objetivo

O objetivo do projeto é estudar:

- estrutura de aplicações OTP
- consumo de APIs HTTP
- organização modular em Elixir
- persistência simples em JSON

## Tecnologias

- Elixir
- Nostrum
- HTTPoison
- Jason

## Estrutura

Os módulos principais do projeto estão organizados assim:

- `ExBot`: funções utilitárias e acesso a configurações da aplicação
- `ExBot.Application`: inicialização da aplicação supervisionada
- `ExBot.Consumer`: consumer do Discord responsável por escutar mensagens e despachar comandos
- `ExBot.Store`: persistência de lembretes em `reminders.json`
- `ExBot.Commands.*`: módulos de comandos do bot

Comandos atualmente organizados em módulos separados:

- `ExBot.Commands.Moeda`
- `ExBot.Commands.Clima`
- `ExBot.Commands.Pokemon`
- `ExBot.Commands.Conversao`
- `ExBot.Commands.Traducao`
- `ExBot.Commands.Lembrar`
- `ExBot.Commands.Lembretes`
- `ExBot.Commands.Curiosidade`

## Configuração do Token

O token do Discord não deve ficar no código.

Defina a variável de ambiente `DISCORD_BOT_TOKEN` antes de executar o projeto.

No `cmd`:

```bat
set DISCORD_BOT_TOKEN=SEU_TOKEN_AQUI
```

No PowerShell:

```powershell
$env:DISCORD_BOT_TOKEN="SEU_TOKEN_AQUI"
```

Importante:

- não suba o token para o GitHub
- não coloque o token diretamente em arquivos do projeto

## Como Executar

Instale as dependências:

```bash
mix deps.get
```

Execute o bot:

```bash
mix run
```

Observação:

- em alguns ambientes, para manter o processo ativo, pode ser necessário usar `mix run --no-halt`

## Comandos

Lista de comandos do bot:

- `!moeda`
- `!clima <cidade>`
- `!pokemon <nome>`
- `!conv <valor> <origem> <destino>`
- `!traduz <texto> <idioma>`
- `!lembrar <texto>`
- `!lembretes`
- `!curiosidade <país>`

## Exemplos de Uso

```text
!moeda
```

```text
!clima fortaleza
```

```text
!pokemon pikachu
```

```text
!conv 100 USD BRL
```

```text
!traduz hello pt
```

```text
!lembrar prova sexta
```

```text
!lembretes
```

```text
!curiosidade japan
```

## Persistência em JSON

Os lembretes são armazenados no arquivo `reminders.json`.

Esse arquivo guarda os lembretes associados ao ID do usuário em formato JSON. Isso permite uma persistência simples sem banco de dados.

Exemplo:

```json
{
  "123456789": [
    "Estudar Elixir",
    "Prova sexta"
  ]
}
```

## OTP

O projeto usa OTP para organizar a aplicação de forma supervisionada.

- `ExBot.Application` inicia a árvore de supervisão
- `ExBot.Consumer` fica supervisionado e responsável por ouvir eventos do Discord

Essa estrutura ajuda a manter o projeto mais organizado e mais próximo das boas práticas do ecossistema Elixir.

## .gitignore

O projeto possui um `.gitignore` configurado para ignorar arquivos gerados automaticamente, dependências, arquivos temporários e dados locais como `reminders.json`.

Também é recomendado não versionar arquivos de ambiente, como:

- `.env`
- `.env.local`

## Observações Finais

- este projeto tem foco didático
- a persistência é simples e baseada em arquivo
- o token do Discord deve permanecer privado
