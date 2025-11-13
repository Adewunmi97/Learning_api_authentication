require 'httparty'
require 'json'

class OpenWeatherMap
  include HTTParty
  API_KEY = ENV["PUBLIC_WEATHER_API_KEY"]

  base_uri 'https://api.openweathermap.org/data/2.5'

  def initialize
    if API_KEY.nil? || API_KEY.empty?
      puts "Warning: api key not set!"
    end
  end

  def get_weather(city)
    puts "fetching weather of #{city} city"
    options = {
      query: {
        q: city,
        appid: API_KEY,
        units: 'metric'
      },
      headers: {
        'Accept' => 'application/json'
      }
    }

    begin
    response = self.class.get('/weather', options)

    handle_response(response, "Weather for #{city}")
    rescue SocketError
      puts "Network Error: Failed to connect to API"
    rescue JSON::ParserError
      puts "Failed to parse json data: #{response.code}"
    rescue StandardError => e
      puts "Unexpected erroe occurred: #{e.message}"
    end
  end


  private

  def handle_response(response, action)
    if response.success?
      puts "Successfully fetched #{action}"
      puts "Status code: #{response.code}"
      data = response.parsed_response
      city_name = data["name"]
      temperature = data["main"]["temp"]
      description = data["weather"][0]["description"] 
  
      puts "Weather today in #{city_name} city"
      puts "Temperature: #{temperature}°C"
      puts "Condition: #{description.capitalize}"
    elsif response.unauthorized?
      puts "Unauthorized: #{response.code}"
    elsif response.forbidden?
      puts "Forbidden: #{response.code}"
    elsif response.not_found?
      puts "Not Found: #{response.code}"
    else
      puts "Error: #{response.code} #{response.message}"
      puts "Response body: #{response.body}"
    end
  end
end

client = OpenWeatherMap.new

akure_weather = client.get_weather("Akure")