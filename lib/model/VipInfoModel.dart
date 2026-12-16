/// 会员信息（getUserVipInfo 返回）
class VipInfoModel {
  bool isVip; // 是否为有效会员（isForever=1 或 expireTime 晚于当前时间）
  bool isExpired; // 是否有会员记录但已过期
  int isForever; // 是否永久会员：1=是 0=否
  int vipLevel; // 会员等级
  String? startTime; // 本段会员起始时间
  String? expireTime; // 会员到期时间，为 null 表示不是会员
  int? packageId; // 最近一次购买的套餐id
  String? packageName; // 最近一次购买的套餐名称
  String? lastOrderNo; // 最近一次订单号

  VipInfoModel({
    required this.isVip,
    required this.isExpired,
    required this.isForever,
    required this.vipLevel,
    this.startTime,
    this.expireTime,
    this.packageId,
    this.packageName,
    this.lastOrderNo,
  });

  factory VipInfoModel.fromJson(dynamic json) {
    return VipInfoModel(
        isVip: _toBool(json["isVip"]) ?? false,
        isExpired: _toBool(json["isExpired"]) ?? false,
        isForever: _toInt(json["isForever"]) ?? 0,
        vipLevel: _toInt(json["vipLevel"]) ?? 0,
        startTime: json["startTime"]?.toString(),
        expireTime: json["expireTime"]?.toString(),
        packageId: _toInt(json["packageId"]),
        packageName: json["packageName"]?.toString(),
        lastOrderNo: json["lastOrderNo"]?.toString());
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  static bool? _toBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) return v.trim() == '1' || v.trim().toLowerCase() == 'true';
    return null;
  }
}
