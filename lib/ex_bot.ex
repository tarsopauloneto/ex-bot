defmodule ExBot do
  @moduledoc """
  Funcoes utilitarias do bot.
  """

  @discord_token_env_var "DISCORD_BOT_TOKEN"

  @doc """
  Nome da variavel de ambiente usada para o token do Discord.
  """
  def discord_token_env_var do
    @discord_token_env_var
  end

  @doc """
  Retorna o token carregado em tempo de execucao.
  """
  def discord_token do
    Application.get_env(:ex_bot, :discord_bot_token)
  end

  @doc """
  Retorna o token do Discord ou levanta erro quando ele nao foi configurado.
  """
  def discord_token! do
    discord_token() ||
      raise """
      Token do Discord nao configurado.
      Defina a variavel de ambiente #{@discord_token_env_var} antes de iniciar o bot.
      """
  end
end
