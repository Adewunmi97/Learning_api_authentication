require 'net/http'
require 'uri'
require 'json'

API_KEY = ENV['MAP_API_KEY'] || 'your_secret_map_api_key_here'

unless API_KEY && API_KEY != 'your_secret_map_api_key_here'
  puts "Please set the MAP_API_KEY environment variable or replace the placeholder."
  exit
end

# Define base URI, then add query parameters
base_uri = URI('https://api.example.com/maps/geocode') # Hypothetical map geocoding API

# Construct query parameters
query_params = {
  address: '1600 Amphitheatre Parkway, Mountain View, CA',
  api_key: API_KEY # API key as a query parameter
}

# Encode query parameters and append to URI
base_uri.query = URI.encode_www_form(query_params)

# Create a new HTTP GET request
request = Net::HTTP::Get.new(base_uri)
request['Accept'] = 'application/json'

# Configure Net::HTTP for SSL/TLS
http = Net::HTTP.new(base_uri.host, base_uri.port)
http.use_ssl = true

# Make the request
response = http.request(request)

# Handle the response
case response
when Net::HTTPSuccess
  puts "Success! Status Code: #{response.code}"
  data = JSON.parse(response.body)
  puts "Geocoding Data: #{data}"
when Net::HTTPUnauthorized
  puts "Error: Unauthorized (401). Check your API key."
when Net::HTTPForbidden
  puts "Error: Forbidden (403). Access denied."
else
  puts "Error: #{response.code} #{response.message}"
  puts "Response body: #{response.body}"
end