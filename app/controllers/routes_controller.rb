# наболело, автолоадер всю душу вынул, при спринге такого не было =)
class RoutesController < ApplicationController
  before_action :check_params
  def index
    permitted_routes = PermittedRoute.by_carrier_and_route(search_params['carrier'], search_params['origin_iata'], search_params['destination_iata']).first
    render json: {status: 200, message: 'route not found', routes: [] } and return if permitted_routes.nil?
    data = FindRoutsService.new.call(permitted_routes, search_params)
    result = format_routes(data)
    # RoutesJsonGenerator.new.format_routes(data)
    render json: {status: 200, routes: result}
  end
  
  private

  def format_routes(routes)
    routes.map do |segments|
      {
        origin_iata: segments.first.origin_iata,
        destination_iata: segments.last.destination_iata,
        departure_time: segments.first.std.iso8601,
        arrival_time: segments.last.sta.iso8601,
        segments: segments.map do |segment|
          {
            carrier: segment.airline,
            segment_number: segment.segment_number,
            origin_iata: segment.origin_iata,
            destination_iata: segment.destination_iata,
            std: segment.std.iso8601,
            sta: segment.sta.iso8601
          }
        end
      }
    end
  end

  def check_params
    required = [:carrier, :origin_iata, :destination_iata, :departure_from, :departure_to]
    render json: {status: 420, message: 'invalid request'} and return unless required.all? {|k| params.has_key? k}
  end

  def search_params
    params.permit(:carrier, :origin_iata, :destination_iata, :departure_from, :departure_to)
  end
end
