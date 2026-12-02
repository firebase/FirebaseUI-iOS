//
//  Copyright (c) 2019 Google Inc.
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//  http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//

@import XCTest;

@import FirebaseCore;
@import FirebaseStorage;
@import FirebaseStorageUI;

#import <objc/runtime.h>

#import "UIImageView+FirebaseStorage.h"

/// Stands in for a `FIRStorageDownloadTask` and records cancellation.
@interface FUIFakeDownloadTask : NSProxy <SDWebImageOperation>
@property (nonatomic, readonly) BOOL cancelled;
@end

@implementation FUIFakeDownloadTask

- (BOOL)isKindOfClass:(Class)aClass {
  return aClass == [FIRStorageDownloadTask class] || aClass == [NSObject class];
}

- (BOOL)conformsToProtocol:(Protocol *)aProtocol {
  return protocol_isEqual(aProtocol, @protocol(SDWebImageOperation));
}

- (void)cancel {
  _cancelled = YES;
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)sel {
  return [NSObject instanceMethodSignatureForSelector:@selector(init)];
}

- (void)forwardInvocation:(NSInvocation *)invocation {
  // Ignore every other message, the way a nice mock would.
  void *nilValue = NULL;
  [invocation setReturnValue:&nilValue];
}

@end

/// Stands in for a `FIRStorageReference`, returning `downloadTask` for downloads
/// whose size matches `stubbedMaxSize`.
@interface FUIFakeStorageReference : NSObject
@property (nonatomic, copy) NSString *bucket;
@property (nonatomic, copy) NSString *fullPath;
@property (nonatomic) int64_t stubbedMaxSize;
@property (nonatomic, strong, nullable) FUIFakeDownloadTask *downloadTask;
@end

@implementation FUIFakeStorageReference

- (instancetype)init {
  self = [super init];
  if (self) {
    _bucket = @"bucket";
    _fullPath = @"path/to/image.png";
  }
  return self;
}

- (void)stubDownloadWithMaxSize:(int64_t)size {
  self.stubbedMaxSize = size;
  self.downloadTask = [FUIFakeDownloadTask alloc];
}

- (FIRStorageDownloadTask *)dataWithMaxSize:(int64_t)size
                                 completion:(void (^)(NSData *, NSError *))completion {
  if (self.downloadTask != nil && size == self.stubbedMaxSize) {
    return (FIRStorageDownloadTask *)self.downloadTask;
  }
  return nil;
}

@end

@interface FUIImageViewCategoryTests : XCTestCase
@property (nonatomic, readwrite) FUIFakeStorageReference *fakeRef;
@property (nonatomic, readwrite) UIImageView *imageView;
@property (nonatomic, readwrite) SDImageCache *cache;
@end

@implementation FUIImageViewCategoryTests

- (void)setUp {
  [super setUp];
  if ([FIRApp defaultApp] == nil) {
    FIROptions *options =
        [[FIROptions alloc] initWithGoogleAppID:@"0:0000000000000:ios:0000000000000000"
                                    GCMSenderID:@"1234567891011"];
    [FIRApp configureWithOptions:options];
  }
  self.fakeRef = [[FUIFakeStorageReference alloc] init];
  self.imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 100, 100)];
}

- (FIRStorageReference *)ref {
  return (FIRStorageReference *)self.fakeRef;
}

- (void)tearDown {
  [super tearDown];
}

- (void)testItCreatesADownloadTaskIfCacheIsEmpty {
  [self.fakeRef stubDownloadWithMaxSize:512];
  [self.imageView sd_setImageWithStorageReference:self.ref
                                     maxImageSize:512
                                 placeholderImage:nil
                                       completion:^(UIImage *image,
                                                    NSError *error,
                                                    SDImageCacheType cacheType,
                                                    FIRStorageReference * storageRef) {
                                         XCTAssert(self.imageView.image == image, @"expected download to populate image");
                                         XCTAssertNil(error, @"expected successful download to not produce an error");
                                         XCTAssertNotNil(self.imageView.sd_currentDownloadTask, @"expected image view with empty cache to attempt a download");
                                       }];
}

- (void)testItDoesNotCreateADownloadIfImageIsCached {
  [self.fakeRef stubDownloadWithMaxSize:4096];
  UIImage *image = [[UIImage alloc] init];
  self.cache = [SDImageCache sharedImageCache];
  NSURL *url = [NSURL sd_URLWithStorageReference:self.ref];
  [self.cache storeImage:image forKey:url.absoluteString completion:nil];
  [self.imageView sd_setImageWithStorageReference:self.ref
                                     maxImageSize:4096
                                 placeholderImage:nil
                                       completion:nil];
  XCTAssertEqual(self.imageView.image, image, @"expected image view to use cached image");
  [self.cache clearDiskOnCompletion:nil];
  [self.cache clearMemory];
}

- (void)testItRaisesAnErrorIfDownloadingFails {
  [self.imageView sd_setImageWithStorageReference:self.ref
                                     maxImageSize:512
                                 placeholderImage:nil
                                       completion:^(UIImage *image,
                                                    NSError *error,
                                                    SDImageCacheType cacheType,
                                                    FIRStorageReference *storageRef) {
                                         XCTAssertNil(image, @"expected failed download to not return an image");
                                         XCTAssertNil(self.imageView.image, @"expected failed download to not populate image");
                                         XCTAssertNotNil(error, @"expected failed download to produce an error");
                                       }];
}

- (void)testItSetsAPlaceholder {
  UIImage *placeholder = [[UIImage alloc] init];
  [self.imageView sd_setImageWithStorageReference:self.ref
                                     maxImageSize:4096
                                 placeholderImage:placeholder
                                       completion:nil];
  XCTAssertEqual(self.imageView.image, placeholder, @"expected image view to use placeholder on failed download");
}

- (void)testItCancelsTheCurrentDownloadWhenSettingAnImage {
  [self.fakeRef stubDownloadWithMaxSize:512];
  FUIFakeDownloadTask *firstTask = self.fakeRef.downloadTask;
  [self.imageView sd_setImageWithStorageReference:self.ref
                                     maxImageSize:512
                                 placeholderImage:nil
                                          options:SDWebImageFromLoaderOnly // Disable cache
                                       completion:nil];
  XCTAssertEqual((id)self.imageView.sd_currentDownloadTask, (id)firstTask,
                 @"expected the first request to be the current download");
  self.fakeRef = [[FUIFakeStorageReference alloc] init];
  [self.imageView sd_setImageWithStorageReference:self.ref
                                     maxImageSize:512
                                 placeholderImage:nil
                                       completion:nil];
  XCTAssertTrue(firstTask.cancelled, @"expected setting a new image to cancel the previous download");
}

- (void)testLoaderWithNilStorageReference {
  [FUIStorageImageLoader.sharedLoader requestImageWithURL:nil
                                                  options:0
                                                  context:nil
                                                 progress:nil
                                                completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, BOOL finished) {
                                                  XCTAssertNil(image);
                                                  XCTAssertNotNil(error);
                                                }];
  NSURL *httpURL = [NSURL URLWithString:@"www.google.com"];
  [FUIStorageImageLoader.sharedLoader requestImageWithURL:httpURL
                                                  options:0
                                                  context:nil
                                                 progress:nil
                                                completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, BOOL finished) {
                                                  XCTAssertNil(image);
                                                  XCTAssertNotNil(error);
                                                }];
}

@end
