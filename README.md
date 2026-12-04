# WeiboSDK

新浪微博 iOS SDK（官方 3.4.2）的 Swift Package Manager 封装，以 `binaryTarget` 形式分发官方预编译的 `WeiboSDK.xcframework`。

无需了解复杂的验证机制即可完成授权登录，并支持通过微博官方客户端分享文本、多图、视频、Live Photo 与超话内容。

## 功能特性

| 模块 | 说明 | 状态 |
| --- | --- | --- |
| 认证授权 | OAuth 2.0 授权认证，集成 SSO 登录 | ✅ 支持 |
| 微博分享 | 分享文本、相册多图、视频、Live Photo 至微博客户端 | ✅ 支持 |
| 登录 / 登出 | 一键 SSO 登录与授权取消 | ✅ 支持 |
| Universal Link | 支持 Universal Link 分享跳转（3.3.0+） | ✅ 支持 |
| 分享到 Story | 单图或视频分享至 Story（3.2.1+） | ✅ 支持 |
| 分享超话 | 需联系商务开通权限（3.3.1+） | ✅ 支持 |

## 环境要求

| 项目 | 要求 |
| --- | --- |
| iOS | 15.0+（由 framework 内 `MinimumOSVersion` 声明） |
| Swift | 6.4+ |
| Xcode | 支持 iOS 15 SDK 及以上 |
| 支持架构 | 真机 `arm64`；模拟器 `arm64` + `x86_64` |
| 开发语言 | Objective-C 二进制 + Swift / Objective-C 调用 |
| 微博客户端 | 按功能需求而定，详见[功能对客户端版本要求](#功能对客户端版本要求) |

### 功能对客户端版本要求

| 功能 | 微博客户端要求 | 备注 |
| --- | --- | --- |
| SSO 授权 / 基础分享 | 能支持客户端内分享的版本 | 未安装或版本过低时回退到 SDK 内置发布器 |
| Universal Link 跳转 | 3.3.0+ 对应版本 | scheme 白名单需添加 `weibosdk3.3`（仅对接老版本 SDK 时） |
| 分享到 Story | 支持 Story 的客户端版本 | 3.2.1+ |
| 分享超话 | ≥ 11.6.2 | 需联系商务开通权限 |
| 分享 Live Photo | ≥ 11.7.2 | 3.3.2+ |

## 安装

### Swift Package Manager

在 Xcode 中通过 `File > Add Package Dependencies...` 添加本仓库地址，或在 `Package.swift` 中声明：

```swift
dependencies: [
    .package(url: "https://github.com/okferret/WeiboSDK.git", from: "3.4.2"),
],
targets: [
    .target(
        name: "YourApp",
        dependencies: ["WeiboSDK"]
    ),
]
```

### 本地开发

```bash
git clone https://github.com/okferret/WeiboSDK.git WeiboSDK
cd WeiboSDK
swift package describe
```

### CocoaPods（官方源，可选）

如需直接使用官方 CocoaPods 版本，可在 `Podfile` 中添加：

```ruby
pod "Weibo_SDK", :git => "https://github.com/sinaweibosdk/weibo_ios_sdk.git"
```

## 前置条件

使用此 SDK 需满足以下条件：

- 在新浪微博开放平台注册并创建应用；
- 已定义本应用的授权回调页；
- 已选择应用为 iOS 平台，并正确填写 Bundle ID 和 Apple ID。

> **注**：授权回调页对移动客户端应用来说对用户是不可见的，因此定义为何种形式都不影响，但**没有定义将无法使用 SDK 认证登录**。建议使用默认回调页 <https://api.weibo.com/oauth2/default.html>。

### 名词解释

| 名词 | 注解 |
| --- | --- |
| AppKey | 分配给每个第三方应用的 app key。用于鉴权身份、显示来源等功能。 |
| RedirectURI | 应用回调页面，可在“新浪微博开放平台 → 我的应用 → 应用信息 → 高级应用 → 授权设置 → 应用回调页”中找到。 |
| AccessToken | 表示用户身份的 token，用于微博 API 的调用。 |
| Expire in | 过期时间，用于判断登录是否过期。 |

## 配置

### 1. 注册应用

在 `AppDelegate` 或 SwiftUI `App` 初始化时注册 AppKey 与 Universal Link：

```swift
import WeiboSDK

WeiboSDK.registerApp("YOUR_APP_KEY", universalLink: "https://your.domain.com/weibo/")
WeiboSDK.enableDebugMode(true) // 可选：开启调试日志
WeiboSDK.banGetIdfa(true)      // 可选：禁止 SDK 获取 IDFA（3.3.0+）
```

### 2. URL Scheme

在 `Info.plist` 中配置微博回跳 Scheme（`wb` + AppKey）：

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>weibo</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>wbYOUR_APP_KEY</string>
        </array>
    </dict>
</array>
```

### 3. 跳转白名单

如需跳转到微博客户端（登录、分享等），需在 `Info.plist` 中添加 `LSApplicationQueriesSchemes`，否则 `canOpenURL` 会返回 `NO`。

SDK 3.4.2 起白名单已精简，**仅保留 `weibosdk`** 即可（规避 Xcode 27 白名单 25 条上限）：

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>weibosdk</string>
</array>
```

<details>
<summary>对接 3.4.2 之前版本 SDK 时使用的完整白名单</summary>

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>sinaweibohd</string>
    <string>sinaweibo</string>
    <string>weibosdk</string>
    <string>weibosdk2.5</string>
    <string>weibosdk3.3</string>
</array>
```

</details>

### 4. Universal Link

```xml
<key>com.apple.developer.associated-domains</key>
<array>
    <string>applinks:your.domain.com</string>
</array>
```

> Universal Link 需与 `registerApp(_:universalLink:)` 中传入的地址保持一致，且域名需托管 `apple-app-site-association` 文件。

### 5. ATS 白名单

iOS 默认要求每次网络传输建立 SSL。未配置白名单时可能遇到
`An SSL error has occurred and a secure connection to the server cannot be made.`。

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSExceptionDomains</key>
    <dict>
        <key>sina.cn</key>
        <dict>
            <key>NSIncludesSubdomains</key>
            <true/>
            <key>NSThirdPartyExceptionRequiresForwardSecrecy</key>
            <false/>
        </dict>
        <key>weibo.cn</key>
        <dict>
            <key>NSIncludesSubdomains</key>
            <true/>
            <key>NSThirdPartyExceptionRequiresForwardSecrecy</key>
            <false/>
        </dict>
        <key>weibo.com</key>
        <dict>
            <key>NSIncludesSubdomains</key>
            <true/>
            <key>NSThirdPartyExceptionAllowsInsecureHTTPLoads</key>
            <true/>
            <key>NSThirdPartyExceptionRequiresForwardSecrecy</key>
            <false/>
        </dict>
        <key>sinaimg.cn</key>
        <dict>
            <key>NSIncludesSubdomains</key>
            <true/>
            <key>NSThirdPartyExceptionAllowsInsecureHTTPLoads</key>
            <true/>
            <key>NSThirdPartyExceptionRequiresForwardSecrecy</key>
            <false/>
        </dict>
        <key>sinajs.cn</key>
        <dict>
            <key>NSIncludesSubdomains</key>
            <true/>
            <key>NSThirdPartyExceptionAllowsInsecureHTTPLoads</key>
            <true/>
            <key>NSThirdPartyExceptionRequiresForwardSecrecy</key>
            <false/>
        </dict>
        <key>sina.com.cn</key>
        <dict>
            <key>NSIncludesSubdomains</key>
            <true/>
            <key>NSThirdPartyExceptionAllowsInsecureHTTPLoads</key>
            <true/>
            <key>NSExceptionMinimumTLSVersion</key>
            <string>TLSv1.0</string>
            <key>NSThirdPartyExceptionRequiresForwardSecrecy</key>
            <false/>
        </dict>
    </dict>
</dict>
```

> 如仅需快速验证，也可强制将 `NSAllowsArbitraryLoads` 设置为 `YES`（不推荐用于上架）。
>
> 从 iOS 10 起，每个域名下需添加 `NSExceptionMinimumTLSVersion`，值为 `TLSv1.0`（上述示例已在 `sina.com.cn` 中体现）。

### 6. 相册权限说明

自 3.3.0 起，文本、单图、相册多图、视频分享均**不再强制申请相册权限**（图片以 `UIImage` / `Data` 形式传入）。仅在使用 `setLivePhotoAsset(_:completion:)` 读取相册 `PHAsset` 时需要声明：

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>用于选择要分享到微博的图片或 Live Photo</string>
```

## 处理回调

```swift
import WeiboSDK

func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
) -> Bool {
    WeiboSDK.handleOpen(url, delegate: self)
}

