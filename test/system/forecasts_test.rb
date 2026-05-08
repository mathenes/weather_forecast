require "application_system_test_case"

class ForecastsTest < ApplicationSystemTestCase
  describe "Forecasts fetching" do
    it "shows correct page" do
      visit new_forecast_path
      assert_selector "h1", text: "Forecast"
      assert_selector "label", text: "Zip code"
      assert_selector "input[name='zip_code']", text: ""
      assert_button "Fetch"
    end

    it "fetches a forecast with a 5 digits code" do
      visit new_forecast_path
      fill_in "Zip code", with: "90210"

      VCR.use_cassette("weather api 5 digits") do
        click_on "Fetch"

        assert_selector "#forecast_result", text: "Results"
        assert_selector "#forecast_result", text: "16.1°C"
        assert_selector "#forecast_result", text: "61.0°F"
      end
    end

    it "fetches a forecast with ZIP plus 4 codes" do
      visit new_forecast_path
      fill_in "Zip code", with: "10118-0110"

      VCR.use_cassette("weather api ZIP+4 codes") do
        click_on "Fetch"

        assert_selector "#forecast_result", text: "Results"
        assert_selector "#forecast_result", text: "14.4°C"
        assert_selector "#forecast_result", text: "57.9°F"
      end
    end

    it "handles missing Zip Code" do
      visit new_forecast_path
      click_on "Fetch"

      assert_selector "#error_explanation", text: "Zip Code is empty."
    end

    it "handles a non US ZIP CODE" do
      visit new_forecast_path
      fill_in "Zip code", with: "11111"

      VCR.use_cassette("weather api non us zip code for page") do
        click_on "Fetch"

        assert_selector "#error_explanation", text: "No place found in the US for this ZIP CODE."
      end
    end

    it "handles a non US ZIP+4 code" do
      visit new_forecast_path
      fill_in "Zip code", with: "90210-2000"

      VCR.use_cassette("weather api non us ZIP+4 codes") do
        click_on "Fetch"

        assert_selector "#error_explanation", text: "No place found in the US for this ZIP CODE."
      end
    end
  end
end
