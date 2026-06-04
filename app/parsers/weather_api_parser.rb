class WeatherApiParser < BaseApiParser
  def raw_data
    name = data&.dig("location", "name")
    region = data&.dig("location", "region")
    temperature_c = data&.dig("current", "temp_c")
    temperature_f = data&.dig("current", "temp_f")
    date = data&.dig("location", "localtime")&.gsub(" ", " | ")
    forecast = format_forecast(data&.dig("forecast", "forecastday"))

    { name:, region:, temperature_c:, temperature_f:, date:, forecast: }
  end

  private

  def format_forecast(raw_forecast_data)
    return [] unless raw_forecast_data

    raw_forecast_data.map do |forecast_data|
      {
        date: forecast_data.dig("date"),
        maxtemp_c: forecast_data.dig("day", "maxtemp_c"),
        maxtemp_f: forecast_data.dig("day", "maxtemp_f"),
        mintemp_c: forecast_data.dig("day", "mintemp_c"),
        mintemp_f: forecast_data.dig("day", "mintemp_f")
      }
    end
  end
end
