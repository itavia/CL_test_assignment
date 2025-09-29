# Константы времени пересадок
MIN_CONNECTION_TIME = ENV.fetch('MIN_CONNECTION_TIME', 480).to_i # минимальное время для пересадки, мин (8 часов)
MAX_CONNECTION_TIME = ENV.fetch('MAX_CONNECTION_TIME', 2880).to_i # максимальное время ожидания, мин (48 часов)
