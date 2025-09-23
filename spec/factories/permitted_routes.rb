FactoryBot.define do
  factory :permitted_route do
    carrier { 'S7' }
    origin_iata { 'UUS' }
    destination_iata { 'DME' }
    direct { true }
    transfer_iata_codes { [] }

    trait :with_transfers do
      direct { false }
      transfer_iata_codes { ['OVB', 'KHV'] }
    end

    trait :with_transfers do
      direct { false }
      transfer_iata_codes { ['OVB', 'KHV', 'VVOOVB'] }
    end

    trait :direct_only do
      direct { true }
      transfer_iata_codes { [] }
    end

    trait :transfers_only do
      direct { false }
      transfer_iata_codes { ['OVB'] }
    end
  end
end