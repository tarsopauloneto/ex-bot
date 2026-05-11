defmodule ExBotTest do
  use ExUnit.Case, async: true

  alias Nostrum.Struct.Message

  setup do
    unique_id = System.unique_integer([:positive])
    reminders_file = Path.join(System.tmp_dir!(), "ex_bot_reminders_test_#{unique_id}.json")

    Application.put_env(:ex_bot, :reminders_file, reminders_file)
    File.rm(reminders_file)

    on_exit(fn ->
      File.rm(reminders_file)
      Application.delete_env(:ex_bot, :reminders_file)
    end)

    :ok
  end

  test "uses the expected environment variable for the discord token" do
    assert ExBot.discord_token_env_var() == "DISCORD_BOT_TOKEN"
  end

  test "loads empty reminders when file does not exist" do
    assert ExBot.Store.load() == %{}
  end

  test "adds and gets reminders from json file" do
    ExBot.Store.add_reminder("123456789", "Estudar Elixir")
    ExBot.Store.add_reminder("123456789", "Prova sexta")

    assert ExBot.Store.get_reminders("123456789") == ["Estudar Elixir", "Prova sexta"]
    assert ExBot.Store.load() == %{"123456789" => ["Estudar Elixir", "Prova sexta"]}
  end

  test "ignores bot messages" do
    message = %Message{content: "!pokemon pikachu", author: %{bot: true}}

    assert ExBot.Consumer.handle_event({:MESSAGE_CREATE, message, nil}) == :ok
  end

  test "ignores messages without command prefix" do
    message = %Message{content: "oi bot", author: %{bot: false}}

    assert ExBot.Consumer.parse_command(message) == :ok
  end

  test "returns unknown for unsupported commands with prefix" do
    message = %Message{content: "!inexistente", author: %{bot: false}}

    assert ExBot.Consumer.parse_command(message) == :unknown_command
  end
end
