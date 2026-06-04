# Weather Forecast APP

## Description
Weather forecast is a Rails application that retrieves forecast data by US ZIP code and caches responses for 30 minutes for an assessment.

## Prerequisites
- **Ruby** 3.4.7 or above
- Rails 8.1.2

## Getting Started

### Installation
1. Clone this repository:
   ```bash
   git clone https://github.com/mathenes/weather_forecast.git
   ```
   or
   ```bash
   git clone git@github.com:mathenes/weather_forecast.git
   ```
2. Install dependencies:
   ```bash
   bundle install
   ```

## Configuration

### Environment Variables

This APP needs a Weather Api Key inside `.env`. Run this command in order to have the example env copied with the correcy env variable:

```bash
cp .env.example .env
```

Then you'll have the .env file as the following:

```bash
# .env
WEATHER_API_KEY=my_weather_api_key
```

Ps: I added my API Key to the .env.example, so it'll be copied to your .env
Of course I know it should not be done this way, I just did this way so you don't need to create a new Api Key for testing this APP.

## Running the Application

```bash
bin/dev
```
Visit `http://localhost:3000` in your browser.

## Testing
Run tests using:
```bash
bin/rails test
```

Run system tests using:
```bash
bin/rails test:system
```

## Documentation

### API Selection

I started by searching which API I could use and found these three:

- Weather API
- National Weather Service API
- Open Weather Map

Weather API has a free tier and is really simple to use. The National Weather Service API seemed a bit more complicated and appears to use latitude and longitude. Open Weather Map also has a free tier, but Weather API still looked simpler overall.

So I chose Weather API for its simplicity.

The Weather API provider supports multiple input formats such as addresses and international postal codes. However, my implementation intentionally focuses on ZIP code input to keep the caching strategy simpler and aligned with the exercise requirements.

So, this APP only allows searching by US ZIP codes.

I researched US ZIP codes and found that there are 2 formats:

- a 5 digit code (such as `12345`)
- a 5 digit + 4 (ZIP+4) format (such as `12345-6789`)

---

### Solving the Problem

The APP basically consists of one page with an input field and a button. This form accepts both ZIP code formats mentioned above as input.

If the user submits the form empty, then an error is shown. If they try to include a different format, then a warning is shown mentioning the required format. If the requested ZIP code does not exist, then a warning is also shown.

If the format is correct and the ZIP code exists, then the result is rendered on the same page below the input field with the following information:

- Location and Region
- Current Temperature — with the date and time
- Extended Forecast for up to 2 days (the free tier only allows a 3-day forecast)

For the Current Temperature section, the current temperature is highlighted so the user can see it more easily.

It also shows the highest and lowest temperatures.

All temperatures are shown in both Celsius and Fahrenheit.

The Extended Forecast section shows the next 2 days alongside the highest and lowest temperatures for each day.

The first time a ZIP code is requested, the result shows the information along with a `Not Cached` tag. For 30 minutes after the request is made, the result is cached and a `Cached` tag is shown instead. After 30 minutes, the cache is invalidated.

---

### System Design

#### Gems

I added only these gems:

- `httparty`
  - for HTTP requests to the external API.
- `dotenv`
  - for loading environment variables. I know this APP only has one environment variable, but this gem is pretty easy to use and helpful.
- `vcr`
  - for testing with the correct fields returned from the external API. I know I could mock and stub things, but having the real fields for testing is great.
- `webmock`
  - necessary for VCR.
- `mocha`
  - for mocking and stubbing.

---

#### Initial Thoughts

The APP is pretty simple and does not require a database, therefore no ActiveRecord. So I ran this command to generate it:

```bash
rails new weather_forecast --css tailwind --skip-active-record
```

I decided to go with Tailwind because of my experience with it and its simplicity.

After having the APP skeleton, I checked the Weather API documentation (`https://www.weatherapi.com/docs/`) and, after playing around with a few endpoints, I decided to go with the Search or Autocomplete (`/search.json`) and Forecast (`/forecast.json`) endpoints.

As mentioned before, for this first version of the APP I decided to limit it to US ZIP codes only. I realized that there were some codes from other countries even though they followed the formats mentioned before.

