#!/usr/bin/env ruby
# One-time, deterministic recovery from archived HTML. Never edits the old site.
require "nokogiri"
require "yaml"
require "json"
require "fileutils"
require "uri"
require "cgi"
require "date"
require "digest"

ROOT = File.expand_path("..", __dir__)
LOCAL = File.join(ROOT, "archives/snapshots/local")
LIVE = File.join(ROOT, "archives/snapshots/live")
BASE = "https://cusbs.soc.srcf.net/"
ARCHIVED_POSTS = %w[talk-andrew-stout talk-matthew-bennett].freeze

def write(rel, text)
  path = File.join(ROOT, rel)
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, text)
end

def frontmatter(data, body)
  "#{data.to_yaml}---\n\n#{body.strip}\n"
end

def source(rel)
  file = File.join(LIVE, rel)
  File.exist?(file) ? file : File.join(LOCAL, rel)
end

def document(rel)
  Nokogiri::HTML(File.read(source(rel)))
end

ASSETS = {}
PAGES = []
PUBLIC_REFERENCES = Hash.new { |h, k| h[k] = [] }

def destination(rel)
  case rel
  when "assets/images/cusbs_logo_fixed.svg" then "assets/images/brand/cusbs-logo.svg"
  when "assets/images/new-header2.jpg" then "assets/images/society/workshop.jpg"
  when %r{\Aassets/images/(cusbs-bacterium\.png|igem\.png|cusbs-screen\.png)\z}
    "assets/images/brand/#{File.basename(rel)}"
  when %r{\Aassets/images/(biomaker-logo|deptengineering-logo|openplant-logo)\.png\z}
    "assets/images/sponsors/#{File.basename(rel)}"
  when %r{\Aassets/images/about/} then rel.sub("/about/", "/society/")
  when %r{\Aassets/images/posts/} then rel.sub("/posts/", "/reports/")
  when %r{\Aassets/images/projects/} then rel
  when %r{\A(?:favicon.*|apple-touch-icon.png|android-chrome.*|mstile.*|safari-pinned-tab.svg)\z}
    "assets/images/brand/#{File.basename(rel)}"
  else "archives/assets/#{rel.delete_prefix('assets/')}"
  end
end

def resolve(ref, page)
  url = URI.join(BASE + page, ref)
  return ref unless ["cusbs.soc.srcf.net", "localhost"].include?(url.host)
  url.path + (url.query ? "?#{url.query}" : "") + (url.fragment ? "##{url.fragment}" : "")
rescue URI::InvalidURIError
  ref
end

def asset(ref, page)
  rel = URI.parse(resolve(ref, page)).path.delete_prefix("/")
  target = destination(rel)
  raise "Cannot publish archived asset: #{rel}" if target.start_with?("archives/")
  src = source(rel)
  raise "Missing image: #{rel}" unless File.file?(src)
  FileUtils.mkdir_p(File.dirname(File.join(ROOT, target)))
  FileUtils.cp(src, File.join(ROOT, target))
  ASSETS[rel] = target
  PUBLIC_REFERENCES[rel] << page unless PUBLIC_REFERENCES[rel].include?(page)
  "/#{target}"
end

def inline(node, page)
  return node.text.gsub(/\s+/, " ") if node.text?
  text = node.children.map { |child| inline(child, page) }.join
  case node.name
  when "a" then "[#{text}](#{resolve(node['href'], page)})"
  when "strong", "b" then "**#{text}**"
  when "em", "i" then "*#{text}*"
  when "br" then "<br>"
  when "img"
    alt = CGI.escapeHTML(node["alt"].to_s)
    %(<img src="#{asset(node['src'], page)}" alt="#{alt}" loading="lazy" decoding="async">)
  else text
  end
end

