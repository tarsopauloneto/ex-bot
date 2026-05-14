defmodule ExBot.Consumer do
  @moduledoc """
  Consumer basico do Discord usando Nostrum.
  """

  use Nostrum.Consumer

  @impl true
  def handle_event({:MESSAGE_CREATE, msg, _ws_state}) do
    cond do
      msg.author.bot ->
        :ignore

      msg.content == "!moeda" ->
        ExBot.Commands.moeda(msg)

      String.starts_with?(msg.content, "!clima") ->
        ExBot.Commands.clima(msg)

      String.starts_with?(msg.content, "!pokemon") ->
        ExBot.Commands.pokemon(msg)

      String.starts_with?(msg.content, "!conv") ->
        ExBot.Commands.conversao(msg)

      String.starts_with?(msg.content, "!traduz") ->
        ExBot.Commands.traducao(msg)

      String.starts_with?(msg.content, "!lembrar") ->
        ExBot.Commands.lembrar(msg)

      String.starts_with?(msg.content, "!lembretes") ->
        ExBot.Commands.lembretes(msg)

      String.starts_with?(msg.content, "!curiosidade") ->
        ExBot.Commands.curiosidade(msg)

      true ->
        :ignore
    end
  end

  def handle_event(_event) do
    :ok
  end
end
