require "rails_helper"

RSpec.describe User, type: :model do
  def build_user(**attributes)
    User.new({ email: "soramame@example.com", password: "password123", password_confirmation: "password123" }.merge(attributes))
  end

  it "メールアドレスとパスワードがあれば登録できる" do
    expect(build_user).to be_valid
  end

  it "メールアドレスがないと登録できない" do
    expect(build_user(email: "")).to be_invalid
  end

  it "大文字と小文字だけがちがう同じメールアドレスは登録できない" do
    build_user.save!
    expect(build_user(email: "SORAMAME@example.com")).to be_invalid
  end

  it "パスワードが7文字だと登録できない" do
    expect(build_user(password: "a" * 7, password_confirmation: "a" * 7)).to be_invalid
  end

  it "確認用のパスワードがちがうと登録できない" do
    expect(build_user(password_confirmation: "different123")).to be_invalid
  end
end
