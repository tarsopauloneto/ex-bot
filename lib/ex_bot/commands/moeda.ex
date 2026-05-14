defmodule ExBot.Commands.Moeda do
  alias Nostrum.Api.Message, as: DiscordMessage

  def run(msg) do
    case HTTPoison.get("https://economia.awesomeapi.com.br/json/last/USD-BRL") do
      {:ok, response} ->
        {:ok, json} = Jason.decode(response.body)
        valor = json["USDBRL"]["bid"]
        DiscordMessage.create(msg.channel_id, "Dolar hoje: R$ #{formatar_numero(valor)}")

      _ ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel consultar a cotacao.")
    end
  end

  defp formatar_numero(valor) do
    valor
    |> String.to_float()
    |> :erlang.float_to_binary(decimals: 2)
  end
end
