/// 会员订单（createVipOrder / payVipOrder 返回）
class VipOrderModel {
  String orderNo; // 订单号
  int payStatus; // 0=待支付 1=已支付 2=已取消
  String? payType; // 支付方式（mock）
  String? payTime; // 支付时间
  double price; // 订单金额
  int packageId; // 套餐id
  String packageName; // 套餐名称
  int durationDays; // 有效天数
  String? vipStartTime; // 本单生效起点
  String? vipExpireTime; // 本单生效后的到期时间

  VipOrderModel({
    required this.orderNo,
    required this.payStatus,
    this.payType,
    this.payTime,
    required this.price,
    required this.packageId,
    required this.packageName,
    required this.durationDays,
    this.vipStartTime,
    this.vipExpireTime,
  });

  factory VipOrderModel.fromJson(dynamic json) {
    return VipOrderModel(
        orderNo: (json["orderNo"] ?? "").toString(),
        payStatus: _toInt(json["payStatus"]) ?? 0,
        payType: json["payType"]?.toString(),
        payTime: json["payTime"]?.toString(),
        price: _toDouble(json["price"]) ?? 0,
        packageId: _toInt(json["packageId"]) ?? 0,
        packageName: (json["packageName"] ?? "").toString(),
        durationDays: _toInt(json["durationDays"]) ?? 0,
        vipStartTime: json["vipStartTime"]?.toString(),
        vipExpireTime: json["vipExpireTime"]?.toString());
  }

  /// 价格展示：整数去掉小数位，如 15.0 -> 15，15.5 -> 15.50
  String get priceText {
    return '¥${price == price.roundToDouble() ? price.toInt().toString() : price.toStringAsFixed(2)}';
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.trim());
    return null;
  }
}
