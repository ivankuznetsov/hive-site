# frozen_string_literal: true

require_relative "test_helper"

class NativeWebContentTest < Minitest::Test
  CANONICAL_WEB_ENV = %w[
    HIVE_WEB_APP_DIR
    HIVE_WEB_ORIGIN
    HIVE_WEB_STORAGE_DIR
    HIVE_WEB_LOCAL_LOOPBACK
    HIVE_WEB_DIFF_TIMEOUT_SEC
    HIVE_WEB_CLONE_TIMEOUT_SEC
  ].freeze

  LEGACY_WEB_ENV = %w[
    HIVEBOX_WEB_APP_DIR
    HIVEBOX_ORIGIN
    HIVEBOX_STORAGE_DIR
    HIVEBOX_LOCAL_LOOPBACK
    HIVEBOX_DIFF_TIMEOUT_SEC
    HIVEBOX_CLONE_TIMEOUT_SEC
  ].freeze

  def test_ordinary_install_and_getting_started_lead_with_native_setup
    %w[_includes/landing/install.html docs/getting-started.md].each do |path|
      content = read(path)
      assert_match(/hive setup\b.*\bhive web status\b/m, content, path)
      refute_match(%r{/(?:box\.sh|box\.ps1)}, content, path)
    end
  end

  def test_command_pages_publish_versioned_state_contracts
    setup = read("docs/commands/setup.md")
    web = read("docs/commands/web.md")

    assert_includes setup, "hive-setup.v1"
    assert_includes setup, "hive setup --no-bootstrap --json"
    assert_includes setup, "manager_unavailable"
    assert_includes web, "hive-web-status.v1"
    assert_includes web, "hive-web-install.v1"

    %w[installed enabled running ready].each do |state|
      assert_includes setup, state
      assert_includes web, state
    end

    assert_includes web, "Status is read-only"
    assert_includes web, "hive web install --force"
  end

  def test_configuration_names_canonical_and_migrating_environment_variables
    configuration = read("docs/configuration.md")

    (CANONICAL_WEB_ENV + LEGACY_WEB_ENV).each do |name|
      assert_includes configuration, name
    end

    assert_includes configuration, "HIVE_WEB_BUNDLE_URL"
    assert_includes configuration, "HIVE_WEB_BUNDLE_SHA256"
  end

  def test_hivebox_archive_routes_new_users_to_native_hive
    archive = read("box/index.md")

    assert_includes archive, "Hivebox is discontinued"
    assert_includes archive, "/docs/getting-started/"
    refute_includes archive, "include box/install.html"
  end

  private

  def read(path)
    File.read(File.join(ROOT, path), encoding: "UTF-8")
  end
end
