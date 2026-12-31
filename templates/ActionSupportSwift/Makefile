export ARCHS = arm64 arm64e
export TARGET = iphone:clang:26.5:18.0

ROOTLESS ?= 0
INSTALL_TARGET_PROCESSES = SpringBoard PosterBoard Preferences

ifeq ($(ROOTLESS),1)
	export THEOS_PACKAGE_SCHEME = rootless
endif

include @@THEOS@@/makefiles/common.mk

BUNDLE_NAME = @@PROJECTNAME@@

@@PROJECTNAME@@_FILES = $(wildcard Sources/*.swift)
@@PROJECTNAME@@_SWIFTFLAGS = -I$(THEOS)/include/ActionSupport
@@PROJECTNAME@@_INSTALL_PATH = /Library/ActionSupport/Actions

include $(THEOS_MAKE_PATH)/bundle.mk
