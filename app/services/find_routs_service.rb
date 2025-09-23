# frozen_string_literal: true
# множественные пересадки поломали голову, был вариант бегать в базу по каждой цепочке,
# если на тестовых данных это еще +/- пойдет, то в бою можно задудосить свою посгрю,
# вот так как оно нам не надо, делаю выгрузку подходящих сегментов, а потом все манипуляции уже в руби
class FindRoutsService
  attr_reader :params, :permitted_routes, :departure_from , :departure_to
  MIN_CONNECTION_TIME = 480.minutes  # минимальное время для пересадки, мин (8 часов)
  MAX_CONNECTION_TIME = 2880.minutes # максимальное время ожидания, мин (48 часов)

  def call(permitted_routes, params)
    @permitted_routes = permitted_routes
    @params = params
    @departure_from = Time.zone.parse(params['departure_from']).beginning_of_day
    @departure_to = Time.zone.parse(params['departure_to']).end_of_day

    all_airports = collect_all_airports
    segments = load_all_segments(all_airports)
    segments_by_route = group_segments_by_route(segments)
    all_routes = find_all_routes(segments_by_route)
  end

  private

  def collect_all_airports
    airports = Set.new([params[:origin_iata], params[:destination_iata]])
    flight_chains.each do |chain|
      airports.merge(chain)
    end
    
    airports.to_a
  end

  def parse_transfer_chain(transfer_code)
    return [] if transfer_code.blank?
    transfer_code.scan(/.{3}/)
  end

  def flight_chains
    chains = []
    
    chains << [permitted_routes.origin_iata, permitted_routes.destination_iata] if permitted_routes.direct

    permitted_routes.transfer_iata_codes.each do |transfer_code|
      airports = parse_transfer_chain(transfer_code)
      chains << [permitted_routes.origin_iata] + airports + [permitted_routes.destination_iata] if airports.any?
    end
    chains
  end

  def load_all_segments(airports)
    Segment.by_carrier(params['carrier'])
          .by_route(airports, airports)
          .departing_between(departure_from, departure_to)
          .order(:origin_iata, :std)
          .to_a
  end

  def group_segments_by_route(segments)
    segments.group_by { |s| [s.origin_iata, s.destination_iata] }
  end

  def find_all_routes(segments_by_route)
    all_routes = []
    
    flight_chains.each do |chain|
        routes_for_chain = find_routes_for_chain(chain, segments_by_route)
        all_routes.concat(routes_for_chain)
      end

    all_routes
  end

  def find_routes_for_chain(airport_chain, segments_by_route, current_route = [], current_index = 0, routes = [])
    return routes if current_index >= airport_chain.length - 1

    current_airport = airport_chain[current_index]
    next_airport = airport_chain[current_index + 1]
    route_key = [current_airport, next_airport]

    segments = segments_by_route[route_key] || []

    segments.each do |segment|
      if valid_connection?(current_route, segment)
        new_route = current_route + [segment]
        
        if next_airport == params['destination_iata']
          routes << new_route.dup
        else
          find_routes_for_chain(airport_chain, segments_by_route, new_route, current_index + 1, routes)
        end
      end
    end

    routes
  end

  def valid_connection?(current_route, next_segment)
    if current_route.empty?
      departure_from <= next_segment.std && next_segment.std <= departure_to
    else
      last_segment = current_route.last
      connection_time = ((next_segment.std.to_time - last_segment.sta.to_time)/1.minutes).minutes
      connection_time >= MIN_CONNECTION_TIME && connection_time <= MAX_CONNECTION_TIME
    end
  end
end