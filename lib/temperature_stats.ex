defmodule TemperatureStats do
  @moduledoc """
  Responsible for obtaining and calculating the average maximum temperature
  for a set of cities over the upcoming days, using data provided by a configured forecasting module.
  """

  @spec max_average_temperatures(integer()) ::
          [
            {:ok, %{city_name: String.t(), max_temp_avg: float()}}
            | {:error, %{city_name: String.t(), message: String.t()}}
          ]
          | []
  def max_average_temperatures(upcoming_days_limit \\ 6)

  def max_average_temperatures(upcoming_days_limit)
      when upcoming_days_limit > 0 do
    coordinates()
    |> max_temperature_api()
    |> Enum.map(&calculate_max_temp_average(&1, upcoming_days_limit))
  end

  def max_average_temperatures(upcoming_days_limit)
      when upcoming_days_limit <= 0 do
    []
  end

  defp max_temperature_api(coordinates) do
    coordinates
    |> Task.async_stream(&forecaster_api().get_max_temperatures(&1), async_stream_config())
    |> Enum.map(fn {:ok, result} -> result end)
  end

  defp calculate_max_temp_average(
         {:ok, %{city: city, max_temperatures: max_temps}},
         upcoming_days_limit
       ) do
    temperatures = Enum.take(max_temps, upcoming_days_limit)
    avg = Enum.sum(temperatures) / length(temperatures)
    {:ok, %{city_name: city, max_temp_avg: Float.round(avg, 1)}}
  end

  defp calculate_max_temp_average({:error, %{city: city, message: message}}, _),
    do: {:error, %{city_name: city, message: message}}

  defp coordinates,
    do: [
      %{city: "São Paulo", lat: -23.55, lng: -46.63},
      %{city: "Belo Horizonte", lat: -19.92, lng: -43.94},
      %{city: "Curitiba", lat: -25.43, lng: -49.27}
    ]

  defp async_stream_config, do: [max_concurrency: 5, timeout: 50_000]
  defp forecaster_api, do: Application.get_env(:ex_meteorology, :forecaster)
end
