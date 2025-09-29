module Api
  module V1
    class AvailableRoutesController < BaseController
      def index
        result = [
          {
            "origin_iata" => "UUS",
            "destination_iata" => "DME", 
            "departure_time" => "2024-01-01T05:45:00.000Z",
            "arrival_time" => "2024-01-02T18:05:00.000Z",
            "segments" => [
              {
                "carrier" => "S7",
                "segment_number" => "6224",
                "origin_iata" => "UUS",
                "destination_iata" => "VVO",
                "std" => "2024-01-01T05:45:00.000Z",
                "sta" => "2024-01-01T07:40:00.000Z"
              },
              {
                "carrier" => "S7", 
                "segment_number" => "5202",
                "origin_iata" => "VVO",
                "destination_iata" => "OVB",
                "std" => "2024-01-01T20:25:00.000Z",
                "sta" => "2024-01-02T02:30:00.000Z"
              },
              {
                "carrier" => "S7",
                "segment_number" => "2514", 
                "origin_iata" => "OVB",
                "destination_iata" => "DME",
                "std" => "2024-01-02T13:40:00.000Z",
                "sta" => "2024-01-02T18:05:00.000Z"
              }
            ]
          }
        ]

        render json: result, status: :ok
      end
    end
  end
end
