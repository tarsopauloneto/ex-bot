defmodule ExBot.Store do
  @moduledoc """
  Persiste lembretes em um arquivo JSON.
  """

  @file_name "reminders.json"

  def load do
    case File.read(file_path()) do
      {:ok, content} ->
        case Jason.decode(content) do
          {:ok, reminders} -> reminders
          _ -> %{}
        end

      _ ->
        %{}
    end
  end

  def save(reminders) do
    json = Jason.encode!(reminders, pretty: true)
    File.write!(file_path(), json)
    reminders
  end

  def add_reminder(user_id, reminder) do
    user_id = to_string(user_id)
    reminders = load()
    current = Map.get(reminders, user_id, [])
    updated = Map.put(reminders, user_id, current ++ [reminder])
    save(updated)
  end

  def get_reminders(user_id) do
    Map.get(load(), to_string(user_id), [])
  end

  defp file_path do
    Application.get_env(:ex_bot, :reminders_file, @file_name)
  end
end
