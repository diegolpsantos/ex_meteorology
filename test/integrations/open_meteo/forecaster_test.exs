defmodule Integrations.OpenMeteo.ForecasterTest do
  use ExUnit.Case
  import Mox

  alias Integrations.OpenMeteo.Forecaster

  setup do
    %{input: %{city: "São Paulo", lat: -23.55, lng: -46.63}}
  end

  describe "get_max_temperatures/1" do
    test "when success request", %{input: input} do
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

      assert Forecaster.get_max_temperatures(input) ==
               {:ok, %{city: "São Paulo", max_temperatures: [28.5, 29.3]}}
    end

    test "when get timezone fails", %{input: input} do
      Integrations.HttpClientMock
      |> expect(
        :get,
        1,
        fn "https://geocoding-api.open-meteo.com/v1/search?name=S%C3%A3o%20Paulo&count=1" ->
          {:error, %{status: 404}}
        end
      )

      assert Forecaster.get_max_temperatures(input) ==
               {:error,
                %{
                  city: "São Paulo",
                  message: "Error when trying to fetch data. Please try again"
                }}
    end

    test "when get max temperature fails", %{input: input} do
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

      assert Forecaster.get_max_temperatures(input) ==
               {:error,
                %{
                  city: "São Paulo",
                  message: "Error when trying to fetch data. Please try again"
                }}
    end
  end
end
