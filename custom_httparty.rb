require 'httparty'
require 'json' # Still good practice for parsing if HTTParty doesn't do it automatically based on content-type

# Define a class to encapsulate API calls (good practice for HTTParty)
class WeatherApiClient
  include HTTParty
  base_uri 'https://api.example.com' # Hypothetical base URI

  # Use environment variable for API key
  API_KEY = ENV['WEATHER_API_KEY_H'] || 'httparty_secret_key_here'

  # Constructor to set default headers if needed, or just define methods
  def initialize
    unless API_KEY && API_KEY != 'httparty_secret_key_here'
      puts "Please set the WEATHER_API_KEY_H environment variable or replace the placeholder."
      exit
    end
    # HTTParty can set default_headers, but for dynamic keys, passing per request is better
  end

  def get_weather(city)
    # The API key is passed in the 'headers' hash for the request
    options = {
      headers: {
        'X-API-KEY' => API_KEY,
        'Accept' => 'application/json'
      },
      query: {
        city: city
      }
    }
    self.class.get('/weather', options) # Call the HTTParty's get method
  end
end

# Instantiate the client and make a request
client = WeatherApiClient.new
response = client.get_weather('Paris')

# HTTParty automatically parses JSON if the Content-Type header is 'application/json'
if response.success?
  puts "Success! Status Code: #{response.code}"
  puts "Weather Data: #{response.parsed_response}"
elsif response.unauthorized?
  puts "Error: Unauthorized (401). Check your API key."
  puts "Response body: #{response.body}"
elsif response.forbidden?
  puts "Error: Forbidden (403). Access denied."
  puts "Response body: #{response.body}"
else
  puts "Error: #{response.code} #{response.message}"
  puts "Response body: #{response.body}"
end