# Planinarski rejting: "karakter" koji korisnik dobija na osnovu kilometara
# predjenih na rutama SNIMLJENIM TRACKINGOM (rucno unete i GPX rute se ne racunaju).
#
# Svaki nivo vazi do svoje gornje granice (ukljucivo): 10 km je jos "Puz avanturista",
# 10.01 km je vec "Kornjaca sa rancem". Poslednji nivo nema granicu.
class HikerRating
  LEVELS = [
    { key: "lenjivac", name: "Lenjivac sa kauča",       max_km: 0 },
    { key: "puz",      name: "Puž avanturista",         max_km: 10 },
    { key: "kornjaca", name: "Kornjača sa rancem",      max_km: 50 },
    { key: "veverica", name: "Veverica planinar",       max_km: 100 },
    { key: "pika",     name: "Alpska pika",             max_km: 200 },
    { key: "divokoza", name: "Divokoza na kofeinu",     max_km: 500 },
    { key: "vuk",      name: "Vuk samotnjak sa vrhova", max_km: 1000 },
    { key: "orao",     name: "Orao iznad oblaka",       max_km: nil },
  ].freeze

  # Vraca hash spreman za JSON, npr. za 34.5 km:
  # { level: 2, key: "kornjaca", name: "Kornjača sa rancem", km: 34.5,
  #   next_key: "veverica", next_name: "Veverica planinar", km_to_next: 15.5, progress: 0.613 }
  def self.for_km(km)
    km = [km.to_f, 0.0].max.round(2)
    index = LEVELS.index { |l| l[:max_km].nil? || km <= l[:max_km] }
    level = LEVELS[index]
    next_level = LEVELS[index + 1]
    floor = index.zero? ? 0.0 : LEVELS[index - 1][:max_km].to_f
    ceiling = level[:max_km]

    progress =
      if ceiling.nil? then 1.0
      elsif ceiling <= floor then 0.0
      else ((km - floor) / (ceiling - floor)).clamp(0.0, 1.0).round(3)
      end

    {
      level: index,
      key: level[:key],
      name: level[:name],
      km: km,
      next_key: next_level&.dig(:key),
      next_name: next_level&.dig(:name),
      km_to_next: ceiling.nil? ? nil : [(ceiling - km).round(2), 0.0].max,
      progress: progress,
    }
  end
end
