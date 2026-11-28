require_relative "test_helper"

class ChangeForeignKeyTest < Minitest::Test
  def test_enforced
    skip unless enforced_option? && postgresql_version >= 19

    assert_unsafe ChangeForeignKeyEnforced
  end
end
