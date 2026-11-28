require_relative "test_helper"

class ChangeCheckConstraintTest < Minitest::Test
  def test_enforced
    skip unless enforced_option? && postgresql_version >= 19

    assert_unsafe ChangeCheckConstraintEnforced
  end
end
