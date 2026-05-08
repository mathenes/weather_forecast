require "test_helper"

describe ExternalForecastApis::WeatherApiFetcher do
  describe "with 5 digits code" do
    before do
      @response = {
        temperature: {
          c: 18.9,
          f: 66.0
        }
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
        _(err.message).must_equal "No place found in the US for this ZIP CODE"
      end
    end
  end

  describe "with ZIP plus 4 codes" do
    before do
      @response = {
        temperature: {
          c: 15.1,
          f: 59.2
        }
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
        _(err.message).must_equal "No place found in the US for this ZIP CODE"
      end
    end
  end
end
