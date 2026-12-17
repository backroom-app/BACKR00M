#import <stdbool.h>
#import <stddef.h>
#import <stdint.h>
#import <objc/message.h>
#import <objc/runtime.h>

#define MUSICNP_SWIFTCALL __attribute__((swiftcall))
#define MUSICNP_SWIFT_SELF __attribute__((swift_context))
#define MUSICNP_SWIFT_OUT __attribute__((swift_indirect_result))

typedef struct {
    const void *metadata;
    size_t state;
} MusicNPMetadataResponse;

typedef struct {
    intptr_t preferredFramesPerSecond;
    intptr_t transitionPreferredFramesPerSecond;
    intptr_t blurDownsample;
} MusicNPPerformanceConcessions;

static inline const void *MusicNPTypeMetadata(const void *fn) {
    return ((MUSICNP_SWIFTCALL MusicNPMetadataResponse (*)(size_t))fn)(0).metadata;
}

static inline const void *const *MusicNPValueWitnesses(const void *type) {
    return ((const void *const *const *)type)[-1];
}

static inline size_t MusicNPValueSize(const void *type) {
    return ((const size_t *)MusicNPValueWitnesses(type))[8];
}

static inline void MusicNPValueDestroy(void *value, const void *type) {
    ((MUSICNP_SWIFTCALL void (*)(void *, const void *))MusicNPValueWitnesses(type)[1])(value, type);
}

static inline void MusicNPValueInitializeWithCopy(void *destination, void *source, const void *type) {
    ((MUSICNP_SWIFTCALL void *(*)(void *, void *, const void *))MusicNPValueWitnesses(type)[2])(destination, source, type);
}

static inline void MusicNPValueInitializeWithTake(void *destination, void *source, const void *type) {
    ((MUSICNP_SWIFTCALL void *(*)(void *, void *, const void *))MusicNPValueWitnesses(type)[4])(destination, source, type);
}

static inline unsigned MusicNPValueEnumTagSinglePayload(const void *value, unsigned emptyCases, const void *type) {
    return ((MUSICNP_SWIFTCALL unsigned (*)(const void *, unsigned, const void *))MusicNPValueWitnesses(type)[6])(value, emptyCases, type);
}

static inline void MusicNPValueStoreEnumTagSinglePayload(void *value, unsigned whichCase, unsigned emptyCases, const void *type) {
    ((MUSICNP_SWIFTCALL void (*)(void *, unsigned, unsigned, const void *))MusicNPValueWitnesses(type)[7])(value, whichCase, emptyCases, type);
}

static inline void *MusicNPAllocWithZone(const void *cls) {
    return ((void *(*)(const void *, SEL, void *))objc_msgSend)(cls, sel_registerName("allocWithZone:"), NULL);
}

static inline void MusicNPCallStaticIndirect(const void *fn, void *out) {
    ((MUSICNP_SWIFTCALL void (*)(MUSICNP_SWIFT_OUT void *))fn)(out);
}

static inline MusicNPPerformanceConcessions MusicNPCallStaticTriple(const void *fn) {
    return ((MUSICNP_SWIFTCALL MusicNPPerformanceConcessions (*)(void))fn)();
}

static inline void MusicNPCallIndirectGetter(const void *fn, void *out, void *receiver) {
    ((MUSICNP_SWIFTCALL void (*)(MUSICNP_SWIFT_OUT void *, MUSICNP_SWIFT_SELF void *))fn)(out, receiver);
}

static inline void *MusicNPCallObjectGetter(const void *fn, void *receiver) {
    return ((MUSICNP_SWIFTCALL void *(*)(MUSICNP_SWIFT_SELF void *))fn)(receiver);
}

static inline bool MusicNPCallBoolGetter(const void *fn, void *receiver) {
    return (((MUSICNP_SWIFTCALL uint32_t (*)(MUSICNP_SWIFT_SELF void *))fn)(receiver) & 1) != 0;
}

static inline void MusicNPCallBoolSetter(const void *fn, bool value, void *receiver) {
    ((MUSICNP_SWIFTCALL void (*)(bool, MUSICNP_SWIFT_SELF void *))fn)(value, receiver);
}

static inline float MusicNPCallFloatGetter(const void *fn, void *receiver) {
    return ((MUSICNP_SWIFTCALL float (*)(MUSICNP_SWIFT_SELF void *))fn)(receiver);
}

static inline void MusicNPCallFloatSetter(const void *fn, float value, void *receiver) {
    ((MUSICNP_SWIFTCALL void (*)(float, MUSICNP_SWIFT_SELF void *))fn)(value, receiver);
}

static inline void MusicNPCallIntSetter(const void *fn, intptr_t value, void *receiver) {
    ((MUSICNP_SWIFTCALL void (*)(intptr_t, MUSICNP_SWIFT_SELF void *))fn)(value, receiver);
}

static inline intptr_t MusicNPCallObjectToInt(const void *fn, void *object, void *receiver) {
    return ((MUSICNP_SWIFTCALL intptr_t (*)(void *, MUSICNP_SWIFT_SELF void *))fn)(object, receiver);
}

static inline void MusicNPCallObjectBool(const void *fn, void *object, bool flag, void *receiver) {
    ((MUSICNP_SWIFTCALL void (*)(void *, bool, MUSICNP_SWIFT_SELF void *))fn)(object, flag, receiver);
}

