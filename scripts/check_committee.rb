#!/usr/bin/env ruby
# Render with populated data in memory, without changing the editable YAML.
require "jekyll"
require "nokogiri"
require "tmpdir"

root = File.expand_path("..", __dir__)
original = File.binread(File.join(root, "_data/committee.yml"))
Dir.mktmpdir("cusbs-committee-check-") do |destination|
  config = Jekyll.configuration("source"=>root,"destination"=>destination,"quiet"=>true)
  site = Jekyll::Site.new(config)
  site.reset
  site.read
  member = site.data["committee"].first
  member["name"] = "Example Member"
  member["photo"] = "/assets/images/society/workshop.jpg"
  member["alt"] = "Portrait example"
  site.generate
  site.render
  site.write
  doc = Nokogiri::HTML(File.read(File.join(destination, "committee/index.html")))
  card = doc.at_css(".committee-card")
  raise "Populated member name missing" unless card.at_css("h2").text == "Example Member"
  raise "Photo alt missing" unless card.at_css("img")["alt"] == "Portrait example"
  raise "Photo path missing" unless card.at_css("img")["src"] == member["photo"]
  raise "Other blank slots changed" unless doc.css(".committee-placeholder").size == 4
end
raise "Source data was modified" unless File.binread(File.join(root, "_data/committee.yml")) == original
puts "PASS: populated committee name/photo/alt render correctly; four empty slots remain; source YAML unchanged."
