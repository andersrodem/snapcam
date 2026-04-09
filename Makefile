.PHONY: build install uninstall run clean

APP_NAME    = SnapCam
BIN_DIR     = $(HOME)/.local/bin
APP_BUNDLE  = /Applications/$(APP_NAME).app
CONTENTS    = $(APP_BUNDLE)/Contents
LAUNCH_AGENT = $(HOME)/Library/LaunchAgents/com.snapcam.app.plist

build:
	swift build -c release

run: build
	.build/release/$(APP_NAME)

install: build
	@# Install binary
	mkdir -p $(BIN_DIR)
	cp .build/release/$(APP_NAME) $(BIN_DIR)/$(APP_NAME)
	@# Create .app bundle (launcher shell script calls the real binary)
	mkdir -p $(CONTENTS)/MacOS $(CONTENTS)/Resources
	cp Resources/Info.plist $(CONTENTS)/
	cp Resources/AppIcon.icns $(CONTENTS)/Resources/
	@printf '#!/bin/bash\nexec "$(BIN_DIR)/$(APP_NAME)"\n' > $(CONTENTS)/MacOS/$(APP_NAME)-launcher
	chmod +x $(CONTENTS)/MacOS/$(APP_NAME)-launcher
	codesign --force --sign - $(APP_BUNDLE) 2>/dev/null || true
	@# Launch agent (start on login)
	@mkdir -p $(HOME)/Library/LaunchAgents
	@printf '<?xml version="1.0" encoding="UTF-8"?>\n\
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n\
<plist version="1.0">\n\
<dict>\n\
    <key>Label</key>\n\
    <string>com.snapcam.app</string>\n\
    <key>ProgramArguments</key>\n\
    <array>\n\
        <string>$(BIN_DIR)/$(APP_NAME)</string>\n\
    </array>\n\
    <key>RunAtLoad</key>\n\
    <true/>\n\
    <key>KeepAlive</key>\n\
    <false/>\n\
</dict>\n\
</plist>\n' > $(LAUNCH_AGENT)
	@echo ""
	@echo "Installed:"
	@echo "  Binary:       $(BIN_DIR)/$(APP_NAME)"
	@echo "  App:          $(APP_BUNDLE)"
	@echo "  Login item:   $(LAUNCH_AGENT)"
	@echo ""
	@echo "SnapCam will start automatically on login."
	@echo "You can also launch from Finder or run: open $(APP_BUNDLE)"

uninstall:
	rm -f $(BIN_DIR)/$(APP_NAME)
	rm -rf $(APP_BUNDLE)
	launchctl unload $(LAUNCH_AGENT) 2>/dev/null || true
	rm -f $(LAUNCH_AGENT)
	@echo "Uninstalled SnapCam"

clean:
	swift package clean
	rm -rf build
