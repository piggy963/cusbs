#!/usr/bin/env ruby
# Build first: bundle exec jekyll build. This verifies migration behaviour, not templates.
require "nokogiri"
require "json"
require "digest"
require "uri"
require "pathname"
require "optparse"

root = File.expand_path("..", __dir__)
options = {}
OptionParser.new { |parser| parser.on("--original DIR") { |value| options[:original] = File.expand_path(value) } }.parse!
site = File.join(root, "_site")
abort "Build _site first." unless File.directory?(site)
inventory = JSON.parse(File.read(File.join(root, "docs/migration-inventory.json")))
failures = []
checks = 0
check = lambda do |condition, message|
  checks += 1
  failures << message unless condition
end
normalize = ->(node) { node&.text.to_s.gsub(/[[:space:]]+/, " ").strip }
parse = ->(path) { Nokogiri::HTML(File.read(path)) }

inventory["files"].each do |item|
  check.call(File.file?(File.join(root, item["destination"])), "Missing destination for #{item['source']}")
  %w[local_snapshot live_snapshot].each do |key|
    file = File.join(root, item[key])
    check.call(File.file?(file) && Digest::SHA256.file(file).hexdigest == item["sha256"], "Snapshot mismatch: #{item[key]}")
  end
  if item["status"] == "public asset"
    file = File.join(site, item["destination"])
    check.call(File.file?(file) && Digest::SHA256.file(file).hexdigest == item["sha256"], "Changed public image: #{item['destination']}")
  end
end

inventory["pages"].select { |page| page["status"] == "public" && !%w[index.html blog/index.html].include?(page["source"]) }.each do |page|
  src = parse.call(File.join(root, "archives/snapshots/live", page["source"]))
  file = File.join(site, page["url"], "index.html")
  check.call(File.file?(file), "Missing public page: #{page['url']}")
  next unless File.file?(file)
  built = parse.call(file)
  original_text = normalize.call(src.at_css("section.page__content"))
  migrated_text = normalize.call(built.at_css(".source-content"))
  check.call(original_text == migrated_text, "Text differs on #{page['url']}\n  original: #{original_text[0,140]}\n  migrated: #{migrated_text[0,140]}")
  source_blocks = src.css("section.page__content p, section.page__content li, section.page__content h2, section.page__content h3").map { |n| normalize.call(n) }.reject(&:empty?)
  built_blocks = built.css(".source-content p, .source-content li, .source-content h2, .source-content h3").map { |n| normalize.call(n) }.reject(&:empty?)
  check.call(source_blocks == built_blocks, "Text blocks/order differ on #{page['url']}")
  check.call(normalize.call(src.at_css("#page-title")) == normalize.call(built.at_css("h1")), "Title changed: #{page['url']}")
  check.call(src.css("section.page__content img").length == built.css(".source-content img").length, "Image count changed: #{page['url']}")
end

home = parse.call(File.join(site, "index.html"))
legacy_home = parse.call(File.join(root, "archives/snapshots/live/index.html"))
check.call(normalize.call(home.at_css("h1")) == normalize.call(legacy_home.at_css(".page__hero--overlay h1")), "Hero heading changed")
check.call(normalize.call(home.at_css(".hero-tagline")) == normalize.call(legacy_home.at_css(".page__lead")), "Hero tagline changed")
check.call(normalize.call(home.at_css(".source-home-introduction")) == normalize.call(legacy_home.at_css(".feature__item--center p")), "Homepage introduction changed")
legacy_features = legacy_home.css(".feature__item").select { |n| %w[Inspire Build Connect].include?(n.at_css("h2")&.text&.strip) }
legacy_features.zip(home.css(".mission-item")).each do |original, migrated|
  check.call(normalize.call(original.at_css("h2")) == normalize.call(migrated&.at_css("h2")) && normalize.call(original.at_css("p")) == normalize.call(migrated&.at_css("p")), "Homepage feature text changed")
