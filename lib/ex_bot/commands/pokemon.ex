defmodule ExBot.Commands.Pokemon do
  @moduledoc """
  Comando `!pokemon`.
  """

  alias Nostrum.Api.Message, as: DiscordMessage
  alias Nostrum.Struct.Message

  @api_url "https://pokeapi.co/api/v2/pokemon"

  @spec handle(Message.t()) :: :ok
  def handle(%Message{content: "!pokemon", channel_id: channel_id}) do
    DiscordMessage.create(channel_id, "Use o comando assim: !pokemon nome_do_pokemon")
    :ok
  end

  def handle(%Message{content: "!pokemon " <> nome} = msg) do
    nome
    |> String.trim()
    |> buscar_pokemon(msg)
  end

  def handle(_message) do
    :ok
  end

  defp buscar_pokemon("", msg) do
    DiscordMessage.create(msg.channel_id, "Informe um Pokemon valido.")
    :ok
  end

  defp buscar_pokemon(nome, msg) do
    nome
    |> montar_url()
    |> consultar_api(msg)
  end

  defp montar_url(nome) do
    nome_formatado =
      nome
      |> String.downcase()
      |> String.trim()
      |> URI.encode()

    "#{@api_url}/#{nome_formatado}"
  end

  defp consultar_api(url, msg) do
    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        tratar_resposta(body, msg)

      {:ok, %{status_code: 404}} ->
        DiscordMessage.create(msg.channel_id, "Pokemon nao encontrado.")
        :ok

      {:ok, %{status_code: _status_code}} ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel consultar esse Pokemon agora.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao acessar a API de Pokemon.")
        :ok
    end
  end

  defp tratar_resposta(body, msg) do
    case Jason.decode(body) do
      {:ok, data} ->
        enviar_resposta(data, msg)

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao interpretar a resposta da API.")
        :ok
    end
  end

  defp enviar_resposta(data, msg) do
    nome = data |> Map.get("name", "") |> String.capitalize()
    tipos = data |> Map.get("types", []) |> extrair_tipos()
    altura = Map.get(data, "height", 0)
    peso = Map.get(data, "weight", 0)

    resposta = """
    Pokemon: #{nome}
    Tipo: #{tipos}
    Altura: #{altura}
    Peso: #{peso}
    """

    DiscordMessage.create(msg.channel_id, resposta)
    :ok
  end

  defp extrair_tipos(tipos) do
    tipos
    |> Enum.map(fn tipo ->
      tipo
      |> Map.get("type", %{})
      |> Map.get("name", "")
    end)
    |> Enum.join(", ")
  end
end
