defmodule ExBot.Commands.Lembretes do
  @moduledoc """
  Comando `!lembretes`.
  """

  alias Nostrum.Api.Message, as: DiscordMessage
  alias Nostrum.Struct.Message

  @spec handle(Message.t()) :: :ok
  def handle(%Message{author: %{id: user_id}, channel_id: channel_id}) do
    lembretes = ExBot.Store.get_reminders(user_id)

    if lembretes == [] do
      DiscordMessage.create(channel_id, "Voce nao possui lembretes salvos.")
      :ok
    else
      resposta = """
      Seus lembretes:
      #{formatar_lembretes(lembretes)}
      """

      DiscordMessage.create(channel_id, resposta)
      :ok
    end
  end

  defp formatar_lembretes(lembretes) do
    lembretes
    |> Enum.map_join("\n", fn lembrete -> "- #{lembrete}" end)
  end
end
