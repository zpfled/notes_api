class CreateNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :notes do |t|
      t.references :user, null: false, foreign_key: true
      t.string  :title, null: false
      t.text    :body,  null: false
      t.text    :tags,  array: true, default: []

      t.timestamps
    end

    add_index :notes, :created_at
    add_index :notes, :tags, using: :gin
  end
end
