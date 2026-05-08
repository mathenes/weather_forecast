require "test_helper"

describe ExternalForecastApis::WeatherApiFetcher do
  describe "with 5 digits code" do
    before do
      @response = {
        name: "Beverly Hills",
        region: "California",
        temperature: {
          c: 18.9,
          f: 66.0
        },
        date: "2026-05-08 | 13:03",
        forecast: [
          { date: "2026-05-08", maxtemp_c: 22.1, maxtemp_f: 71.8, mintemp_c: 14.7, mintemp_f: 58.5 },
          { date: "2026-05-09", maxtemp_c: 25.5, maxtemp_f: 78.0, mintemp_c: 16.8, mintemp_f: 62.2 },
          { date: "2026-05-10", maxtemp_c: 27.3, maxtemp_f: 81.1, mintemp_c: 17.4, mintemp_f: 63.2 }
        ]
      }
    end

    it "should fetch the current temperature in Celsius and Fahrenheit of a Zip Code" do
      VCR.use_cassette("weather api 5 digits") do
        data = ExternalForecastApis::WeatherApiFetcher.call("90210")
        _(data).must_equal @response
      end
    end

    it "should raise an error for a non US ZIP CODE" do
      VCR.use_cassette("weather api non us zip code") do
        err = _ { ExternalForecastApis::WeatherApiFetcher.call("SW1") }.must_raise ExternalForecastApis::InvalidZipCodeError
        _(err.message).must_equal "No place found in the US for this ZIP CODE."
      end
    end
  end

  describe "with ZIP plus 4 codes" do
    before do
      @response = {
        name: "New York",
        region: "New York",
        temperature: {
          c: 15.6,
          f: 60.1
        },
        date: "2026-05-08 | 16:03",
        forecast: [
          { date: "2026-05-08", maxtemp_c: 19.3, maxtemp_f: 66.7, mintemp_c: 8.1, mintemp_f: 46.6 },
          { date: "2026-05-09", maxtemp_c: 14.7, maxtemp_f: 58.5, mintemp_c: 11.7, mintemp_f: 53.1 },
          { date: "2026-05-10", maxtemp_c: 22.0, maxtemp_f: 71.5, mintemp_c: 11.9, mintemp_f: 53.4 }
        ]
      }
    end

    it "should fetch the current temperature in Celsius and Fahrenheit of a Zip Code" do
      VCR.use_cassette("weather api ZIP+4 codes") do
        data = ExternalForecastApis::WeatherApiFetcher.call("10118-0110")
        _(data).must_equal @response
      end
    end

    it "should raise an error for a non US ZIP CODE" do
      VCR.use_cassette("weather api non us ZIP+4 codes") do
        err = _ { ExternalForecastApis::WeatherApiFetcher.call("90210-2000") }.must_raise ExternalForecastApis::InvalidZipCodeError
        _(err.message).must_equal "No place found in the US for this ZIP CODE."
      end
    end
  end
end
