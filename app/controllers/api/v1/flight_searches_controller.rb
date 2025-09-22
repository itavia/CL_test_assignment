# frozen_string_literal: true

module Api
  module V1
    class FlightSearchesController < ApplicationController
      before_action :check_departure_dates, only: [ :index ]

      def index
        search_params = params.permit(:carrier, :origin_iata, :destination_iata, :departure_from, :departure_to)

        routes = FlightRouteSearchService.call(search_params)

        render json: routes, status: (routes.any? ? :ok : :not_found)
      end

      private

      def check_departure_dates
        if params[:departure_from].blank? || params[:departure_to].blank?
          render json: [], status: :unprocessable_entity
        end
      end
    end
  end
end
