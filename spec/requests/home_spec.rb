require "rails_helper"

RSpec.describe "みんなの一覧", type: :request do
  let(:user) { create_user("soramame@example.com") }

  before do
    create_profile(create_user("ramune@example.com"), nickname: "ラムネ", term: 72, hobby: "銭湯")
    create_profile(create_user("monaka@example.com"), nickname: "もなか", term: 73, hobby: "編み物")
    create_profile(create_user("yuzuko@example.com"), nickname: "ゆずこ", term: 73, visibility: :same_term)
    create_profile(create_user("himitsu@example.com"), nickname: "ひみつさん", term: 72, visibility: :hidden)
    log_in_as(user)
  end

  it "見てもよいプロフだけが並ぶ" do
    create_profile(user, term: 72)
    get root_path
    expect(response.body).to include("そらまめ", "ラムネ", "もなか")
    expect(response.body).not_to include("ゆずこ")
    expect(response.body).not_to include("ひみつさん")
  end

  it "期で絞り込むと、その期のプロフ帳になる" do
    get root_path(term: 72)
    expect(response.body).to include("72期のプロフ帳", "ラムネ")
    expect(response.body).not_to include("もなか")
  end

  it "運営の人だけに絞り込める" do
    create_profile(create_user("staff@example.com"), nickname: "うんえいさん", term: nil, staff: true)
    get root_path(term: "staff")
    expect(response.body).to include("運営メンバーのプロフ帳", "うんえいさん")
    expect(response.body).not_to include("ラムネ")
  end

  it "言葉で探せる" do
    get root_path(word: "編み物")
    expect(response.body).to include("もなか")
    expect(response.body).not_to include("ラムネ")
  end

  it "見つからないときは、お知らせが出る" do
    get root_path(word: "だれもいない")
    expect(response.body).to include("見つかりませんでした")
  end

  it "プロフを書いていない人には、書くボタンが出る" do
    get root_path
    expect(response.body).to include("プロフを書く")
  end
end
