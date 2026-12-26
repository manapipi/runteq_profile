require "rails_helper"

RSpec.describe "ユーザー登録", type: :request do
  let(:user_params) { { email: "soramame@example.com", password: "password123", password_confirmation: "password123" } }

  around do |example|
    original = ENV["SIGNUP_PASSCODE"]
    ENV["SIGNUP_PASSCODE"] = "himitsu"
    example.run
  ensure
    ENV["SIGNUP_PASSCODE"] = original
  end

  it "登録画面を開ける" do
    get signup_path
    expect(response).to have_http_status(:ok)
  end

  it "合言葉が正しいと登録でき、そのままログインする" do
    expect { post signup_path, params: { passcode: "himitsu", user: user_params } }.to change(User, :count).by(1)

    get root_path
    expect(response).to have_http_status(:ok)
  end

  it "合言葉がちがうと登録できない" do
    expect { post signup_path, params: { passcode: "chigau", user: user_params } }.not_to change(User, :count)
    expect(response.body).to include("合言葉がちがいます")
  end

  it "合言葉が設定されていないときは、だれも登録できない" do
    ENV["SIGNUP_PASSCODE"] = ""
    expect { post signup_path, params: { passcode: "", user: user_params } }.not_to change(User, :count)
  end
end
