# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'Routes API', type: :request do
  path '/routes' do
    get 'Search for flight routes' do
      tags 'Routes'
      produces 'application/json'
      
      parameter name: :carrier, in: :query, type: :string, required: true, description: 'Airline carrier code'
      parameter name: :origin_iata, in: :query, type: :string, required: true, description: 'Origin airport IATA code'
      parameter name: :destination_iata, in: :query, type: :string, required: true, description: 'Destination airport IATA code'
      parameter name: :departure_from, in: :query, type: :string, required: true, description: 'Departure date from (YYYY-MM-DD)'
      parameter name: :departure_to, in: :query, type: :string, required: true, description: 'Departure date to (YYYY-MM-DD)'

      response '200', 'routes found' do
        schema type: :object,
          properties: {
            status: { type: :integer },
            routes: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  origin_iata: { type: :string },
                  destination_iata: { type: :string },
                  departure_time: { type: :string },
                  arrival_time: { type: :string },
                  segments: {
                    type: :array,
                    items: {
                      type: :object,
                      properties: {
                        carrier: { type: :string },
                        segment_number: { type: :string },
                        origin_iata: { type: :string },
                        destination_iata: { type: :string },
                        std: { type: :string },
                        sta: { type: :string }
                      }
                    }
                  }
                }
              }
            }
          }

        let(:carrier) { 'S7' }
        let(:origin_iata) { 'UUS' }
        let(:destination_iata) { 'DME' }
        let(:departure_from) { '2024-01-01' }
        let(:departure_to) { '2024-01-07' }

        run_test! do
        end
      end

      response '200', 'routes not found' do
        schema type: :object,
          properties: {
            status: { type: :integer },
            message: { type: :string },
            routes: { 
              type: :array,
              items: {} 
            }
          }

        let(:carrier) { 'S7' }
        let(:origin_iata) { 'UUS' }
        let(:destination_iata) { 'DME' }
        let(:departure_from) { '2024-01-01' }
        let(:departure_to) { '2024-01-07' }

        before do
          allow(PermittedRoute).to receive(:find_by).and_return(nil)
        end

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['message']).to eq('route not found')
          expect(data['routes']).to be_empty
        end
      end

      response '420', 'invalid request - missing parameters' do
        schema type: :object,
          properties: {
            status: { type: :integer },
            message: { type: :string }
          }

        let(:carrier) { 'S7' }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['status']).to eq(420)
          expect(data['message']).to eq('invalid request')
        end
      end

      response '420', 'invalid request - empty parameters' do
        schema type: :object,
          properties: {
            status: { type: :integer },
            message: { type: :string }
          }

        let(:carrier) { '' }
        let(:origin_iata) { '' }
        let(:destination_iata) { '' }
        let(:departure_from) { '' }
        let(:departure_to) { '' }

        run_test! do |response|
          expect(response).to have_http_status(420)
        end
      end
    end
  end
end