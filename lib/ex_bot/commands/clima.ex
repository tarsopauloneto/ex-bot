defmodule ExBot.Commands.Clima do
  alias Nostrum.Api.Message, as: DiscordMessage

  def run(msg) do
    cidade =
      msg.content
      |> String.replace_prefix("!clima", "")
      |> String.trim()

    if cidade == "" do
      DiscordMessage.create(msg.channel_id, "Use: !clima nome_da_cidade")
    else
      url = "https://wttr.in/#{URI.encode(cidade)}?format=j1"

      case HTTPoison.get(url) do
        {:ok, response} ->
          {:ok, json} = Jason.decode(response.body)
          atual = List.first(json["current_condition"])
          temperatura = atual["temp_C"]
          descricao = atual["weatherDesc"] |> List.first() |> Map.get("value")

          DiscordMessage.create(
            msg.channel_id,
            "Clima em #{cidade}:\n#{temperatura} C\n#{descricao}"
          )

        _ ->
          DiscordMessage.create(msg.channel_id, "Nao foi possivel consultar o clima.")
      end
    end
  end
end
