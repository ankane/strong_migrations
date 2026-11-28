class AddCheckConstraint < TestMigration
  def change
    add_check_constraint :users, "credit_score > 0"
  end
end

class AddCheckConstraintSafe < TestMigration
  def change
    add_check_constraint :users, "credit_score > 0", validate: false
  end
end

class AddCheckConstraintEnforcedFalse < TestMigration
  def change
    add_check_constraint :users, "credit_score > 0", enforced: false
  end
end

class AddCheckConstraintNewTable < TestMigration
  def change
    create_table :new_users do |t|
      t.string :name
    end

    add_check_constraint :new_users, "name IS NOT NULL"
  end
end

class AddCheckConstraintName < TestMigration
  def change
    add_check_constraint :users, "credit_score > 0", name: "credit_check"
  end
end

class AddCheckConstraintExtraArguments < TestMigration
  def change
    add_check_constraint :users, "credit_score > 0", :extra
  end
end
