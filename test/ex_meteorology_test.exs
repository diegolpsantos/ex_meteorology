defmodule ExMeteorologyTest do
  use ExUnit.Case, async: false
  import Mox

  test "when success request" do
    expect(Integrations.Forecaster.ForecasterMock, :get_max_temps, 3, fn %{
                                                                           city: cityname,
                                                                           lat: _,
                                                                           long: _
                                                                         } ->
      case cityname do
        "São Paulo" ->
          {:ok, %{city: "São Paulo", max_temps: [24.2, 28.1, 25.3, 25.2, 24.0, 29.9, 31.5]}}

        "Belo Horizonte" ->
          {:ok, %{city: "Belo Horizonte", max_temps: [27.0, 29.5, 30.2, 28.3, 28.3, 29.0, 30.3]}}

        _ ->
          {:ok, %{city: "Curitiba", max_temps: [21.0, 20.5, 24.0, 23.5, 22.7, 26.3, 27.8]}}
      end
    end)

    assert ExMeteorology.execute() ==
             "São Paulo: 26.1°C\nBelo Horizonte: 28.7°C\nCuritiba: 23.0°C\n"
  end

  test "when failed one request" do
    Integrations.Forecaster.ForecasterMock
    |> expect(:get_max_temps, 1, fn %{city: "São Paulo"} ->
      {:ok, %{city: "São Paulo", max_temps: [24.2, 28.1, 25.3, 25.2, 24.0, 29.9, 31.5]}}
    end)
    |> expect(:get_max_temps, 1, fn %{city: "Belo Horizonte"} ->
      {:error,
       %{
         city: "Belo Horizonte",
         message: "erro ao tentar consultar dados. Por favor, tente novamente"
       }}
    end)
    |> expect(:get_max_temps, 1, fn %{city: "Curitiba"} ->
      {:ok, %{city: "Curitiba", max_temps: [21.0, 20.5, 24.0, 23.5, 22.7, 26.3, 27.8]}}
    end)

    assert ExMeteorology.execute() ==
             "São Paulo: 26.1°C\nBelo Horizonte: erro ao tentar consultar dados. Por favor, tente novamente\nCuritiba: 23.0°C\n"
  end
end
