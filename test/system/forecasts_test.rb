require "application_system_test_case"

class ForecastsTest < ApplicationSystemTestCase
  describe "Forecasts fetching" do
    before do
      Rails.cache.clear
    end
    it "shows correct page" do
      visit new_forecast_path
      assert_selector "h1", text: "Forecast"
      assert_selector "label", text: "Zip code"
      assert_selector "input[name='zip_code']", text: ""
      assert_button "Fetch"
    end

    describe "when cache miss" do
      it "fetches a forecast with a 5 digits code" do
        visit new_forecast_path
        fill_in "Zip code", with: "90210"

        VCR.use_cassette("weather api 5 digits") do
          click_on "Fetch"

          assert_forecast_layout_when_5_digit_code("(Not Cached)")
        end
      end

      it "fetches a forecast with ZIP plus 4 codes" do
        visit new_forecast_path
        fill_in "Zip code", with: "10118-0110"

        VCR.use_cassette("weather api ZIP+4 codes") do
          click_on "Fetch"

          assert_forecast_layout_when_zip_plus_4_code("(Not Cached)")
        end
      end
    end

    describe "when cache hit" do
      it "fetches a forecast with a 5 digits code" do
        visit new_forecast_path
        fill_in "Zip code", with: "90210"

        VCR.use_cassette("weather api 5 digits") do
          click_on "Fetch"
        end

        VCR.use_cassette("weather api 5 digits") do
          click_on "Fetch"
          assert_forecast_layout_when_5_digit_code("(Cached)")
        end
      end

      it "fetches a forecast with ZIP plus 4 codes" do
        visit new_forecast_path
        fill_in "Zip code", with: "10118-0110"

        VCR.use_cassette("weather api ZIP+4 codes") do
          click_on "Fetch"
        end

        VCR.use_cassette("weather api ZIP+4 codes") do
          click_on "Fetch"

          assert_forecast_layout_when_zip_plus_4_code("(Cached)")
        end
      end
    end

    describe "when no data from API" do
      before do
        ExternalForecastApis::WeatherApiFetcher.any_instance.stubs(:forecast_data).returns(nil)
      end

      it "shows the page with no data" do
        visit new_forecast_path
        fill_in "Zip code", with: "90210"
        click_on "Fetch"

        assert_selector "#forecast_result h1", text: "(Not Cached)"
        assert_selector "#forecast_result h1", text: "Results"

        assert_selector "#forecast_result h2", text: "Location and Region"
        assert_selector "[data-testid='location_and_region']", text: ""

        assert_selector "#forecast_result h2", text: "Current Temperature "
        assert_selector "[data-testid='current_temp_c']", text: ""
        assert_selector "[data-testid='current_temp_f']", text: ""
        assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='maxtemp_c']", text: ""
        assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='maxtemp_f']", text: ""
        assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='mintemp_c']", text: ""
        assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='mintemp_f']", text: ""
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

  def assert_forecast_layout_when_5_digit_code(status_text)
    assert_selector "#forecast_result h1", text: status_text
    assert_selector "#forecast_result h1", text: "Results"

    assert_selector "#forecast_result h2", text: "Location and Region"
    assert_selector "[data-testid='location_and_region']", text: "Beverly Hills, California"

    assert_selector "#forecast_result h2", text: "Current Temperature (2026-05-08 | 13:03)"
    assert_selector "[data-testid='current_temp_c']", text: "18.9"
    assert_selector "[data-testid='current_temp_f']", text: "66.0"
    assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='maxtemp_c']", text: "22.1"
    assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='maxtemp_f']", text: "71.8"
    assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='mintemp_c']", text: "14.7"
    assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='mintemp_f']", text: "58.5"

    assert_selector "#forecast_result h2", text: "Extended Forecast"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_0'] [data-testid='maxtemp_c']", text: "25.5"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_0'] [data-testid='maxtemp_f']", text: "78.0"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_0'] [data-testid='mintemp_c']", text: "16.8"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_0'] [data-testid='mintemp_f']", text: "62.2"

    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_1'] [data-testid='maxtemp_c']", text: "27.3"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_1'] [data-testid='maxtemp_f']", text: "81.1"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_1'] [data-testid='mintemp_c']", text: "17.4"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_1'] [data-testid='mintemp_f']", text: "63.2"
  end

  def assert_forecast_layout_when_zip_plus_4_code(status_text)
    assert_selector "#forecast_result h1", text: status_text
    assert_selector "#forecast_result h1", text: "Results"

    assert_selector "#forecast_result h2", text: "Location and Region"
    assert_selector "[data-testid='location_and_region']", text: "New York, New York"

    assert_selector "#forecast_result h2", text: "Current Temperature (2026-05-08 | 16:03)"
    assert_selector "[data-testid='current_temp_c']", text: "15.6"
    assert_selector "[data-testid='current_temp_f']", text: "60.1"
    assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='maxtemp_c']", text: "19.3"
    assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='maxtemp_f']", text: "66.7"
    assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='mintemp_c']", text: "8.1"
    assert_selector "[data-testid='current_temp'] [data-testid='high_and_low_0'] [data-testid='mintemp_f']", text: "46.6"

    assert_selector "#forecast_result h2", text: "Extended Forecast"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_0'] [data-testid='maxtemp_c']", text: "14.7"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_0'] [data-testid='maxtemp_f']", text: "58.5"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_0'] [data-testid='mintemp_c']", text: "11.7"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_0'] [data-testid='mintemp_f']", text: "53.1"

    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_1'] [data-testid='maxtemp_c']", text: "22.0"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_1'] [data-testid='maxtemp_f']", text: "71.5"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_1'] [data-testid='mintemp_c']", text: "11.9"
    assert_selector "[data-testid='forecast'] [data-testid='high_and_low_1'] [data-testid='mintemp_f']", text: "53.4"
  end
end
