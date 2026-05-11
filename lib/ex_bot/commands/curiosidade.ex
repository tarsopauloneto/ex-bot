defmodule ExBot.Commands.Curiosidade do
  @moduledoc """
  Comando `!curiosidade`.
  """

  alias Nostrum.Api.Message, as: DiscordMessage
  alias Nostrum.Struct.Message

  @countries_api_url "https://restcountries.com/v3.1/name"
  @wikipedia_api_url "https://en.wikipedia.org/api/rest_v1/page/summary"

  @spec handle(Message.t()) :: :ok
  def handle(%Message{content: "!curiosidade", channel_id: channel_id}) do
    DiscordMessage.create(channel_id, "Use o comando assim: !curiosidade nome_do_pais")
    :ok
  end

  def handle(%Message{content: "!curiosidade " <> pais} = msg) do
    pais
    |> String.trim()
    |> buscar_pais(msg)
  end

  def handle(_message) do
    :ok
  end

  defp buscar_pais("", msg) do
    DiscordMessage.create(msg.channel_id, "Informe um pais valido.")
    :ok
  end

  defp buscar_pais(pais, msg) do
    pais
    |> montar_url_pais()
    |> consultar_pais(msg)
  end

  defp montar_url_pais(pais) do
    pais_formatado = URI.encode(pais)
    "#{@countries_api_url}/#{pais_formatado}?fields=capital,population"
  end

  defp consultar_pais(url, msg) do
    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        tratar_resposta_pais(body, msg)

      {:ok, %{status_code: 404}} ->
        DiscordMessage.create(msg.channel_id, "Pais nao encontrado.")
        :ok

      {:ok, %{status_code: _status_code}} ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel consultar esse pais agora.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao acessar a API de paises.")
        :ok
    end
  end

  defp tratar_resposta_pais(body, msg) do
    case Jason.decode(body) do
      {:ok, [%{"capital" => [capital | _], "population" => population} | _]} ->
        buscar_curiosidade(capital, population, msg)

      {:ok, _data} ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel ler os dados do pais.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao interpretar a resposta da API de paises.")
        :ok
    end
  end

  defp buscar_curiosidade(capital, population, msg) do
    capital
    |> montar_url_wikipedia()
    |> consultar_wikipedia(capital, population, msg)
  end

  defp montar_url_wikipedia(capital) do
    capital_formatada = URI.encode(capital)
    "#{@wikipedia_api_url}/#{capital_formatada}"
  end

  defp consultar_wikipedia(url, capital, population, msg) do
    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        tratar_resposta_wikipedia(body, capital, population, msg)

      {:ok, %{status_code: 404}} ->
        responder_sem_curiosidade(capital, population, msg)

      {:ok, %{status_code: _status_code}} ->
        responder_sem_curiosidade(capital, population, msg)

      {:error, _reason} ->
        responder_sem_curiosidade(capital, population, msg)
    end
  end

  defp tratar_resposta_wikipedia(body, capital, population, msg) do
    case Jason.decode(body) do
      {:ok, %{"extract" => curiosidade}} when is_binary(curiosidade) ->
        resposta = """
        Capital: #{capital}
        Populacao: #{formatar_populacao(population)}
        Curiosidade: #{curiosidade}
        """

        DiscordMessage.create(msg.channel_id, resposta)
        :ok

      {:ok, _data} ->
        responder_sem_curiosidade(capital, population, msg)

      {:error, _reason} ->
        responder_sem_curiosidade(capital, population, msg)
    end
  end

  defp responder_sem_curiosidade(capital, population, msg) do
    resposta = """
    Capital: #{capital}
    Populacao: #{formatar_populacao(population)}
    Curiosidade: Nao foi possivel obter um resumo da capital.
    """

    DiscordMessage.create(msg.channel_id, resposta)
    :ok
  end

  defp formatar_populacao(population) when is_integer(population) do
    Integer.to_string(population)
  end
end
