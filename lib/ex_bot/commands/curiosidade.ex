defmodule ExBot.Commands.Curiosidade do
  alias Nostrum.Api.Message, as: DiscordMessage

  def run(msg) do
    pais =
      msg.content
      |> String.replace_prefix("!curiosidade", "")
      |> String.trim()

    if pais == "" do
      DiscordMessage.create(msg.channel_id, "Use: !curiosidade nome_do_pais")
    else
      url = "https://restcountries.com/v3.1/name/#{URI.encode(pais)}?fields=capital,population"

      case HTTPoison.get(url) do
        {:ok, %{status_code: 200} = response} ->
          {:ok, paises} = Jason.decode(response.body)
          dados = List.first(paises)
          capital = dados["capital"] |> List.first()
          populacao = dados["population"]

          wiki = "https://en.wikipedia.org/api/rest_v1/page/summary/#{URI.encode(capital)}"

          curiosidade =
            case HTTPoison.get(wiki) do
              {:ok, wiki_response} ->
                {:ok, wiki_json} = Jason.decode(wiki_response.body)
                Map.get(wiki_json, "extract", "Nao foi possivel obter um resumo da capital.")

              _ ->
                "Nao foi possivel obter um resumo da capital."
            end

          DiscordMessage.create(
            msg.channel_id,
            "Capital: #{capital}\nPopulacao: #{populacao}\nCuriosidade: #{curiosidade}"
          )

        _ ->
          DiscordMessage.create(msg.channel_id, "Pais nao encontrado.")
      end
    end
  end
end
