require "test_helper"
require "open3"
require "tmpdir"

class SessionCookieTest < ActionDispatch::IntegrationTest
  test "the app's session cookie is named for this checkout" do
    get root_path
    assert_response :success
    names = Array(response.headers["Set-Cookie"]).flat_map { _1.split("\n") }.map { _1[/\A[^=]+/] }
    assert_includes names, Petshop.session_key(Rails.root, local: true)
    assert_not_includes names, "_petshop_session"
  end

  test "two checkouts get different names, and one checkout keeps its name" do
    Dir.mktmpdir do |dir|
      first, second, link = %w[first second link].map { File.join(dir, _1) }
      [first, second].each { Dir.mkdir(_1) }
      File.symlink(first, link)

      name = Petshop.session_key(first, local: true)
      assert_match(/\A_petshop_session_[0-9a-f]{12}\z/, name)
      assert_equal name, Petshop.session_key(Pathname(link), local: true)
      assert_not_equal name, Petshop.session_key(second, local: true)
    end
  end

  test "outside local environments the name is the Rails default" do
    assert_equal "_petshop_session", Petshop.session_key("/not/a/checkout", local: false)
  end

  test "a production boot uses the Rails default name" do
    Dir.mktmpdir do |dir|
      env = { "RAILS_ENV" => "production", "SECRET_KEY_BASE_DUMMY" => "1", "XDG_STATE_HOME" => dir }
      script = %q(puts "session_key=#{Rails.application.config.session_options[:key]}")
      output, status = Open3.capture2e(env, RbConfig.ruby, "bin/rails", "runner", script, chdir: Rails.root.to_s)
      assert status.success?, output
      assert_includes output.lines(chomp: true), "session_key=_petshop_session"
    end
  end
end
