defmodule Integrations.HttpClient do
  @moduledoc """
  Behaviors module for HTTP client operations.

  This module defines a set of callback functions that any HTTP client implementation
  should provide. It allows for easy swapping of HTTP client implementations and
  facilitates testing by allowing the use of mocks.
  """

  @type url :: String.t()
  @type response :: {:ok, map()} | {:error, any()}

  @doc """
  Performs a GET request to the specified URL.
  """
  @callback get(url) :: response
end
