import Config

# Configuração em tempo de execução.
# Aqui o token do Discord é lido do ambiente e propagado
# tanto para a aplicação (`:ex_bot`) quanto para o Nostrum,
# que usa esse valor para autenticar a conexão do bot.
if config_env() != :test do
  discord_token =
    System.get_env("DISCORD_BOT_TOKEN") ||
      raise """
      Variavel de ambiente DISCORD_BOT_TOKEN nao encontrada.
      Configure o token do bot antes de iniciar a aplicacao.
      """

  config :ex_bot, :discord_bot_token, discord_token

  config :nostrum, :token, discord_token
end
