# frozen_string_literal: true

class FlightRouteSearchService
  def self.call(params)
    new(params).call
  end

  def initialize(params)
    @carrier = params[:carrier]
    @origin_iata = params[:origin_iata]
    @destination_iata = params[:destination_iata]
    @departure_from = params[:departure_from]
    @departure_to = params[:departure_to]
  end

  def call
    routes = FlightRoute::Finder.call(carrier: @carrier, origin: @origin_iata, destination: @destination_iata)
    available_routes = []

    if routes.any?
      available_routes = FlightRoute::Validator.available_routes(
        routes,
        airline: @carrier,
        departure_from: @departure_from,
        departure_to: @departure_to
      )
    end

    available_routes
  end
end
