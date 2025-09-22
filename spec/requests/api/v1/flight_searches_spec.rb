# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::FlightSearches", type: :request do
  describe 'GET #index' do
    let(:carrier) { 'S7' }
    let(:origin_iata) { 'UUS' }
    let(:destination_iata) { 'DME' }
    let(:departure_from) { '2024-01-01' }
    let(:departure_to) { '2024-01-07' }

    def request_routes
      get api_v1_flight_searches_path, params: {
        carrier: carrier,
        origin_iata: origin_iata,
        destination_iata: destination_iata,
        departure_from: departure_from,
        departure_to: departure_to
      }
    end

    context 'format .json' do
      it 'generates correct output' do
        Segment.create!(
          airline: 'S7',
          segment_number: '6384',
          origin_iata: 'UUS',
          destination_iata: 'IKT',
          std: Time.new(2024, 1, 4, 22, 35),
          sta: Time.new(2024, 1, 5, 2, 55)
        )
        Segment.create!(
          airline: 'S7',
          segment_number: '3018',
          origin_iata: 'IKT',
          destination_iata: 'DME',
          std: Time.new(2024, 1, 6, 1, 35),
          sta: Time.new(2024, 1, 6, 8, 5)
        )
        Segment.create!(
          airline: 'S7',
          segment_number: '6204',
          origin_iata: 'UUS',
          destination_iata: 'VVO',
          std: Time.new(2024, 1, 1, 7, 30),
          sta: Time.new(2024, 1, 1, 9, 25)
        )
        Segment.create!(
          airline: 'S7',
          segment_number: '5204',
          origin_iata: 'VVO',
          destination_iata: 'OVB',
          std: Time.new(2024, 1, 1, 22, 55),
          sta: Time.new(2024, 1, 2, 5, 5)
        )
        Segment.create!(
          airline: 'S7',
          segment_number: '2514',
          origin_iata: 'OVB',
          destination_iata: 'DME',
          std: Time.new(2024, 1, 2, 13, 40),
          sta: Time.new(2024, 1, 2, 18, 15)
        )

        create(:permitted_route,
          carrier: carrier,
          origin_iata: origin_iata,
          destination_iata: destination_iata,
          transfer_iata_codes: '{OVB,KHV,IKT,VVOOVB}',
          direct: true
        )

        get api_v1_flight_searches_path, params: {
          carrier: carrier,
          origin_iata: origin_iata,
          destination_iata: destination_iata,
          departure_from: departure_from,
          departure_to: departure_to
        }

        json = JSON.parse(response.body, symbolize_names: true)

        expect(response.status).to eq 200
        expect(json.first[:segments].size).to eq(2)

        airports = json.first[:segments].map { |s| [ s[:origin_iata], s[:destination_iata] ] }.flatten.uniq

        expect(airports).to eq([ 'UUS', 'IKT', 'DME' ])
        expect(json.last[:segments].size).to eq(3)

        airports = json.last[:segments].map { |s| [ s[:origin_iata], s[:destination_iata] ] }.flatten.uniq

        expect(airports).to eq([ 'UUS', 'VVO', 'OVB', 'DME' ])
      end

      it 'generates correct output with direct route' do
        Segment.create!(
            airline: 'S7',
            segment_number: '6384',
            origin_iata: 'UUS',
            destination_iata: 'DME',
            std: Time.new(2024, 1, 4, 22, 35),
            sta: Time.new(2024, 1, 5, 2, 55)
        )

        create(:permitted_route,
               carrier: carrier,
               origin_iata: origin_iata,
               destination_iata: destination_iata,
               transfer_iata_codes: '{OVB,KHV,IKT,VVOOVB}',
               direct: true
        )

        get api_v1_flight_searches_path, params: {
            carrier: carrier,
            origin_iata: origin_iata,
            destination_iata: destination_iata,
            departure_from: departure_from,
            departure_to: departure_to
        }

        json = JSON.parse(response.body, symbolize_names: true)

        expect(response.status).to eq 200
        expect(json.first[:segments].size).to eq(1)

        airports = json.first[:segments].map { |s| [ s[:origin_iata], s[:destination_iata] ] }.flatten.uniq

        expect(airports).to eq([ 'UUS', 'DME' ])
      end

      it 'returns [] where the connecting time is incorrect' do
        Segment.create!(
            airline: 'S7',
            segment_number: '6384',
            origin_iata: 'UUS',
            destination_iata: 'IKT',
            std: Time.new(2024, 1, 4, 22, 35),
            sta: Time.new(2024, 1, 5, 2, 55)
        )
        Segment.create!(
            airline: 'S7',
            segment_number: '3018',
            origin_iata: 'IKT',
            destination_iata: 'DME',
            std: Time.new(2024, 1, 5, 3, 15),
            sta: Time.new(2024, 1, 5, 16, 5)
        )

        get api_v1_flight_searches_path, params: {
            carrier: carrier,
            origin_iata: origin_iata,
            destination_iata: destination_iata,
            departure_from: departure_from,
            departure_to: departure_to
        }

        json = JSON.parse(response.body, symbolize_names: true)

        expect(response.status).to eq 404
        expect(json).to eq([])
      end

      it 'returns [] if no routes found' do
        create(:permitted_route,
          carrier: carrier,
          origin_iata: origin_iata,
          destination_iata: destination_iata,
          transfer_iata_codes: '{OVB,KHV,IKT,VVOOVB}',
          direct: true
        )

        get api_v1_flight_searches_path, params: {
          carrier: carrier,
          origin_iata: origin_iata,
          destination_iata: destination_iata,
          departure_from: departure_from,
          departure_to: departure_to
        }

        json = JSON.parse(response.body, symbolize_names: true)

        expect(response.status).to eq 404
        expect(json).to eq([])
      end

      it 'returns unprocessable_entity error' do
        get api_v1_flight_searches_path, params: {
          carrier: carrier,
          origin_iata: origin_iata,
          destination_iata: destination_iata
        }

        json = JSON.parse(response.body, symbolize_names: true)

        expect(response.status).to eq 422
        expect(json).to eq([])
      end
    end
  end
end
