defmodule ExBot.Commands.Lembrar do
  @moduledoc """
  Comando `!lembrar`.
  """

  alias Nostrum.Api.Message, as: DiscordMessage
  alias Nostrum.Struct.Message

  @spec handle(Message.t()) :: :ok
  def handle(%Message{content: "!lembrar", channel_id: channel_id}) do
    DiscordMessage.create(channel_id, "Use o comando assim: !lembrar seu lembrete")
    :ok
  end

  def handle(%Message{content: "!lembrar " <> texto, author: %{id: user_id}} = msg) do
    lembrete = String.trim(texto)

    if lembrete == "" do
      DiscordMessage.create(msg.channel_id, "Informe um lembrete valido.")
      :ok
    else
      ExBot.Store.add_reminder(user_id, lembrete)
      DiscordMessage.create(msg.channel_id, "Lembrete salvo!")
      :ok
    end
  end

  def handle(_message) do
    :ok
  end
end
