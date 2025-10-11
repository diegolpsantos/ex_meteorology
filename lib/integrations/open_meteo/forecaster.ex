defmodule Integrations.OpenMeteo.Forecaster do
  @moduledoc """
  Implementation of the `Integrations.Forecaster` behaviour using the Open-Meteo API.

  This module provides functionality to fetch maximum temperature forecasts using
  Open-Meteo services, including the Geocoding API to resolve timezones and the
  Forecast API to retrieve weather data.

  ## Dependencies

  Requires an HTTP client configured in the application through the `:http` key
  in the `:ex_meteorology` environment.
  """

  @behaviour Integrations.Forecaster

  @impl true
  def get_max_temps(%{city: city, lat: lat, long: long}) do
    with {:ok, timezone} <- get_timezone(city),
         {:ok, max_temps} <-
           get_temperature_max(lat, long, timezone) do
      {:ok, %{city: city, max_temps: max_temps}}
    else
      _ ->
        {:error,
         %{city: city, message: "erro ao tentar consultar dados. Por favor, tente novamente"}}
    end
  end

  defp get_timezone(city) do
    case http_client().get(
           "#{get_base_url_geocoding_api()}/search?name=#{URI.encode(city)}&count=1"
         ) do
      {:ok, %{status: 200, body: %{"results" => results}}} ->
        {:ok,
         results
         |> List.first()
         |> Map.get("timezone")}

      {:ok, %{status: 404}} ->
        {:error, :integration_error}

      error ->
        error
    end
  end

  defp get_temperature_max(lat, long, timezone) do
    case http_client().get(
           "#{get_base_url_open_meteo_api()}/forecast?latitude=#{lat}&longitude=#{long}&daily=temperature_2m_max&timezone=#{timezone}"
         ) do
      {:ok, %{status: 200, body: body}} ->
        {:ok, get_in(body, ["daily", "temperature_2m_max"])}

      {:ok, %{status: 404}} ->
        {:error, :integration_error}

      error ->
        {:error, error}
    end
  end

  defp http_client, do: Application.get_env(:ex_meteorology, :http)
  defp get_base_url_open_meteo_api, do: "https://api.open-meteo.com/v1"
  defp get_base_url_geocoding_api, do: "https://geocoding-api.open-meteo.com/v1"
end
