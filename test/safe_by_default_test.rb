require_relative "test_helper"

class SafeByDefaultTest < Minitest::Test
  def setup
    StrongMigrations.safe_by_default = true
    super
  end

  def teardown
    StrongMigrations.safe_by_default = false
  end

  def test_add_index
    assert_safe AddIndexes
  end

  def test_add_index_invalid
    skip unless postgresql?

    with_locked_table("users") do
      with_lock_timeout(0.1) do
        assert_raises(ActiveRecord::LockWaitTimeout) do
          migrate AddIndexes
        end
      end
    end

    error = assert_raises(ActiveRecord::StatementInvalid) do
      migrate AddIndexes
    end
    assert_kind_of PG::DuplicateTable, error.cause

    with_option(:remove_invalid_indexes, true) do
      # fail if same name but different options
      error = assert_raises(ActiveRecord::StatementInvalid) do
        migrate AddIndexUnique
      end
      assert_kind_of PG::DuplicateTable, error.cause

      migrate AddIndexes

      # fail if trying to add the same index in a future migration
      error = assert_raises(ActiveRecord::StatementInvalid) do
        migrate AddIndexes
      end
      assert_kind_of PG::DuplicateTable, error.cause
    end

    migrate AddIndexes, direction: :down
  end

  def test_add_index_auto_analyze
    with_auto_analyze do
      assert_analyzed AddIndexes
    end
  end

  def test_add_index_invalid_if_not_exists
    skip unless postgresql?

    with_locked_table("users") do
      with_lock_timeout(0.1) do
        assert_raises(ActiveRecord::LockWaitTimeout) do
          migrate AddIndexes
        end
      end
    end

    with_option(:remove_invalid_indexes, true) do
      assert_unsafe AddIndexUniqueIfNotExists, "invalid index"
    end

    assert ActiveRecord::Base.connection.index_exists?(:users, :name, unique: false, valid: false)
    assert_empty schema_migration.normalized_versions
  ensure
    ActiveRecord::Base.connection.remove_index(:users, name: "index_users_on_name", if_exists: true) if postgresql?
  end

  def test_add_index_extra_arguments
    assert_argument_error AddIndexExtraArguments
  end

  def test_remove_index
    migrate AddIndex
    assert_safe RemoveIndex
    assert_safe RemoveIndexColumn
  ensure
    migrate AddIndex, direction: :down
  end

  def test_remove_index_name
    migrate AddIndexName
    migrate RemoveIndexName
  end

  def test_remove_index_options
    migrate RemoveIndexOptions
  end

  def test_remove_index_extra_arguments
    assert_argument_error RemoveIndexExtraArguments
  end

  def test_add_reference
    assert_safe AddReference
  end

  def test_add_reference_foreign_key
    skip unless postgresql?

    assert_safe AddReferenceForeignKey
  end

  def test_add_reference_foreign_key_validate_false
    skip unless postgresql?

    assert_safe AddReferenceForeignKeyValidateFalseIndex
  end

  def test_add_reference_foreign_key_to_table
    skip unless postgresql?

    assert_safe AddReferenceForeignKeyToTable
  end

  def test_add_reference_foreign_key_on_delete
    skip unless postgresql?

    assert_safe AddReferenceForeignKeyOnDelete
  end

  def test_add_reference_auto_analyze
    with_auto_analyze do
      assert_analyzed AddReference
    end
  end

  def test_add_reference_extra_arguments
    assert_argument_error AddReferenceExtraArguments
  end

  def test_add_foreign_key
    skip unless postgresql?

    assert_safe AddForeignKey
  end

  def test_add_foreign_key_extra_arguments
    skip unless postgresql?

    assert_argument_error AddForeignKeyExtraArguments
  end

  def test_add_foreign_key_name
    skip unless postgresql?

    migrate AddForeignKeyName
    foreign_keys = ActiveRecord::Schema.foreign_keys(:users)
    assert_equal 2, foreign_keys.size
    if postgresql?
      assert foreign_keys.all? { |fk| fk.options[:validate] }
    end

    migrate AddForeignKeyName, direction: :down
    assert_equal 0, ActiveRecord::Schema.foreign_keys(:users).size
  end

  def test_add_foreign_key_column
    skip unless postgresql?

    migrate AddForeignKeyColumn
    foreign_keys = ActiveRecord::Schema.foreign_keys(:users)
    assert_equal 2, foreign_keys.size
    if postgresql?
      assert foreign_keys.all? { |fk| fk.options[:validate] }
    end

    migrate AddForeignKeyColumn, direction: :down
    assert_equal 0, ActiveRecord::Schema.foreign_keys(:users).size
  end

  def test_add_foreign_key_invalid
    skip unless postgresql?

    user = User.create!(order_id: 1)

    error = assert_raises(ActiveRecord::StatementInvalid) do
      migrate AddForeignKey
    end
    assert_kind_of PG::ForeignKeyViolation, error.cause

    user.update!(order_id: nil)

    migrate AddForeignKey

    # fail if trying to add the same foreign key in a future migration
    assert_raises(ActiveRecord::StatementInvalid) do
      migrate AddForeignKey
    end

    migrate AddForeignKey, direction: :down
  ensure
    User.delete_all
  end

  def test_add_check_constraint
    skip unless postgresql?

    assert_safe AddCheckConstraint
  end

  def test_add_check_constraint_extra_arguments
    skip unless postgresql?

    assert_argument_error AddCheckConstraintExtraArguments
  end

  def test_add_check_constraint_invalid
    skip unless postgresql?

    user = User.create!(credit_score: -1)

    error = assert_raises(ActiveRecord::StatementInvalid) do
      migrate AddCheckConstraint
    end
    assert_kind_of PG::CheckViolation, error.cause

    user.update!(credit_score: 1)

    migrate AddCheckConstraint

    # fail if trying to add the same constraint in a future migration
    assert_raises(ActiveRecord::StatementInvalid) do
      migrate AddCheckConstraint
    end

    migrate AddCheckConstraint, direction: :down
  ensure
    User.delete_all
  end

  def test_change_column_null
    skip unless postgresql?

    assert_safe ChangeColumnNull
  end

  def test_change_column_null_default
    skip unless postgresql?

    User.create!(name: "Existing")
    User.insert_all!(10000.times.map { {city: "Test"} })

    assert_safe ChangeColumnNullDefault

    assert_equal "Existing", User.first.name
    assert_equal "Andy", User.last.name
  ensure
    User.delete_all
  end

  def test_change_column_null_default_callable
    skip unless postgresql?

    User.create!
    assert_safe ChangeColumnNullDefaultCallable
    refute_nil User.last.deleted_at
  ensure
    User.delete_all
  end

  def test_change_column_null_default_uuid
    skip unless postgresql?

    User.create!
    assert_safe ChangeColumnNullDefaultUUID
  ensure
    User.delete_all
  end

  def test_change_column_null_default_version_safe
    skip unless postgresql?

    with_start_after(20260101000001) do
      assert_safe ChangeColumnNullDefault
    end
  end

  def test_change_column_null_invalid
    skip unless postgresql?

    user = User.create!

    error = assert_raises(ActiveRecord::StatementInvalid) do
      migrate ChangeColumnNull
    end
    assert_kind_of PG::CheckViolation, error.cause

    user.update!(name: "Test")

    assert_safe ChangeColumnNull
  ensure
    User.delete_all
  end

  def test_change_column_null_long_name
    skip unless postgresql?

    assert_safe ChangeColumnNullLongName
  end
end
