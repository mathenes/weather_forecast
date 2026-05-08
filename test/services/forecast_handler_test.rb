require "test_helper"
include ActiveSupport::Testing::TimeHelpers

describe ForecastHandler do
  before do
    Rails.cache.clear
  end

  describe "with correct data" do
    describe "when cache miss" do
      before do
        @response = {
          temperature: {
            c: 21.7,
            f: 71.1
          },
          from_cache: false
        }
      end

      [ { zip: "90210", type: "String" }, { zip: 90210, type: "Number" }, { zip: "90210-1234", type: "ZIP plus 4 codes" } ].each do |hash|
        it "returns the correct forecast for ZIP code as #{hash[:type]}" do
          ExternalForecastApis::WeatherApiFetcher.expects(:call).with(hash[:zip].to_s).returns(@response)
          handler = ForecastHandler.call(zip_code: hash[:zip])
          _(handler.data).must_equal @response
        end
      end
    end

    describe "when cache hit" do
      before do
        @response = {
          temperature: {
            c: 21.7,
            f: 71.1
          }
        }
      end

      it "returns the correct forecast from cache" do
        ExternalForecastApis::WeatherApiFetcher.expects(:call).with("90210").returns(@response).once
        handler = ForecastHandler.call(zip_code: "90210")
        _(handler.data).must_equal @response.merge(from_cache: false)

        handler = ForecastHandler.call(zip_code: "90210")
        _(handler.data).must_equal @response.merge(from_cache: true)
      end
    end

    describe "when cache expires" do
      before do
        @response = {
          temperature: {
            c: 21.7,
            f: 71.1
          }
        }
      end

      it "returns the correct forecast from cache" do
        ExternalForecastApis::WeatherApiFetcher.expects(:call).with("90210").returns(@response).twice
        handler = ForecastHandler.call(zip_code: "90210")
        _(handler.data).must_equal @response.merge(from_cache: false)

        travel (ForecastHandler::CACHE_EXPIRATION_TIME + 1.minute) do
          handler = ForecastHandler.call(zip_code: "90210")
          _(handler.data).must_equal @response.merge(from_cache: false)
        end
      end
    end
  end

  describe "with incorrect data" do
    it "returns an error when Zip Code is empty" do
      handler = ForecastHandler.call(zip_code: "")
      _(handler.success?).must_equal false
      _(handler.error).must_equal "Zip Code is empty."
    end

    it "returns an error when Zip Code does not have the correct format of 5-digit codes" do
      handler = ForecastHandler.call(zip_code: "123")
      _(handler.success?).must_equal false
      _(handler.error).must_equal "Zip Code format is not correct. Please use 5-digit or ZIP+4 formats."
    end

    it "returns an error when Zip Code does not have the correct format of ZIP plus 4 codes" do
      handler = ForecastHandler.call(zip_code: "12345-123")
      _(handler.success?).must_equal false
      _(handler.error).must_equal "Zip Code format is not correct. Please use 5-digit or ZIP+4 formats."
    end
  end

  describe "when an unkown exception raises" do
    before do
      ExternalForecastApis::WeatherApiFetcher.stubs(:call).raises(StandardError.new("API error"))
    end

    it "returns an unknown error and logs the exception" do
      Rails.logger.expects(:error).with("Error on Forecast Handler. Zip Code: 90210 | Error message: API error").once
      handler = ForecastHandler.call(zip_code: "90210")

      _(handler.success?).must_equal false
      _(handler.error).must_equal "Error message: API error"
    end
  end

  describe "when an InvalidZipCodeError exception raises" do
    before do
      ExternalForecastApis::WeatherApiFetcher.stubs(:call).raises(ExternalForecastApis::InvalidZipCodeError.new)
    end

    it "returns an unknown error and logs the exception" do
      Rails.logger.expects(:error).with("Error on Forecast Handler. Zip Code: 11111 | Error message: No place found in the US for this ZIP CODE").once
      handler = ForecastHandler.call(zip_code: "11111")

      _(handler.success?).must_equal false
      _(handler.error).must_equal "Error message: No place found in the US for this ZIP CODE"
    end
  end

  describe "when a timeout exception raises" do
    describe "open timeout exception" do
      before do
        ExternalForecastApis::WeatherApiFetcher.stubs(:call).raises(Net::OpenTimeout.new("open tpc connection timeout"))
      end

      it "returns a timeout error and logs the exception" do
        Rails.logger.expects(:error).with("Timeout Error on Forecast Fetcher. Zip Code: 90210 | Error message: open tpc connection timeout").once
        handler = ForecastHandler.call(zip_code: "90210")

        _(handler.success?).must_equal false
        _(handler.error).must_equal "Timeout error."
      end
    end

    describe "read timeout exception" do
      before do
        ExternalForecastApis::WeatherApiFetcher.stubs(:call).raises(Net::ReadTimeout.new("read timeout"))
      end

      it "returns a timeout error and logs the exception" do
        Rails.logger.expects(:error).with('Timeout Error on Forecast Fetcher. Zip Code: 90210 | Error message: Net::ReadTimeout with "read timeout"').once
        handler = ForecastHandler.call(zip_code: "90210")

        _(handler.success?).must_equal false
        _(handler.error).must_equal "Timeout error."
      end
    end
  end
end
