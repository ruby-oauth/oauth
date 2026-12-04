# frozen_string_literal: true

require "oauth"

setup do
  @raw_values = [
    "https://api.example.com/v1/statuses/update.json?include_entities=true",
    "Hello, World! OAuth 1.0a RFC-3986 encoding + spaces & symbols = 100%",
    "oauth_consumer_key=xvz1evFS4wEEPTGEFPHBog&oauth_nonce=kYjzVBB8Y0ZFabxSWbWovY3uYSQ2pTgmZeNu2VS4cg"
  ].freeze
  @encoded_values = @raw_values.map { |v| OAuth::Helper.escape(v) }.freeze
  @query_string = "oauth_consumer_key=dpf43f3p2l4k3l03&oauth_nonce=kllo9940pd9333jh&oauth_signature_method=HMAC-SHA1&oauth_timestamp=1191242096&oauth_token=nnch734d00sl2jdk&oauth_version=1.0&size=original&file=vacation.jpg"
end

duel "helper: escape and unescape RFC 3986 values" do
  @raw_values.each { |v| OAuth::Helper.escape(v) }
  @encoded_values.each { |v| OAuth::Helper.unescape(v) }
end

duel "helper: parse_query on OAuth 1.0 parameter string" do
  OAuth::Helper.parse_query(@query_string)
end
