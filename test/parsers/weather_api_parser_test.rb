require "test_helper"

describe WeatherApiParser do
  describe "with valid data" do
    before do
      @data = {
        "location" => {
          "name" => "Beverly Hills",
          "region" => "California",
          "localtime" => "2026-05-08 13:03"
        },
        "current" => {
          "temp_c" => 18.9,
          "temp_f" => 66.0
        },
        "forecast" => {
          "forecastday" => [
            {
              "date" => "2026-05-08",
              "day" => {
                "maxtemp_c" => 22.1,
                "maxtemp_f" => 71.8,
                "mintemp_c" => 14.7,
                "mintemp_f" => 58.5
              }
            },
            {
              "date" => "2026-05-09",
              "day" => {
                "maxtemp_c" => 25.5,
                "maxtemp_f" => 78.0,
                "mintemp_c" => 16.8,
                "mintemp_f" => 62.2
              }
            },
            {
              "date" => "2026-05-10",
              "day" => {
                "maxtemp_c" => 27.3,
                "maxtemp_f" => 81.1,
                "mintemp_c" => 17.4,
                "mintemp_f" => 63.2
              }
            }
          ]
        }
      }

      @response = {
        name: "Beverly Hills",
        region: "California",
        temperature: {
          c: 18.9,
          f: 66.0
        },
        date: "2026-05-08 | 13:03",
        forecast: [
          {
            date: "2026-05-08",
            maxtemp_c: 22.1,
            maxtemp_f: 71.8,
            mintemp_c: 14.7,
            mintemp_f: 58.5
          },
          {
            date: "2026-05-09",
            maxtemp_c: 25.5,
            maxtemp_f: 78.0,
            mintemp_c: 16.8,
            mintemp_f: 62.2
          },
          {
            date: "2026-05-10",
            maxtemp_c: 27.3,
            maxtemp_f: 81.1,
            mintemp_c: 17.4,
            mintemp_f: 63.2
          }
        ]
      }
    end

    it "should format data correctly" do
      _(WeatherApiParser.parse(@data)).must_equal @response
    end
  end

  describe "with invalid data" do
    before do
      @response = {
        name: nil,
        region: nil,
        temperature: {
          c: nil,
          f: nil
        },
        date: nil,
        forecast: []
      }
    end
    it "should not break when data is nil" do
      _(WeatherApiParser.parse(nil)).must_equal @response
    end

    it "should not break when data is an empty hash" do
      _(WeatherApiParser.parse({})).must_equal @response
    end
  end
end
