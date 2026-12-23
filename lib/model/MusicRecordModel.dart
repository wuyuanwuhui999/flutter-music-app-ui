class MusicRecordModel {
  int musicId; // 音乐id
  int? categoryId; // 分类id（非必传，分类列表播放时带上，搜索/歌手列表没有就不传）
  String? device; // 设备型号
  String? version; // 软件版本
  String? platform; // 平台

  MusicRecordModel({
    required this.musicId, // 音乐id
    this.categoryId, // 分类id
    this.device, // 设备型号
    this.version, // 软件版本
    this.platform // 平台
  });

  Map toMap() {
    Map<String, dynamic> map = {
      "musicId": musicId,
      "platform": platform,
      "device": device,
      "version": version
    };
    // categoryId 非必传：有就传，没有就不传
    if (categoryId != null) {
      map["categoryId"] = categoryId;
    }
    return map;
  }
}
