include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = EmeraldTokPrefs
EmeraldTokPrefs_FILES = ETPrefsRootController.m ../ETCommon.m ../ETEditor.m
EmeraldTokPrefs_CFLAGS = -fobjc-arc -I.. -Wno-deprecated-declarations -Wno-unused-function -Wno-unused-variable
EmeraldTokPrefs_FRAMEWORKS = UIKit Foundation
EmeraldTokPrefs_PRIVATE_FRAMEWORKS = Preferences
EmeraldTokPrefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/bundle.mk
