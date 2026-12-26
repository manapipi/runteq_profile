# テストでよく使う準備をまとめたもの
module TestHelpers
  def create_user(email)
    User.create!(email: email, password: "password123", password_confirmation: "password123")
  end

  def create_profile(user, **attributes)
    Profile.create!({ user: user, nickname: "そらまめ", term: 72, visibility: :everyone }.merge(attributes))
  end

  def log_in_as(user)
    post login_path, params: { email: user.email, password: "password123" }
  end
end
