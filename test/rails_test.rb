require "test_helper"

class RailsTest < ActionDispatch::IntegrationTest
  def app = ShopApplication

  setup do
    Rails.cache.clear
    Shiplico::Rails.reset!
    @calls = []
  end

  test "the client uses the configuration" do
    stub_request(:get, "#{Shiplico::Client::API_URL}/orders").to_return(body: '{"member":[],"totalItems":0}')

    Shiplico::Rails.client.orders.list

    assert_requested(:get, "#{Shiplico::Client::API_URL}/orders",
                     headers: { "Authorization" => "Bearer shiplico_test", "Accept-Language" => "fr" })
    assert_same Shiplico::Rails.client, Shiplico::Rails.client
  end

  test "a message reaches the listeners once" do
    listen

    assert_equal 204, receive
    assert_equal 204, receive
    assert_equal [ "any label.created", "label 6A123" ], @calls

    receive(id: "msg_2", type: "ping")
    assert_equal "any ping", @calls.last
    assert_equal 3, @calls.size
  end

  test "a message comes back after a failure" do
    fails = true
    Shiplico::Rails.on("label.created") do |event|
      raise "The listener fails." if fails

      @calls << event.id
    end

    assert_equal 500, receive
    fails = false
    assert_equal 204, receive
    assert_equal [ "msg_1" ], @calls
  end

  test "a message refreshes the delivery modes" do
    api = stub_modes(modes("Express delivery"), modes("Tracked delivery"))

    assert_equal 990, Shiplico::Rails.delivery_modes.first.price_for(country: "DE", weight: 800)
    assert_equal "Express delivery", Shiplico::Rails.delivery_modes.first.name
    assert_requested api, times: 1

    assert_equal 204, receive(type: "delivery_modes.updated")
    assert_equal "Tracked delivery", Shiplico::Rails.delivery_modes.first.name
    assert_requested api, times: 2
  end

  test "the old modes stay when the API fails" do
    api = stub_modes({ status: 403, body: "{}" }, modes("Express delivery"), { status: 403, body: "{}" })

    assert_raises(Shiplico::Error) { Shiplico::Rails.delivery_modes }
    Shiplico::Rails.delivery_modes
    travel 1.day do
      2.times { assert_equal "Express delivery", Shiplico::Rails.delivery_modes.first.name }
    end
    assert_requested api, times: 3
  end

  test "a bad signature is refused" do
    listen

    assert_equal 401, receive(secret: "whsec_c2VjcmV0")
    assert_empty @calls
  end

  private

  def stub_modes(*answers) = stub_request(:get, "#{Shiplico::Client::API_URL}/delivery-modes").to_return(*answers)

  def modes(name)
    mode = { id: "1", name:, carrier: "ups", carrierName: "UPS", service: "ups_standard", currency: "EUR",
             prices: [ { country: "DE", maxWeight: 1000, amount: 990 } ] }

    { body: JSON.generate(member: [ mode ], totalItems: 1) }
  end

  def listen
    Shiplico::Rails.on { |event| @calls << "any #{event.type}" }
    Shiplico::Rails.on("label.created") { |event| @calls << "label #{event.data["trackingNumber"]}" }
  end

  def receive(id: "msg_1", type: "label.created", secret: SECRET)
    body = JSON.generate(type:, timestamp: "2026-12-25T09:30:00+00:00", data: { trackingNumber: "6A123" })
    time = Time.now.to_i
    key = secret.delete_prefix("whsec_").unpack1("m0")
    signature = [ OpenSSL::HMAC.digest("SHA256", key, "#{id}.#{time}.#{body}") ].pack("m0")

    post "/shiplico/webhook", params: body, headers: {
      "Content-Type" => "application/json",
      "Webhook-Id" => id,
      "Webhook-Timestamp" => time.to_s,
      "Webhook-Signature" => "v1,#{signature}"
    }
  end
end
