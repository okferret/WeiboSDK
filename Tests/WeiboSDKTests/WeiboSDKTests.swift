import Testing
import Foundation
import UIKit
import WeiboSDK

/// 基础冒烟测试：验证 WeiboSDK 二进制模块可以被正确链接，并暴露预期的 API。
@Suite("WeiboSDK 基础能力")
struct WeiboSDKSmokeTests {

    @Test("SDK 版本号可获取")
    func sdkVersion() {
        let version = WeiboSDK.getVersion()
        #expect(version?.isEmpty == false)
    }

    @Test("微博客户端安装地址可获取")
    func installUrl() {
        #expect(WeiboSDK.getWeiboAppInstallUrl()?.isEmpty == false)
    }

    @Test("环境检测接口可安全调用")
    func environmentChecks() {
        // 模拟器 / 未安装微博客户端时，这些接口应当安全返回 false 而不是崩溃。
        _ = WeiboSDK.isWeiboAppInstalled()
        _ = WeiboSDK.isCanShareInWeiboAPP()
        _ = WeiboSDK.isCanSSOInWeiboApp()
    }

    @Test("注册应用成功")
    func registerApp() {
        #expect(WeiboSDK.registerApp("1234567890", universalLink: "https://example.com/weibo/") == true)
    }

    @Test("调试与隐私开关可安全调用")
    func debugAndPrivacySwitches() {
        WeiboSDK.enableDebugMode(false)
        WeiboSDK.banGetIdfa(true)
        WeiboSDK.banGetIdfa(false)
    }
}

/// 数据传输对象（DTO）行为测试。
@Suite("WeiboSDK 数据对象")
struct WeiboSDKObjectTests {

    @Test("WBMessageObject 支持文本与图片")
    func messageObject() {
        let message = WBMessageObject.message() as! WBMessageObject
        message.text = "Hello Weibo"

        let image = WBImageObject.object() as! WBImageObject
        image.imageData = Data([0x89, 0x50, 0x4E, 0x47])
        message.imageObject = image

        #expect(message.text == "Hello Weibo")
        #expect(message.imageObject?.imageData?.count == 4)
    }

    @Test("WBImageObject 默认值")
    func imageObjectDefaults() {
        let image = WBImageObject.object() as! WBImageObject
        #expect(image.isShareToStory == false)
        #expect(image.finalAssetArray() == nil)
    }

    @Test("授权请求默认值")
    func authorizeRequest() {
        let request = WBAuthorizeRequest.request() as! WBAuthorizeRequest
        #expect(request.shouldShowWebViewForAuthIfCannotSSO == true)

        request.scope = "all"
        request.redirectURI = "https://example.com/callback"
        #expect(request.scope == "all")
        #expect(request.redirectURI == "https://example.com/callback")
    }

    @Test("发送消息请求构建")
    func sendMessageRequest() {
        let message = WBMessageObject.message() as! WBMessageObject
        message.text = "分享内容"

        let request = WBSendMessageToWeiboRequest.request(withMessage: message) as! WBSendMessageToWeiboRequest
        #expect(request.message.text == "分享内容")
    }

    @Test("响应对象默认状态码为成功")
    func responseDefaults() {
        let response = WBBaseResponse.response() as! WBBaseResponse
        #expect(response.statusCode == WeiboSDKResponseStatusCode.success)
    }

    @Test("超话对象属性可读写")
    func superGroupObject() {
        let object = WBSuperGroupObject.object() as! WBSuperGroupObject
        object.superGroup = "#Swift#"
        object.section = "讨论区"
        object.extData = ["key": "value"]

        #expect(object.superGroup == "#Swift#")
        #expect(object.section == "讨论区")
        #expect(object.extData?["key"] as? String == "value")
    }

    @Test("数据传输对象通用属性")
    func dataTransferObject() {
        let request = WBBaseRequest.request() as! WBBaseRequest
        request.userInfo = ["scene": "test"]
        request.shouldOpenWeiboAppInstallPageIfNotInstalled = false

        #expect(request.userInfo?["scene"] as? String == "test")
        #expect(request.shouldOpenWeiboAppInstallPageIfNotInstalled == false)
    }
}

/// HTTP 请求封装测试（仅验证对象构建，不发起网络请求）。
@Suite("WeiboSDK HTTP 请求")
struct WeiboSDKHttpRequestTests {

    @Test("可通过初始化器构建请求")
    func buildRequest() throws {
        // 注意：WeiboSDK 内部使用 CFURLCreateStringByAddingPercentEscapes 序列化参数，
        // params 的取值必须是字符串，传入 NSNumber 会触发 unrecognized selector 崩溃。
        let request = WBHttpRequest(
            url: "https://api.weibo.com/2/statuses/public_timeline.json",
            httpMethod: "GET",
            params: ["count": "10"],
            delegate: nil,
            withTag: "timeline"
        )

        let unwrapped = try #require(request)
        #expect(unwrapped.url?.contains("public_timeline") == true)
        #expect(unwrapped.httpMethod == "GET")
        #expect(unwrapped.tag == "timeline")
        #expect(unwrapped.params?["count"] as? String == "10")
        // 未真正发起请求，disconnect 应当是安全的空操作。
        unwrapped.disconnect()
    }
}
