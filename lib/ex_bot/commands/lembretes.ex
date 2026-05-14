defmodule ExBot.Commands.Lembretes do
  alias Nostrum.Api.Message, as: DiscordMessage

  def run(msg) do
    lembretes = ExBot.Store.get_reminders(msg.author.id)

    if lembretes == [] do
      DiscordMessage.create(msg.channel_id, "Voce nao possui lembretes salvos.")
    else
      texto =
        lembretes
        |> Enum.map(fn lembrete -> "- #{lembrete}" end)
        |> Enum.join("\n")

      DiscordMessage.create(msg.channel_id, "Seus lembretes:\n#{texto}")
    end
  end
end
