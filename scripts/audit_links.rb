#!/usr/bin/env ruby
# Uses GET (rather than assuming a blocked HEAD response means a dead link).
require "nokogiri"
require "json"
require "net/http"
require "uri"
require "time"

ROOT = File.expand_path("..", __dir__)
BASE = "https://cusbs.soc.srcf.net/"

def fetch_link(original)
  uri = URI(original)
  redirects = []
  7.times do
    raise "Unsupported redirect scheme" unless %w[http https].include?(uri.scheme)
    response = nil
    body = +""
    Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 12, read_timeout: 15) do |http|
      request = Net::HTTP::Get.new(uri.request_uri)
      request["User-Agent"] = "CUSBS website link audit/1.0"
      http.request(request) do |result|
        response = result
        # Cap inspection at 256 KiB, enough to detect common expired-invitation messages.
        result.read_body { |part| body << part if body.bytesize < 262144 }
      end
    end
    code = response.code.to_i
    if (300..399).cover?(code) && response["location"]
      uri = URI.join(uri.to_s, response["location"])
      redirects << {"status"=>code,"url"=>uri.to_s}
      next
    end
    status = case code
             when 404, 410 then "dead"
             when 401 then "login_required"
             when 403, 429 then "blocked"
             when 200..299 then "reachable"
             else "unverified"
             end
    if code == 200 && (uri.host.to_s.start_with?("auth.") || uri.path.match?(%r{/(?:login|accounts/login|signin|authenticate)(?:/|$)}))
      status = "login_required"
    end
    if code == 200 && uri.host.to_s.include?("slack.com") && body.match?(/invite (?:link )?(?:is )?(?:no longer|expired|not active)|invitation has expired/i)
      status = "expired_invitation"
    end
    return {"status"=>status,"http_status"=>code,"final_url"=>uri.to_s,"redirects"=>redirects}
  end
  {"status"=>"unverified","error"=>"Too many redirects","redirects"=>redirects}
rescue => error
  {"status"=>"unverified","error"=>"#{error.class}: #{error.message}","redirects"=>redirects || []}
end

if __FILE__ == $PROGRAM_NAME
  references = Hash.new { |hash, key| hash[key] = {"legacy_pages"=>[],"public_pages"=>[]} }
  [["archives/snapshots/live", "legacy_pages"], ["_site", "public_pages"]].each do |directory, key|
    Dir.glob(File.join(ROOT, directory, "**/*.html")).sort.each do |file|
      rel = file.delete_prefix(File.join(ROOT, directory) + "/")
      doc = Nokogiri::HTML(File.read(file))
      doc.css("a[href]").each do |link|
        href = link["href"]
        next if href.to_s.empty?
        next if href.include?("/intent/tweet?") || href.include?("/sharer/sharer.php?") || href.include?("/shareArticle?")
        begin
          uri = URI.join(BASE + rel, href)
          next unless %w[http https].include?(uri.scheme)
          if uri.host == "cusbs.soc.srcf.net"
            next unless uri.path.start_with?("/tags/")
            next if key == "public_pages" && uri.fragment == "main"
          end
          references[uri.to_s][key] << rel unless references[uri.to_s][key].include?(rel)
        rescue URI::InvalidURIError
          next
        end
      end
    end
  end
  # URLs printed in the archived term card, not clickable anchors in its HTML.
  %w[https://bit.ly/cusynbiosoc_slack https://linktr.ee/cusynbiosoc].each do |url|
    references[url]["legacy_pages"] << "assets/term_card/termcard.png (printed URL; transcription)"
  end
  now = Time.now.utc.iso8601
  queue = Queue.new
  references.each { |url, refs| queue << [url, refs] }
  results = []
  mutex = Mutex.new
  workers = Array.new(6) do
    Thread.new do
      loop do
        url, refs = queue.pop(true)
        result = if URI(url).host == "localhost"
                   {"status"=>"invalid_internal_url","error"=>"Legacy build linked to localhost:4000; rebuilt internal URLs are corrected."}
                 else fetch_link(url)
                 end
        if URI(url).host == "cusbs.soc.srcf.net" && URI(url).path.start_with?("/tags/")
          tag_file = File.join(ROOT, "_site/tags/index.html")
          fragment = URI(url).fragment
          tags = Nokogiri::HTML(File.read(tag_file))
          result["legacy_status"] = result["status"]
          result["status"] = tags.css("[id]").any? { |node| node["id"] == fragment } ? "fixed_in_rebuild" : "archived_missing_route"
        end
        mutex.synchronize { results << {"url"=>url,"checked_at"=>now}.merge(refs).merge(result) }
      rescue ThreadError
        break
      end
    end
  end
  workers.each(&:join)
  results.sort_by! { |row| row["url"] }
  File.write(File.join(ROOT, "docs/link-audit.json"), JSON.pretty_generate({"checked_at"=>now,"links"=>results}) + "\n")
  lines = ["# Link audit", "", "Checked #{now}. GET requests follow redirects. A blocked response, login barrier, TLS/DNS failure or timeout does not prove that a destination is dead. HTTP 200 means the endpoint responded, not that a social account or invitation is active. Mailboxes cannot be validated with an HTTP request.", "", "Internal tag URLs are checked against the old production site and then classified against the rebuilt files: `fixed_in_rebuild` means the new route and anchor work; `archived_missing_route` refers only to tags on archived talks. All rebuilt internal links are checked separately by `scripts/verify.rb`.", "", "Legacy share-widget URLs embed localhost and have been replaced by ordinary navigation. Original targets remain in the snapshots. Confirmed dead external destinations are preserved in the public prose or contact data, and flagged here rather than silently replaced.", "", "| URL | Result | HTTP | Used publicly |", "| --- | --- | --- | --- |"]
  results.each do |row|
    lines << "| #{row['url'].gsub('|','%7C')} | #{row['status']} | #{row['http_status'] || '—'} | #{row['public_pages'].empty? ? 'No (legacy/archive)' : 'Yes'} |"
  end
  lines += ["", "Full referring pages, redirect chains and failure details are in `link-audit.json`.", "", "Printed poster URLs are included for historical reference; their transcription should be checked against the archived term-card image before reuse.", "", "No replacement social handle, invitation or mailing-list address has been guessed."]
  File.write(File.join(ROOT, "docs/link-audit.md"), lines.join("\n") + "\n")
  puts results.group_by { |row| row["status"] }.transform_values(&:length).to_json
end
