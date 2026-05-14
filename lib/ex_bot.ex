defmodule ExBot do
  @moduledoc """
  Configuracao basica do bot.
  """

  @discord_token_env_var "DISCORD_BOT_TOKEN"

  def discord_token_env_var do
    @discord_token_env_var
  end

  def discord_token! do
    Application.get_env(:ex_bot, :discord_bot_token) ||
      raise """
      Token do Discord nao configurado.
      Defina a variavel de ambiente #{@discord_token_env_var} antes de iniciar o bot.
      """
  end
end
