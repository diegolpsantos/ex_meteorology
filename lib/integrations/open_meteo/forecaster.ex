defmodule Integrations.OpenMeteo.Forecaster do
  @moduledoc """
  Implementation of the `Integrations.ForecasterAPI` behaviour using the Open-Meteo API.

  This module provides functionality to fetch maximum temperature forecasts using
  Open-Meteo services, including the Geocoding API to resolve timezones and the
  Forecast API to retrieve weather data.

  ## Dependencies

  Requires an HTTP client configured in the application through the `:http` key
  in the `:ex_meteorology` environment.
  """

  @behaviour Integrations.ForecasterAPI

  @impl true
  @spec get_max_temperatures(%{
          :city => String.t(),
          :lat => float(),
          :lng => float()
        }) ::
          {:error, %{city: binary(), message: String.t()}}
          | {:ok, %{city: binary(), max_temperatures: any()}}
  def get_max_temperatures(%{city: city, lat: lat, lng: lng}) do
    with {:ok, timezone} <- get_timezone(city),
         {:ok, max_temperatures} <- get_max_temperature(lat, lng, timezone) do
      {:ok, %{city: city, max_temperatures: max_temperatures}}
    else
      _ ->
        {:error, %{city: city, message: "Error when trying to fetch data. Please try again"}}
    end
  end

  defp get_timezone(city) do
    url = get_timezone_url(city)

    case client().get(url) do
      {:ok, %{status: 200, body: %{"results" => [first | _]}}} ->
        {:ok, Map.get(first, "timezone")}

      {:ok, %{status: 404}} ->
        {:error, :integration_error}

      error ->
        error
    end
  end

  defp get_max_temperature(lat, lng, timezone) do
    url = get_max_temperature_url(lat, lng, timezone)

    case client().get(url) do
      {:ok, %{status: 200, body: body}} ->
        {:ok, get_in(body, ["daily", "temperature_2m_max"])}

      error ->
        {:error, error}
    end
  end

  defp client, do: Application.get_env(:ex_meteorology, :http)

  defp get_timezone_url(city),
    do: "#{get_base_url_geocoding_api()}/search?name=#{URI.encode(city)}&count=1"

  defp get_max_temperature_url(lat, lng, timezone),
    do:
      "#{get_base_url_open_meteo_api()}/forecast?latitude=#{lat}&longitude=#{lng}&daily=temperature_2m_max&timezone=#{timezone}"

  defp get_base_url_open_meteo_api, do: "https://api.open-meteo.com/v1"
  defp get_base_url_geocoding_api, do: "https://geocoding-api.open-meteo.com/v1"
end
