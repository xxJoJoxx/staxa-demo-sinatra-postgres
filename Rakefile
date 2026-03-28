require 'sequel'

namespace :db do
  desc 'Run database migrations'
  task :migrate do
    db = Sequel.connect(ENV.fetch('DATABASE_URL'))
    Sequel.extension :migration
    Sequel::Migrator.run(db, 'db/migrate')
    puts 'Migrations complete.'
  end

  desc 'Seed the database with sample contacts'
  task :seed do
    require_relative 'seed'
  end
end
