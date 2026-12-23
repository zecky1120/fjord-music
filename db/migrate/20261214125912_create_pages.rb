class CreatePages < ActiveRecord::Migration[8.1]
  def change
    create_table :pages do |t|
      t.string :title, index: { unique: true }
      t.string :slug, index: { unique: true }
      t.string :content

      t.timestamps
    end
  end
end
