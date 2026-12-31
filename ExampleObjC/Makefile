export ARCHS = arm64 arm64e
export TARGET = iphone:clang:26.5:18.0

ROOTLESS ?= 0
INSTALL_TARGET_PROCESSES = SpringBoard PosterBoard Preferences
PACKAGE_VERSION = 1.0.0

ifeq ($(ROOTLESS),1)
	export THEOS_PACKAGE_SCHEME = rootless
endif

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = ActionSupportExampleObjC

ActionSupportExampleObjC_FILES = $(wildcard Sources/*.m)
ActionSupportExampleObjC_CFLAGS = -fobjc-arc -I../Headers
ActionSupportExampleObjC_FRAMEWORKS = UIKit
ActionSupportExampleObjC_INSTALL_PATH = /Library/ActionSupport/Actions

include $(THEOS_MAKE_PATH)/bundle.mk
