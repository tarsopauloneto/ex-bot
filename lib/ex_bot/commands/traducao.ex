defmodule ExBot.Commands.Traducao do
  @moduledoc """
  Comando `!traduz`.
  """

  alias Nostrum.Api.Message, as: DiscordMessage
  alias Nostrum.Struct.Message

  @api_url "https://api.mymemory.translated.net/get"

  @spec handle(Message.t()) :: :ok
  def handle(%Message{content: "!traduz", channel_id: channel_id}) do
    DiscordMessage.create(channel_id, "Use o comando assim: !traduz texto idioma")
    :ok
  end

  def handle(%Message{content: "!traduz " <> params} = msg) do
    params
    |> String.trim()
    |> String.split()
    |> traduzir(msg)
  end

  def handle(_msg) do
    :ok
  end

  defp traduzir([], msg) do
    DiscordMessage.create(msg.channel_id, "Use o comando assim: !traduz texto idioma")
    :ok
  end

  defp traduzir([_idioma], msg) do
    DiscordMessage.create(msg.channel_id, "Informe um texto e um idioma. Exemplo: !traduz hello pt")
    :ok
  end

  defp traduzir(partes, msg) do
    idioma = List.last(partes)
    texto = partes |> Enum.drop(-1) |> Enum.join(" ")

    if texto == "" do
      DiscordMessage.create(msg.channel_id, "Informe um texto valido para traducao.")
      :ok
    else
      texto
      |> montar_url(idioma)
      |> consultar_api(msg)
    end
  end

  defp montar_url(texto, idioma) do
    query =
      URI.encode_query(%{
        q: texto,
        langpair: "en|#{String.downcase(idioma)}"
      })

    @api_url <> "?" <> query
  end

  defp consultar_api(url, msg) do
    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        tratar_resposta(body, msg)

      {:ok, %{status_code: _status_code}} ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel traduzir agora.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao acessar a API de traducao.")
        :ok
    end
  end

  defp tratar_resposta(body, msg) do
    case Jason.decode(body) do
      {:ok, %{"responseData" => %{"translatedText" => traducao}}} when is_binary(traducao) ->
        DiscordMessage.create(msg.channel_id, "Traducao: #{traducao}")
        :ok

      {:ok, _data} ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel traduzir esse texto.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao interpretar a resposta da API.")
        :ok
    end
  end
end
