defmodule ExBot.Commands do
  @moduledoc """
  Ponto central dos comandos do bot.
  """

  def moeda(msg), do: ExBot.Commands.Moeda.run(msg)
  def clima(msg), do: ExBot.Commands.Clima.run(msg)
  def pokemon(msg), do: ExBot.Commands.Pokemon.run(msg)
  def conversao(msg), do: ExBot.Commands.Conversao.run(msg)
  def traducao(msg), do: ExBot.Commands.Traducao.run(msg)
  def lembrar(msg), do: ExBot.Commands.Lembrar.run(msg)
  def lembretes(msg), do: ExBot.Commands.Lembretes.run(msg)
  def curiosidade(msg), do: ExBot.Commands.Curiosidade.run(msg)
end
