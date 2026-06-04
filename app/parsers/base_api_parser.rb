class BaseApiParser
  attr_reader :data

  def initialize(data)
    @data = data
  end

  def self.parse(data)
    new(data).parse
  end

  def parse
    format_output(**raw_data)
  end

  def raw_data
    raise NotImplementedError, "#{self.class} must implement the #raw_data method"
  end

  private

  def format_output(name:, region:, temperature_c:, temperature_f:, date:, forecast:)
    {
      name:,
      region:,
      temperature: {
        c: temperature_c,
        f: temperature_f
      },
      date:,
      forecast:
    }
  end
end
