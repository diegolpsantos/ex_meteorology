defmodule Integrations.Forecaster do
  @callback get_max_temps(map()) :: {:ok, map()} | {:error, any()}
end
