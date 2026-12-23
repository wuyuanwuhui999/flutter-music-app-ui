import 'dart:convert';

import './ClassMusicParamsModel.dart';

class MusicModel extends ClassMusicParamsModel{
  int id; //主键
  int albumId; // 专辑id
  String songName; // 歌曲名称
  String authorName; // 歌手名称
  int? authorId; // 歌手id
  String? albumName; // 专辑
  String? version; // 版本
  String? language; // 语言
  String? publishDate; // 发布时间
  int? wideAudioId; // 未使用字段
  int? isPublish; // 是否发布
  int? bigPackId; // 未使用字段
  int? finalId; // 未使用字段
  int audioId; // 音频id
  String? similarAudioId; // 未使用字段
  int? isHot; // 是否热门
  int albumAudioId; // 音频专辑id
  int? audioGroupId; // 歌曲组id
  String cover; // 歌曲图片
  String playUrl; // 网络播放地址
  String localPlayUrl; // 本地播放地址
  String localPreviewUrl; // 本地试听地址（localPlayUrl 为空时用它）
  int? duration; // 歌曲总时长（秒），由 getMusicDetail 下发
  bool? isPreview; // 是否试听（非会员播放会员歌曲时下发试听地址）
  int? needVip; // 是否需要会员：1=会员专享
  int? categoryId; // 分类id（仅 getMusicListByCategoryId 返回，搜索/歌手列表没有）
  String? sourceName; // 歌曲来源
  String? sourceUrl; // 来源地址
  String? createTime; // 创建时间
  String? updateTime; // 更新时间
  String? label; // 标签
  String? lyrics; // 歌词
  int isLike; // 是否喜欢
  int times; //  听过的次数，在获取播放记录的时候才有
  MusicModel(
      {
        required this.id, //主键
        required this.albumId, // 专辑id
        required this.songName, // 歌曲名称
        required this.authorName, // 歌手名称
        this.authorId, // 歌手id
        this.albumName, // 专辑
      this.version, // 版本
      this.language, // 语言
      this.publishDate, // 发布时间
      this.wideAudioId, // 未使用字段
      this.isPublish, // 是否发布
      this.bigPackId, // 未使用字段
      this.finalId, // 未使用字段
        required this.audioId, // 音频id
      this.similarAudioId, // 未使用字段
      this.isHot, // 是否热门
        required this.albumAudioId, // 音频专辑id
      this.audioGroupId, // 歌曲组id
        required this.cover, // 歌曲图片
        required this.playUrl, // 网络播放地址
        required this.localPlayUrl, // 本地播放地址
        this.localPreviewUrl = "", // 本地试听地址
        this.duration, // 歌曲总时长（秒）
        this.isPreview, // 是否试听
        this.needVip, // 是否需要会员
        this.categoryId, // 分类id（仅分类列表返回）
        this.sourceName, // 歌曲来源
        this.sourceUrl, // 来源地址
        this.createTime, // 创建时间
        this.updateTime, // 更新时间
      this.label, // 标签
      this.lyrics, // 歌词
        required this.isLike, // 是否喜欢
        required this.times,
        required super.classifyId,
        required super.pageNum,
        required super.pageSize,
        super.isRedis // 听过的次数，在获取播放记录的时候才有
      });

  //工厂模式-用这种模式可以省略New关键字
  factory MusicModel.fromJson(dynamic json) {
    return MusicModel(
        id: _toInt(json["id"]) ?? 0,
        albumId: _toInt(json["albumId"]) ?? 0,
        songName: json["songName"] ?? "",
        authorName: json["authorName"] ?? "",
        // 后端 authorId 实测以字符串返回（如 "173618"），字段是 int?，
        // 直接赋值会抛 type 'String' is not a subtype of type 'int?'，
        // 导致首页整页红屏。这里统一走宽松转换。
        authorId: _toInt(json["authorId"]),
        albumName: json["albumName"],
        version: json["version"],
        language: json["language"],
        publishDate: json["publishDate"],
        wideAudioId: _toInt(json["wideAudioId"]),
        isPublish: _toInt(json["isPublish"]),
        bigPackId: _toInt(json["isPublish"]),
        finalId: _toInt(json["finalId"]),
        audioId: _toInt(json["audioId"]) ?? 0,
        // 字段类型已改为 String?，后端可能返回数字，统一转成字符串
        similarAudioId: json["similarAudioId"]?.toString(),
        isHot: _toInt(json["isHot"]),
        albumAudioId: _toInt(json["albumAudioId"]) ?? 0,
        audioGroupId: _toInt(json["audioGroupId"]),
        cover: json["cover"] ?? "",
        playUrl: json["playUrl"] ?? "",
        localPlayUrl: json["localPlayUrl"] ?? "",
        localPreviewUrl: json["localPreviewUrl"] ?? "",
        duration: _toInt(json["duration"]),
        isPreview: _toBool(json["isPreview"]),
        needVip: _toInt(json["needVip"]),
        categoryId: _toInt(json["categoryId"]),
        sourceName: json["sourceName"],
        sourceUrl: json["sourceUrl"],
        createTime: json["createTime"],
        updateTime: json["updateTime"],
        label: json["label"],
        lyrics: json["lyrics"],
        isLike: _toInt(json["isLike"]) ?? 0,
        times: _toInt(json["times"]) ?? 0,
        classifyId: null, pageNum: null, pageSize: null);
  }

  /// 宽松地把后端返回值转成 int?，兼容 "173618" / 173618 / null 等情况。
  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  /// 宽松地把后端返回值转成 bool?，兼容 true/false、1/0、"1"/"true"、null。
  static bool? _toBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) return v.trim() == '1' || v.trim().toLowerCase() == 'true';
    return null;
  }

  static Map toMap(MusicModel musicModel) {
    return {
      "id": musicModel.id,
      "albumId": musicModel.albumId,
      "songName": musicModel.songName,
      "authorName": musicModel.authorName,
      "authorId": musicModel.authorId,
      "albumName": musicModel.albumName,
      "version": musicModel.version,
      "language": musicModel.language,
      "publishDate": musicModel.publishDate,
      "wideAudioId": musicModel.wideAudioId,
      "isPublish": musicModel.isPublish,
      "bigPackId": musicModel.isPublish,
      "finalId": musicModel.finalId,
      "audioId": musicModel.audioId,
      "similarAudioId": musicModel.similarAudioId,
      "isHot": musicModel.isHot,
      "albumAudioId": musicModel.albumAudioId,
      "audioGroupId": musicModel.audioGroupId,
      "cover": musicModel.cover,
      "playUrl": musicModel.playUrl,
      "localPlayUrl": musicModel.localPlayUrl,
      "localPreviewUrl": musicModel.localPreviewUrl,
      "duration": musicModel.duration,
      "isPreview": musicModel.isPreview,
      "needVip": musicModel.needVip,
      "categoryId": musicModel.categoryId,
      "sourceName": musicModel.sourceName,
      "sourceUrl": musicModel.sourceUrl,
      "createTime": musicModel.createTime,
      "updateTim": musicModel.updateTime,
      "label": musicModel.label,
      "lyrics": musicModel.lyrics,
      "isLike": musicModel.isLike,
      "times": musicModel.times
    };
  }

  static String stringify(MusicModel musicModel) {
    return json.encode(MusicModel.toMap(musicModel));
  }
}
