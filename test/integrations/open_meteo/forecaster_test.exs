defmodule Integrations.OpenMeteo.ForecasterTest do
  use ExUnit.Case
  import Mox

  alias Integrations.OpenMeteo.Forecaster

  describe "get_max_temps/1" do
    test "when success request" do
      input = %{city: "São Paulo", lat: -23.55, long: -46.63}

      Integrations.HttpClientMock
      |> expect(
        :get,
        1,
        fn "https://geocoding-api.open-meteo.com/v1/search?name=S%C3%A3o%20Paulo&count=1" ->
          {:ok, %{status: 200, body: %{"results" => [%{"timezone" => "America/Sao_Paulo"}]}}}
        end
      )
      |> expect(
        :get,
        1,
        fn "https://api.open-meteo.com/v1/forecast?latitude=-23.55&longitude=-46.63&daily=temperature_2m_max&timezone=America/Sao_Paulo" ->
          {:ok,
           %{
             status: 200,
             body: %{
               "daily" => %{
                 "time" => ["2024-04-21", "2024-04-22"],
                 "temperature_2m_max" => [28.5, 29.3]
               }
             }
           }}
        end
      )

      assert Forecaster.get_max_temps(input) ==
               {:ok, %{city: "São Paulo", max_temps: [28.5, 29.3]}}
    end

    test "when get timezone fails" do
      input = %{city: "São Paulo", lat: -23.55, long: -46.63}

      Integrations.HttpClientMock
      |> expect(
        :get,
        1,
        fn "https://geocoding-api.open-meteo.com/v1/search?name=S%C3%A3o%20Paulo&count=1" ->
          {:error, %{status: 404}}
        end
      )

      assert Forecaster.get_max_temps(input) ==
               {:error,
                %{
                  city: "São Paulo",
                  message: "erro ao tentar consultar dados. Por favor, tente novamente"
                }}
    end

    test "when get max temperature fails" do
      input = %{city: "São Paulo", lat: -23.55, long: -46.63}

      Integrations.HttpClientMock
      |> expect(
        :get,
        1,
        fn "https://geocoding-api.open-meteo.com/v1/search?name=S%C3%A3o%20Paulo&count=1" ->
          {:ok, %{status: 200, body: %{"results" => [%{"timezone" => "America/Sao_Paulo"}]}}}
        end
      )
      |> expect(
        :get,
        1,
        fn "https://api.open-meteo.com/v1/forecast?latitude=-23.55&longitude=-46.63&daily=temperature_2m_max&timezone=America/Sao_Paulo" ->
          {:error, %{status: 404}}
        end
      )

      assert Forecaster.get_max_temps(input) ==
               {:error,
                %{
                  city: "São Paulo",
                  message: "erro ao tentar consultar dados. Por favor, tente novamente"
                }}
    end
  end
end
