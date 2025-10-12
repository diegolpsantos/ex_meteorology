defmodule TemperatureStatsTest do
  use ExUnit.Case
  import Mox

  alias TemperatureStats

  describe "max_average_temperatures/1" do
    test "when success request" do
      expect(Integrations.Forecaster.ForecasterMock, :get_max_temperatures, 3, fn %{
                                                                                    city:
                                                                                      cityname,
                                                                                    lat: _,
                                                                                    lng: _
                                                                                  } ->
        case cityname do
          "São Paulo" ->
            {:ok,
             %{city: "São Paulo", max_temperatures: [24.2, 28.1, 25.3, 25.2, 24.0, 29.9, 31.5]}}

          "Belo Horizonte" ->
            {:ok,
             %{
               city: "Belo Horizonte",
               max_temperatures: [27.0, 29.5, 30.2, 28.3, 28.3, 29.0, 30.3]
             }}

          _ ->
            {:ok,
             %{city: "Curitiba", max_temperatures: [21.0, 20.5, 24.0, 23.5, 22.7, 26.3, 27.8]}}
        end
      end)

      assert TemperatureStats.max_average_temperatures(6) == [
               {:ok, %{city_name: "São Paulo", max_temp_avg: 26.1}},
               {:ok, %{city_name: "Belo Horizonte", max_temp_avg: 28.7}},
               {:ok, %{city_name: "Curitiba", max_temp_avg: 23.0}}
             ]
    end

    test "when failed one request" do
      Integrations.Forecaster.ForecasterMock
      |> expect(:get_max_temperatures, 3, fn %{
                                               city: cityname,
                                               lat: _,
                                               lng: _
                                             } ->
        case cityname do
          "São Paulo" ->
            {:ok,
             %{city: "São Paulo", max_temperatures: [24.2, 28.1, 25.3, 25.2, 24.0, 29.9, 31.5]}}

          "Belo Horizonte" ->
            {:error,
             %{
               city: "Belo Horizonte",
               message: "Error when trying to fetch data. Please try again"
             }}

          _ ->
            {:ok,
             %{city: "Curitiba", max_temperatures: [21.0, 20.5, 24.0, 23.5, 22.7, 26.3, 27.8]}}
        end
      end)

      assert TemperatureStats.max_average_temperatures(6) == [
               {:ok, %{city_name: "São Paulo", max_temp_avg: 26.1}},
               {:error,
                %{
                  message: "Error when trying to fetch data. Please try again",
                  city_name: "Belo Horizonte"
                }},
               {:ok, %{city_name: "Curitiba", max_temp_avg: 23.0}}
             ]
    end

    test "when next_days_count is zero" do
      expect(Integrations.Forecaster.ForecasterMock, :get_max_temperatures, 3, fn %{
                                                                                    city:
                                                                                      cityname,
                                                                                    lat: _,
                                                                                    lng: _
                                                                                  } ->
        case cityname do
          "São Paulo" ->
            {:ok,
             %{city: "São Paulo", max_temperatures: [24.2, 28.1, 25.3, 25.2, 24.0, 29.9, 31.5]}}

          "Belo Horizonte" ->
            {:ok,
             %{
               city: "Belo Horizonte",
               max_temperatures: [27.0, 29.5, 30.2, 28.3, 28.3, 29.0, 30.3]
             }}

          _ ->
            {:ok,
             %{city: "Curitiba", max_temperatures: [21.0, 20.5, 24.0, 23.5, 22.7, 26.3, 27.8]}}
        end
      end)

      assert TemperatureStats.max_average_temperatures(0) == []
    end
  end
end
