module Api::V1
  class AvailableRoutes < BaseInteraction
    string :carrier
    string :origin_iata
    string :destination_iata
    string :departure_from
    string :departure_to

    def execute
      response
    end

    private

    def transfer_iata
      PermittedRoute
        .find_by(carrier:, origin_iata:, destination_iata:)
        .transfer_iata_codes
        .flat_map { _1.length == 6 ? [_1[0,3], _1[3,3]] : _1[0,3] }.uniq
    end

    def origin_segments
      Segment.where(airline: carrier, origin_iata:, destination_iata: transfer_iata).order(:sta)
    end
    memoize :origin_segments

    def connection_segments
      Segment.where(airline: carrier, origin_iata: transfer_iata, destination_iata: transfer_iata).order(:sta)
    end
    memoize :connection_segments

    def destination_segments
      Segment.where(airline: carrier, origin_iata: transfer_iata, destination_iata:).order(:sta)
    end
    memoize :destination_segments

    def segment_hash(segment)
      {
        'carrier' => segment.airline,
        'segment_number' => segment.segment_number,
        'origin_iata' => segment.origin_iata,
        'destination_iata' => segment.destination_iata,
        'std' => segment.std.iso8601(3),
        'sta' => segment.sta.iso8601(3)
      }
    end

    def total_segment(origin_segment, destination_segment, segments)
      {
        "origin_iata" => origin_segment.origin_iata,
        "destination_iata" => destination_segment.destination_iata, 
        "departure_time" => origin_segment.std.iso8601(3),
        "arrival_time" => destination_segment.sta.iso8601(3),
        "segments" => segments
      }
    end

    def response
      total_segments = []
      origin_segments.each do |origin_segment|
        destination_segments.each do |destination_segment|
          transfers = connection_segments.select { origin_segment.destination_iata == _1.origin_iata || _1.destination_iata == destination_segment.origin_iata }

          if transfers.any? && transfers.any? { origin_segment.destination_iata == _1.origin_iata && _1.destination_iata == destination_segment.origin_iata }
            transfers.each do |transfer|
              next if origin_segment.std > transfer.sta
              next if transfer.std > destination_segment.sta
              next if (transfer.sta - transfer.std) / 1.minute > MAX_CONNECTION_TIME
              next if (transfer.sta - transfer.std) / 1.minute <= MIN_CONNECTION_TIME

              segments = []
              segments << segment_hash(origin_segment)
              segments << segment_hash(transfer)
              segments << segment_hash(destination_segment)

              total_segments << total_segment(origin_segment, destination_segment, segments)
            end
          else
            next if origin_segment.std > destination_segment.sta
            next if origin_segment.destination_iata != destination_segment.origin_iata

            segments = []
            segments << segment_hash(origin_segment)
            segments << segment_hash(destination_segment)

            total_segments << total_segment(origin_segment, destination_segment, segments)
          end
        end
      end

      total_segments
    end
  end
end
