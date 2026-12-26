require "rails_helper"

RSpec.describe "ログイン", type: :request do
  before { User.create!(email: "soramame@example.com", password: "password123", password_confirmation: "password123") }

  it "ログインしていないと、トップページを見られない" do
    get root_path
    expect(response).to redirect_to(login_path)
  end

  it "正しいメールアドレスとパスワードでログインできる" do
    post login_path, params: { email: "soramame@example.com", password: "password123" }
    expect(response).to redirect_to(root_path)

    get root_path
    expect(response).to have_http_status(:ok)
  end

  it "パスワードがちがうとログインできない" do
    post login_path, params: { email: "soramame@example.com", password: "chigau123" }
    expect(response.body).to include("メールアドレスかパスワードがちがいます")

    get root_path
    expect(response).to redirect_to(login_path)
  end

  it "ログアウトすると、トップページを見られなくなる" do
    post login_path, params: { email: "soramame@example.com", password: "password123" }
    delete logout_path

    get root_path
    expect(response).to redirect_to(login_path)
  end
end
