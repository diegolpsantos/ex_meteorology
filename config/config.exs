import Config

config :ex_meteorology, :forecaster, Integrations.OpenMeteo.Forecaster
config :ex_meteorology, :http, Integrations.OpenMeteo.OpenMeteoClient
