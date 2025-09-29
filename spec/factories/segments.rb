FactoryBot.define do
  factory :segment do
    sequence(:id)

    airline { 'S7' }
    segment_number { '0321' }
    origin_iata { 'UUS' }
    destination_iata { 'DME' }
    std { Time.new(2024, 1, 1, 5, 45, 0) }
    sta { Time.new(2024, 1, 2, 18, 5, 0) }
  end
end
