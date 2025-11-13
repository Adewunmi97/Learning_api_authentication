require 'net/http'
require 'uri'
require 'json'


API_KEY = ENV["PUBLIC_WEATHER_API_KEY"]

if API_KEY.nil? || API_KEY.empty?
  puts "Warning: api_key not set!"
end

uri = URI('https://api.openweathermap.org/data/2.5/weather')
query_params = {
  q: 'Ondo',
  appid: API_KEY,
  units: 'metric'
}

begin

uri.query = URI.encode_www_form(query_params)
request = Net::HTTP::Get.new(uri)
request['Accept'] = 'application/json'

http = Net::HTTP.new(uri.host, uri.port)
http.use_ssl = true
response = http.request(request)

case response
when Net::HTTPSuccess
  puts "Successful: Status code #{response.code}"
  data = JSON.parse(response.body)
  city_name = data["name"]
  temperature = data["main"]["temp"]
  description = data["weather"][0]["description"] 
  
  puts "Weather today in #{city_name} city"
  puts "Temperature: #{temperature}°C"
  puts "Condition: #{description.capitalize}"
when Net::HTTPForbidden
  puts "Forbidden: Status code #{response.code}"
when Net::HTTPUnauthorized
  puts "Unauthorized: Status code #{response.code}"
when Net::HTTPNotFound
  puts "City not found"
else
  puts "Error: #{response.code} #{response.message}"
  puts "Response body: #{response.body}"
end

rescue SocketError
  puts "Network connection failed!"
rescue JSON::ParserError
  puts "Response was not valid JSON."
rescue  StandardError => e
  puts "Unexpected error: #{e.message}"
end