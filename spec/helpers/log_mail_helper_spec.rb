require "rails_helper"

RSpec.describe LogMailHelper, type: :helper do
  describe "#severity_color" do
    { 50 => "text-white", 51 => "text-warning", 100 => "text-warning", 101 => "text-error-light" }.each do |count, color|
      it "con #{count} e soglie 50 e 100 usa #{color}" do
        expect(helper.severity_color(count, warning: 50, error: 100)).to eq(color)
      end
    end
  end
end
