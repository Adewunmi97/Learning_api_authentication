require 'net/http'
require 'uri'
require 'json'

# Use environment variables for sensitive credentials
USERNAME = ENV['PROJECT_API_USER'] || 'admin'
PASSWORD = ENV['PROJECT_API_PASS'] || 'supersecret'

# Define the API endpoint
uri = URI('https://api.example.com/projects') # Hypothetical API endpoint for projects

# Create a new HTTP GET request
request = Net::HTTP::Get.new(uri)

# Apply Basic Authentication
# Net::HTTP handles the Base64 encoding for you
request.basic_auth(USERNAME, PASSWORD)
request['Accept'] = 'application/json'

# Configure Net::HTTP for SSL/TLS
http = Net::HTTP.new(uri.host, uri.port)
http.use_ssl = true

# Make the request
response = http.request(request)

# Handle the response
case response
when Net::HTTPSuccess
  puts "Success! Status Code: #{response.code}"
  data = JSON.parse(response.body)
  puts "Projects Data: #{data}"
when Net::HTTPUnauthorized
  puts "Error: Unauthorized (401). Check your username/password."
  puts "Response body: #{response.body}"
else
  puts "Error: #{response.code} #{response.message}"
  puts "Response body: #{response.body}"
end