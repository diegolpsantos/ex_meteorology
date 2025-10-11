defmodule Integrations.OpenMeteo.OpenMeteoClient do
  @moduledoc """
  HTTP client implementation for the Open-Meteo API using the Req library.

  This module implements the `Integrations.HttpClient` behaviour and provides
  a wrapper around the Req HTTP client specifically configured for interacting
  with Open-Meteo services.

  ## Behaviour

  Implements `Integrations.HttpClient` to provide a consistent interface for
  HTTP operations across the application.

  ## Response Handling

  - **200 OK**: Returns `{:ok, %{status: 200, body: body}}` with the parsed response body
  - **404 Not Found**: Returns `{:error, :not_found}`
  - **Other errors**: Returns `{:error, error}` with the original error details

  ## Dependencies

  Requires the `Req` library for HTTP operations.
  """

  @behaviour Integrations.HttpClient

  @impl true
  def get(endpoint) do
    case Req.get(endpoint) do
      {:ok, %Req.Response{status: 200, body: body}} -> {:ok, %{status: 200, body: body}}
      {:ok, %Req.Response{status: 404}} -> {:error, :not_found}
      error -> {:error, error}
    end
  end
end
