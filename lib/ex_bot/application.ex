defmodule ExBot.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children =
      if Application.get_env(:ex_bot, :start_discord_bot, true) do
        [ExBot.Consumer]
      else
        []
      end

    opts = [strategy: :one_for_one, name: ExBot.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
