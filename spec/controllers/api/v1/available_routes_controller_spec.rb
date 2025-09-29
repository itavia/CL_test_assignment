require 'rails_helper'

describe Api::V1::AvailableRoutesController, type: :controller do
  describe '#index' do

    context 'simple segment' do
      let!(:permitted_route) { create(:permitted_route, carrier: 'S7', origin_iata: 'UUS', destination_iata: 'DME', direct: true, transfer_iata_codes: %w[OVB]) }
      let!(:segment1) { create(:segment, airline: 'S7', segment_number: '5258', origin_iata: 'UUS', destination_iata: 'OVB') }
      let!(:segment2) { create(:segment, airline: 'S7', segment_number: '2502', origin_iata: 'OVB', destination_iata: 'DME') }

      subject(:send_request) do
        get :index, params: {
          carrier: 'S7',
          origin_iata: 'UUS',
          destination_iata: 'DME',
          departure_from: '2024-01-01',
          departure_to: '2024-01-07',
        }
      end

      it 'return status 200' do
        expect(subject).to have_http_status :ok
      end

      it 'return not empty body' do
        expect(subject.body).to_not be_empty
      end
    end
  end
end
