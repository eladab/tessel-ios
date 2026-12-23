#!/usr/bin/env ruby
# frozen_string_literal: true

require "yaml"

root = File.expand_path("..", __dir__)
spec = YAML.load_file(File.join(root, "project.yml"))
abort "project name" unless spec["name"] == "Tessel"

targets = spec.fetch("targets")
%w[Tessel TesselTests TesselUITests].each do |name|
  abort "missing target #{name}" unless targets.key?(name)
end

app_bundle = targets["Tessel"].dig("settings", "base", "PRODUCT_BUNDLE_IDENTIFIER")
abort "app bundle id must be $(APP_BUNDLE_IDENTIFIER)" unless app_bundle == "$(APP_BUNDLE_IDENTIFIER)"

test_bundle = targets["TesselTests"].dig("settings", "base", "PRODUCT_BUNDLE_IDENTIFIER")
abort "unit test bundle id" unless test_bundle == "$(APP_BUNDLE_IDENTIFIER).tests"

ui_bundle = targets["TesselUITests"].dig("settings", "base", "PRODUCT_BUNDLE_IDENTIFIER")
abort "ui test bundle id" unless ui_bundle == "$(APP_BUNDLE_IDENTIFIER).uitests"

deployment = spec.dig("options", "deploymentTarget", "iOS")
abort "deployment target" unless deployment == "17.0"

package_path = spec.dig("packages", "GameCore", "path")
abort "GameCore package path" unless package_path == "Packages/GameCore"

app_products = Array(targets["Tessel"]["dependencies"]).map { |item| item.is_a?(Hash) ? item["product"] : nil }
abort "app must link GameCore" unless app_products.include?("GameCore")

scheme_targets = spec.dig("schemes", "Tessel", "test", "targets") || []
names = scheme_targets.map { |item| item.is_a?(Hash) ? item["name"] : item }
abort "scheme is missing unit tests" unless names.include?("TesselTests")
abort "scheme is missing UI tests" unless names.include?("TesselUITests")

text = File.read(File.join(root, "project.yml"))
abort "project.yml must not hardcode a team id" if text.match?(/DEVELOPMENT_TEAM\s*:/)
abort "project.yml must not hardcode the placeholder bundle id" if text.include?("com.eladab.pipelinestarter")
abort "project.yml must hide the status bar" unless text.include?("INFOPLIST_KEY_UIStatusBarHidden")
abort "display name must be Tessel" unless text.include?("INFOPLIST_KEY_CFBundleDisplayName: Tessel")

fastfile = File.read(File.join(root, "fastlane", "Fastfile"))
abort "Fastfile scheme must be Tessel" unless fastfile.include?('scheme: "Tessel"')
abort "Fastfile project must be Tessel.xcodeproj" unless fastfile.include?("Tessel.xcodeproj")

puts "project.yml structure ok"
