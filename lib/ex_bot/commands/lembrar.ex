defmodule ExBot.Commands.Lembrar do
  alias Nostrum.Api.Message, as: DiscordMessage

  def run(msg) do
    lembrete =
      msg.content
      |> String.replace_prefix("!lembrar", "")
      |> String.trim()

    if lembrete == "" do
      DiscordMessage.create(msg.channel_id, "Use: !lembrar texto")
    else
      ExBot.Store.add_reminder(msg.author.id, lembrete)
      DiscordMessage.create(msg.channel_id, "Lembrete salvo!")
    end
  end
end
