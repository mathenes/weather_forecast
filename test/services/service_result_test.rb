require "test_helper"

describe ServiceResult do
  describe "for success" do
    before do
      @data = { data: "some_data" }
      @result = ServiceResult.success(@data)
    end

    it "should return success? true" do
      _(@result.success?).must_equal true
    end

    it "should have the data" do
      _(@result.data).must_equal @data
    end
  end

  describe "for failure" do
    before do
      @error = "some error"
      @result = ServiceResult.failure(@error)
    end

    it "should return success? false" do
      _(@result.success?).must_equal false
    end

    it "should have the error" do
      _(@result.error).must_equal @error
    end
  end
end
