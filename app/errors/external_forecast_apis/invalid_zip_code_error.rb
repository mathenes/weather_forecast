module ExternalForecastApis
  class InvalidZipCodeError < StandardError
    def initialize(msg = "No place found in the US for this ZIP CODE.")
      super(msg)
    end
  end
end
