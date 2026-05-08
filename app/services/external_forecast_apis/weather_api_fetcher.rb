module ExternalForecastApis
  class WeatherApiFetcher
    include HTTParty

    base_uri "api.weatherapi.com/v1"
    default_timeout 3

    COUNTRY = "United States of America"

    attr_reader :params

    def initialize(zip_code)
      @params = {
        query: {
          q: zip_code,
          key: ENV["WEATHER_API_KEY"]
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
      raise InvalidZipCodeError.new("No place found in the US for this ZIP CODE") if selected_data.empty?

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
        temperature: {
          c: data.dig("current", "temp_c"),
          f: data.dig("current", "temp_f")
        }
      }
    end
  end
end
