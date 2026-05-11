import Config

config :ex_bot,
  start_discord_bot: config_env() != :test

config :tesla, adapter: Tesla.Adapter.Hackney

config :nostrum,
  ffmpeg: false,
  gateway_intents: [:guilds, :guild_messages, :direct_messages, :message_content]

import_config "#{config_env()}.exs"
