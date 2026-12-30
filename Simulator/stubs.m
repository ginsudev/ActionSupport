// Stands in for Substrate, which the simulator doesn't have.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>

void MSHookMessageEx(Class cls, SEL sel, IMP imp, IMP *old) {
    Method method = class_getInstanceMethod(cls, sel);
    if (!method) { NSLog(@"[ActionSupport] nothing to hook: %@ %@", cls, NSStringFromSelector(sel)); return; }
    if (old) *old = method_getImplementation(method);
    if (!class_addMethod(cls, sel, imp, method_getTypeEncoding(method))) method_setImplementation(method, imp);
}
