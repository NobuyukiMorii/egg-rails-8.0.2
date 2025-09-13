class CreateMasterColors < ActiveRecord::Migration[8.0]
  def up
    create_table Master::Color.table_name do |t|
      t.string :name,      null: false
      t.string :name_key,  null: false
      t.string :color_code, null: false
      t.timestamps
      t.datetime "deleted_at"
    end
  end

  def down
    drop_table Master::Color.table_name
  end

end