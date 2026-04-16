#import "SBRingBuffer.h"

@interface SBRingBuffer ()
@property (nonatomic, readonly) NSMutableData *storage;
@property (nonatomic) NSUInteger head;
@property (nonatomic) NSUInteger tail;
@property (nonatomic) NSUInteger internalCount;
@end

@implementation SBRingBuffer

- (instancetype)initWithCapacity:(NSUInteger)capacity {
    NSParameterAssert(capacity > 0);
    self = [super init];
    if (self) {
        _capacity = capacity;
        _storage = [NSMutableData dataWithLength:capacity];
        _head = 0;
        _tail = 0;
        _internalCount = 0;
    }
    return self;
}

- (NSUInteger)count {
    return _internalCount;
}

- (void)appendBytes:(const void *)bytes length:(NSUInteger)length {
    if (length == 0 || bytes == NULL) { return; }

    const uint8_t *src = (const uint8_t *)bytes;
    uint8_t *dst = (uint8_t *)self.storage.mutableBytes;

    // If incoming data exceeds capacity, keep only the tail end.
    if (length >= self.capacity) {
        src += (length - self.capacity);
        length = self.capacity;
        self.head = 0;
        self.tail = 0;
        self.internalCount = 0;
    }

    // Make space by dropping oldest bytes if needed.
    NSUInteger freeSpace = self.capacity - self.internalCount;
    if (length > freeSpace) {
        NSUInteger toDrop = length - freeSpace;
        self.tail = (self.tail + toDrop) % self.capacity;
        self.internalCount -= toDrop;
    }

    // Write in up to two segments (wrap-around).
    NSUInteger firstChunk = MIN(length, self.capacity - self.head);
    memcpy(dst + self.head, src, firstChunk);
    NSUInteger remaining = length - firstChunk;
    if (remaining > 0) {
        memcpy(dst, src + firstChunk, remaining);
    }

    self.head = (self.head + length) % self.capacity;
    self.internalCount += length;
}

- (NSUInteger)readBytes:(void *)dest maxLength:(NSUInteger)maxLength {
    if (maxLength == 0 || dest == NULL || self.internalCount == 0) { return 0; }

    uint8_t *out = (uint8_t *)dest;
    const uint8_t *src = (const uint8_t *)self.storage.bytes;

    NSUInteger toRead = MIN(maxLength, self.internalCount);

    // Read in up to two segments (wrap-around).
    NSUInteger firstChunk = MIN(toRead, self.capacity - self.tail);
    memcpy(out, src + self.tail, firstChunk);
    NSUInteger remaining = toRead - firstChunk;
    if (remaining > 0) {
        memcpy(out + firstChunk, src, remaining);
    }

    self.tail = (self.tail + toRead) % self.capacity;
    self.internalCount -= toRead;
    return toRead;
}

@end