Such as this one:

```text
90210-2000
```

It is not from the US, but from Mexico.

So, I decided to combine the results from both endpoints in order to only retrieve US locations. This will be explained later.

---

#### Code Structure

I realized the APP would work with only a few services. Because more APIs exist and could be used later, I decided to use the Strategy Pattern by having an abstraction for the `external_api_fetcher`, allowing additional API fetchers if necessary.

For now there is only one fetcher: the Weather API Fetcher.

This service basically fetches the data from the Weather API and returns it formatted like this:

- `name`
  - The locale
- `region`
  - The region
- `date`
  - The local time
- `temperature`
  - `c`
    - Temperature in Celsius
  - `f`
    - Temperature in Fahrenheit
- `forecast`
  - An array of hashes containing:
    - `date`
    - `maxtemp_c`
    - `maxtemp_f`
    - `mintemp_c`
    - `mintemp_f`

If we added new fetchers, they would have to follow this structure. The fetcher was created inside the `external_forecast_apis` namespace, so new ones would have to be created there as well.

I believe the main choices in this file that are worth mentioning are the country selection and the endpoints being used.

As mentioned before, only US ZIP codes are being used to simplify things and also simplify caching.

Two endpoints are being used:

- `/search.json`
- `/forecast.json`

I decided to use the Search endpoint to retrieve multiple places and select only the options where the country is the United States (it is even hardcoded as a constant).

The first place is retrieved and its `url` field is used as the query for the Forecast endpoint.

The first place can be selected without a problem because the user needs to input the full ZIP code, and the response will either return a place in the US or nothing at all.

The service that uses the fetchers is the `ForecastHandler`.

This service is the orchestrator. As mentioned before, I developed it thinking about the Strategy Pattern and it responds to a `call` method which accepts `zip_code` and `external_api_fetcher` as parameters.

The `external_api_fetcher` param uses `ExternalForecastApis::WeatherApiFetcher` by default.

To keep responsibilities separated, data parsing is handled by `WeatherApiParser`, so the fetcher remains focused on API communication. All parsers inherit from `BaseApiParser`, which enforces a shared output structure and a consistent API contract.

The handler is where the user data is normalized and validated. It is also where the error handling and caching logic are implemented.

I created custom error classes to better control the error handling flow and improve readability.

As we are dealing with HTTP requests, the `httparty` gem handles timeout exceptions with:

- `Net::OpenTimeout`
- `Net::ReadTimeout`

For errors I cannot control, such as timeouts and unexpected standard errors, I decided to log them with `Rails.logger.error` for observability.

The result is handled with the `ServiceResult` class, which is a good practice so the controller always knows how to handle the return value of a service object by checking the `success?` method.

Another interesting part is the caching logic that shows the `Cached` or `Not Cached` tag for the user.

I was a bit unsure about how to achieve it, but then it hit me that I could use a variable.

This is handled with a `from_cache` variable.

It is initialized as `true`, and if the data is fetched from the external API fetcher, it gets updated to `false`.

If the cache is used, then the `from_cache` variable remains `true`.

This variable is then merged into the final data rendered on the page.

Simple.

Last but not least is the page and the controller.

It is just one controller with 2 actions.

I decided to use Hotwire to make the experience feel a bit more dynamic for the user.

I also decided to go with the `create` action because I wanted it to be RESTful.

---

## Problems

The exercise mentions an address but then mentions a ZIP code, and this got me a bit confused, especially because the API I chose (Weather API) allows searching by address as well.

I had a small issue with CI and VCR when filtering the `WEATHER_API_KEY`.

This was fixed by adding:

```yaml
WEATHER_API_KEY: dummy
```

to the `env` section of the CI file.

I also tried to mock a timeout for the external API, but could not make it work and it raised a timeout exception instead.

I also had an issue with a brittle test and then realized that I forgot to add `Rails.cache.clear`.

---

## What I Would Do Next

- Add support for other countries by allowing addresses and/or other formats.
- Add localization (`I18n`) and a way to change the API language.
- Allow autocomplete with the `/search` endpoint for a better user experience.
- Show dates as weekdays instead of raw dates.
- Create other fetchers.