#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A small bounded ring buffer intended to demonstrate Objective‑C ARC + interop with Swift.
/// Thread-safety: callers must synchronize access.
@interface SBRingBuffer : NSObject

- (instancetype)initWithCapacity:(NSUInteger)capacity NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// Appends bytes into the ring buffer. If the buffer is full, older bytes are dropped.
- (void)appendBytes:(const void *)bytes length:(NSUInteger)length;

/// Reads up to `maxLength` bytes into `dest`, returning number of bytes copied.
- (NSUInteger)readBytes:(void *)dest maxLength:(NSUInteger)maxLength;

/// Current stored byte count (<= capacity).
@property (nonatomic, readonly) NSUInteger count;

/// Maximum storable bytes.
@property (nonatomic, readonly) NSUInteger capacity;

@end

NS_ASSUME_NONNULL_END

