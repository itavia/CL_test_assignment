# frozen_string_literal: true

module FlightRoute
  class Validator
    MIN_CONNECTION_TIME = 480.minutes   # 8 часов
    MAX_CONNECTION_TIME = 2880.minutes  # 48 часов

    class << self
      def available_routes(routes, airline:, departure_from:, departure_to:)
        segments_map = build_segments_map(routes, airline, departure_from, departure_to)

        routes.map do |route_hash|
          route = route_hash[:route] || route_hash["route"]
          segments_sequence = route_segments(route, segments_map)
          next unless segments_sequence

          {
              origin_iata: segments_sequence.first.origin_iata,
              destination_iata: segments_sequence.last.destination_iata,
              departure_time: segments_sequence.first.std,
              arrival_time: segments_sequence.last.sta,
              segments: segments_sequence.map do |s|
                {
                    carrier: s.airline,
                    segment_number: s.segment_number,
                    origin_iata: s.origin_iata,
                    destination_iata: s.destination_iata,
                    std: s.std,
                    sta: s.sta
                }
              end
          }
        end.compact
      end

      private

      def expand_route(route)
        route.flat_map { |point| point.length > 3 ? point.scan(/.{3}/) : [ point ] }
      end

      def route_segments(route, segments_map)
        expanded_route = expand_route(route)
        segments_sequence = []

        expanded_route.each_cons(2) do |from_iata, to_iata|
          possible_segments = segments_map[[ from_iata, to_iata ]] || []
          return nil if possible_segments.empty?

          if segments_sequence.empty?
            segment = possible_segments.first
          else
            prev = segments_sequence.last
            segment = possible_segments.find do |s|
              layover = s.std - prev.sta
              layover >= MIN_CONNECTION_TIME && layover <= MAX_CONNECTION_TIME
            end
          end

          return nil unless segment
          segments_sequence << segment
        end

        segments_sequence
      end

      def build_segments_map(routes, airline, departure_from, departure_to)
        from = Date.parse(departure_from).beginning_of_day
        to   = Date.parse(departure_to).end_of_day

        pairs = routes.flat_map do |route_hash|
          route = route_hash[:route] || route_hash["route"]
          expand_route(route).each_cons(2).to_a
        end.uniq

        segments = Segment.where([ pairs.map { |from, to| "(origin_iata = ? AND destination_iata = ?)" }.join(" OR "), *pairs.flatten ])
                     .where(airline: airline)
                     .where(std: from..to)
                     .order(:std)

        segments_map = Hash.new { |h, k| h[k] = [] }
        segments.each { |s| segments_map[[ s.origin_iata, s.destination_iata ]] << s }
        segments_map
      end
    end
  end
end
