# practical_weather_client.rb
require 'httparty'
require 'json'

class PublicWeatherAPI
  include HTTParty
  base_uri 'https://api.publicweather.com/v1' # Hypothetical base URI

  # IMPORTANT: Replace with your actual API key from environment variable
  API_KEY = ENV['PUBLIC_WEATHER_API_KEY'] || 'YOUR_VERY_SECRET_WEATHER_API_KEY'

  def initialize
    if API_KEY == 'YOUR_VERY_SECRET_WEATHER_API_KEY'
      puts "WARNING: Please set the PUBLIC_WEATHER_API_KEY environment variable for production use."
      puts "Using a placeholder key. Requests might fail if API is real and key is invalid."
    end
  end

  def get_current_weather(city)
    puts "Fetching weather for #{city}..."
    options = {
      headers: {
        'X-Api-Key' => API_KEY, # API Key in a custom header
        'Accept' => 'application/json'
      },
      query: {
        q: city # Assuming 'q' is the query parameter for city
      }
    }
    response = self.class.get('/current', options)

    handle_response(response, "weather for #{city}")
  end

  private

  def handle_response(response, action_description)
    if response.success?
      puts "Successfully fetched #{action_description}."
      puts "Status Code: #{response.code}"
      return response.parsed_response
    elsif response.unauthorized?
      puts "Error 401: Unauthorized. Check your API Key."
      puts "Response: #{response.body}"
    elsif response.forbidden?
      puts "Error 403: Forbidden. Your API Key might lack necessary permissions."
      puts "Response: #{response.body}"
    elsif response.not_found?
      puts "Error 404: Not Found. The resource or city might not exist."
      puts "Response: #{response.body}"
    else
      puts "Error #{response.code}: Failed to fetch #{action_description}."
      puts "Message: #{response.message}"
      puts "Response: #{response.body}"
    end
    nil # Return nil on error
  end
end

# --- Script Execution ---
weather_client = PublicWeatherAPI.new

# Get weather for a specific city
london_weather = weather_client.get_current_weather('London')
if london_weather
  puts "London's Temperature: #{london_weather['main']['temp']}°C" if london_weather['main']
  puts "London's Description: #{london_weather['weather'][0]['description']}" if london_weather['weather']
end

puts "\n--- Another city ---"
tokyo_weather = weather_client.get_current_weather('Tokyo')
if tokyo_weather
  puts "Tokyo's Temperature: #{tokyo_weather['main']['temp']}°C" if tokyo_weather['main']
  puts "Tokyo's Description: #{tokyo_weather['weather'][0]['description']}" if tokyo_weather['weather']
end