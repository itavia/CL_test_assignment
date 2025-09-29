FactoryBot.define do
  factory :permitted_route do
    sequence(:id)

    carrier { 'S7' }
    origin_iata { 'UUS' }
    destination_iata { 'DME' }
    direct { true }
    transfer_iata_codes { %w[OVB KHV IKT VVOOVB] }
  end
end
