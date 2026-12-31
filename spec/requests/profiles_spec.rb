require "rails_helper"

RSpec.describe "プロフ", type: :request do
  let(:user) { create_user("soramame@example.com") }
  let(:other_user) { create_user("ramune@example.com") }

  describe "書く・直す" do
    before { log_in_as(user) }

    it "プロフを書いて、見られる" do
      get new_my_profile_path
      expect(response).to have_http_status(:ok)

      post my_profile_path, params: { profile: { nickname: "そらまめ", term: 72, visibility: "everyone", favorite_food: "プリン", shy: "true", indoor: "" } }
      get profile_path(user.reload.profile)
      expect(response.body).to include("そらまめ", "72期", "プリン", "実は人見知り")
      expect(response.body).not_to include("アウトドアよりインドア")
    end

    it "ニックネームがないと、保存できずに書く画面に戻る" do
      post my_profile_path, params: { profile: { nickname: "", term: 72, visibility: "everyone" } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(Profile.count).to eq(0)
    end

    it "色と呼んでほしい名前を変えられる" do
      profile = create_profile(user)
      patch my_profile_path, params: { profile: { color: "purple", call_name: "そらちゃん" } }

      get profile_path(profile)
      expect(response.body).to include("card-holes note-purple", "そらちゃん", "って呼んでね！")
      get root_path
      expect(response.body).to include("card-holes note-purple")
    end

    it "MBTI と RUNTEQ に入ったきっかけを書ける" do
      profile = create_profile(user)
      patch my_profile_path, params: { profile: { mbti: "INFP", joined_reason: "モノづくりがしたくなったから" } }

      get profile_path(profile)
      expect(response.body).to include("INFP", "RUNTEQに入ったきっかけ", "モノづくりがしたくなったから")
    end

    it "運営の人は、期を空けたままプロフを書ける" do
      post my_profile_path, params: { profile: { nickname: "うんえい", term: "", staff: "1", visibility: "everyone" } }
      get profile_path(user.reload.profile)
      expect(response.body).to include("うんえい", "運営")
    end

    it "プロフを書きなおせる" do
      profile = create_profile(user)
      get edit_my_profile_path
      expect(response).to have_http_status(:ok)

      patch my_profile_path, params: { profile: { nickname: "えだまめ" } }
      expect(profile.reload.nickname).to eq("えだまめ")
    end

    it "写真をのせて、消せる" do
      post my_profile_path, params: { profile: { nickname: "そらまめ", term: 72, visibility: "everyone", photo: fixture_file_upload("photo.png", "image/png") } }
      profile = user.reload.profile
      get photo_profile_path(profile)
      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("image/webp")

      patch my_profile_path, params: { profile: { nickname: "そらまめ", remove_photo: "1" } }
      expect(profile.reload).not_to be_photo
      expect(ProfilePhoto.count).to eq(0)
    end

    it "写真を変えずに保存しても、写真は消えない" do
      profile = create_profile(user, photo: fixture_file_upload("photo.png", "image/png"))
      patch my_profile_path, params: { profile: { nickname: "えだまめ", remove_photo: "0" } }
      expect(profile.reload).to be_photo
      expect(ProfilePhoto.count).to eq(1)
    end

    it "画像ではないファイルは、写真にできない" do
      post my_profile_path, params: { profile: { nickname: "そらまめ", term: 72, visibility: "everyone", photo: fixture_file_upload("not_image.png", "image/png") } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(Profile.count).to eq(0)
    end
  end

  describe "公開範囲" do
    it "非公開にしたり、公開に戻したりできる" do
      profile = create_profile(user, hobby: "散歩")
      log_in_as(user)

      patch my_profile_visibility_path, params: { profile: { visibility: "hidden" } }
      expect(profile.reload).to be_visibility_hidden

      patch my_profile_visibility_path, params: { profile: { visibility: "everyone" } }
      expect(profile.reload).to be_visibility_everyone
      expect(profile.hobby).to eq("散歩")
    end

    it "非公開のプロフと写真は、URL を直接開いてもほかの人には見えない" do
      profile = create_profile(user, visibility: :hidden)
      log_in_as(other_user)

      get profile_path(profile)
      expect(response).to have_http_status(:not_found)
      get photo_profile_path(profile)
      expect(response).to have_http_status(:not_found)
    end

    it "ほかの人のプロフには、公開範囲のボタンが出ない" do
      profile = create_profile(user)
      log_in_as(other_user)

      get profile_path(profile)
      expect(response.body).to include("そらまめ")
      expect(response.body).not_to include("公開範囲")
    end
  end

  it "ログインしていないと、プロフを見られない" do
    get profile_path(create_profile(user))
    expect(response).to redirect_to(login_path)
  end
end
