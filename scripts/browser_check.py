#!/usr/bin/env python3
"""Optional Firefox QA. Install selenium separately; not needed to build the site."""
import argparse
import json
from pathlib import Path
import shutil
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.firefox.options import Options
from selenium.webdriver.firefox.service import Service
from selenium.webdriver.support.ui import WebDriverWait

parser = argparse.ArgumentParser()
parser.add_argument("--base-url", default="http://127.0.0.1:8765")
parser.add_argument("--firefox", default=shutil.which("firefox"))
parser.add_argument("--geckodriver", default=shutil.which("geckodriver"))
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
out = root / "docs/previews"
out.mkdir(parents=True, exist_ok=True)
options = Options()
options.binary_location = args.firefox
options.add_argument("-headless")
options.enable_bidi = True
options.set_preference("layout.css.devPixelsPerPx", "1.0")
options.set_preference("browser.aboutwelcome.enabled", False)
options.set_preference("datareporting.policy.dataSubmissionEnabled", False)
driver = webdriver.Firefox(service=Service(executable_path=args.geckodriver), options=options)
checks = []
routes = ["/", "/about/", "/committee/", "/projects/", "/blog/", "/tags/", "/openscope-automation/", "/workshop-4-testing-the-gene-circuit-11-november/"]
try:
    for width in (1440, 768, 390, 320):
        # Firefox's desktop window has a minimum size. BiDi sets the content
        # viewport itself, so narrow phone checks test their actual CSS width.
        driver.browsing_context.set_viewport(context=driver.current_window_handle, viewport={"width": width, "height": 1050}, device_pixel_ratio=1)
        assert driver.execute_script("return innerWidth") == width, "Browser did not apply the requested CSS viewport"
        for route in routes:
            driver.get(args.base_url + route)
            driver.execute_script("document.querySelectorAll('img').forEach(image => image.loading = 'eager')")
            WebDriverWait(driver, 15).until(lambda d: d.execute_script("return Array.from(document.images).every(image => image.complete && image.naturalWidth > 0)"))
            assert driver.execute_script("return document.documentElement.scrollWidth <= innerWidth"), f"Horizontal overflow: {width}px {route}"
            assert driver.find_element(By.TAG_NAME, "h1").is_displayed(), f"Heading hidden: {route}"
            checks.append(f"{width}px {route}: no overflow; images loaded; heading visible")
            if (width, route) in {(1440, "/"), (390, "/"), (1440, "/projects/"), (1440, "/blog/"), (390, "/committee/"), (390, "/openscope-automation/")}:
                name = "home" if route == "/" else route.strip("/")
                driver.save_full_page_screenshot(str(out / f"{name}-{width}.png"))
    driver.browsing_context.set_viewport(context=driver.current_window_handle, viewport={"width": 1440, "height": 1050}, device_pixel_ratio=1)
    driver.get(args.base_url + "/")
    driver.find_element(By.TAG_NAME, "body").send_keys(Keys.TAB)
    assert driver.switch_to.active_element.get_attribute("class") == "skip-link", "Skip link is not first keyboard stop"
    assert driver.switch_to.active_element.is_displayed(), "Focused skip link is hidden"
    driver.switch_to.active_element.send_keys(Keys.ENTER)
    assert driver.execute_script("return document.activeElement.id") == "main", "Skip link did not focus content"
    checks.append("Keyboard: first stop reveals skip link; Enter focuses main content")
    driver.get(args.base_url + "/")
    for _ in range(3):
        driver.switch_to.active_element.send_keys(Keys.TAB)
    focused = driver.switch_to.active_element
    assert focused.text == "About", f"Unexpected keyboard navigation stop: {focused.text}"
    assert driver.execute_script("return getComputedStyle(document.activeElement).outlineStyle") != "none", "Keyboard focus outline missing"
    focused.send_keys(Keys.ENTER)
    WebDriverWait(driver, 10).until(lambda d: d.current_url.rstrip("/").endswith("/about"))
    checks.append("Keyboard: navigation focus is visible and Enter opens About")
    footer_link = driver.find_element(By.CSS_SELECTOR, ".site-footer a")
    footer_link.send_keys(Keys.TAB)
    assert driver.execute_script("return getComputedStyle(document.activeElement).outlineColor") == "rgb(146, 182, 68)", "Footer focus must contrast against its navy background"
    checks.append("Keyboard: footer links use a contrasting green focus outline")
    record = {"browser": driver.capabilities.get("browserVersion"), "checks": checks, "screenshots": sorted(p.name for p in out.glob("*.png"))}
    (root / "docs/browser-check.json").write_text(json.dumps(record, indent=2) + "\n")
    print(f"PASS: {len(checks)} Firefox checks; screenshots in {out}")
finally:
    driver.quit()