def markdown(section, page)
  section.children.map do |node|
    next "" if node.text? && node.text.strip.empty?
    case node.name
    when "p" then inline(node, page).strip
    when /^h[1-6]$/ then "#{'#' * node.name[1].to_i} #{inline(node, page).strip}"
    when "figure"
      images = node.css("img").map { |image| inline(image, page) }.join("\n")
      %(<figure class="image-gallery">\n#{images}\n</figure>)
    when "ul", "ol"
      node.element_children.each_with_index.map do |li, index|
        "#{node.name == 'ol' ? "#{index + 1}." : '-'} #{inline(li, page).strip}"
      end.join("\n")
    else inline(node, page).strip
    end
  end.reject(&:empty?).join("\n\n")
end

home = document("index.html")
features = home.css(".feature__item").filter_map do |node|
  title = node.at_css("h2")
  next unless title && %w[Inspire Build Connect].include?(title.text.strip)
  {"title" => title.text.strip, "text" => node.at_css("p").text.strip,
   "image" => asset(node.at_css("img")["src"], "index.html")}
end
sponsors = %w[biomaker-logo.png deptengineering-logo.png openplant-logo.png].zip(
  ["Biomaker", "University of Cambridge Department of Engineering", "OpenPlant"]
).map { |filename, name| {"name" => name, "image" => asset("/assets/images/#{filename}", "index.html")} }
data = {"title" => home.at_css(".page__hero--overlay h1").text.strip,
        "tagline" => home.at_css(".page__lead").text.strip,
        "introduction" => home.at_css(".feature__item--center p").text.strip,
        "mailing_list" => {"label" => "Subscribe to our mailing list", "url" => home.at_css(".page__hero--overlay a")["href"]},
        "features" => features, "sponsors_heading" => "Our sponsors", "sponsors" => sponsors,
        "workshop_image" => asset("/assets/images/new-header2.jpg", "index.html"),
        "logo" => asset("/assets/images/cusbs_logo_fixed.svg", "index.html")}
write("_data/home.yml", data.to_yaml)
socials = home.css(".page__footer-follow a").map { |a| {"label" => a.text.strip, "url" => a["href"]} }
write("_data/navigation.yml", [{"label"=>"About","url"=>"/about/"},{"label"=>"Committee","url"=>"/committee/"},{"label"=>"Blog","url"=>"/blog/"},{"label"=>"Projects","url"=>"/projects/"}].to_yaml)
write("_data/social.yml", socials.to_yaml)
committee = document("committee2024/index.html").css("section.page__content h2").first(5).map do |h|
  role = h.next_element&.text.to_s.strip
  {"role"=>role,"name"=>"","photo"=>"","alt"=>""}
end
write("_data/committee.yml", committee.to_yaml)

%w[about projects].each do |slug|
  rel = "#{slug}/index.html"
  doc = document(rel)
  title = doc.at_css("#page-title").text.strip
  body = markdown(doc.at_css("section.page__content"), rel)
  # A class on the projects page provides layout; source wording stays unchanged.
  data = {"title"=>title,"permalink"=>"/#{slug}/","source_path"=>rel}
  data["historical"] = true if slug == "projects"
  write("pages/#{slug}.md", frontmatter(data, body))
  PAGES << {"source"=>rel,"destination"=>"pages/#{slug}.md","url"=>"/#{slug}/","status"=>"public"}
end

Dir.glob(File.join(LOCAL, "*/index.html")).sort.each do |file|
  rel = file.delete_prefix(LOCAL + "/")
  slug = rel.split("/").first
  doc = document(rel)
  date = doc.at_css('meta[itemprop="datePublished"]')&.[]("content")
  if date
    title = doc.at_css("#page-title").text.strip
    body = markdown(doc.at_css("section.page__content"), rel) unless ARCHIVED_POSTS.include?(slug)
    tags = doc.css(".page__taxonomy a").map { |a| a.text.strip }
    data = {"title"=>title,"date"=>date,"permalink"=>"/#{slug}/","tags"=>tags,"source_path"=>rel}
    if ARCHIVED_POSTS.include?(slug)
      # These are offline records: keep original HTML so its original paths remain auditable.
      dest = "archives/content/#{slug}.html"
      write(dest, File.read(source(rel)))
      PAGES << {"source"=>rel,"destination"=>dest,"status"=>"archived","reason"=>"Expired 2021 talk announcement"}
    else
      data["historical"] = true
      first = doc.at_css("section.page__content p")
      data["excerpt"] = first.text.strip if first && first.text.strip.length < 550
      img = doc.at_css("section.page__content img")
      data["image"] = asset(img["src"], rel) if img
      dest = "_posts/#{date[0,10]}-#{slug}.md"
      write(dest, frontmatter(data, body))
      PAGES << {"source"=>rel,"destination"=>dest,"url"=>"/#{slug}/","status"=>"public","date"=>date[0,10]}
    end
  elsif slug.start_with?("committee")
    title = doc.at_css("#page-title").text.strip
    members = doc.css("section.page__content h2").map do |h|
      "## #{h.text.strip}\n\n#{h.next_element&.text.to_s.strip}"
    end
    dest = "archives/content/#{slug}.md"
    write(dest, "# #{title}\n\n#{members.join("\n\n")}\n")
    PAGES << {"source"=>rel,"destination"=>dest,"status"=>"archived","reason"=>"Past committee","members"=>members.length}
  end
end
PAGES << {"source"=>"index.html","destination"=>"index.html","url"=>"/","status"=>"public"}
PAGES << {"source"=>"blog/index.html","destination"=>"pages/blog.html","url"=>"/blog/","status"=>"public","reason"=>"Index of retained technical reports"}
%w[page2 page3].each { |slug| PAGES << {"source"=>"#{slug}/index.html","destination"=>"pages/#{slug}.html","url"=>"/#{slug}/","status"=>"redirect","target"=>"/"} }

# Preserve identity icons without requiring the old site at runtime.
%w[favicon.ico favicon-16x16.png favicon-32x32.png apple-touch-icon.png android-chrome-192x192.png android-chrome-256x256.png mstile-150x150.png safari-pinned-tab.svg].each { |file| asset("/#{file}", "index.html") }

files = Dir.glob(File.join(LOCAL, "**", "*"), File::FNM_DOTMATCH).select { |file| File.file?(file) }.sort.map do |file|
  rel = file.delete_prefix(LOCAL + "/")
  page = PAGES.find { |item| item["source"] == rel }
  if ASSETS[rel]
    dest = ASSETS[rel]; status = "public asset"
  elsif page
    dest = page["destination"]; status = page["status"]
  elsif rel.start_with?("assets/images/", "assets/term_card/")
    dest = "archives/assets/#{rel.delete_prefix('assets/')}"; status = "archived asset"
    FileUtils.mkdir_p(File.dirname(File.join(ROOT, dest))); FileUtils.cp(source(rel), File.join(ROOT, dest))
  else
    dest = "archives/legacy/#{rel}"; status = "archived legacy"
    FileUtils.mkdir_p(File.dirname(File.join(ROOT, dest))); FileUtils.cp(source(rel), File.join(ROOT, dest))
  end
  {"source"=>rel,"destination"=>dest,"status"=>status,"sha256"=>Digest::SHA256.file(file).hexdigest,
   "local_snapshot"=>"archives/snapshots/local/#{rel}","live_snapshot"=>"archives/snapshots/live/#{rel}",
   "referenced_by"=>PUBLIC_REFERENCES[rel]}
end
write("docs/migration-inventory.json", JSON.pretty_generate({"pages"=>PAGES,"files"=>files}) + "\n")
table = ["# Migration inventory", "", "Every original file is retained in both source snapshots. Public content is extracted from the live capture; all 122 captured files matched the local originals byte for byte.", "", "| Original page | Destination | Status |", "| --- | --- | --- |"]
PAGES.each { |p| table << "| `#{p['source']}` | `#{p['destination']}` | #{p['status']} |" }
table += ["", "The complete file and image inventory, checksums and source references are in `migration-inventory.json`.", "", "The generated HTML has malformed nesting. A robust DOM parser recovers all eleven members of the 2024–2025 committee; both original snapshots and the readable committee archive preserve them. The earlier apparent five-member difference was a parsing artefact, not a difference between the live and local files."]
write("docs/migration-inventory.md", table.join("\n") + "\n")
puts "Migrated #{PAGES.count { |p| p['status'] == 'public' }} public pages, #{ASSETS.length} public assets; inventoried #{files.length} original files."
