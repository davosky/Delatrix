require "rails_helper"

RSpec.describe LogMailHelper, type: :helper do
  describe "#attempts_number" do
    { 100 => "text-white", 101 => "text-warning", 500 => "text-warning", 501 => "text-error-light" }.each do |attempts, color|
      it "con #{attempts} tentativi usa #{color}" do
        expect(helper.attempts_number(JailSummary.new(attempts: attempts))).to eq("text-center #{color}")
      end
    end
  end

  describe "#banned_number" do
    { 50 => "text-white", 51 => "text-warning", 100 => "text-warning", 101 => "text-error-light" }.each do |banned, color|
      it "con #{banned} IP bloccati usa #{color}" do
        expect(helper.banned_number(JailSummary.new(banned: banned))).to eq("text-center #{color}")
      end
    end
  end
end
