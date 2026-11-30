require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  test "seeding again keeps the stock and orders, and updates the catalogue details" do
    # The test database outlives a run; start without pets someone else seeded.
    CartItem.delete_all
    Pet.delete_all
    seed
    dog = Pet.find_by!(sku: "DOG-002")
    name, price_cents = dog.name, dog.price_cents
    assert_equal 1, dog.stock
    assert_equal 0, Pet.find_by!(sku: "CAT-002").stock

    cart = Cart.create!(token: "seeds-1")
    cart.add(dog, 1)
    order, = Order.place!(cart, "seeds-1")
    dog.reload.update!(name: "Old name", price_cents: 1)

    assert_no_difference -> { Pet.count } do
      seed
    end
    dog.reload
    assert_equal 0, dog.stock, "the only one was sold: seeding must not put it back"
    assert Order.exists?(order.id)
    assert_equal [name, price_cents], [dog.name, dog.price_cents]
  end

  private

  def seed = capture_io { Rails.application.load_seed }
end
