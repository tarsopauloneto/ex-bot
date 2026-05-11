defmodule ExBot.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = supervisor_children()

    opts = [strategy: :one_for_one, name: ExBot.Supervisor]
    Supervisor.start_link(children, opts)
  end

  defp supervisor_children do
    if start_discord_bot?() do
      [ExBot.Consumer]
    else
      []
    end
  end

  defp start_discord_bot? do
    Application.get_env(:ex_bot, :start_discord_bot, true)
  end
end
