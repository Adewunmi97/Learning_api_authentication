require 'httparty'
require 'json'

class GithubAPI
  include HTTParty
  base_uri 'https://api.github.com'

  USERNAME = ENV['USERNAME']
  PASSWORD = ENV['PASSWORD']

  def initialize 
    puts "Warning: USERNAME not set!" if USERNAME.nil? || USERNAME.empty?
    puts "Warning: PASSWORD not set!" if PASSWORD.nil? || PASSWORD.empty?
  end

  def auth_options 
    {
      basic_auth: {
        username: USERNAME,
        password: PASSWORD
      },
      headers: {
        'Accept' => 'application/json'
      }
    }
  end

  def get_details
    begin
    response = self.class.get('/user', auth_options)
      if response.success?
        puts "Successfully fetched user..."
        puts "Status code: #{response.code}"
        data = response.parsed_response
        username = data["login"]
        id = data["id"]
    
        puts "Username: #{username}"
        puts "ID: #{id}"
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
    rescue SocketError
      puts "Network connection failed!"
    rescue JSON::ParserError
      puts "Response was not valid JSON."
    rescue  StandardError => e
      puts "Unexpected error: #{e.message}"
    end
  end
end

client = GithubAPI.new

user_details = client.get_details

