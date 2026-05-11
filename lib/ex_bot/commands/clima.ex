defmodule ExBot.Commands.Clima do
  @moduledoc """
  Comando `!clima`.
  """

  alias Nostrum.Api.Message, as: DiscordMessage
  alias Nostrum.Struct.Message

  @api_url "https://wttr.in"

  @spec handle(Message.t()) :: :ok
  def handle(%Message{content: "!clima", channel_id: channel_id}) do
    DiscordMessage.create(channel_id, "Use o comando assim: !clima nome_da_cidade")
    :ok
  end

  def handle(%Message{content: "!clima " <> cidade} = msg) do
    cidade
    |> String.trim()
    |> buscar_clima(msg)
  end

  def handle(_msg) do
    :ok
  end

  defp buscar_clima("", msg) do
    DiscordMessage.create(msg.channel_id, "Informe uma cidade valida.")
    :ok
  end

  defp buscar_clima(cidade, msg) do
    cidade
    |> montar_url()
    |> consultar_api(msg)
  end

  defp montar_url(cidade) do
    cidade_formatada = URI.encode(cidade)
    "#{@api_url}/#{cidade_formatada}?format=j1&lang=pt-br"
  end

  defp consultar_api(url, msg) do
    case HTTPoison.get(url) do
      {:ok, %{status_code: 200, body: body}} ->
        tratar_resposta(body, msg)

      {:ok, %{status_code: _status_code}} ->
        DiscordMessage.create(msg.channel_id, "Nao foi possivel consultar o clima agora.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao acessar a API de clima.")
        :ok
    end
  end

  defp tratar_resposta(body, msg) do
    case Jason.decode(body) do
      {:ok,
       %{
         "current_condition" => [
           %{
             "temp_C" => temp,
             "weatherDesc" => [%{"value" => descricao} | _]
           }
           | _
         ],
         "nearest_area" => [
           %{"areaName" => [%{"value" => nome} | _]}
           | _
         ]
       }} ->
        resposta = """
        Clima em #{nome}:
        #{temp} C
        #{descricao}
        """

        DiscordMessage.create(msg.channel_id, resposta)
        :ok

      {:ok, _data} ->
        DiscordMessage.create(msg.channel_id, "Cidade nao encontrada.")
        :ok

      {:error, _reason} ->
        DiscordMessage.create(msg.channel_id, "Erro ao interpretar a resposta da API.")
        :ok
    end
  end
end
