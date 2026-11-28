class ValidateCheckConstraintSameTransaction < TestMigration
  def change
    add_check_constraint :users, "credit_score > 0", name: "credit_check", validate: false
    validate_check_constraint :users, name: "credit_check"
  end
end

class ValidateCheckConstraintNoTransaction < TestMigration
  disable_ddl_transaction!

  def change
    add_check_constraint :users, "credit_score > 0", name: "credit_check", validate: false
    validate_check_constraint :users, name: "credit_check"
  end
end