func application(
    _ application: UIApplication,
    continue userActivity: NSUserActivity,
    restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
) -> Bool {
    WeiboSDK.handleOpenUniversalLink(userActivity, delegate: self)
}
```

实现 `WeiboSDKDelegate` 接收授权 / 分享结果：

```swift
extension AppDelegate: WeiboSDKDelegate {
    func didReceiveWeiboRequest(_ request: WBBaseRequest?) {
        // 微博客户端向本应用发起的请求，需通过 WeiboSDK.sendResponse(_:completion:) 应答
    }

    func didReceiveWeiboResponse(_ response: WBBaseResponse?) {
        guard let response else { return }

        switch response.statusCode {
        case .success: // 0
            if let auth = response as? WBAuthorizeResponse {
                print("accessToken: \(auth.accessToken ?? "")")
                print("userID: \(auth.userID ?? "")")
                print("expirationDate: \(String(describing: auth.expirationDate))")
                print("refreshToken: \(auth.refreshToken ?? "")")
            }
            if let send = response as? WBSendMessageToWeiboResponse {
                print("分享过程中可能产生的授权信息: \(String(describing: send.authResponse))")
            }
        case .userCancel:          print("用户取消")            // -1
        case .sentFail:            print("发送失败")            // -2
        case .authDeny:            print("授权被拒绝")          // -3
        case .userCancelInstall:   print("用户取消安装微博客户端") // -4
        case .pasteboardUnenable:  print("剪贴板未授权")        // -6
        case .shareInSDKFailed:    print("分享失败，详情见 response.userInfo") // -8
        case .unsupport:           print("不支持的请求")        // -99
        default:                   print("其他失败: \(response.statusCode)")   // -100 unknown
        }
    }
}
```

### 响应状态码

| 常量 | 原始值 | 含义 |
| --- | --- | --- |
| `success` | 0 | 成功 |
| `userCancel` | -1 | 用户取消发送 |
| `sentFail` | -2 | 发送失败 |
| `authDeny` | -3 | 授权失败 |
| `userCancelInstall` | -4 | 用户取消安装微博客户端 |
| `pasteboardUnenable` | -6 | 剪贴板未授权 |
| `shareInSDKFailed` | -8 | 分享失败（详情见 `response.userInfo`） |
| `unsupport` | -99 | 不支持的请求 |
| `unknown` | -100 | 未知错误 |

## 授权

```swift
let request = WBAuthorizeRequest.request() as! WBAuthorizeRequest
request.redirectURI = "https://your.domain.com/callback" // 需与开放平台配置一致
request.scope = "all"
request.shouldShowWebViewForAuthIfCannotSSO = true

