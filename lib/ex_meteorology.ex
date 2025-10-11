defmodule ExMeteorology do
  @moduledoc """
  Main entry point for the ExMeteorology application.

  ExMeteorology is a weather forecasting application that retrieves and analyzes
  maximum temperature data for multiple cities. It calculates average maximum
  temperatures over a configurable period and presents the results in a formatted
  output.

  ## Overview

  The module orchestrates the weather data retrieval process by:
  1. Fetching maximum temperature forecasts for configured cities
  2. Computing average maximum temperatures over the next 6 days
  3. Formatting the results into a human-readable string output
  """

  def execute do
    max_day_to_take()
    |> Contexts.TemperatureStats.max_average_temps()
    |> format()
  end

  defp format([]) do
    "No result"
  end

  defp format(results) do
    Enum.reduce(results, "", fn result, acc ->
      acc <> write_message(result)
    end)
  end

  defp write_message({:ok, %{city_name: city, max_temp_avg: max_temp_avg}}),
    do: "#{city}: #{max_temp_avg}°C\n"

  defp write_message({:error, %{city_name: city, message: message}}), do: "#{city}: #{message}\n"

  defp max_day_to_take, do: 6
end
