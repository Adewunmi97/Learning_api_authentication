require 'net/http'
require 'uri'
require 'json' # To parse the (hypothetical) JSON response

# Always use environment variables for sensitive keys
API_KEY = ENV['WEATHER_API_KEY'] || 'your_secret_api_key_here' # Replace with actual key or env variable

unless API_KEY && API_KEY != 'your_secret_api_key_here'
  puts "Please set the WEATHER_API_KEY environment variable or replace the placeholder."
  exit
end

# Define the API endpoint
uri = URI('https://api.example.com/weather?city=London') # Hypothetical API endpoint

# Create a new HTTP GET request
request = Net::HTTP::Get.new(uri)

# Add the API key to a custom HTTP header
# The header name 'X-API-KEY' is common, but check the API's documentation.
request['X-API-KEY'] = API_KEY
request['Accept'] = 'application/json' # Specify that we prefer JSON response

# Configure Net::HTTP for SSL/TLS (essential for production)
http = Net::HTTP.new(uri.host, uri.port)
http.use_ssl = true # Always use SSL/TLS for secure communication

# Make the request
response = http.request(request)

# Handle the response
case response
when Net::HTTPSuccess
  puts "Success! Status Code: #{response.code}"
  # Parse the JSON response body
  data = JSON.parse(response.body)
  puts "Weather Data: #{data}"
when Net::HTTPUnauthorized
  puts "Error: Unauthorized (401). Check your API key."
  puts "Response body: #{response.body}"
when Net::HTTPForbidden
  puts "Error: Forbidden (403). Access denied."
  puts "Response body: #{response.body}"
else
  puts "Error: #{response.code} #{response.message}"
  puts "Response body: #{response.body}"
end