WeiboSDK.sendRequest(request) { success in
    // 成功唤起微博客户端（不代表授权已完成，结果通过 delegate 回调）
}
```

未安装微博客户端或版本过低无法 SSO 时：`shouldShowWebViewForAuthIfCannotSSO = true` 会弹出 SDK 内置 WebView 授权；为 `false` 时依据 `shouldOpenWeiboAppInstallPageIfNotInstalled` 决定是否提示安装 / 更新。

### 登出

```swift
WeiboSDK.logOut(withToken: accessToken, delegate: httpDelegate, withTag: "logout")
```

调用后 token 将失效。

## 分享

### 文本 + 图片

```swift
let message = WBMessageObject.message() as! WBMessageObject
message.text = "分享一段文字到微博"

let image = WBImageObject.object() as! WBImageObject
image.imageData = UIImage(named: "cover")?.jpegData(compressionQuality: 0.9)
message.imageObject = image

let request = WBSendMessageToWeiboRequest.request(withMessage: message) as! WBSendMessageToWeiboRequest
WeiboSDK.sendRequest(request) { success in
    print("唤起微博客户端: \(success)")
}
```

### 相册多图

```swift
let image = WBImageObject.object() as! WBImageObject
image.delegate = self                       // 实现 WBMediaTransferProtocol 获取准备结果
image.addImages([image1, image2, image3])   // 图片数据总计不超过 30MB
message.imageObject = image
```

### 视频

```swift
let message = WBMessageObject.message() as! WBMessageObject

let video = WBNewVideoObject.object() as! WBNewVideoObject
video.delegate = self
video.addVideo(fileURL)                     // 视频数据不超过 50MB
message.videoObject = video
```

> 图片与视频不能共存；`WBImageObject` 中 `imageData` 与多图数组也只能二者取一，单张 `imageData` 不超过 10MB。

### Live Photo

```swift
// 方式一：直接传相册资源（需 NSPhotoLibraryUsageDescription）
image.setLivePhotoAsset(phAsset) { error in
    // error 为 nil 表示准备成功
}

