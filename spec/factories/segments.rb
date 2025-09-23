FactoryBot.define do
  factory :segment do
    airline { 'S7' }
    sequence(:segment_number) { |n| "%04d" % n }
    origin_iata { 'UUS' }
    destination_iata { 'DME' }
    std { Time.zone.parse('2024-01-01 10:00:00 UTC') }
    sta { Time.zone.parse('2024-01-01 14:00:00 UTC') }

    trait :with_transfer do
      origin_iata { 'UUS' }
      destination_iata { 'OVB' }
      std { Time.zone.parse('2024-01-01 10:00:00 UTC') }
      sta { Time.zone.parse('2024-01-01 12:00:00 UTC') }
    end

    trait :from_uus_to_ovb do
      origin_iata { 'UUS' }
      destination_iata { 'OVB' }
      std { Time.zone.parse('2024-01-02 10:00:00 UTC') }
      sta { Time.zone.parse('2024-01-02 12:00:00 UTC') }
    end

    trait :from_ovb_to_dme do
      origin_iata { 'OVB' }
      destination_iata { 'DME' }
      std { Time.zone.parse('2024-01-02 20:00:00 UTC') }
      sta { Time.zone.parse('2024-01-02 22:00:00 UTC') }
    end

    trait :invalid_connection do
      origin_iata { 'OVB' }
      destination_iata { 'DME' }
      std { Time.zone.parse('2024-01-02 13:00:00 UTC') }
      sta { Time.zone.parse('2024-01-02 15:00:00 UTC') }
    end

  end
end