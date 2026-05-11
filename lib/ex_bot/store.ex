defmodule ExBot.Store do
  @moduledoc """
  Armazena lembretes em um arquivo JSON.
  """

  @file_name "reminders.json"

  @doc """
  Carrega todos os lembretes do arquivo.
  """
  def load do
    case File.read(file_path()) do
      {:ok, content} ->
        case Jason.decode(content) do
          {:ok, reminders} when is_map(reminders) -> reminders
          _ -> %{}
        end

      {:error, :enoent} ->
        %{}

      {:error, _reason} ->
        %{}
    end
  end

  @doc """
  Salva os lembretes no arquivo e retorna o mapa salvo.
  """
  def save(reminders) when is_map(reminders) do
    encoded_reminders = Jason.encode_to_iodata!(reminders, pretty: true)

    case File.write(file_path(), encoded_reminders) do
      :ok -> reminders
      {:error, _reason} -> reminders
    end
  end

  @doc """
  Adiciona um lembrete para o usuario informado.
  """
  def add_reminder(user_id, reminder) do
    reminders = load()
    user_id = to_string(user_id)

    updated_reminders =
      Map.update(reminders, user_id, [reminder], fn items ->
        items ++ [reminder]
      end)

    save(updated_reminders)
  end

  @doc """
  Retorna a lista de lembretes de um usuario.
  """
  def get_reminders(user_id) do
    load()
    |> Map.get(to_string(user_id), [])
  end

  defp file_path do
    Application.get_env(:ex_bot, :reminders_file, @file_name)
  end
end