// 方式二：分片传本地文件（图片 ≤ 10MB，视频 ≤ 30MB）
image.setLivePhotoImageUrl(imageURL, livePhotoVideoUrl: videoURL)
```

> 需要微博客户端 ≥ 11.7.2。

### 分享到 Story

将 `WBImageObject` / `WBNewVideoObject` 的 `isShareToStory` 置为 `true` 后随消息发送（3.2.1+）。

> `isShareToStory` 在 3.4.2 中已标注 `DEPRECATED_MSG_ATTRIBUTE`，新接入建议直接依赖客户端最新分享流程。

### 分享超话

```swift
let superGroup = WBSuperGroupObject.object() as! WBSuperGroupObject
superGroup.superGroup = "#Swift#"          // 超话名称，长度不超过 150
superGroup.section = "讨论区"               // 版块名，可选
superGroup.extData = ["key": "value"]      // 自定义参数，可选

message.superTopicObject = superGroup
```

> 需要微博客户端 ≥ 11.6.2，且需联系商务开通分享超话权限（3.3.1+）。

### 应答微博客户端的请求

```swift
WeiboSDK.sendResponse(response) { success in
    // 结果在主线程回调
}
```

## API 命名说明

由于官方头文件未提供 `NS_SWIFT_NAME` 标注，部分 Objective-C 方法在 Swift 中会被自动重命名（或返回 `id` 映射为 `Any`）。调用时请以 Xcode 自动补全为准：

| Objective-C | Swift |
| --- | --- |
| `+getSDKVersion` | `WeiboSDK.getVersion()` |
| `+handleOpenURL:delegate:` | `WeiboSDK.handleOpen(_:delegate:)` |
| `+handleOpenUniversalLink:delegate:` | `WeiboSDK.handleOpenUniversalLink(_:delegate:)` |
| `+sendRequest:completion:` | `WeiboSDK.sendRequest(_:completion:)` |
| `+sendResponse:completion:` | `WeiboSDK.sendResponse(_:completion:)` |
| `+openWeiboApp:` | `WeiboSDK.openWeiboApp(_:)` |
| `+registerApp:universalLink:` | `WeiboSDK.registerApp(_:universalLink:)` |
| `+isWeiboAppInstalled` / `+isCanShareInWeiboAPP` / `+isCanSSOInWeiboApp` | `WeiboSDK.isWeiboAppInstalled()` 等 |
| `+getWeiboAppInstallUrl` | `WeiboSDK.getWeiboAppInstallUrl()` |
| `+enableDebugMode:` / `+banGetIdfa:` | `WeiboSDK.enableDebugMode(_:)` / `WeiboSDK.banGetIdfa(_:)` |
| `+logOutWithToken:delegate:withTag:` | `WeiboSDK.logOut(withToken:delegate:withTag:)` |
| `+linkToUser:` / `+linkToSingleBlog:blogID:` / `+linkToArticle:` | `WeiboSDK.linkToUser(_:)` 等 |
| `+shareToWeibo:` / `+commentToWeibo:` / `+linkToSearch:` | `WeiboSDK.shareToWeibo(_:)` 等 |
| `+linkToTimeLine` / `+linkToProfile` | `WeiboSDK.linkToTimeLine()` / `WeiboSDK.linkToProfile()` |
| `-addImages:` | `WBImageObject.add(_:)` |
| `-addVideo:` | `WBNewVideoObject.addVideo(_:)` |
| `-setLivePhotoAsset:completion:` | `WBImageObject.setLivePhotoAsset(_:completion:)` |
| `-setLivePhotoImageUrl:livePhotoVideoUrl:` | `WBImageObject.setLivePhotoImageUrl(_:livePhotoVideoUrl:)` |
| `-finalAssetArray` / `-finalAsset` | `WBImageObject.finalAssetArray()` / `WBNewVideoObject.finalAsset()` |
| `-wbsdk_TransferDidReceiveObject:` | `wbsdk_TransferDidReceive(_:)` |
| `-wbsdk_TransferDidFailWithErrorCode:andError:` | `wbsdk_TransferDidFailWith(_:andError:)` |
| `+request` / `+message` / `+object` / `+response` | 返回类型为 `Any`，需 `as!` 转换为具体类型 |
| `+requestWithMessage:authInfo:access_token:` | `WBSendMessageToWeiboRequest.request(withMessage:authInfo:access_token:)` |
| `+requestWithURL:httpMethod:params:delegate:withTag:` | `WBHttpRequest(url:httpMethod:params:delegate:withTag:)` |

> `WBHttpRequest` 的 `params` 取值必须是 `String`。SDK 内部使用 `CFURLCreateStringByAddingPercentEscapes` 序列化，传入 `NSNumber` 等非字符串对象会触发 `unrecognized selector` 崩溃。
>
> `WBBaseMediaObject` / `WBWebpageObject`（多媒体、网页卡片分享）已被官方标记弃用，请勿在新代码中使用。

## 平台适配说明

### iOS 9

- **传输安全**：默认每次网络传输需建立 SSL，需配置 [ATS 白名单](#5-ats-白名单)。
- **应用跳转**：需在 plist 中添加 `LSApplicationQueriesSchemes`，否则 `canOpenURL` 返回 `NO`。
- **bitcode**：最新代码已支持应用瘦身与 bitcode。

### iOS 10

原有 ATS 设置在 iOS 10 上会出现 HTTPS 网络访问限制，需在每个域名下添加 `NSExceptionMinimumTLSVersion`，值为 `TLSv1.0`。

### iOS 14+

3.3.0 修复了多图 / 视频分享丢数据问题；同版本起支持关闭 IDFA 获取（`banGetIdfa(true)`）。

### ADSupport

- **如需集成**：提交 App Store 时勾选用于跟踪用户广告效果的选项即可。
- **如不集成**：直接删去即可，SDK 并非强制要求集成，不影响正常使用。
- **替代方案**：调用 `WeiboSDK.banGetIdfa(true)` 可直接关闭 IDFA 获取（3.3.0+）。

### IPv6

苹果商店自 6 月 1 日起强制要求 app 支持 IPv6-only 网络，微博 SDK 已更新底层网络代码（包括 reachability 库）予以支持。

## 构建与测试

```bash
# 解析包清单
swift package describe