static inline void MusicNPCallExistentialSetter(const void *fn, void *object, const void *witnessTable, void *receiver) {
    ((MUSICNP_SWIFTCALL void (*)(void *, const void *, MUSICNP_SWIFT_SELF void *))fn)(object, witnessTable, receiver);
}

static inline void *MusicNPCallInitializer(const void *fn, void *first, void *second, void *receiver) {
    return ((MUSICNP_SWIFTCALL void *(*)(void *, void *, MUSICNP_SWIFT_SELF void *))fn)(first, second, receiver);
}

// 0x10043f8cc
MUSICNP_SWIFTCALL static inline void MusicNPBackdropObserverDidChangeState(void *renderer, MUSICNP_SWIFT_SELF void *receiver) {
    ((void (*)(void *, SEL, void *))objc_msgSend)(receiver, sel_registerName("didChangeStateWithRenderer:"), renderer);
}

// 0x10043fa9c
static inline const void *MusicNPBackdropObserverWitnessTable(void) {
    static const void *table[2] = { NULL, (const void *)&MusicNPBackdropObserverDidChangeState };
    return table;
}

typedef struct {
    uint64_t first;
    uint64_t second;
} MusicNPStringValue;

typedef struct {
    void (*make)(void *out, void *info);
    void *info;
} MusicNPStaticArt;

extern const void *swift_getWitnessTable(const void *conformance, const void *type, const void *const *instantiationArgs);

static inline const void *MusicNPWitnessTable(const void *conformance, const void *type) {
    return swift_getWitnessTable(conformance, type, NULL);
}

static inline const void *MusicNPGenericTypeMetadata(const void *fn, const void *argument, const void *witnessTable) {
    return ((MUSICNP_SWIFTCALL MusicNPMetadataResponse (*)(size_t, const void *, const void *))fn)(0, argument, witnessTable).metadata;
}

static inline void MusicNPCallGenericStaticIndirect(const void *fn, void *out, const void *argument, const void *witnessTable) {
    ((MUSICNP_SWIFTCALL void (*)(MUSICNP_SWIFT_OUT void *, const void *, const void *))fn)(out, argument, witnessTable);
}

MUSICNP_SWIFTCALL static inline void MusicNPStaticArtThunk(MUSICNP_SWIFT_OUT void *out, MUSICNP_SWIFT_SELF void *context) {
    const MusicNPStaticArt *staticArt = (const MusicNPStaticArt *)context;
    staticArt->make(out, staticArt->info);
}

static inline void MusicNPCallArtworkBackgroundInit(const void *fn, void *out, void *videoURL, bool showsPlainMotion, double width, double height, bool sizeIsNil, void *aspectRatio, MusicNPStaticArt *staticArt, const void *content, const void *contentView) {
    int64_t widthBits = 0, heightBits = 0;
    __builtin_memcpy(&widthBits, &width, sizeof widthBits);
    __builtin_memcpy(&heightBits, &height, sizeof heightBits);
    ((MUSICNP_SWIFTCALL void (*)(MUSICNP_SWIFT_OUT void *, void *, bool, int64_t, int64_t, bool, void *, const void *, void *, const void *, const void *))fn)(out, videoURL, showsPlainMotion, widthBits, heightBits, sizeIsNil, aspectRatio, (const void *)&MusicNPStaticArtThunk, staticArt, content, contentView);
}

extern MusicNPMetadataResponse swift_getOpaqueTypeMetadata(size_t request, const void *const *arguments, const void *descriptor, intptr_t index);
extern const void *swift_getOpaqueTypeConformance2(const void *const *arguments, const void *descriptor, intptr_t index);

// 0x1006c1458
static inline void MusicNPCallViewMCUI(const void *fn, void *out, const void *metadata, const void *witnessTable, void *receiver) {
    ((MUSICNP_SWIFTCALL void (*)(MUSICNP_SWIFT_OUT void *, const void *, const void *, MUSICNP_SWIFT_SELF void *))fn)(out, metadata, witnessTable, receiver);
}

// 0x1006c1458
static inline void MusicNPStoreCustomMotionPolicy(void *buffer, bool isMotionPlaying, const void *caseTag, const void *type) {
    *(uint8_t *)buffer = isMotionPlaying ? 1 : 0;
    ((MUSICNP_SWIFTCALL void (*)(void *, unsigned, const void *))MusicNPValueWitnesses(type)[13])(buffer, *(const uint32_t *)caseTag, type);
}

// 0x1006c1458
static inline void MusicNPCallMotionCollection(const void *fn, void *out, void *policy, const void *baseMetadata, const void *baseWitnessTable, void *namespaceValue) {
    ((MUSICNP_SWIFTCALL void (*)(MUSICNP_SWIFT_OUT void *, void *, const void *, const void *, MUSICNP_SWIFT_SELF void *))fn)(out, policy, baseMetadata, baseWitnessTable, namespaceValue);
}

static inline void MusicNPCallAnyViewInit(const void *fn, void **out, void *value, const void *type, const void *witnessTable) {
    *out = ((MUSICNP_SWIFTCALL void *(*)(void *, const void *, const void *))fn)(value, type, witnessTable);
}

static inline MusicNPStringValue MusicNPCallSizeDescription(const void *fn, double width, double height) {
    return ((MUSICNP_SWIFTCALL MusicNPStringValue (*)(double, double))fn)(width, height);
}
