# frozen_string_literal: true

module FlightRoute
  class Finder
    def self.call(carrier:, origin:, destination:)
      query = <<-SQL.squish
        WITH transferpoint_routes AS (
          SELECT
            pr.id,
            pr.origin_iata,
            pr.destination_iata,
            tp AS transferpoint
          FROM permitted_routes pr
          CROSS JOIN LATERAL unnest(COALESCE(pr.transfer_iata_codes, ARRAY[]::text[])) AS tp
          WHERE pr.origin_iata = '#{origin}' AND pr.destination_iata = '#{destination}' AND pr.carrier = '#{carrier}'#{' '}
        ),
        direct_only AS (
          SELECT
            pr.id,
            pr.origin_iata,
            pr.destination_iata,
            NULL::text AS transferpoint
          FROM permitted_routes pr
          WHERE pr.direct = true
            AND pr.origin_iata = '#{origin}'
            AND pr.destination_iata = '#{destination}'
            AND pr.carrier = '#{carrier}'
        )
        SELECT
          id,
          origin_iata,
          destination_iata,
          CASE
            WHEN transferpoint IS NULL THEN ARRAY[origin_iata, destination_iata]
            ELSE ARRAY[origin_iata, transferpoint, destination_iata]#{' '}
          END AS route
        FROM (
          SELECT * FROM transferpoint_routes
          UNION ALL
          SELECT * FROM direct_only
        ) all_routes
        ORDER BY id, route;
      SQL

      ActiveRecord::Base.connection.execute(query).to_a.map do |row|
        row["route"] = row["route"].delete("{}").split(",")
        row
      end
    end
  end
end
