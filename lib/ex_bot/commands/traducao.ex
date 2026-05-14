defmodule ExBot.Commands.Traducao do
  alias Nostrum.Api.Message, as: DiscordMessage

  def run(msg) do
    partes =
      msg.content
      |> String.replace_prefix("!traduz", "")
      |> String.trim()
      |> String.split()

    case partes do
      [] ->
        DiscordMessage.create(msg.channel_id, "Use: !traduz texto idioma")

      [_idioma] ->
        DiscordMessage.create(msg.channel_id, "Use: !traduz texto idioma")

      _ ->
        idioma = List.last(partes)
        texto = partes |> Enum.drop(-1) |> Enum.join(" ")

        url =
          "https://api.mymemory.translated.net/get?" <>
            URI.encode_query(%{q: texto, langpair: "en|#{String.downcase(idioma)}"})

        case HTTPoison.get(url) do
          {:ok, response} ->
            {:ok, json} = Jason.decode(response.body)
            DiscordMessage.create(msg.channel_id, "Traducao: #{json["responseData"]["translatedText"]}")

          _ ->
            DiscordMessage.create(msg.channel_id, "Nao foi possivel traduzir.")
        end
    end
  end
end
