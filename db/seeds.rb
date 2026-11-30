# The example catalogue. Fixed and deterministic: a new database, or one
# after `gmake reset`, always starts from this data, so e2e runs reset first.
# Safe to run again: it updates names, species and prices, but sets stock only on a new
# pet. Resetting stock while keeping the orders would sell a pet twice;
# `gmake reset` starts over.
#
# Stock is chosen to exercise boundaries: a pet with stock 1 (sells out on one
# checkout), one with stock 0 (never addable), and plenty of the rest.
catalogue = [
  # sku,       name,               species,  price_cents, stock
  ["DOG-001", "Biscuit",          "dog",     45_000,      3],
  ["DOG-002", "Pepper",           "dog",     52_500,      1],
  ["CAT-001", "Miso",             "cat",     30_000,      5],
  ["CAT-002", "Juniper",          "cat",     27_500,      0],
  ["BRD-001", "Kiwi",             "bird",     8_999,     12],
  ["BRD-002", "Sunny",            "bird",    12_050,      4],
  ["FSH-001", "Bubbles",          "fish",       499,     50],
  ["FSH-002", "Captain Fin",      "fish",     1_250,     20],
  ["RPT-001", "Basil",            "reptile", 18_000,      2],
  ["RBT-001", "Clover",           "rabbit",  15_000,      6]
].freeze

catalogue.each do |sku, name, species, price_cents, stock|
  pet = Pet.find_or_initialize_by(sku: sku)
  pet.stock = stock if pet.new_record?
  pet.update!(name: name, species: species, price_cents: price_cents)
end

puts "seeded #{Pet.count} pets (#{Pet.sum(:stock)} in stock)"
