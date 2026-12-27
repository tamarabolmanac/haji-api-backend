require "test_helper"

class HikerRatingTest < ActiveSupport::TestCase
  test "nivoi na granicama" do
    {
      0 => "lenjivac", 0.4 => "puz", 10 => "puz", 10.01 => "kornjaca",
      50 => "kornjaca", 100 => "veverica", 150 => "pika", 200 => "pika",
      200.5 => "divokoza", 500 => "divokoza", 501 => "vuk",
      1000 => "vuk", 1000.01 => "orao", 5000 => "orao"
    }.each do |km, key|
      assert_equal key, HikerRating.for_km(km)[:key], "#{km} km"
    end
  end

  test "napredak i kilometri do sledeceg nivoa" do
    r = HikerRating.for_km(34.5)
    assert_equal "Kornjača sa rancem", r[:name]
    assert_equal "Veverica planinar", r[:next_name]
    assert_equal 15.5, r[:km_to_next]
    assert_in_delta 0.613, r[:progress], 0.001
  end

  test "poslednji nivo nema sledeci" do
    r = HikerRating.for_km(2000)
    assert_nil r[:next_key]
    assert_nil r[:km_to_next]
    assert_equal 1.0, r[:progress]
  end

  test "negativni kilometri se tretiraju kao nula" do
    assert_equal "lenjivac", HikerRating.for_km(-5)[:key]
  end
end
