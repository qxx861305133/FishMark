/// @desc 本机号码一键登录服务（运营商统一认证抽象层）
///
/// ⚠️ 当前为模拟实现（模拟「中国移动统一认证」SDK 流程），供演示与联调。
/// 接入真实 SDK 时（中国移动统一认证，或 flutter_shield / 易盾 / 运营商一键登录插件），
/// 仅替换 [preGetPhoneNumber] / [quickLogin] 的内部实现，保持接口签名与调用方不变：
/// - preGetPhoneNumber：SDK 初始化 + 预取号，返回掩码手机号（如 138 **** 9044），
///   无 SIM 卡 / SDK 不可用时返回 null，调用方降级到「其他手机号登录」。
/// - quickLogin：运营商预取号 token → 服务端换取登录凭证（access_token + user）。
class OneClickLoginService {
  OneClickLoginService._();

  static final OneClickLoginService instance = OneClickLoginService._();

  /// 模拟运营商本机号码（真实 SDK 从 SIM 卡读取）
  static const String _mockPhone = '13800009044';

  /// 预取号：延迟 600ms 返回掩码号；失败返回 null
  Future<String?> preGetPhoneNumber() async {
    // 模拟 SDK 初始化 + getVerificationCode 预取号耗时
    await Future.delayed(const Duration(milliseconds: 600));
    return '138 **** 9044';
  }

  /// 一键登录：用预取号 token 模拟换取登录凭证
  ///
  /// 返回结构与 sms_login 的 data 一致：{token, user}；失败返回 null
  Future<Map<String, dynamic>?> quickLogin(String token) async {
    // 模拟运营商 token → 服务端 access_token 的交换耗时
    await Future.delayed(const Duration(milliseconds: 600));
    if (token.isEmpty) return null;
    return {
      'token': 'oneclick-token-${DateTime.now().millisecondsSinceEpoch}',
      'user': {
        'phone': _mockPhone,
        'nickname': '路亚新手',
      },
    };
  }
}
