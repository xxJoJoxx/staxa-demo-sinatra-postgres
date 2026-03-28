require 'sequel'

DB = Sequel.connect(ENV.fetch('DATABASE_URL')) unless defined?(DB)

# Only seed if the contacts table is empty
if DB[:contacts].count == 0
  DB[:contacts].multi_insert([
    {
      name: 'Alice Johnson',
      email: 'alice@example.com',
      phone: '555-0101',
      notes: 'Met at RubyConf 2024. Interested in microservices architecture.',
      created_at: Time.now,
      updated_at: Time.now
    },
    {
      name: 'Bob Smith',
      email: 'bob@example.com',
      phone: '555-0102',
      notes: 'Team lead at Acme Corp. Prefers email communication.',
      created_at: Time.now,
      updated_at: Time.now
    },
    {
      name: 'Carol Williams',
      email: 'carol@example.com',
      phone: '555-0103',
      notes: 'Freelance designer. Available for contract work.',
      created_at: Time.now,
      updated_at: Time.now
    }
  ])
  puts 'Seeded 3 sample contacts.'
else
  puts 'Contacts already exist, skipping seed.'
end
