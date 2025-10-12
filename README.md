# ExMeteorology

An Elixir library for meteorological calculations and conversions. ExMeteorology provides a function that get forecasts data for the next 6 days, do calculations to return the max average temperature of three cities (São Paulo, Belo Horizonte and Curitiba).

## Installation

The package can be installed by adding `ex_meteorology` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:ex_meteorology, "~> 0.1.0"}
  ]
end
```

## Features

- **Max Average Temperature**: calculations for the next 6 day

## Usage

```elixir
# Main function
ExMeteorology.execute()
# => [{:ok, %{city_name: "São Paulo", max_temp_avg: 26.1}}, {:ok, %{city_name: "Belo Horizonte", max_temp_avg: 28.7}}, {:ok, %{city_name: "Curitiba", max_temp_avg: 23.0}}]

# Max Average Temperature for the next 6 days at 3 cities (São Paulo, Belo Horizonte and Curitiba)
Contexts.TemperatureStats.max_average_temps(6)
# => [{:ok, %{city_name: "São Paulo", max_temp_avg: 26.1}}, {:ok, %{city_name: "Belo Horizonte", max_temp_avg: 28.7}}, {:ok, %{city_name: "Curitiba", max_temp_avg: 23.0}}]

# Max Average Temperature receiving zero as input
Contexts.TemperatureStats.max_average_temps(0)
# => []
```

## Testing

Run the test suite with:

```bash
mix test
```

To run with coverage:

```bash
mix coveralls
```

## Roadmap

- [ ] Add more unit conversions
- [ ] Implement calculations for more days
- [ ] Add more cities
- [ ] Implement a function to receive a city name and calculate its maximum average temperature
- [ ] Provide additional forecast API options

## License

This project is licensed under the [MIT License](LICENSE).

## Author

Diego Santos - [@diegolpsantos](https://github.com/diegolpsantos)
