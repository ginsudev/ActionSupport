#import <ActionSupport/ActionSupport.h>
#import <AudioToolbox/AudioToolbox.h>

/// Vibrates. The class's name must match `ASPClass` in Info.plist.
@interface @@PROJECTNAME@@Action : NSObject <ASPAction>
@end

@implementation @@PROJECTNAME@@Action

- (void)perform {
    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
}

@end
