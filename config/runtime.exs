import Config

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
