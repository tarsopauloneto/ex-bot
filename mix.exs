defmodule ExBot.MixProject do
  use Mix.Project

  def project do
    [
      app: :ex_bot,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [
      extra_applications: [:logger],
      mod: {ExBot.Application, []}
    ]
  end

  defp deps do
    [
      {:nostrum, "~> 0.10", runtime: Mix.env() != :test},
      {:httpoison, "~> 2.2"},
      {:jason, "~> 1.4"}
    ]
  end
end
