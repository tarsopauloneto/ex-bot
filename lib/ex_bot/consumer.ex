defmodule ExBot.Consumer do
  @moduledoc """
  Consumer basico do Discord usando Nostrum.
  """

  use Nostrum.Consumer

  alias Nostrum.Struct.Message
  alias ExBot.Commands.Clima
  alias ExBot.Commands.Conversao
  alias ExBot.Commands.Curiosidade
  alias ExBot.Commands.Lembrar
  alias ExBot.Commands.Lembretes
  alias ExBot.Commands.Moeda
  alias ExBot.Commands.Pokemon
  alias ExBot.Commands.Traducao

  @impl true
  def handle_event({:MESSAGE_CREATE, %Message{author: %{bot: true}}, _ws_state}) do
    :ok
  end

  def handle_event({:MESSAGE_CREATE, %Message{} = message, _ws_state}) do
    parse_command(message)
  end

  def handle_event(_event) do
    :ok
  end

  def parse_command(%Message{content: "!" <> content} = message) do
    case String.split(content, ~r/\s+/, parts: 2, trim: true) do
      [command | _rest] -> dispatch_command(command, message)
      [] -> :unknown_command
    end
  end

  def parse_command(%Message{}) do
    :ok
  end

  defp dispatch_command("moeda", message), do: Moeda.handle(message)
  defp dispatch_command("clima", message), do: Clima.handle(message)
  defp dispatch_command("pokemon", message), do: Pokemon.handle(message)
  defp dispatch_command("conv", message), do: Conversao.handle(message)
  defp dispatch_command("traduz", message), do: Traducao.handle(message)
  defp dispatch_command("lembrar", message), do: Lembrar.handle(message)
  defp dispatch_command("lembretes", message), do: Lembretes.handle(message)
  defp dispatch_command("curiosidade", message), do: Curiosidade.handle(message)
  defp dispatch_command(_command, _message), do: :unknown_command
end
