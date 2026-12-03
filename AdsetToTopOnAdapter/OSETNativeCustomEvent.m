//
//  OSETNativeCustomEvent.m
//  YhsADSProject
//
//  Created by Shens on 21/3/2025.
//

#import "OSETNativeCustomEvent.h"
#import "OSETNativeCustomRenderer.h"

@interface OSETNativeCustomEvent()

@property (nonatomic, strong) OSETNativeAd *nativeFeedAd;

@end

@implementation OSETNativeCustomEvent

- (void)nativeExpressAdLoadSuccessWithNative:(id)native nativeExpressViews:(NSArray *)nativeExpressViews{
    self.nativeFeedAd = native;
    if (![nativeExpressViews isKindOfClass:NSArray.class] ||
        ![nativeExpressViews.firstObject isKindOfClass:OSETBaseView.class]) {
        [self.adStatusBridge atOnAdLoadFailed:[NSError errorWithDomain:@"OSETAnyThinkAdapter" code:200008
            userInfo:@{NSLocalizedDescriptionKey: @"模板广告返回空或无效素材"}] adExtra:nil];
        return;
    }
    if (nativeExpressViews.count > 0) {
        OSETBaseView * view =nativeExpressViews.firstObject;
        self.biddingAd = view;
        NSMutableArray *offerArray = [NSMutableArray array];
        NSDictionary *infoDic = [OSETCustomBaseAdapter getC2SInfo:view.eCPM];
        // 每次参竞交付一条素材，价格、展示和竞价通知使用同一对象。
        [@[view] enumerateObjectsUsingBlock:^(OSETBaseView * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            UIView *nativeAdView = obj;
            OSETNativeCustomRenderer *nativeObject = [[OSETNativeCustomRenderer alloc] init];
            nativeObject.feedAdModel = self.nativeFeedAd;
            nativeObject.templateView = nativeAdView;
            nativeObject.nativeAdRenderType = ATNativeAdRenderExpress;
            nativeObject.nativeExpressAdViewWidth = nativeAdView.frame.size.width;
            nativeObject.nativeExpressAdViewHeight = nativeAdView.frame.size.height;
            [offerArray addObject:nativeObject];
        }];
        [self.adStatusBridge atOnNativeAdLoadedArray:offerArray adExtra:infoDic];
    }
}

- (void)nativeExpressAdFailedToLoad:(nonnull id)nativeExpressAd error:(nonnull NSError *)error {
    [self.adStatusBridge atOnAdLoadFailed:error adExtra:nil];
}
- (void)nativeExpressAdFailedToRender:(nonnull id)nativeExpressView {
    [self.adStatusBridge atOnAdShowFailed:[NSError errorWithDomain:@"OSETAnyThinkAdapter" code:200012
        userInfo:@{NSLocalizedDescriptionKey: @"模板广告渲染失败"}] extra:nil];
}
- (void)nativeExpressAdDidClick:(nonnull id)nativeExpressView {
    [self.adStatusBridge atOnAdClick:nil];
}
- (void)nativeExpressAdDidClose:(nonnull id)nativeExpressView {
    [self.adStatusBridge atOnAdClosed:nil];
}

-(void)nativeExpressAdDidExposured:(id)nativeExpressView{
    [self.adStatusBridge atOnAdShow:nil];
}

/// 信息流加载成功
/// @param nativeDataObjects 信息流广告data数组
- (void)nativeDataAdLoadSuccessWithNative:(id)nativeDataAd nativeDataObjects:(NSArray<OSETNativeDataAdObject *> * _Nullable)nativeDataObjects{
//    self.nativeFeedAd = native;
    if (![nativeDataObjects isKindOfClass:NSArray.class] ||
        ![nativeDataObjects.firstObject isKindOfClass:OSETNativeDataAdObject.class]) {
        [self.adStatusBridge atOnAdLoadFailed:[NSError errorWithDomain:@"OSETAnyThinkAdapter" code:200008
            userInfo:@{NSLocalizedDescriptionKey: @"自渲染广告返回空或无效素材"}] adExtra:nil];
        return;
    }
    if (nativeDataObjects.count > 0) {
        OSETNativeDataAdObject * nativeAdData =nativeDataObjects.firstObject;
        self.biddingAd = nativeDataAd;
        NSMutableArray *offerArray = [NSMutableArray array];
        NSDictionary *infoDic = [OSETCustomBaseAdapter getC2SInfo:nativeAdData.eCPM];
        OSETNativeCustomRenderer *nativeObject = [[OSETNativeCustomRenderer alloc] init];
        nativeObject.renderer= [[OSETNativeAdRenderer alloc]init];
        nativeObject.renderer.delegate = self;
        nativeObject.dataAdObject = nativeAdData;
        nativeObject.feedDataAdModel = nativeDataAd;
        nativeObject.nativeAdRenderType = ATNativeAdRenderSelfRender;
        nativeObject.title = nativeAdData.title;
        nativeObject.mainText = nativeAdData.desc;
        if(nativeAdData.buttonText && [nativeAdData.buttonText isKindOfClass:[NSString class]] && nativeAdData.buttonText.length > 0){
            nativeObject.ctaText = nativeAdData.buttonText;
        }else{
            nativeObject.ctaText = @"";
        }
        nativeObject.logoUrl = nativeAdData.adIconUrl;
        nativeObject.iconUrl = nativeAdData.appIconUrl;
        id firstImage = nativeAdData.imageList.firstObject;
        id imageURL = [firstImage isKindOfClass:NSDictionary.class] ? firstImage[@"url"] : nil;
        if ([imageURL isKindOfClass:NSString.class] && [imageURL length] > 0) {
            nativeObject.imageUrl = imageURL;
            nativeObject.imageList = @[nativeObject.imageUrl];
        }else{
            nativeObject.imageUrl = nativeAdData.appIconUrl;
        }
        //根据自定义广告平台SDK素材类型，设置是否是视频素材
        if (nativeAdData.isVideoAd) {
            //设置为视频素材
            nativeObject.isVideoContents = YES;
            // 平台先布局媒体容器，SDK 在绑定素材时才创建播放器视图。
            nativeObject.mediaView = [UIView new];
        }

        [offerArray addObject:nativeObject];
        [self.adStatusBridge atOnNativeAdLoadedArray:offerArray adExtra:infoDic];
    }
}

/// 加载失败
/// @param nativeDataAd 信息流实例
/// @param error 错误信息
- (void)nativeDataAdFailedToLoad:(id)nativeDataAd error:(NSError *)error{
    [self.adStatusBridge atOnAdLoadFailed:error adExtra:nil];
}

/**
 广告曝光回调
 */
- (void)OSETNativeAdRendererWillExpose:(OSETNativeAdRenderer *)renderer{
    [self.adStatusBridge atOnAdShow:nil];

}

- (void)OSETNativeAdRenderer:(OSETNativeAdRenderer *)renderer didFailToRenderWithError:(NSError *)error {
    [self.adStatusBridge atOnAdShowFailed:error extra:nil];
}

/**
 广告点击回调
 */
- (void)OSETNativeAdRendererDidClick:(OSETNativeAdRenderer *)renderer{
    [self.adStatusBridge atOnAdClick:nil];
}

/**
 广告关闭回调
 */
- (void)OSETNativeAdRendererDidClose:(OSETNativeAdRenderer *)renderer{
    [self.adStatusBridge atOnAdClosed:nil];

}

/**
 广告详情页关闭回调
 */
- (void)OSETNativeAdRendererDetailViewClosed:(OSETNativeAdRenderer *)renderer{

}

@end
