require "test_helper"

class ForecastsControllerTest < ActionDispatch::IntegrationTest
  describe ForecastsController do
    before do
      Rails.cache.clear
    end

    it "should show new page" do
      get new_forecast_url
      assert_response :success
    end

    describe "when cache miss" do
      it "should fetch forecast with a 5 digits code" do
        VCR.use_cassette("weather api 5 digits") do
          post forecasts_url, params: { zip_code: "90210" }, as: :turbo_stream
        end

        assert_response :success
        expect(response.content_type).must_equal "text/vnd.turbo-stream.html; charset=utf-8"
        expect(response.body).must_match(/turbo-stream action="replace" target="forecast_result"/)
        expect(response.body).must_match("(Not Cached)")
      end

      it "should fetch forecast with ZIP plus 4 codes" do
        VCR.use_cassette("weather api ZIP+4 codes") do
          post forecasts_url, params: { zip_code: "10118-0110" }, as: :turbo_stream
        end

        assert_response :success
        expect(response.content_type).must_equal "text/vnd.turbo-stream.html; charset=utf-8"
        expect(response.body).must_match(/turbo-stream action="replace" target="forecast_result"/)
        expect(response.body).must_match("(Not Cached)")
      end
    end

    describe "when cache hit" do
      it "should fetch forecast with a 5 digits code" do
        VCR.use_cassette("weather api 5 digits") do
          post forecasts_url, params: { zip_code: "90210" }, as: :turbo_stream
        end

        VCR.use_cassette("weather api 5 digits") do
          post forecasts_url, params: { zip_code: "90210" }, as: :turbo_stream
        end

        assert_response :success
        expect(response.content_type).must_equal "text/vnd.turbo-stream.html; charset=utf-8"
        expect(response.body).must_match(/turbo-stream action="replace" target="forecast_result"/)
        expect(response.body).must_match("(Cached)")
      end

      it "should fetch forecast with ZIP plus 4 codes" do
        VCR.use_cassette("weather api ZIP+4 codes") do
          post forecasts_url, params: { zip_code: "10118-0110" }, as: :turbo_stream
        end

        VCR.use_cassette("weather api ZIP+4 codes") do
          post forecasts_url, params: { zip_code: "10118-0110" }, as: :turbo_stream
        end

        assert_response :success
        expect(response.content_type).must_equal "text/vnd.turbo-stream.html; charset=utf-8"
        expect(response.body).must_match(/turbo-stream action="replace" target="forecast_result"/)
        expect(response.body).must_match("(Cached)")
      end
    end

    it "should handle empty zip code" do
      post forecasts_url, params: { zip_code: "" }, as: :turbo_stream
      assert_response :unprocessable_entity
      expect(response.body).must_match(/Zip Code is empty./)
    end

    it "should handle invalid zip code" do
      post forecasts_url, params: { zip_code: "123" }, as: :turbo_stream
      assert_response :unprocessable_entity
      expect(response.body).must_match(/Zip Code format is not correct. Please use 5-digit or ZIP\+4 formats/)
    end

    it "should handle a non US ZIP CODE" do
      VCR.use_cassette("weather api non us zip code for page") do
        post forecasts_url, params: { zip_code: "11111" }, as: :turbo_stream
      end

      assert_response :unprocessable_entity
      expect(response.body).must_match(/No place found in the US for this ZIP CODE/)
    end

    it "should handle a non US ZIP+4 code" do
      VCR.use_cassette("weather api non us ZIP+4 codes") do
        post forecasts_url, params: { zip_code: "90210-2000" }, as: :turbo_stream
      end

      assert_response :unprocessable_entity
      expect(response.body).must_match(/No place found in the US for this ZIP CODE./)
    end
  end
end
