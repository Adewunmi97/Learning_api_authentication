require 'httparty'

class MapApiClient
  include HTTParty
  base_uri 'https://api.example.com'

  API_KEY = ENV['MAP_API_KEY_H'] || 'httparty_map_key_here'

  def initialize
    unless API_KEY && API_KEY != 'httparty_map_key_here'
      puts "Please set the MAP_API_KEY_H environment variable or replace the placeholder."
      exit
    end
  end

  def geocode_address(address)
    options = {
      query: {
        address: address,
        api_key: API_KEY # API key as a query parameter
      },
      headers: {
        'Accept' => 'application/json'
      }
    }
    self.class.get('/maps/geocode', options)
  end
end

client = MapApiClient.new
response = client.geocode_address('1 Infinite Loop, Cupertino, CA')

if response.success?
  puts "Success! Status Code: #{response.code}"
  puts "Geocoding Data: #{response.parsed_response}"
else
  puts "Error: #{response.code} #{response.message}"
  puts "Response body: #{response.body}"
end