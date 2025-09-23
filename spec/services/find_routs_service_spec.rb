# frozen_string_literal: true

require 'rails_helper'

RSpec.describe FindRoutsService do
  let(:carrier) { 'S7' }
  let(:origin_iata) { 'UUS' }
  let(:destination_iata) { 'DME' }
  let(:departure_from) { '2024-01-01' }
  let(:departure_to) { '2024-01-07' }
  
  let(:params) do
    {
      'carrier' => carrier,
      'origin_iata' => origin_iata,
      'destination_iata' => destination_iata,
      'departure_from' => departure_from,
      'departure_to' => departure_to
    }
  end

  let(:permitted_route) do
    instance_double(
      'PermittedRoute',
      carrier: carrier,
      origin_iata: origin_iata,
      destination_iata: destination_iata,
      direct: true,
      transfer_iata_codes: ['OVB', 'KHV', 'VVOOVB']
    )
  end

  let(:service) { described_class.new }

  describe '#call' do
    context 'when permitted route has direct flights' do
      let(:direct_segment) do
        instance_double(
          'Segment',
          airline: carrier,
          segment_number: '1234',
          origin_iata: origin_iata,
          destination_iata: destination_iata,
          std: Time.zone.parse('2024-01-02 10:00:00 UTC'),
          sta: Time.zone.parse('2024-01-02 14:00:00 UTC')
        )
      end

      before do
        allow(service).to receive(:collect_all_airports).and_return([origin_iata, destination_iata])
        allow(service).to receive(:load_all_segments).and_return([direct_segment])
        allow(service).to receive(:group_segments_by_route).and_return({
          [origin_iata, destination_iata] => [direct_segment]
        })
        allow(service).to receive(:find_all_routes).and_return([[direct_segment]])
      end

      it 'returns routes with direct flight' do
        result = service.call(permitted_route, params)
        
        expect(result).to eq([[direct_segment]])
      end
    end

    context 'when no segments found' do
      before do
        allow(service).to receive(:collect_all_airports).and_return([origin_iata, destination_iata])
        allow(service).to receive(:load_all_segments).and_return([])
        allow(service).to receive(:group_segments_by_route).and_return({})
        allow(service).to receive(:find_all_routes).and_return([])
      end

      it 'returns empty array' do
        result = service.call(permitted_route, params)
        
        expect(result).to eq([])
      end
    end
  end

  describe '#flight_chains' do
    context 'when permitted route has direct flights and transfers' do
      it 'returns all flight chains including direct route' do
        service.instance_variable_set(:@permitted_routes, permitted_route)
        
        chains = service.send(:flight_chains)
        
        expect(chains).to include([origin_iata, destination_iata])
        expect(chains).to include([origin_iata, 'OVB', destination_iata])
        expect(chains).to include([origin_iata, 'KHV', destination_iata])
        expect(chains).to include([origin_iata, 'VVO', 'OVB', destination_iata])
      end
    end

    context 'when permitted route has only direct flights' do
      let(:direct_only_route) do
        instance_double(
          'PermittedRoute',
          direct: true,
          transfer_iata_codes: [],
          origin_iata: origin_iata,
          destination_iata: destination_iata
        )
      end

      it 'returns only direct route chain' do
        service.instance_variable_set(:@permitted_routes, direct_only_route)
        
        chains = service.send(:flight_chains)
        
        expect(chains).to eq([[origin_iata, destination_iata]])
      end
    end

    context 'when permitted route has only transfers' do
      let(:transfer_only_route) do
        instance_double(
          'PermittedRoute',
          direct: false,
          transfer_iata_codes: ['OVB'],
          origin_iata: origin_iata,
          destination_iata: destination_iata
        )
      end

      it 'returns only transfer chains' do
        service.instance_variable_set(:@permitted_routes, transfer_only_route)
        
        chains = service.send(:flight_chains)
        
        expect(chains).to eq([[origin_iata, 'OVB', destination_iata]])
        expect(chains).not_to include([origin_iata, destination_iata])
      end
    end
  end

  describe '#parse_transfer_chain' do
    it 'parses simple transfer code' do
      result = service.send(:parse_transfer_chain, 'OVB')
      expect(result).to eq(['OVB'])
    end

    it 'parses complex transfer code with multiple airports' do
      result = service.send(:parse_transfer_chain, 'VVOOVB')
      expect(result).to eq(['VVO', 'OVB'])
    end

    it 'returns empty array for blank transfer code' do
      result = service.send(:parse_transfer_chain, '')
      expect(result).to eq([])
      
      result = service.send(:parse_transfer_chain, nil)
      expect(result).to eq([])
    end
  end

  describe '#load_all_segments' do
    let(:airports) { [origin_iata, destination_iata, 'OVB', 'KHV'] }
    let(:segments_scope) { double('SegmentScope') }

    before do
      service.instance_variable_set(:@params, params)
      service.instance_variable_set(:@departure_from, Time.zone.parse(departure_from).beginning_of_day)
      service.instance_variable_set(:@departure_to, Time.zone.parse(departure_to).end_of_day)
      
      allow(Segment).to receive(:by_carrier).with(carrier).and_return(segments_scope)
      allow(segments_scope).to receive(:by_route).with(airports, airports).and_return(segments_scope)
      allow(segments_scope).to receive(:departing_between).and_return(segments_scope)
      allow(segments_scope).to receive(:order).with(:origin_iata, :std).and_return(segments_scope)
      allow(segments_scope).to receive(:to_a).and_return([])
    end

    it 'calls Segment scopes with correct parameters' do
      expect(Segment).to receive(:by_carrier).with(carrier)
      expect(segments_scope).to receive(:by_route).with(airports, airports)
      expect(segments_scope).to receive(:departing_between).with(
        Time.zone.parse(departure_from).beginning_of_day,
        Time.zone.parse(departure_to).end_of_day
      )
      
      service.send(:load_all_segments, airports)
    end
  end

  describe '#valid_connection?' do
    let(:first_segment) do
      instance_double(
        'Segment',
        std: Time.zone.parse('2024-01-02 10:00:00 UTC'),
        sta: Time.zone.parse('2024-01-02 12:00:00 UTC')
      )
    end

    let(:valid_connection_segment) do
      instance_double(
        'Segment',
        std: Time.zone.parse('2024-01-02 20:00:00 UTC')
      )
    end

    let(:invalid_connection_segment) do
      instance_double(
        'Segment', 
        std: Time.zone.parse('2024-01-02 13:00:00 UTC')
      )
    end

    before do
      service.instance_variable_set(:@departure_from, Time.zone.parse('2024-01-01 00:00:00 UTC'))
      service.instance_variable_set(:@departure_to, Time.zone.parse('2024-01-07 23:59:59 UTC'))
    end

    context 'when current_route is empty (first segment)' do
      it 'returns true for segment within departure range' do
        result = service.send(:valid_connection?, [], first_segment)
        expect(result).to be true
      end

      it 'returns false for segment before departure range' do
        early_segment = instance_double('Segment', std: Time.zone.parse('2023-12-31 23:00:00 UTC'))
        result = service.send(:valid_connection?, [], early_segment)
        expect(result).to be false
      end

      it 'returns false for segment after departure range' do
        late_segment = instance_double('Segment', std: Time.zone.parse('2024-01-08 01:00:00 UTC'))
        result = service.send(:valid_connection?, [], late_segment)
        expect(result).to be false
      end
    end

    context 'when current_route has segments (connection)' do
      let(:current_route) { [first_segment] }

      it 'returns true for valid connection time' do
        result = service.send(:valid_connection?, current_route, valid_connection_segment)
        expect(result).to be true
      end

      it 'returns false for connection time less than MIN_CONNECTION_TIME' do
        result = service.send(:valid_connection?, current_route, invalid_connection_segment)
        expect(result).to be false
      end

      it 'returns false for connection time more than MAX_CONNECTION_TIME' do
        very_late_segment = instance_double(
          'Segment', 
          std: Time.zone.parse('2024-01-04 12:01:00 UTC')
        )
        result = service.send(:valid_connection?, current_route, very_late_segment)
        expect(result).to be false
      end
    end
  end

  describe '#find_routes_for_chain' do
    let(:airport_chain) { [origin_iata, 'OVB', destination_iata] }
    let(:segments_by_route) { {} }

    let(:first_segment) do
      instance_double(
        'Segment',
        airline: carrier,
        origin_iata: origin_iata,
        destination_iata: 'OVB',
        std: Time.zone.parse('2024-01-02 10:00:00 UTC'),
        sta: Time.zone.parse('2024-01-02 12:00:00 UTC')
      )
    end

    let(:second_segment) do
      instance_double(
        'Segment',
        airline: carrier,
        origin_iata: 'OVB',
        destination_iata: destination_iata,
        std: Time.zone.parse('2024-01-02 20:00:00 UTC'),
        sta: Time.zone.parse('2024-01-02 22:00:00 UTC')
      )
    end

    before do
      service.instance_variable_set(:@params, params)
      service.instance_variable_set(:@departure_from, Time.zone.parse(departure_from).beginning_of_day)
      service.instance_variable_set(:@departure_to, Time.zone.parse(departure_to).end_of_day)
    end

    context 'when valid chain exists' do
      before do
        segments_by_route[[origin_iata, 'OVB']] = [first_segment]
        segments_by_route[['OVB', destination_iata]] = [second_segment]
      end

      it 'finds complete route' do
        routes = service.send(:find_routes_for_chain, airport_chain, segments_by_route)
        
        expect(routes.size).to eq(1)
        expect(routes.first).to eq([first_segment, second_segment])
      end
    end

    context 'when no segments for part of chain' do
      before do
        segments_by_route[[origin_iata, 'OVB']] = [first_segment]
        segments_by_route[['OVB', destination_iata]] = [] 
      end

      it 'returns empty array' do
        routes = service.send(:find_routes_for_chain, airport_chain, segments_by_route)
        expect(routes).to eq([])
      end
    end

    context 'when connection time is invalid' do
      let(:invalid_second_segment) do
        instance_double(
          'Segment',
          airline: carrier,
          origin_iata: 'OVB',
          destination_iata: destination_iata,
          std: Time.zone.parse('2024-01-02 13:00:00 UTC'),
          sta: Time.zone.parse('2024-01-02 15:00:00 UTC')
        )
      end

      before do
        segments_by_route[[origin_iata, 'OVB']] = [first_segment]
        segments_by_route[['OVB', destination_iata]] = [invalid_second_segment]
      end

      it 'does not include route with invalid connection' do
        routes = service.send(:find_routes_for_chain, airport_chain, segments_by_route)
        expect(routes).to eq([])
      end
    end
  end
end