require_relative "test_helper"

class AddForeignKeyTest < Minitest::Test
  def test_basic
    assert_unsafe AddForeignKey
  end

  def test_safe
    skip unless postgresql?

    assert_safe AddForeignKeySafe
  end

  def test_extra_arguments
    assert_unsafe AddForeignKeyExtraArguments
  end

  def test_add_foreign_key_no_checks
    skip unless mysql? || mariadb?

    assert_safe AddForeignKeyNoChecks
  end

  def test_not_enforced
    if enforced_option?
      if postgresql_version >= 18
        assert_safe AddForeignKeyNotEnforced
      else
        error = assert_raises(ArgumentError) do
          migrate AddForeignKeyNotEnforced
        end
        assert_match "NOT ENFORCED foreign key constraints require PostgreSQL 18.4+", error.message
      end
    else
      assert_unsafe AddForeignKeyNotEnforced
    end
  end
end
