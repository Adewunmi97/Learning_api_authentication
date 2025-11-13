# internal_crm_client.rb
require 'httparty'
require 'json'

class InternalCRM
  include HTTParty
  base_uri 'https://crm.mycompany.com/api/v2' # Hypothetical internal CRM API

  # IMPORTANT: Replace with actual credentials from environment variables
  CRM_USERNAME = ENV['CRM_API_USERNAME'] || 'crm_user'
  CRM_PASSWORD = ENV['CRM_API_PASSWORD'] || 'crm_password_123'

  def initialize
    if CRM_USERNAME == 'crm_user' || CRM_PASSWORD == 'crm_password_123'
      puts "WARNING: Please set CRM_API_USERNAME and CRM_API_PASSWORD environment variables."
      puts "Using placeholder credentials. Requests will likely fail."
    end
  end

  # Helper for common authentication and headers
  def auth_options
    {
      basic_auth: {
        username: CRM_USERNAME,
        password: CRM_PASSWORD
      },
      headers: {
        'Accept' => 'application/json'
      }
    }
  end

  def get_customers
    puts "Fetching all customers..."
    response = self.class.get('/customers', auth_options)
    handle_response(response, "all customers")
  end

  def get_customer_by_id(customer_id)
    puts "Fetching customer with ID: #{customer_id}..."
    response = self.class.get("/customers/#{customer_id}", auth_options)
    handle_response(response, "customer ID #{customer_id}")
  end

  def create_customer(customer_data)
    puts "Creating a new customer: #{customer_data['name']}..."
    options = auth_options.merge(
      headers: auth_options[:headers].merge('Content-Type' => 'application/json'), # Add Content-Type for POST
      body: customer_data.to_json
    )
    response = self.class.post('/customers', options)
    handle_response(response, "new customer")
  end

  private

  def handle_response(response, action_description)
    if response.success?
      puts "Successfully performed action: #{action_description}."
      puts "Status Code: #{response.code}"
      return response.parsed_response
    elsif response.unauthorized?
      puts "Error 401: Unauthorized. Check your CRM username and password."
      puts "Response: #{response.body}"
    elsif response.forbidden?
      puts "Error 403: Forbidden. Your user might lack necessary permissions in CRM."
      puts "Response: #{response.body}"
    else
      puts "Error #{response.code}: Failed to perform action: #{action_description}."
      puts "Message: #{response.message}"
      puts "Response: #{response.body}"
    end
    nil
  end
end

# --- Script Execution ---
crm_client = InternalCRM.new

# 1. Get all customers
all_customers = crm_client.get_customers
puts "Total Customers: #{all_customers.length}" if all_customers

# 2. Create a new customer
new_customer_data = {
  name: "Jane Doe",
  email: "jane.doe@example.com",
  phone: "555-123-4567"
}
created_customer = crm_client.create_customer(new_customer_data)
puts "New customer ID: #{created_customer['id']}" if created_customer && created_customer['id']

# 3. Get the newly created customer by ID (assuming ID is returned and available)
if created_customer && created_customer['id']
  customer_id = created_customer['id']
  fetched_customer = crm_client.get_customer_by_id(customer_id)
  puts "Fetched customer name: #{fetched_customer['name']}" if fetched_customer && fetched_customer['name']
end