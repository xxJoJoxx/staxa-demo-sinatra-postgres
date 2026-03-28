class Contact < Sequel::Model(:contacts)
  plugin :timestamps, update_on_create: true
end
