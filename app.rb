require 'sinatra/base'
require 'sinatra/json'
require 'sequel'
require 'json'

DB = Sequel.connect(ENV.fetch('DATABASE_URL'))

require_relative 'models/contact'

class ContactManagerApp < Sinatra::Base
  helpers Sinatra::JSON

  enable :method_override
  enable :sessions

  # Allow requests from any host (Staxa generates dynamic *.tenants.dev.staxa.dev hostnames)
  set :host_authorization, { permitted_hosts: [] }

  helpers do
    def h(text)
      Rack::Utils.escape_html(text.to_s)
    end

    def valid_email?(email)
      email.match?(/\A[^@\s]+@[^@\s]+\.[^@\s]+\z/)
    end
  end

  # Home — contact list
  get '/' do
    @contacts = Contact.order(Sequel.desc(:created_at)).all
    erb :'contacts/index'
  end

  # New contact form
  get '/contacts/new' do
    @contact = Contact.new
    @errors = []
    erb :'contacts/new'
  end

  # Create contact
  post '/contacts' do
    @errors = []
    @errors << 'Name is required' if params[:name].nil? || params[:name].strip.empty?
    @errors << 'Email is required' if params[:email].nil? || params[:email].strip.empty?
    @errors << 'Email must be a valid format' if params[:email] && !params[:email].strip.empty? && !valid_email?(params[:email].strip)

    if @errors.any?
      @contact = Contact.new(name: params[:name], email: params[:email], phone: params[:phone], notes: params[:notes])
      return erb(:'contacts/new')
    end

    Contact.create(
      name: params[:name].strip,
      email: params[:email].strip,
      phone: params[:phone]&.strip,
      notes: params[:notes]&.strip
    )
    session[:flash] = 'Contact created successfully.'
    redirect '/'
  end

  # View contact
  get '/contacts/:id' do
    @contact = Contact[params[:id].to_i]
    halt 404, erb(:'not_found') unless @contact
    erb :'contacts/show'
  end

  # Edit contact form
  get '/contacts/:id/edit' do
    @contact = Contact[params[:id].to_i]
    halt 404, erb(:'not_found') unless @contact
    @errors = []
    erb :'contacts/edit'
  end

  # Update contact
  post '/contacts/:id' do
    @contact = Contact[params[:id].to_i]
    halt 404, erb(:'not_found') unless @contact

    @errors = []
    @errors << 'Name is required' if params[:name].nil? || params[:name].strip.empty?
    @errors << 'Email is required' if params[:email].nil? || params[:email].strip.empty?
    @errors << 'Email must be a valid format' if params[:email] && !params[:email].strip.empty? && !valid_email?(params[:email].strip)

    if @errors.any?
      @contact.set(name: params[:name], email: params[:email], phone: params[:phone], notes: params[:notes])
      return erb(:'contacts/edit')
    end

    @contact.update(
      name: params[:name].strip,
      email: params[:email].strip,
      phone: params[:phone]&.strip,
      notes: params[:notes]&.strip,
      updated_at: Sequel::CURRENT_TIMESTAMP
    )
    session[:flash] = 'Contact updated successfully.'
    redirect "/contacts/#{@contact.id}"
  end

  # Delete contact
  post '/contacts/:id/delete' do
    contact = Contact[params[:id].to_i]
    halt 404, erb(:'not_found') unless contact
    contact.destroy
    session[:flash] = 'Contact deleted successfully.'
    redirect '/'
  end

  # Health check
  get '/healthz' do
    begin
      DB.run('SELECT 1')
      json({ status: 'ok' })
    rescue Sequel::DatabaseError => e
      status 503
      json({ status: 'error', message: e.message })
    end
  end

  not_found do
    erb :not_found
  end
end
