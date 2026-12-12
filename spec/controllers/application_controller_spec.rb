require "rails_helper"

RSpec.describe ApplicationController do
  controller do
    def index
      raise Pundit::NotAuthorizedError
    end
  end

  let(:user) { create(:user) }

  before { sign_in user }

  context "quando Pundit nega l'accesso" do
    it "reindirizza alla home con un avviso" do
      get :index
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq(I18n.t("authorization.not_authorized"))
    end
  end
end
