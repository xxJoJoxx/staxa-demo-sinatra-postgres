Sequel.migration do
  up do
    create_table(:contacts) do
      primary_key :id
      String :name, null: false, size: 255
      String :email, null: false, size: 255
      String :phone, size: 50
      Text :notes
      DateTime :created_at, default: Sequel::CURRENT_TIMESTAMP
      DateTime :updated_at, default: Sequel::CURRENT_TIMESTAMP
    end
  end

  down do
    drop_table(:contacts)
  end
end
