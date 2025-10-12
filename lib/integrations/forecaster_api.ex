defmodule Integrations.ForecasterAPI do
  @moduledoc """
  Behaviour defining the interface for weather forecast API integrations.

  This module specifies the `get_max_temperatures/1` callback, which must be implemented
  by modules that perform calls to external services to obtain
  the maximum forecasted temperatures based on the given input data.

  ## Callbacks

    * `get_max_temperatures/1` - receives a map with request parameters and returns
      `{:ok, map()}` containing the maximum temperatures on success,
      or `{:error, any()}` indicating failure to retrieve the data.

  ### Usage

  Modules implementing `Integrations.ForecasterAPI` are expected to define the
  `get_max_temperatures/1` function, respecting the signature and contract defined here.
  """
  @callback get_max_temperatures(map()) :: {:ok, map()} | {:error, any()}
end
