// Vitrine port: minimal stand-ins for the two Core helpers SGMotionCatalog.m
// and SGMotionStore.m use (My-Name-Is-Jeff/vitrine, GPL-3.0).
// In the tweak these live in Core/SGCore.h (SGLog) and Core/SGPrefs.h (SGFlag).
// Behavior is identical: NSLog-backed logging, UserDefaults-backed flag.
#import <Foundation/Foundation.h>

#define SGKeyMotionLowData @"spotifyglass.motion.lowdata"

static inline void SGLog(NSString *format, ...) {
    va_list args;
    va_start(args, format);
    NSString *message = [[NSString alloc] initWithFormat:format arguments:args];
    va_end(args);
    NSLog(@"[Vitrine] %@", message);
}

static inline BOOL SGFlag(NSString *key, BOOL def) {
    if ([[NSUserDefaults standardUserDefaults] objectForKey:key] == nil) return def;
    return [[NSUserDefaults standardUserDefaults] boolForKey:key];
}