end
check.call(!home.text.include?("Term Card"), "Obsolete term card still public")
committee = parse.call(File.join(site, "committee/index.html"))
check.call(committee.css(".committee-card").length == 5, "Expected five editable committee role slots")
check.call(committee.css(".committee-photo").empty?, "Committee should start without photos")
check.call(committee.css(".committee-details h2").all? { |h| h["class"] == "vacant-role" }, "Committee starts with unexpected names")
legacy_committee = parse.call(File.join(root, "archives/snapshots/live/committee2024/index.html"))
check.call(legacy_committee.css("section.page__content h2").size == 11, "The complete 2024 committee was not preserved")
check.call(File.read(File.join(root, "archives/content/committee2024.md")).scan(/^## /).size == 11, "Readable committee archive is incomplete")

html_files = Dir.glob(File.join(site, "**/*.html"))
html_files.each do |file|
  doc = parse.call(file)
  rel = Pathname.new(file).relative_path_from(Pathname.new(site)).to_s
  url = "https://cusbs.soc.srcf.net/#{rel}"
  check.call(doc.css("h1").size == 1, "Expected one h1: #{rel}") unless %w[page2/index.html page3/index.html].include?(rel)
  check.call(doc.css("img:not([alt])").empty?, "Image missing alt attribute: #{rel}")
  check.call(!File.read(file).include?("localhost:4000"), "localhost reference in #{rel}")
  ids = doc.css("[id]").map { |node| node["id"] }
  check.call(ids.uniq.size == ids.size, "Duplicate IDs in #{rel}")
  doc.css("a[href], img[src], link[href], script[src]").each do |node|
    ref = node["href"] || node["src"]
    next if ref.to_s.empty? || ref.start_with?("mailto:", "tel:", "data:")
    begin
      uri = URI.join(url, ref)
      next unless uri.host == "cusbs.soc.srcf.net"
      path = URI::DEFAULT_PARSER.unescape(uri.path).delete_prefix("/")
      target = File.join(site, path)
      target = File.join(target, "index.html") if File.directory?(target)
      check.call(File.file?(target), "Broken internal reference #{rel}: #{ref}")
      if uri.fragment && File.file?(target) && File.extname(target) == ".html"
        target_doc = parse.call(target)
        fragment = URI::DEFAULT_PARSER.unescape(uri.fragment)
        check.call(target_doc.css("[id]").any? { |n| n["id"] == fragment }, "Missing fragment #{rel}: #{ref}")
      end
    rescue URI::InvalidURIError
      check.call(false, "Invalid URL #{rel}: #{ref}")
    end
  end
end

%w[archives bin docs scripts Gemfile Gemfile.lock README.md .git _posts _data _includes _layouts].each do |path|
  check.call(!File.exist?(File.join(site, path)), "Private/source path leaked into build: #{path}")
end
archived = inventory["pages"].select { |page| page["status"] == "archived" }.map { |page| "/#{page['source'].delete_suffix('index.html')}" }
archived.each do |path|
  check.call(!File.exist?(File.join(site, path, "index.html")), "Archived page is public: #{path}")
  html_files.each do |file|
    doc = parse.call(file)
    check.call(doc.css("a[href]").none? { |node| node["href"] == path }, "Public link to archived page: #{path}")
  end
end
%w[feed.xml sitemap.xml robots.txt].each do |path|
  text = File.read(File.join(site, path))
  check.call(!text.include?("localhost") && !text.include?("/archives/"), "Invalid public metadata: #{path}")
  archived.each { |url| check.call(!text.include?(url), "Archived URL in #{path}: #{url}") }
end
feed = Nokogiri::XML(File.read(File.join(site, "feed.xml")))
check.call(feed.xpath("//*[local-name()='entry']").size == 9, "Feed must contain the nine retained reports")
svg = Nokogiri::XML(File.read(File.join(root, "assets/images/brand/hero-biology.svg"))) { |config| config.strict }
check.call(svg.root["viewBox"] == "0 0 640 480", "Hero viewBox changed")
%w[dish dna molecule].each { |id| check.call(!svg.at_xpath("//*[@id='#{id}']").nil?, "Missing editable hero group #{id}") }
check.call(svg.xpath("//*[local-name()='text' or local-name()='image' or local-name()='script']").empty?, "Hero must be text-free, vector-only and script-free")

if options[:original]
  baseline = JSON.parse(File.read(File.join(root, "docs/original-checksums.json")))
  current = Dir.glob(File.join(options[:original], "**/*")).select { |path| File.file?(path) }.map { |path| path.delete_prefix(options[:original] + "/") }.sort
  check.call(current == baseline.keys.sort, "Files added or removed in the original site")
  baseline.each do |rel, sha|
    path = File.join(options[:original], rel)
    check.call(File.file?(path) && Digest::SHA256.file(path).hexdigest == sha, "Original file modified: #{rel}")
  end
end

if failures.empty?
  puts "PASS: #{checks} checks; #{html_files.size} HTML pages; all migrated text, assets, links, archives and metadata verified."
else
  warn failures.join("\n")
  abort "FAIL: #{failures.size}/#{checks} checks failed."
end
