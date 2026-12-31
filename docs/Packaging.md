# Packaging

Your actions go in a bundle in `/Library/ActionSupport/Actions`. The [Quick Start](../README.md#quick-start) has a full Makefile and `control` for Swift.

On rootless, Theos puts that folder inside `/var/jb` for you.

## The header

Copy [`Headers/ActionSupport`](../Headers/ActionSupport) into your project's `Headers` folder.

| | Compiler flag | Import |
|---|---|---|
| Swift | `-IHeaders/ActionSupport` | `import ActionSupportAPI` |
| Objective-C | `-IHeaders` | `#import <ActionSupport/ActionSupport.h>` |

## Objective-C

Replace the middle of the Quick Start's Makefile with:

```makefile
BUNDLE_NAME = MyActions
MyActions_FILES = $(wildcard Sources/*.m)
MyActions_CFLAGS = -fobjc-arc -IHeaders
MyActions_FRAMEWORKS = UIKit AudioToolbox
MyActions_INSTALL_PATH = /Library/ActionSupport/Actions
```

And `Sources/BuzzAction.m` is:

```objc
#import <ActionSupport/ActionSupport.h>
#import <AudioToolbox/AudioToolbox.h>

@interface MyBuzzAction : NSObject <ASPAction>
@end

@implementation MyBuzzAction

- (void)perform {
    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
}

@end
```

## Rootless and RootHide

Keep `INSTALL_PATH` the same for every jailbreak. To build all three as the examples do, add this above `include $(THEOS)/makefiles/common.mk`:

```makefile
ROOTLESS ?= 0
ROOTHIDE ?= 0

ifeq ($(ROOTLESS),1)
	export THEOS_PACKAGE_SCHEME = rootless
endif

# RootHide can use rootless binaries, but its packages have no /var/jb folder.
ifeq ($(ROOTHIDE),1)
	export THEOS_PACKAGE_SCHEME = rootless
	override THEOS_PACKAGE_INSTALL_PREFIX :=
	override THEOS_PACKAGE_ARCH := iphoneos-arm64e
endif
```

```bash
make package              # Rootful
make package ROOTLESS=1   # Rootless
make package ROOTHIDE=1   # RootHide
```

## Adding to an existing tweak

Put the `MyActions` folder inside your tweak, without its `control`. Then add it at the end of the tweak's Makefile:

```makefile
SUBPROJECTS += MyActions
include $(THEOS_MAKE_PATH)/aggregate.mk
```

Add `com.ginsu.actionsupport (>= 0.1.0)` to `Depends` in the tweak's `control`.

## Restarting

New actions show up once SpringBoard, PosterBoard and Settings restart. This line does that after `make install`:

```makefile
INSTALL_TARGET_PROCESSES = SpringBoard PosterBoard Preferences
```

In an existing tweak, it goes in the tweak's own Makefile.
