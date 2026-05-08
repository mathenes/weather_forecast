class ForecastsController < ApplicationController
  def new
  end

  def create
    zip_code = params[:zip_code]
    forecast_handler = ForecastHandler.call(zip_code:)

    if forecast_handler.success?
      @forecast_data = forecast_handler.data
      @forecast_error = nil

      respond_to do  |format|
        format.turbo_stream
      end
    else
      @forecast_error = forecast_handler.error
      @zip_code = params[:zip_code]

      render :new, status: :unprocessable_entity
    end
  end
end
