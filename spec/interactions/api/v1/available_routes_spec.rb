require 'rails_helper'

RSpec.describe Api::V1::AvailableRoutes do
  describe '#call' do
    describe 'for one route' do
      describe 'simple segment' do
        subject { described_class.run!(**parameters) }

        let!(:permitted_route) { create(:permitted_route, carrier: 'S7', origin_iata: 'UUS', destination_iata: 'DME', direct: true, transfer_iata_codes: %w[OVB]) }
        let!(:segment1) { create(:segment, airline: 'S7', segment_number: '5258', origin_iata: 'UUS', destination_iata: 'OVB', std: Time.parse('2024-01-01 22:45:00 UTC'), sta: Time.parse('2024-01-02 05:00:00 UTC')) }
        let!(:segment2) { create(:segment, airline: 'S7', segment_number: '2508', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-02 05:35:00 UTC'), sta: Time.parse('2024-01-02 10:05:00 UTC')) }

        let(:parameters) {
          {
            "carrier" => "S7",
            "origin_iata"  => "UUS",
            "destination_iata" => "DME",
            "departure_from" => "2024-01-01",
            "departure_to" => "2024-01-07"
          }
        }

        let(:response) {
          [
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-01T22:45:00.000Z",
              "arrival_time" => "2024-01-02T10:05:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "5258",
                  "origin_iata" => "UUS",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-01T22:45:00.000Z",
                  "sta" => "2024-01-02T05:00:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2508",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-02T05:35:00.000Z",
                  "sta" => "2024-01-02T10:05:00.000Z"
                }
              ]
            }
          ]
        }

        it 'return available routes' do
          expect(subject).to eq response
        end
      end

      describe 'connection segment' do
        context 'segment with correct min connection time' do
          subject { described_class.run!(**parameters) }

          let!(:permitted_route) { create(:permitted_route, carrier: 'S7', origin_iata: 'UUS', destination_iata: 'DME', direct: true, transfer_iata_codes: %w[VVOOVB]) }
          let!(:segment1) { create(:segment, airline: 'S7', segment_number: '6204', origin_iata: 'UUS', destination_iata: 'VVO', std: Time.parse('2024-01-04 05:20:00 UTC'), sta: Time.parse('2024-01-04 07:15:00 UTC')) }
          let!(:segment12) { create(:segment, airline: 'S7', segment_number: '5202', origin_iata: 'VVO', destination_iata: 'OVB', std: Time.parse('2024-01-04 20:10:00 UTC'), sta: Time.parse('2024-01-06 02:15:00 UTC')) }
          let!(:segment2) { create(:segment, airline: 'S7', segment_number: '2508', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-06 05:35:00 UTC'), sta: Time.parse('2024-01-06 10:05:00 UTC')) }

          let(:parameters) {
            {
              "carrier" => "S7",
              "origin_iata"  => "UUS",
              "destination_iata" => "DME",
              "departure_from" => "2024-01-01",
              "departure_to" => "2024-01-07"
            }
          }

          let(:response) {
            [
              {
                "origin_iata" => "UUS",
                "destination_iata" => "DME",
                "departure_time" => "2024-01-04T05:20:00.000Z",
                "arrival_time" => "2024-01-06T10:05:00.000Z",
                "segments" => [
                  {
                    "carrier" => "S7",
                    "segment_number" => "6204",
                    "origin_iata" => "UUS",
                    "destination_iata" => "VVO",
                    "std" => "2024-01-04T05:20:00.000Z",
                    "sta" => "2024-01-04T07:15:00.000Z"
                  },
                  {
                    "carrier" => "S7",
                    "segment_number" => "5202",
                    "origin_iata" => "VVO",
                    "destination_iata" => "OVB",
                    "std" => "2024-01-04T20:10:00.000Z",
                    "sta" => "2024-01-06T02:15:00.000Z"
                  },
                  {
                    "carrier" => "S7",
                    "segment_number" => "2508",
                    "origin_iata" => "OVB",
                    "destination_iata" => "DME",
                    "std" => "2024-01-06T05:35:00.000Z",
                    "sta" => "2024-01-06T10:05:00.000Z"
                  }
                ]
              }
            ]
          }

          it 'return available routes' do
            expect(subject).to eq response
          end
        end

        context 'segment with less than 8 hour min_connection_time' do
          subject { described_class.run!(**parameters) }

          let!(:permitted_route) { create(:permitted_route, carrier: 'S7', origin_iata: 'UUS', destination_iata: 'DME', direct: true, transfer_iata_codes: %w[VVOOVB]) }
          let!(:segment1) { create(:segment, airline: 'S7', segment_number: '6202', origin_iata: 'UUS', destination_iata: 'VVO', std: Time.parse('2024-01-05 11:05:00 UTC'), sta: Time.parse('2024-01-05 12:55:00')) }
          let!(:segment12) { create(:segment, airline: 'S7', segment_number: '5204', origin_iata: 'VVO', destination_iata: 'OVB', std: Time.parse('2024-01-05 20:55:00 UTC'), sta: Time.parse('2024-01-06 02:15:00 UTC')) }
          let!(:segment2) { create(:segment, airline: 'S7', segment_number: '2502', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-06 23:20:00 UTC'), sta: Time.parse('2024-01-07 03:55:00 UTC')) }

          let(:parameters) {
            {
              "carrier" => "S7",
              "origin_iata"  => "UUS",
              "destination_iata" => "DME",
              "departure_from" => "2024-01-01",
              "departure_to" => "2024-01-07"
            }
          }

          let(:response) {
            []
          }

          it 'return available routes' do
            expect(subject).to eq response
          end
        end

        context 'segment with more than 48 hours max_connection_time' do
          subject { described_class.run!(**parameters) }

          let!(:permitted_route) { create(:permitted_route, carrier: 'S7', origin_iata: 'UUS', destination_iata: 'DME', direct: true, transfer_iata_codes: %w[VVOOVB]) }
          let!(:segment1) { create(:segment, airline: 'S7', segment_number: '6204', origin_iata: 'UUS', destination_iata: 'VVO', std: Time.parse('2024-01-01 07:30:00 UTC'), sta: Time.parse('2024-01-01 09:25:00')) }
          let!(:segment12) { create(:segment, airline: 'S7', segment_number: '5202', origin_iata: 'VVO', destination_iata: 'OVB', std: Time.parse('2024-01-01 20:05:00 UTC'), sta: Time.parse('2024-01-07 02:15:00 UTC')) }
          let!(:segment2) { create(:segment, airline: 'S7', segment_number: '2502', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-06 23:20:00 UTC'), sta: Time.parse('2024-01-07 03:55:00 UTC')) }

          let(:parameters) {
            {
              "carrier" => "S7",
              "origin_iata"  => "UUS",
              "destination_iata" => "DME",
              "departure_from" => "2024-01-01",
              "departure_to" => "2024-01-07"
            }
          }

          let(:response) {
            []
          }

          it 'return available routes' do
            expect(subject).to eq response
          end
        end
      end

      describe 'two simple segments' do
        subject { described_class.run!(**parameters) }

        let!(:permitted_route) { create(:permitted_route, carrier: 'S7', origin_iata: 'UUS', destination_iata: 'DME', direct: true, transfer_iata_codes: %w[OVB]) }
        let!(:segment4) { create(:segment, airline: 'S7', segment_number: '2502', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-03 23:20:00 UTC'), sta: Time.parse('2024-01-04 03:55:00 UTC')) }
        let!(:segment3) { create(:segment, airline: 'S7', segment_number: '5258', origin_iata: 'UUS', destination_iata: 'OVB', std: Time.parse('2024-01-02 22:45:00 UTC'), sta: Time.parse('2024-01-03 05:00:00 UTC')) }
        let!(:segment2) { create(:segment, airline: 'S7', segment_number: '2508', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-02 05:35:00 UTC'), sta: Time.parse('2024-01-02 10:05:00 UTC')) }
        let!(:segment1) { create(:segment, airline: 'S7', segment_number: '5258', origin_iata: 'UUS', destination_iata: 'OVB', std: Time.parse('2024-01-01 22:45:00 UTC'), sta: Time.parse('2024-01-02 05:00:00 UTC')) }

        let(:parameters) {
          {
            "carrier" => "S7",
            "origin_iata"  => "UUS",
            "destination_iata" => "DME",
            "departure_from" => "2024-01-01",
            "departure_to" => "2024-01-07"
          }
        }

        let(:response) {
          [
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-01T22:45:00.000Z",
              "arrival_time" => "2024-01-02T10:05:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "5258",
                  "origin_iata" => "UUS",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-01T22:45:00.000Z",
                  "sta" => "2024-01-02T05:00:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2508",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-02T05:35:00.000Z",
                  "sta" => "2024-01-02T10:05:00.000Z"
                }
              ]
            },
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-01T22:45:00.000Z",
              "arrival_time" => "2024-01-04T03:55:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "5258",
                  "origin_iata" => "UUS",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-01T22:45:00.000Z",
                  "sta" => "2024-01-02T05:00:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2502",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-03T23:20:00.000Z",
                  "sta" => "2024-01-04T03:55:00.000Z"
                }
              ]
            },
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-02T22:45:00.000Z",
              "arrival_time" => "2024-01-04T03:55:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "5258",
                  "origin_iata" => "UUS",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-02T22:45:00.000Z",
                  "sta" => "2024-01-03T05:00:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2502",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-03T23:20:00.000Z",
                  "sta" => "2024-01-04T03:55:00.000Z"
                }
              ]
            }
          ]
        }

        it 'return available routes' do
          expect(subject).to eq response
        end
      end

      describe 'two connection segments' do
        subject { described_class.run!(**parameters) }

        let!(:permitted_route) { create(:permitted_route, carrier: 'S7', origin_iata: 'UUS', destination_iata: 'DME', direct: true, transfer_iata_codes: %w[VVOOVB]) }
        let!(:segment1) { create(:segment, airline: 'S7', segment_number: '6204', origin_iata: 'UUS', destination_iata: 'VVO', std: Time.parse('2024-01-01 05:20:00 UTC'), sta: Time.parse('2024-01-01 07:15:00 UTC')) }
        let!(:segment12) { create(:segment, airline: 'S7', segment_number: '5202', origin_iata: 'VVO', destination_iata: 'OVB', std: Time.parse('2024-01-01 20:10:00 UTC'), sta: Time.parse('2024-01-03 02:15:00 UTC')) }
        let!(:segment2) { create(:segment, airline: 'S7', segment_number: '2508', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-03 05:35:00 UTC'), sta: Time.parse('2024-01-03 10:05:00 UTC')) }
        let!(:segment3) { create(:segment, airline: 'S7', segment_number: '6202', origin_iata: 'UUS', destination_iata: 'VVO', std: Time.parse('2024-01-03 11:05:00 UTC'), sta: Time.parse('2024-01-03 12:55:00 UTC')) }
        let!(:segment34) { create(:segment, airline: 'S7', segment_number: '5202', origin_iata: 'VVO', destination_iata: 'OVB', std: Time.parse('2024-01-03 20:05:00 UTC'), sta: Time.parse('2024-01-05 02:15:00 UTC')) }
        let!(:segment4) { create(:segment, airline: 'S7', segment_number: '2502', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-05 23:20:00 UTC'), sta: Time.parse('2024-01-06 03:55:00 UTC')) }

        let(:parameters) {
          {
            "carrier" => "S7",
            "origin_iata"  => "UUS",
            "destination_iata" => "DME",
            "departure_from" => "2024-01-01",
            "departure_to" => "2024-01-07"
          }
        }

        let(:response) {
          [
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-01T05:20:00.000Z",
              "arrival_time" => "2024-01-03T10:05:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "6204",
                  "origin_iata" => "UUS",
                  "destination_iata" => "VVO",
                  "std" => "2024-01-01T05:20:00.000Z",
                  "sta" => "2024-01-01T07:15:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "5202",
                  "origin_iata" => "VVO",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-01T20:10:00.000Z",
                  "sta" => "2024-01-03T02:15:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2508",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-03T05:35:00.000Z",
                  "sta" => "2024-01-03T10:05:00.000Z"
                }
              ]
            },
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-01T05:20:00.000Z",
              "arrival_time" => "2024-01-06T03:55:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "6204",
                  "origin_iata" => "UUS",
                  "destination_iata" => "VVO",
                  "std" => "2024-01-01T05:20:00.000Z",
                  "sta" => "2024-01-01T07:15:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "5202",
                  "origin_iata" => "VVO",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-01T20:10:00.000Z",
                  "sta" => "2024-01-03T02:15:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2502",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-05T23:20:00.000Z",
                  "sta" => "2024-01-06T03:55:00.000Z"
                }
              ]
            },
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-01T05:20:00.000Z",
              "arrival_time" => "2024-01-06T03:55:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "6204",
                  "origin_iata" => "UUS",
                  "destination_iata" => "VVO",
                  "std" => "2024-01-01T05:20:00.000Z",
                  "sta" => "2024-01-01T07:15:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "5202",
                  "origin_iata" => "VVO",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-03T20:05:00.000Z",
                  "sta" => "2024-01-05T02:15:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2502",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-05T23:20:00.000Z",
                  "sta" => "2024-01-06T03:55:00.000Z"
                }
              ]
            },
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-03T11:05:00.000Z",
              "arrival_time" => "2024-01-06T03:55:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "6202",
                  "origin_iata" => "UUS",
                  "destination_iata" => "VVO",
                  "std" => "2024-01-03T11:05:00.000Z",
                  "sta" => "2024-01-03T12:55:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "5202",
                  "origin_iata" => "VVO",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-03T20:05:00.000Z",
                  "sta" => "2024-01-05T02:15:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2502",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-05T23:20:00.000Z",
                  "sta" => "2024-01-06T03:55:00.000Z"
                }
              ]
            }
          ]
        }

        it 'return available routes' do
          expect(subject).to eq response
        end
      end
    end

    describe 'for several routes' do
      describe 'simple segments' do
        subject { described_class.run!(**parameters) }

        let!(:permitted_route) { create(:permitted_route, carrier: 'S7', origin_iata: 'UUS', destination_iata: 'DME', direct: true, transfer_iata_codes: %w[OVB IKT]) }
        let!(:segment1) { create(:segment, airline: 'S7', segment_number: '5258', origin_iata: 'UUS', destination_iata: 'OVB', std: Time.parse('2024-01-01 22:45:00 UTC'), sta: Time.parse('2024-01-02 05:00:00 UTC')) }
        let!(:segment2) { create(:segment, airline: 'S7', segment_number: '2508', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-02 05:35:00 UTC'), sta: Time.parse('2024-01-02 10:05:00 UTC')) }
        let!(:segment3) { create(:segment, airline: 'S7', segment_number: '6384', origin_iata: 'UUS', destination_iata: 'IKT', std: Time.parse('2024-01-04 22:35:00 UTC'), sta: Time.parse('2024-01-05 02:55:00 UTC')) }
        let!(:segment4) { create(:segment, airline: 'S7', segment_number: '3020', origin_iata: 'IKT', destination_iata: 'DME', std: Time.parse('2024-01-05 04:05:00 UTC'), sta: Time.parse('2024-01-05 10:35:00 UTC')) }

        let(:parameters) {
          {
            "carrier" => "S7",
            "origin_iata"  => "UUS",
            "destination_iata" => "DME",
            "departure_from" => "2024-01-01",
            "departure_to" => "2024-01-07"
          }
        }

        let(:response) {
          [
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-01T22:45:00.000Z",
              "arrival_time" => "2024-01-02T10:05:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "5258",
                  "origin_iata" => "UUS",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-01T22:45:00.000Z",
                  "sta" => "2024-01-02T05:00:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2508",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-02T05:35:00.000Z",
                  "sta" => "2024-01-02T10:05:00.000Z"
                }
              ]
            },
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-04T22:35:00.000Z",
              "arrival_time" => "2024-01-05T10:35:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "6384",
                  "origin_iata" => "UUS",
                  "destination_iata" => "IKT",
                  "std" => "2024-01-04T22:35:00.000Z",
                  "sta" => "2024-01-05T02:55:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "3020",
                  "origin_iata" => "IKT",
                  "destination_iata" => "DME",
                  "std" => "2024-01-05T04:05:00.000Z",
                  "sta" => "2024-01-05T10:35:00.000Z"
                }
              ]
            }
          ]
        }

        it 'return available routes' do
          expect(subject).to eq response
        end
      end

      describe 'simple and connection segments' do
        subject { described_class.run!(**parameters) }

        let!(:permitted_route) { create(:permitted_route, carrier: 'S7', origin_iata: 'UUS', destination_iata: 'DME', direct: true, transfer_iata_codes: %w[OVB IKT VVOOVB]) }
        let!(:segment1) { create(:segment, airline: 'S7', segment_number: '5258', origin_iata: 'UUS', destination_iata: 'OVB', std: Time.parse('2024-01-01 22:45:00 UTC'), sta: Time.parse('2024-01-02 05:00:00 UTC')) }
        let!(:segment2) { create(:segment, airline: 'S7', segment_number: '2508', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-02 05:35:00 UTC'), sta: Time.parse('2024-01-02 10:05:00 UTC')) }
        let!(:segment3) { create(:segment, airline: 'S7', segment_number: '6384', origin_iata: 'UUS', destination_iata: 'IKT', std: Time.parse('2024-01-04 22:35:00 UTC'), sta: Time.parse('2024-01-05 02:55:00 UTC')) }
        let!(:segment4) { create(:segment, airline: 'S7', segment_number: '3020', origin_iata: 'IKT', destination_iata: 'DME', std: Time.parse('2024-01-05 04:05:00 UTC'), sta: Time.parse('2024-01-05 10:35:00 UTC')) }
        let!(:segment5) { create(:segment, airline: 'S7', segment_number: '6202', origin_iata: 'UUS', destination_iata: 'VVO', std: Time.parse('2024-01-06 11:05:00 UTC'), sta: Time.parse('2024-01-06 12:55:00 UTC')) }
        let!(:segment56) { create(:segment, airline: 'S7', segment_number: '5202', origin_iata: 'VVO', destination_iata: 'OVB', std: Time.parse('2024-01-06 20:05:00 UTC'), sta: Time.parse('2024-01-07 06:05:00 UTC')) }
        let!(:segment6) { create(:segment, airline: 'S7', segment_number: '2502', origin_iata: 'OVB', destination_iata: 'DME', std: Time.parse('2024-01-06 23:20:00 UTC'), sta: Time.parse('2024-01-07 03:55:00 UTC')) }

        let(:parameters) {
          {
            "carrier" => "S7",
            "origin_iata"  => "UUS",
            "destination_iata" => "DME",
            "departure_from" => "2024-01-01",
            "departure_to" => "2024-01-07"
          }
        }

        let(:response) {
          [
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-01T22:45:00.000Z",
              "arrival_time" => "2024-01-02T10:05:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "5258",
                  "origin_iata" => "UUS",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-01T22:45:00.000Z",
                  "sta" => "2024-01-02T05:00:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2508",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-02T05:35:00.000Z",
                  "sta" => "2024-01-02T10:05:00.000Z"
                }
              ]
            },
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-01T22:45:00.000Z",
              "arrival_time" => "2024-01-07T03:55:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "5258",
                  "origin_iata" => "UUS",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-01T22:45:00.000Z",
                  "sta" => "2024-01-02T05:00:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2502",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-06T23:20:00.000Z",
                  "sta" => "2024-01-07T03:55:00.000Z"
                }
              ]
            },
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-04T22:35:00.000Z",
              "arrival_time" => "2024-01-05T10:35:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "6384",
                  "origin_iata" => "UUS",
                  "destination_iata" => "IKT",
                  "std" => "2024-01-04T22:35:00.000Z",
                  "sta" => "2024-01-05T02:55:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "3020",
                  "origin_iata" => "IKT",
                  "destination_iata" => "DME",
                  "std" => "2024-01-05T04:05:00.000Z",
                  "sta" => "2024-01-05T10:35:00.000Z"
                }
              ]
            },
            {
              "origin_iata" => "UUS",
              "destination_iata" => "DME",
              "departure_time" => "2024-01-06T11:05:00.000Z",
              "arrival_time" => "2024-01-07T03:55:00.000Z",
              "segments" => [
                {
                  "carrier" => "S7",
                  "segment_number" => "6202",
                  "origin_iata" => "UUS",
                  "destination_iata" => "VVO",
                  "std" => "2024-01-06T11:05:00.000Z",
                  "sta" => "2024-01-06T12:55:00.000Z"
                },
                {
                  "carrier" => "S7", 
                  "segment_number" => "5202",
                  "origin_iata" => "VVO",
                  "destination_iata" => "OVB",
                  "std" => "2024-01-06T20:05:00.000Z",
                  "sta" => "2024-01-07T06:05:00.000Z"
                },
                {
                  "carrier" => "S7",
                  "segment_number" => "2502",
                  "origin_iata" => "OVB",
                  "destination_iata" => "DME",
                  "std" => "2024-01-06T23:20:00.000Z",
                  "sta" => "2024-01-07T03:55:00.000Z"
                }
              ]
            }
          ]
        }

        it 'return available routes' do
          expect(subject).to eq response
        end
      end
    end
  end
end
