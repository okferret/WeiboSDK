# WeiboSDK

新浪微博 iOS SDK 的 Swift Package Manager 封装，以 `binaryTarget` 形式分发官方预编译的 `WeiboSDK.xcframework`。

## 环境要求

| 项目 | 要求 |
| --- | --- |
| iOS | 15.0+（由 framework 内 `MinimumOSVersion` 声明） |
| Swift | 6.4+ |
| Xcode | 支持 iOS 15 SDK 及以上 |
| 支持架构 | 真机 `arm64`；模拟器 `arm64` + `x86_64` |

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

## 配置

### 1. 注册应用

在 `AppDelegate` 或 SwiftUI `App` 初始化时注册 AppKey 与 Universal Link：

```swift
import WeiboSDK

WeiboSDK.registerApp("YOUR_APP_KEY", universalLink: "https://your.domain.com/weibo/")
WeiboSDK.enableDebugMode(true) // 可选：开启调试日志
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

### 3. 白名单

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>sinaweibo</string>
    <string>sinaweibohd</string>
    <string>weibosdk</string>
    <string>weibosdk2.5</string>
</array>
```

### 4. Universal Link

```xml
<key>com.apple.developer.associated-domains</key>
<array>
    <string>applinks:your.domain.com</string>
</array>
```

### 5. 系统权限说明

分享图片 / Live Photo 需要相册权限，请在 `Info.plist` 中补充：

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>用于选择要分享到微博的图片</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>用于保存分享相关的图片资源</string>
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
        // 微博客户端向本应用发起的请求
    }

    func didReceiveWeiboResponse(_ response: WBBaseResponse?) {
        guard let response else { return }

        switch response.statusCode {
        case .success:
            if let auth = response as? WBAuthorizeResponse {
                print("accessToken: \(auth.accessToken ?? "")")
                print("userID: \(auth.userID ?? "")")
            }
        case .userCancel:
            print("用户取消")
        case .authDeny:
            print("授权被拒绝")
        case .sentFail:
            print("发送失败")
        default:
            print("其他失败: \(response.statusCode)")
        }
    }
}
```

## 授权

```swift
let request = WBAuthorizeRequest.request() as! WBAuthorizeRequest
request.redirectURI = "https://your.domain.com/callback"
request.scope = "all"
request.shouldShowWebViewForAuthIfCannotSSO = true

WeiboSDK.sendRequest(request) { success in
    // 成功唤起微博客户端（不代表授权已完成，结果通过 delegate 回调）
}
```

## 分享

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

## API 命名说明

由于官方头文件未提供 `NS_SWIFT_NAME` 标注，部分 Objective-C 方法在 Swift 中会被自动重命名（或返回 `id` 映射为 `Any`）。调用时请以 Xcode 自动补全为准：

| Objective-C | Swift |
| --- | --- |
| `+getSDKVersion` | `WeiboSDK.getVersion()` |
| `+handleOpenURL:delegate:` | `WeiboSDK.handleOpen(_:delegate:)` |
| `+logOutWithToken:delegate:withTag:` | `WeiboSDK.logOut(withToken:delegate:withTag:)` |
| `-addImages:` | `WBImageObject.add(_:)` |
| `-wbsdk_TransferDidReceiveObject:` | `wbsdk_TransferDidReceive(_:)` |
| `-wbsdk_TransferDidFailWithErrorCode:andError:` | `wbsdk_TransferDidFailWith(_:andError:)` |
| `+request` / `+message` / `+object` / `+response` | 返回类型为 `Any`，需 `as!` 转换为具体类型 |
| `+requestWithURL:httpMethod:params:delegate:withTag:` | `WBHttpRequest(url:httpMethod:params:delegate:withTag:)` |

> `WBHttpRequest` 的 `params` 取值必须是 `String`。SDK 内部使用 `CFURLCreateStringByAddingPercentEscapes` 序列化，传入 `NSNumber` 等非字符串对象会触发 `unrecognized selector` 崩溃。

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

## 许可证

二进制 framework 版权归新浪微博所有，使用须遵守微博开放平台开发者协议。
