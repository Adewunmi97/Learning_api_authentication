require 'net/http'
require 'uri'
require 'json'

USERNAME = ENV['USERNAME']
PASSWORD = ENV['PASSWORD']

if (USERNAME.nil? || USERNAME.empty?) && (PASSWORD.nil? || PASSWORD.empty?)
  puts "Warning: credentials not set!"
end

begin
  uri = URI('https://api.github.com/user')

  request = Net::HTTP::Get.new(uri)
  request.basic_auth(USERNAME, PASSWORD)
  request['Accept'] = 'application/json'

  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl = true
  response = http.request(request)

  case response 
  when Net::HTTPSuccess
    puts "Successful: Status code #{response.code}"
    data = JSON.parse(response.body)
    username = data["login"]
    id = data["id"]
    puts "Details of user: "
    puts "Username: #{username}"
    puts "ID: #{id}"
  when Net::HTTPForbidden
    puts "Forbidden: #{response.code}"
  when Net::HTTPNotFound
    puts "Not Found! #{response.code}"
  when Net::HTTPUnauthorized
    puts "Unauthorized: #{response.code}"
  end
rescue SocketError
  puts "Network error!"
rescue JSON::ParserError
  puts "Failed to parse json data!"
rescue StandardError => e
  puts "Unexpected error occurred! #{e.message}"
end