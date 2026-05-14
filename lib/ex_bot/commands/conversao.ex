defmodule ExBot.Commands.Conversao do
  alias Nostrum.Api.Message, as: DiscordMessage

  def run(msg) do
    partes =
      msg.content
      |> String.replace_prefix("!conv", "")
      |> String.trim()
      |> String.split()

    case partes do
      [valor, origem, destino] ->
        case Float.parse(valor) do
          {valor_numero, ""} ->
            origem = String.upcase(origem)
            destino = String.upcase(destino)
            url = "https://economia.awesomeapi.com.br/json/last/#{origem}-#{destino}"

            case HTTPoison.get(url) do
              {:ok, %{status_code: 200} = response} ->
                {:ok, json} = Jason.decode(response.body)
                chave = origem <> destino

                case json[chave] do
                  %{"bid" => bid} ->
                    case Float.parse(bid) do
                      {cotacao, _} ->
                        resultado = valor_numero * cotacao

                        DiscordMessage.create(
                          msg.channel_id,
                          "#{valor} #{origem} = #{formatar_numero(resultado)} #{destino}"
                        )

                      :error ->
                        DiscordMessage.create(msg.channel_id, "Nao foi possivel fazer a conversao.")
                    end

                  _ ->
                    DiscordMessage.create(msg.channel_id, "Moeda invalida.")
                end

              _ ->
                DiscordMessage.create(msg.channel_id, "Nao foi possivel fazer a conversao.")
            end

          _ ->
            DiscordMessage.create(msg.channel_id, "Valor invalido. Use: !conv valor origem destino")
        end

      _ ->
        DiscordMessage.create(msg.channel_id, "Use: !conv valor origem destino")
    end
  end

  defp formatar_numero(valor) do
    valor
    |> :erlang.float_to_binary(decimals: 2)
    |> String.replace_suffix(".00", "")
  end
end
