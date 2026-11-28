class ChangeCheckConstraintEnforced < TestMigration
  def change
    add_check_constraint :users, "credit_score > 0", name: "credit_check", enforced: false
    change_check_constraint :users, name: "credit_check", enforced: true
  end
end
