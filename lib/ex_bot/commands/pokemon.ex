defmodule ExBot.Commands.Pokemon do
  alias Nostrum.Api.Message, as: DiscordMessage

  def run(msg) do
    nome =
      msg.content
      |> String.replace_prefix("!pokemon", "")
      |> String.trim()
      |> String.downcase()

    if nome == "" do
      DiscordMessage.create(msg.channel_id, "Use: !pokemon nome")
    else
      url = "https://pokeapi.co/api/v2/pokemon/#{URI.encode(nome)}"

      case HTTPoison.get(url) do
        {:ok, %{status_code: 200} = response} ->
          {:ok, json} = Jason.decode(response.body)

          tipos =
            json["types"]
            |> Enum.map(fn item -> item["type"]["name"] end)
            |> Enum.join(", ")

          nome = json["name"] |> String.capitalize()

          DiscordMessage.create(
            msg.channel_id,
            "Pokemon: #{nome}\nTipo: #{tipos}\nAltura: #{json["height"]}\nPeso: #{json["weight"]}"
          )

        _ ->
          DiscordMessage.create(msg.channel_id, "Pokemon nao encontrado.")
      end
    end
  end
end
