require "spec_helper"
ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
abort("本番環境ではテストを実行できません") if Rails.env.production?
require "rspec/rails"
require_relative "support/test_helpers"

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  config.include TestHelpers
  config.include ActionDispatch::TestProcess::FixtureFile, type: :request
  config.fixture_paths = [ Rails.root.join("spec/fixtures") ]

  # テストで作ったデータを、1つ終わるごとに元に戻す
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!
end
