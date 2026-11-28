require_relative "test_helper"

class ValidateForeignKeyTest < Minitest::Test
  def test_same_transaction
    skip unless postgresql?

    assert_unsafe ValidateForeignKeySameTransaction
  end

  def test_no_transaction
    skip unless postgresql?

    assert_safe ValidateForeignKeyNoTransaction
  end
end
