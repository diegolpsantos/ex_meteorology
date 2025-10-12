defmodule Integrations.Forecaster do
  @moduledoc false
  @callback get_max_temps(map()) :: {:ok, map()} | {:error, any()}
end
