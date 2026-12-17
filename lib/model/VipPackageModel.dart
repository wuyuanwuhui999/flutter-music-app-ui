/// 会员套餐（getVipPackageList 返回）
class VipPackageModel {
  int id; // 套餐ID
  String name; // 套餐名称
  String packageType; // duration=时长套餐，forever=永久
  double price; // 现价（元）
  double? originalPrice; // 原价（划线价）
  int durationDays; // 有效天数（永久套餐为 0）
  String? description; // 套餐说明（一句话卖点）
  List<String> benefit; // 权益说明
  int isRecommend; // 是否推荐：1=推荐 0=否
  int sort; // 排序，越小越靠前
  int status; // 1=上架 0=下架

  VipPackageModel({
    required this.id,
    required this.name,
    required this.packageType,
    required this.price,
    this.originalPrice,
    required this.durationDays,
    this.description,
    required this.benefit,
    required this.isRecommend,
    required this.sort,
    required this.status,
  });

  factory VipPackageModel.fromJson(dynamic json) {
    return VipPackageModel(
        id: _toInt(json["id"]) ?? 0,
        name: json["name"] ?? "",
        packageType: json["packageType"] ?? "",
        price: _toDouble(json["price"]) ?? 0,
        originalPrice: _toDouble(json["originalPrice"]),
        durationDays: _toInt(json["durationDays"]) ?? 0,
        description: json["description"],
        benefit: (json["benefit"] as List?)?.map((e) => e.toString()).toList() ??
            <String>[],
        isRecommend: _toInt(json["isRecommend"]) ?? 0,
        sort: _toInt(json["sort"]) ?? 0,
        status: _toInt(json["status"]) ?? 0);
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
