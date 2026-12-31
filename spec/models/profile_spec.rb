require "rails_helper"

RSpec.describe Profile, type: :model do
  let(:user) { create_user("soramame@example.com") }

  def build_profile(**attributes)
    Profile.new({ user: user, nickname: "そらまめ", term: 72, visibility: :everyone }.merge(attributes))
  end

  it "ニックネームと期だけで保存できる" do
    expect(build_profile).to be_valid
  end

  it "ニックネームがないと保存できない" do
    expect(build_profile(nickname: "")).to be_invalid
  end

  it "期がないと保存できない" do
    expect(build_profile(term: nil)).to be_invalid
  end

  it "存在しない日は誕生日にできない" do
    expect(build_profile(birth_month: 2, birth_day: 30)).to be_invalid
    expect(build_profile(birth_month: 2, birth_day: nil)).to be_invalid
  end

  it "誕生日から星座がわかる" do
    expect(build_profile(birth_month: 10, birth_day: 4).zodiac_sign).to eq("てんびん座")
    expect(build_profile(birth_month: 12, birth_day: 31).zodiac_sign).to eq("やぎ座")
    expect(build_profile(birth_month: 1, birth_day: 1).zodiac_sign).to eq("やぎ座")
  end

  it "リンクには https:// から始まる URL だけを入れられる" do
    expect(build_profile(portfolio_url: "https://example.com/soramame")).to be_valid
    expect(build_profile(portfolio_url: "javascript:alert(1)")).to be_invalid
  end

  it "プロフの色は、決まった色だけを選べる" do
    expect(build_profile(color: "blue")).to be_valid
    expect(build_profile(color: "")).to be_valid
    expect(build_profile(color: "black")).to be_invalid
  end

  it "MBTI は、16タイプの中からだけ選べる" do
    expect(Profile::MBTI_TYPES.uniq.size).to eq(16)
    expect(build_profile(mbti: "INFP")).to be_valid
    expect(build_profile(mbti: "")).to be_valid
    expect(build_profile(mbti: "ABCD")).to be_invalid
  end

  it "運営の人は、期がなくても保存できる" do
    expect(build_profile(term: nil, staff: true)).to be_valid
  end

  it "期がない人は「同じ期だけ」を選べない" do
    expect(build_profile(term: nil, staff: true, visibility: :same_term)).to be_invalid
  end

  describe ".search" do
    it "名前や勉強中のことから探せる" do
      profile = create_profile(user, learning: "Rails基礎")
      expect(Profile.search("そら")).to include(profile)
      expect(Profile.search("rails")).to include(profile)
      expect(Profile.search("水族館")).not_to include(profile)
    end

    it "% や _ は、ふつうの文字として探す" do
      create_profile(user)
      expect(Profile.search("%")).to be_empty
    end
  end

  describe ".visible_to" do
    let(:same_term_user) { create_user("same@example.com") }
    let(:other_term_user) { create_user("other@example.com") }

    before do
      create_profile(same_term_user, term: 72)
      create_profile(other_term_user, term: 73)
    end

    it "全員に公開したプロフは、だれでも見られる" do
      profile = create_profile(user, visibility: :everyone)
      expect(Profile.visible_to(same_term_user)).to include(profile)
      expect(Profile.visible_to(other_term_user)).to include(profile)
    end

    it "同じ期だけのプロフは、同じ期の人だけが見られる" do
      profile = create_profile(user, visibility: :same_term)
      expect(Profile.visible_to(same_term_user)).to include(profile)
      expect(Profile.visible_to(other_term_user)).not_to include(profile)
    end

    it "同じ期だけのプロフは、プロフを書いていない人には見えない" do
      profile = create_profile(user, visibility: :same_term)
      expect(Profile.visible_to(create_user("none@example.com"))).not_to include(profile)
    end

    it "非公開のプロフは、自分だけが見られる" do
      profile = create_profile(user, visibility: :hidden)
      expect(Profile.visible_to(user)).to include(profile)
      expect(Profile.visible_to(same_term_user)).not_to include(profile)
    end
  end
end
