//
//  OSETCustomAdapterCommonHeader.h
//  OSETATADemo
//
//  Created by Shens on 25/11/2025.
//

#ifndef OSETCustomAdapterCommonHeader_h
#define OSETCustomAdapterCommonHeader_h

#import <AnyThinkSDK/AnyThinkSDK.h>


#if __has_include(<OSETSDK/OSETSDK.h>)
#import <OSETSDK/OSETSDK.h>
#else
#import <Adset/OSETSDK.h>
#endif

#import "OSETCustomBaseAdapter.h"
#import "OSETCustomInitAdapter.h"


#endif /* OSETCustomAdapterCommonHeader_h */
