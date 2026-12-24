#!/usr/bin/env ruby
# Check deployment output without requiring editorial content to match the old site.
require "json"
require "nokogiri"
require "optparse"
require "pathname"
require "uri"
require "yaml"

root = File.expand_path("..", __dir__)
config = YAML.safe_load_file(File.join(root, "_config.yml"))
options = {url: config.fetch("url"), baseurl: config.fetch("baseurl", ""), destination: File.join(root, "_site")}
OptionParser.new do |parser|
  parser.on("--url ORIGIN") { |value| options[:url] = value }
  parser.on("--baseurl PATH") { |value| options[:baseurl] = value }
  parser.on("--destination DIR") { |value| options[:destination] = value }
end.parse!
site = File.expand_path(options[:destination])
abort "Build the site first: #{site}" unless File.directory?(site)
origin = URI(options[:url].delete_suffix("/"))
abort "--url must be an HTTPS origin" unless origin.scheme == "https" && origin.host && origin.path.empty?
baseurl = options[:baseurl].delete_suffix("/")
abort "--baseurl must be empty or start with /" unless baseurl.empty? || baseurl.start_with?("/")
base = "#{origin}#{baseurl}/"
failures = []
checks = 0
check = lambda do |condition, message|
  checks += 1
  failures << message unless condition
end
documents = {}
parse = ->(file) { documents[file] ||= Nokogiri::HTML(File.read(file)) }

reference = lambda do |ref, from, page_url|
  next if ref.to_s.empty? || ref.start_with?("mailto:", "tel:", "data:")
  begin
    uri = URI.join(page_url, ref)
    next unless [uri.scheme, uri.host, uri.port] == [origin.scheme, origin.host, origin.port]
    path = URI::DEFAULT_PARSER.unescape(uri.path)
    inside = baseurl.empty? || path == baseurl || path.start_with?("#{baseurl}/")
    check.call(inside, "URL escapes the deployment prefix in #{from}: #{ref}")
    next unless inside
    target = File.expand_path(path.delete_prefix(baseurl).delete_prefix("/"), site)
    next unless target == site || target.start_with?(site + "/")
    target = File.join(target, "index.html") if File.directory?(target)
    check.call(File.file?(target), "Broken internal reference in #{from}: #{ref}")
    if uri.fragment && File.file?(target) && File.extname(target) == ".html"
      fragment = URI::DEFAULT_PARSER.unescape(uri.fragment)
      check.call(parse.call(target).css("[id]").any? { |node| node["id"] == fragment }, "Missing fragment in #{from}: #{ref}")
    end
  rescue URI::InvalidURIError
    check.call(false, "Invalid URL in #{from}: #{ref}")
  end
end

%w[index.html about/index.html projects/index.html committee/index.html blog/index.html tags/index.html 404.html feed.xml sitemap.xml robots.txt site.webmanifest].each do |path|
  check.call(File.file?(File.join(site, path)), "Missing public file: #{path}")
end
%w[archives bin docs scripts vendor .github .git Gemfile Gemfile.lock README.md _posts _data _includes _layouts].each do |path|
  check.call(!File.exist?(File.join(site, path)), "Private/source path leaked into output: #{path}")
end

html_files = Dir.glob(File.join(site, "**/*.html"))
html_files.each do |file|
  rel = Pathname.new(file).relative_path_from(Pathname.new(site)).to_s
  page_url = URI.join(base, rel).to_s
  doc = parse.call(file)
  check.call(!File.read(file).include?("localhost"), "Localhost URL in #{rel}")
  check.call(doc.css("img:not([alt])").empty?, "Missing image alt attribute in #{rel}")
  doc.css("a[href], img[src], link[href], script[src], meta[property='og:image'], meta[property='og:url']").each do |node|
    reference.call(node["href"] || node["src"] || node["content"], rel, page_url)
  end
  canonical = doc.at_css("link[rel='canonical']")&.[]("href")
  route = %w[page2/index.html page3/index.html].include?(rel) ? "" : rel.delete_suffix("index.html")
  check.call(canonical == URI.join(base, route).to_s, "Incorrect canonical URL in #{rel}: #{canonical}")
  doc.css("meta[http-equiv='refresh']").each do |node|
    destination = node["content"].split(/url=/i, 2).last
    check.call(destination == "#{baseurl}/", "Incorrect homepage redirect in #{rel}")
  end
end

%w[feed.xml sitemap.xml].each do |rel|
  file = File.join(site, rel)
  next unless File.file?(file)
  xml = Nokogiri::XML(File.read(file)) { |settings| settings.strict }
  check.call(!File.read(file).match?(%r{localhost|/archives/}), "Private/local URL in #{rel}")
  xml.xpath("//*[local-name()='loc'] | //*[local-name()='link']/@href").each do |node|
    url = node.text
    check.call(url.start_with?(base), "Wrong production URL in #{rel}: #{url}")
    reference.call(url, rel, base)
  end
  xml.xpath("//*[local-name()='content']").each do |node|
    Nokogiri::HTML.fragment(node.text).css("a[href], img[src]").each do |element|
      reference.call(element["href"] || element["src"], rel, base)
    end
  end
end

manifest_file = File.join(site, "site.webmanifest")
if File.file?(manifest_file)
  manifest = JSON.parse(File.read(manifest_file))
  check.call(manifest["start_url"] == "#{baseurl}/", "Incorrect manifest start URL")
  manifest.fetch("icons").each { |icon| reference.call(icon.fetch("src"), "site.webmanifest", base) }
end
robots_file = File.join(site, "robots.txt")
check.call(File.read(robots_file).include?("Sitemap: #{base}sitemap.xml"), "Incorrect robots.txt sitemap URL") if File.file?(robots_file)

abort failures.join("\n") unless failures.empty?
puts "PASS: #{checks} deployment checks across #{html_files.size} HTML pages at #{base}"
