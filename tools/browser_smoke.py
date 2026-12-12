from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(args=["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"])
    page = browser.new_page(viewport={"width": 1280, "height": 720})
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.on("console", lambda msg: print(msg.type, msg.text))
    try:
        page.goto("http://127.0.0.1:8765/", wait_until="load")
        page.locator("#status").wait_for(state="detached", timeout=120000)
        page.wait_for_timeout(4000)
        canvas = page.locator("#canvas")
        assert canvas.is_visible()
        assert canvas.evaluate("(c) => c.width > 0 && c.height > 0")
        canvas.click(position={"x": 640, "y": 360})
        page.wait_for_timeout(1500)
        assert not errors, errors
        print("PASS: browser startup and pointer input")
        page.set_viewport_size({"width": 390, "height": 844})
        page.wait_for_timeout(1500)
        assert canvas.is_visible()
        assert canvas.evaluate("(c) => c.width > 0 && c.height > 0")
        page.screenshot(path="browser-portrait.png")
        page.set_viewport_size({"width": 844, "height": 390})
        page.wait_for_timeout(1500)
        assert canvas.is_visible()
        assert not errors, errors
        print("PASS: portrait and landscape viewport transitions")
        touch_page = browser.new_page(viewport={"width": 844, "height": 390}, is_mobile=True, has_touch=True)
        touch_errors = []
        touch_page.on("pageerror", lambda error: touch_errors.append(str(error)))
        touch_page.goto("http://127.0.0.1:8765/", wait_until="load")
        touch_page.locator("#status").wait_for(state="detached", timeout=120000)
        touch_canvas = touch_page.locator("#canvas")
        assert touch_canvas.is_visible()
        touch_page.touchscreen.tap(422, 195)
        touch_page.wait_for_timeout(1000)
        assert not touch_errors, touch_errors
        touch_page.screenshot(path="browser-touch.png")
        print("PASS: emulated mobile touch input")
    finally:
        page.screenshot(path="browser-runtime.png")
        browser.close()
