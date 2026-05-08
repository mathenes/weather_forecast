module ExternalForecastApis
  class WeatherApiFetcher
    include HTTParty

    base_uri "api.weatherapi.com/v1"
    default_timeout 3

    COUNTRY = "United States of America"
    FORECAST_DAYS = 3

    attr_reader :params

    def initialize(zip_code)
      @params = {
        query: {
          q: zip_code,
          key: ENV["WEATHER_API_KEY"],
          days: FORECAST_DAYS
        }
      }
    end

    def self.call(zip_code)
      new(zip_code).call
    end

    def call
      forecast_data
    end

    def forecast_data
      selected_data = search.select { |el| el["country"].include? COUNTRY }
      raise InvalidZipCodeError if selected_data.empty?

      url = selected_data.first["url"]
      params[:query][:q] = url

      formatted_data(forecast)
    end

    private

    def forecast
      self.class.get("/forecast.json", params)
    end

    def search
      self.class.get("/search.json", params)
    end

    def formatted_data(data)
      {
        name: data.dig("location", "name"),
        region: data.dig("location", "region"),
        temperature: {
          c: data.dig("current", "temp_c"),
          f: data.dig("current", "temp_f")
        },
        date: data.dig("location", "localtime").gsub(" ", " | "),
        forecast: format_forecast(data.dig("forecast", "forecastday"))
      }
    end

    def format_forecast(data)
      data.map do |forecast_data|
        {
          date: forecast_data["date"],
          maxtemp_c: forecast_data["day"]["maxtemp_c"],
          maxtemp_f: forecast_data["day"]["maxtemp_f"],
          mintemp_c: forecast_data["day"]["mintemp_c"],
          mintemp_f: forecast_data["day"]["mintemp_f"]
        }
      end
    end
  end
end
