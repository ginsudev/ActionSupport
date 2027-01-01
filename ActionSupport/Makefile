MODULES = shook

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ActionSupport

# Private classes are weak and come from the frameworks each process already has, so nothing extra is loaded.
# (The 26.5 SDK's ChronoServices.tbd can't be linked to anyway.)
ActionSupport_LDFLAGS = -undefined dynamic_lookup
ActionSupport_FILES = $(shell find Sources/ActionSupport -name '*.swift')
ActionSupport_FILES += $(shell find Sources/ActionSupportC Sources/ActionSupportLoader -name '*.m')
ActionSupport_SWIFTFLAGS = -ISources/ActionSupportC/include -I$(THEOS)/include/ActionSupport
ActionSupport_CFLAGS = -fobjc-arc -ISources/ActionSupportC/include -ISources/ActionSupportLoader/include

include $(THEOS_MAKE_PATH)/tweak.mk