# 真机构建
xcodebuild -scheme WeiboSDK -destination 'generic/platform=iOS' build

# 模拟器构建
xcodebuild -scheme WeiboSDK -destination 'generic/platform=iOS Simulator' build

# 运行测试
xcodebuild test -scheme WeiboSDK -destination 'platform=iOS Simulator,name=iPhone 17'
```

> 注意：本项目仅支持 iOS 平台。在 macOS 下直接执行 `swift build` 会因二进制目标不包含 macOS 切片而无法构建，请使用 `xcodebuild` 并指定 iOS destination。

## 目录结构

```
.
├── Package.swift                          # SPM 清单
├── Sources/
│   └── WeiboSDK.xcframework/              # 官方二进制 framework
│       ├── Info.plist
│       ├── ios-arm64/                     # 真机切片
│       └── ios-arm64_x86_64-simulator/    # 模拟器切片
└── Tests/
    └── WeiboSDKTests/                     # Swift Testing 测试
```

## 隐私清单

framework 内置 `PrivacyInfo.xcprivacy`，声明了 `NSPrivacyAccessedAPICategoryUserDefaults`（原因 `CA92.1`）。App Store 提交时无需额外补充该条目。

## 更新日志

| 版本 | 更新内容 | 备注 |
| --- | --- | --- |
| **3.4.2** | scheme 白名单精简为仅保留 `weibosdk` | 解决 Xcode 27 白名单缩减到 25 条的问题 |
| **3.3.2** | 支持分享 Live Photo | 微博 App ≥ 11.7.2 |
| **3.3.1** | 支持分享超话 | 微博 App ≥ 11.6.2；需联系商务开通权限 |
| **3.3.0** | 支持 Universal Link 跳转；修复 iOS 14 多图 / 视频丢数据；可关闭 IDFA 获取；去掉相册权限 | 对接老版本 SDK 时 scheme 白名单需添加 `weibosdk3.3` |
| **3.2.7** | 替换 `NSURLConnection` / `UIAlertView` API；增加 i386 架构 | — |
| **3.2.6** | 修复页面适配及 iTunes 下载链接；修复部分 issue；补充 FAQ | — |
| **3.2.5** | 替换 `UIWebView`；适配 iOS 13；精简包体积 | — |
| **3.2.1** | 分享支持相册多图、视频；新增分享到 Story | — |
| **3.2.0** | 精简为 4 大模块，多项功能下线 | 热评、私信、短信登录下线，多媒体分享改为文本链接 |

## 相关文档

- 📖 [官方 API 文档](http://sinaweibosdk.github.io/weibo_ios_sdk/index.html)
- 💻 [官方 GitHub Repository](https://github.com/sinaweibosdk/weibo_ios_sdk)
- 🐛 [问题反馈 Issues](https://github.com/sinaweibosdk/weibo_ios_sdk/issues)

## 许可证

二进制 framework 版权归新浪微博（北京微梦创科网络技术有限公司）所有，以二进制形式分发，使用须遵守《微博开放平台开发者协议》及微博 SDK 许可条款。详见 [新浪微博开放平台](https://open.weibo.com/)。
