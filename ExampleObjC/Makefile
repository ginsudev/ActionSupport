export ARCHS = arm64 arm64e
export TARGET = iphone:clang:26.5:18.0

ROOTLESS ?= 0
ROOTHIDE ?= 0
INSTALL_TARGET_PROCESSES = SpringBoard PosterBoard Preferences
PACKAGE_VERSION = 0.1.0

ifeq ($(ROOTLESS),1)
	export THEOS_PACKAGE_SCHEME = rootless
endif

# RootHide can use rootless binaries, but its packages have no /var/jb folder.
ifeq ($(ROOTHIDE),1)
	export THEOS_PACKAGE_SCHEME = rootless
	override THEOS_PACKAGE_INSTALL_PREFIX :=
	override THEOS_PACKAGE_ARCH := iphoneos-arm64e
endif

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = ActionSupportExampleObjC

ActionSupportExampleObjC_FILES = $(wildcard Sources/*.m)
ActionSupportExampleObjC_CFLAGS = -fobjc-arc -I../Headers
ActionSupportExampleObjC_FRAMEWORKS = UIKit
ActionSupportExampleObjC_INSTALL_PATH = /Library/ActionSupport/Actions

include $(THEOS_MAKE_PATH)/bundle.mk
