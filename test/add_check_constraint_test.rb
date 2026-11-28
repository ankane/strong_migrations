require_relative "test_helper"

class AddCheckConstraintTest < Minitest::Test
  def test_basic
    assert_unsafe AddCheckConstraint
  end

  def test_safe
    if postgresql?
      assert_safe AddCheckConstraintSafe
    else
      assert_unsafe AddCheckConstraintSafe
    end
  end

  def test_enforced_false
    if enforced_option?
      if postgresql_version >= 18
        assert_safe AddCheckConstraintEnforcedFalse
      else
        error = assert_raises(ArgumentError) do
          migrate AddCheckConstraintEnforcedFalse
        end
        assert_match "NOT ENFORCED check constraints require PostgreSQL 18+", error.message
      end
    else
      assert_unsafe AddCheckConstraintEnforcedFalse
    end
  end

  def test_new_table
    assert_safe AddCheckConstraintNewTable
  end

  def test_name
    assert_unsafe AddCheckConstraintName
  end

  def test_extra_arguments
    assert_unsafe AddCheckConstraintExtraArguments
  end
end
