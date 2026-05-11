defmodule ExBot.Commands.Conversao do
  @moduledoc """
  Comando `!conv`.
  """

  alias Nostrum.Api.Message, as: DiscordMessage
  alias Nostrum.Struct.Message

  @api_url "https://economia.awesomeapi.com.br/json/last"

  @spec handle(Message.t()) :: :ok
  def handle(%Message{content: "!conv", channel_id: channel_id}) do
    DiscordMessage.create(channel_id, "Use o comando assim: !conv valor origem destino")
    :ok
  end

  def handle(%Message{content: "!conv " <> params} = msg) do
    params
    |> String.trim()
    |> String.split()
    |> converter(msg)
  end

  def handle(_msg) do
    :ok
  end

  defp converter([valor, origem, destino], msg) do
    case Float.parse(valor) do
      {numero, ""} ->
        origem = String.upcase(origem)
        destino = String.upcase(destino)

        origem
        |> montar_url(destino)
        |> consultar_api(numero, origem, destino, msg)

      _ ->
        DiscordMessage.create(msg.channel_id, "Valor invalido. Exemplo: !conv 100 USD BRL")
        :ok
    end
  end

  defp converter(_, msg) do
    DiscordMessage.create(msg.channel_id, "Use o comando assim: !conv valor origem destino")
    :ok
  end

  defp montar_url(origem, destino) do
    "#{@api_url}/#{origem}-#{destino}"
  end

  defp consultar_api(url, valor, origem, destino, msg) do
    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        tratar_resposta(body, valor, origem, destino, msg)

      {:ok, %{status_code: _status_code}} ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel consultar a conversao agora.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao acessar a API de conversao.")
        :ok
    end
  end

  defp tratar_resposta(body, valor, origem, destino, msg) do
    chave = origem <> destino

    case Jason.decode(body) do
      {:ok, %{^chave => %{"bid" => cotacao}}} ->
        responder_conversao(valor, cotacao, origem, destino, msg)

      {:ok, _data} ->
        DiscordMessage.create(msg.channel_id, "Moeda invalida ou conversao nao encontrada.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao interpretar a resposta da API.")
        :ok
    end
  end

  defp responder_conversao(valor, cotacao, origem, destino, msg) do
    case Float.parse(cotacao) do
      {taxa, _resto} ->
        resultado = valor * taxa

        resposta =
          "#{formatar_numero(valor)} #{origem} = #{formatar_numero(resultado)} #{destino}"

        DiscordMessage.create(msg.channel_id, resposta)
        :ok

      :error ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel calcular a conversao.")
        :ok
    end
  end

  defp formatar_numero(numero) when is_float(numero) do
    numero
    |> :erlang.float_to_binary(decimals: 2)
    |> remover_zeros_finais()
  end

  defp remover_zeros_finais(numero) do
    if String.ends_with?(numero, ".00") do
      String.replace_suffix(numero, ".00", "")
    else
      numero
    end
  end
end
