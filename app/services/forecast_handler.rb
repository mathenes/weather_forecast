class ForecastHandler
  ZIP_CODE_REGEX = /^\d{5}(-\d{4})?$/
  CACHE_EXPIRATION_TIME = 30.minutes

  class InvalidDataError < StandardError; end

  attr_reader :zip_code, :external_api_fetcher

  def initialize(zip_code, external_api_fetcher)
    @zip_code = zip_code
    @external_api_fetcher = external_api_fetcher
  end

  def self.call(zip_code:, external_api_fetcher: ExternalForecastApis::WeatherApiFetcher)
    new(zip_code, external_api_fetcher).call
  end

  def call
    normalize_data
    check_invalid_params

    ServiceResult.success(retrieve_data)
  rescue InvalidDataError => e
    ServiceResult.failure(e.message)
  rescue Net::OpenTimeout, Net::ReadTimeout => e
    Rails.logger.error("Timeout Error on Forecast Fetcher. Zip Code: #{zip_code} | Error message: #{e.message}")
    ServiceResult.failure("Timeout error.")
  rescue StandardError => e
    Rails.logger.error("Error on Forecast Handler. Zip Code: #{zip_code} | Error message: #{e.message}")
    ServiceResult.failure("Error message: #{e.message}")
  end

  private

  def check_invalid_params
    raise InvalidDataError.new("Zip Code is empty.") if zip_code.blank?
    raise InvalidDataError.new("Zip Code format is not correct. Please use 5-digit or ZIP+4 formats.") unless zip_code.match(ZIP_CODE_REGEX)
  end

  def normalize_data
    @zip_code = zip_code.to_s.strip
  end

  def cache_key
    "forecast:#{zip_code}"
  end

  # TODO: handle error
  # {"error" => {"code" => 1006, "message" => "No matching location found."}}
  # Do NOT cache error states
  def retrieve_data
    from_cache = true
    data = Rails.cache.fetch(cache_key, expires_in: CACHE_EXPIRATION_TIME) do
      from_cache = false
      external_api_fetcher.call(zip_code)
    end
    data.merge(from_cache:)
  end
end
