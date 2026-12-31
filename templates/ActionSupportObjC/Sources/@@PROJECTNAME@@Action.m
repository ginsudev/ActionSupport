#import <ActionSupport/ActionSupport.h>

/// The class's name must match `ASPClass` in Info.plist.
/// Docs: https://github.com/ginsudev/ActionSupport/tree/main/docs
@interface @@PROJECTNAME@@Action : NSObject <ASPAction>
@end

@implementation @@PROJECTNAME@@Action

- (void)perform {
    // Runs when the user presses the button.
}

@end
