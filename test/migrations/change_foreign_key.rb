class ChangeForeignKeyEnforced < TestMigration
  def change
    add_foreign_key :users, :orders, enforced: false
    change_foreign_key :users, :orders, enforced: true
  end
end
