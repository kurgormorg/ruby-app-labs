class CreateResortsAndApartments < ActiveRecord::Migration[8.1]
  def change
    create_table :resorts do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.text :description
      t.timestamps
    end

    create_table :apartments do |t|
      t.string :room_type, null: false
      t.text :description
      t.references :resort, null: false, foreign_key: true
      t.timestamps
    end
  end
end
