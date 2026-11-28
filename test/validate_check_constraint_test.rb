require_relative "test_helper"

class ValidateCheckConstraintTest < Minitest::Test
  def test_same_transaction
    assert_unsafe ValidateCheckConstraintSameTransaction
  end

  def test_no_transaction
    if postgresql?
      assert_safe ValidateCheckConstraintNoTransaction
    else
      assert_unsafe ValidateCheckConstraintNoTransaction
    end
  end
end
