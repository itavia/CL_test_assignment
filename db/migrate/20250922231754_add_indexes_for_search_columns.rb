# мне кажется индексы нам тут не помешают,
# в рамках тестового повлияет не сильно,
# но если мы планируем много читать, то пожертвовать скоростью в записи можно
class AddIndexesForSearchColumns < ActiveRecord::Migration[8.0]
  def change
    add_index :segments, :airline
    add_index :segments, :origin_iata
    add_index :segments, :destination_iata
    add_index :segments, :std
    add_index :segments, :sta
    add_index :permitted_routes, :carrier
    add_index :permitted_routes, :origin_iata
    add_index :permitted_routes, :destination_iata
  end
end
