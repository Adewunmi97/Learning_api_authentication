require 'httparty'
require 'json'

class EmployeeDirectory
  include HTTParty
  base_uri 'https://api.example.com'

  USERNAME = ENV['BASIC_USERNAME']
  PASSWORD = ENV['BASIC_PASSWORD']
  DEPT_TOKEN = ENV['TOKEN']

  def initialize
    puts "Username not set" if USERNAME.nil? || USERNAME.empty?
    puts "Password not set" if PASSWORD.nil? || PASSWORD.empty?
  end

  def auth_one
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

  def auth_two
    {
      headers: {
        'Accept' => 'application/json',
        'X-Department-Key' => DEPT_TOKEN
      }
    }
  end

  def get_employees
    begin
      response = self.class.get('/employees', auth_one )
      handle_response(response, "Fetching all emplyees...")
    rescue SocketError
      puts "Network connection failed!"
    rescue JSON::ParserError
      puts "Response was not valid JSON."
    rescue  StandardError => e
      puts "Unexpected error: #{e.message}"
    end
  end

  def get_departments
    begin
      response = self.class.get('/public/departments', auth_two )
      handle_response(response, "Fetching all departments...")
      rescue SocketError
        puts "Network connection failed!"
      rescue JSON::ParserError
        puts "Response was not valid JSON."
      rescue  StandardError => e
        puts "Unexpected error: #{e.message}"
    end
  end

  private

  def handle_response(response, action)
    if response.success?
      puts "Successfully performed action: #{action}."
      puts "Response Status Code: #{response.code}"
      data = response.parsed_response
      pp data
    elsif response.unauthorized?
      puts "Unauthorized: #{response.code}"
    elsif response.forbidden?
      puts "Forbidden: #{response.code}"
    elsif response.not_found?
      puts "Not Found: #{response.code}"
    else
      puts "Error #{response.code}: Failed to perform action: #{action}."
      puts "Message: #{response.message}"
      puts "Response body: #{response.body}"
    end
    nil
  end

end

client = EmployeeDirectory.new

puts "--- Employees ---"
client.get_employees

puts "\n--- Departments ---"
client.get_departments