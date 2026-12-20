TARGET := iphone:clang:latest:14.0
INSTALL_TARGET_PROCESSES = TikTok
ARCHS = arm64 arm64e

# Default to the rootless scheme (Dopamine / palera1n rootless).
# For a rootful package: make THEOS_PACKAGE_SCHEME=rootful package
THEOS_PACKAGE_SCHEME ?= rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = EmeraldTok
EmeraldTok_FILES = Tweak.xm ETCommon.m ETEditor.m ETMenuButton.m
EmeraldTok_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unused-function -Wno-unused-variable
EmeraldTok_FRAMEWORKS = UIKit Foundation CoreFoundation CoreGraphics QuartzCore AVFoundation LocalAuthentication

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += prefs
include $(THEOS)/makefiles/aggregate.mk

after-install::
	install.exec "killall -9 TikTok || true"
