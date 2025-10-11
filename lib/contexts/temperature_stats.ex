defmodule Contexts.TemperatureStats do
  @moduledoc """
  Responsible for obtaining and calculating the average maximum temperature
  for a set of cities over the upcoming days, using data provided by a configured forecasting module.
  """

  @spec get_max_average_for_the_next(next_days_count :: integer()) ::
          [
            {:ok, %{city_name: String.t(), max_temp_avg: float()}}
            | {:error, %{city_name: String.t(), message: String.t()}}
          ]
          | []
  def get_max_average_for_the_next(next_days_count \\ 6) do
    get_data()
    |> call_max_temp
    |> Enum.map(&calculate_max_temp_average(&1, next_days_count))
  end

  defp call_max_temp(datas) do
    datas
    |> Task.async_stream(&get_forecaster().get_max_temps(&1), max_concurrency: 5, timeout: 50_000)
    |> Enum.map(fn {:ok, result} -> result end)
  end

  defp calculate_max_temp_average({:ok, %{city: city, max_temps: max_temps}}, next_days_count) do
    next_day_max_temp = Enum.take(max_temps, next_days_count)

    if length(next_day_max_temp) > 0 do
      avg = Enum.sum(next_day_max_temp) / length(next_day_max_temp)
      {:ok, %{city_name: city, max_temp_avg: Float.round(avg, 1)}}
    else
      {:error, %{city_name: city, message: "No temperature data"}}
    end
  end

  defp calculate_max_temp_average({:error, %{city: city, message: message}}, _),
    do: {:error, %{city_name: city, message: message}}

  defp get_data,
    do: [
      %{city: "São Paulo", lat: -23.55, long: -46.63},
      %{city: "Belo Horizonte", lat: -19.92, long: -43.94},
      %{city: "Curitiba", lat: -25.43, long: -49.27}
    ]

  defp get_forecaster, do: Application.get_env(:ex_meteorology, :forecaster)
end
