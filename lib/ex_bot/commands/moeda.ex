defmodule ExBot.Commands.Moeda do
  @moduledoc """
  Comando `!moeda`.
  """

  alias Nostrum.Api.Message, as: DiscordMessage
  alias Nostrum.Struct.Message

  @api_url "https://economia.awesomeapi.com.br/json/last/USD-BRL"

  @spec handle(Message.t()) :: :ok
  def handle(msg) do
    if msg.content == "!moeda" do
      enviar_cotacao(msg)
    else
      :ok
    end
  end

  defp enviar_cotacao(msg) do
    case HTTPoison.get(@api_url) do
      {:ok, %{status_code: 200, body: body}} ->
        tratar_resposta(msg, body)

      {:ok, %{status_code: _status_code}} ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel consultar a cotacao agora.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao acessar a API de cotacao.")
        :ok
    end
  end

  defp tratar_resposta(msg, body) do
    case Jason.decode(body) do
      {:ok, %{"USDBRL" => %{"bid" => valor}}} ->
        DiscordMessage.create(msg.channel_id, "Dolar hoje: R$ #{formatar_valor(valor)}")
        :ok

      {:ok, _data} ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel ler a cotacao do dolar.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao interpretar a resposta da API.")
        :ok
    end
  end

  defp formatar_valor(valor) when is_binary(valor) do
    case Float.parse(valor) do
      {numero, _resto} -> :erlang.float_to_binary(numero, decimals: 2)
      :error -> valor
    end
  end
end
