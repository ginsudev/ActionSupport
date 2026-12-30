//
//  ActionSupportLoader.m
//  ActionSupport
//

#import <ActionSupportTweak.h>

__attribute__((constructor)) static void init() {
    [ActionSupportTweak setup];
}
