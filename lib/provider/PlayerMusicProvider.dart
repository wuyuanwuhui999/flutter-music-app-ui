import 'dart:io';

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../utils/LocalStorageUtils.dart';
import '../utils/HttpUtil.dart';
import '../common/constant.dart';
import '../service/serverMethod.dart';
import '../model/MusicModel.dart';
import '../model/MusicRecordModel.dart';
enum  LoopModeEnum {
  ORDER,// 顺序播放
  RANDOM,// 随机播放
  REPEAT// 单曲循环
}

class PlayerMusicProvider with ChangeNotifier {
  MusicModel? _musicModel; // 正在播放的音乐
  bool _playing = false;
  PlayerMusicProvider(this._musicModel) {
    // 记录本次已播放的秒数（取进度最大值：播放完成后进度可能归零）
    _player.onPositionChanged.listen((Duration d) {
      if (d.inSeconds > _playedDuration) _playedDuration = d.inSeconds;
    });
  }
  final AudioPlayer _player = AudioPlayer();
  List<MusicModel> _musicList = []; // 所有音乐
  List<MusicModel> _playMusicList = [];// 已经播放过的音乐
  List<MusicModel> _unPlayMusicList = []; // 待播放的歌曲列表
  int _playIndex = 0; // 音乐播放的下标
  String _classifyName = '';// 分类的名称
  LoopModeEnum _loopMode = LoopModeEnum.ORDER;
  String _localPlayUrl = ''; // 播放地址（由 getMusicDetail 下发，可能是试听地址）
  int? _duration; // 当前歌曲总时长（秒），由 getMusicDetail 下发
  bool _isPreview = false; // 当前歌曲是否是试听
  int? _detailMusicId; // 已拿到详情的歌曲id，重复播放同一首歌不再请求
  int? _recordId; // 本次播放记录id（insertMusicRecord 返回的 data.id）
  int _playedDuration = 0; // 本次已播放的秒数（取播放进度最大值）
  late String _version;
  late String _device;
  final String _platform = '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';

  void setVersion(String version){
    _version = version;
  }

  void setDevice(String device){
    _device = device;
  }

  ///  @desc 清空当前歌曲的播放详情，切歌/换歌后需要重新请求 getMusicDetail
  void _resetMusicDetail() {
    _detailMusicId = null;
    _localPlayUrl = '';
    _duration = null;
    _isPreview = false;
  }

  ///  @desc 获取当前歌曲详情：播放地址、总时长、是否试听
  ///         列表接口不返回 localPlayUrl，这里统一取；同一首歌重复播放复用结果
  ///  @return false 表示详情无效（duration 为空或没有播放地址），调用方应跳过这首歌
  Future<bool> loadMusicDetail() async {
    MusicModel? music = _musicModel;
    if (music == null) return false;
    if (_detailMusicId == music.id && _localPlayUrl.isNotEmpty) return true;
    ResponseModel<dynamic> res = await getMusicDetailService(music.id);
    if (music.id != _musicModel?.id) return false; // 请求期间已经切歌
    if (res.status != SUCCESS || res.data == null) return false;
    MusicModel detail = MusicModel.fromJson(res.data);
    // duration 为空：跳过这首歌
    if (detail.duration == null || detail.duration! <= 0) return false;
    // localPlayUrl 为空表示这首歌需要会员且当前用户不是会员，用试听地址 localPreviewUrl 播放
    bool isPreview = detail.localPlayUrl.isEmpty;
    String playUrl =
        isPreview ? detail.localPreviewUrl : detail.localPlayUrl;
    if (playUrl.isEmpty) return false; // 完整地址和试听地址都为空：跳过这首歌
    _detailMusicId = music.id;
    _localPlayUrl = playUrl;
    _duration = detail.duration;
    _isPreview = isPreview || (detail.isPreview ?? false);
    music.duration = detail.duration;
    music.isPreview = _isPreview;
    notifyListeners();
    return true;
  }

  ///  @desc 重置本次播放记录（插入新记录前调用）
  void _resetPlayRecord() {
    _recordId = null;
    _playedDuration = 0;
  }

  ///  @desc 插入播放记录，并保存返回的 recordId（用于上报播放时长）
  ///  @date: 2026-12-25 10:00
  ///  @author wuwenqiang
  void _insertMusicRecord(MusicModel music) {
    _resetPlayRecord();
    insertMusicRecordService(MusicRecordModel(
        musicId: music.id,
        categoryId: music.categoryId,
        version: _version,
        device: _device,
        platform: _platform)).then((res) {
      if (res.status != SUCCESS || res.data == null) return;
      // insertMusicRecord 返回的 data 是播放记录 json 对象，从中取 id 作为 recordId
      dynamic data = res.data;
      int? recordId;
      if (data is Map) {
        recordId = _toInt(data['id']);
      } else {
        recordId = _toInt(data);
      }
      if (recordId == null) return;
      if (_musicModel?.id != music.id) return; // 响应回来时已切歌
      _recordId = recordId;
    });
  }

  int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  ///  @desc 上报本次播放时长：播放完成 / 切歌 / 退出 App 时调用
  ///  @date: 2026-12-25 10:00
  ///  @author wuwenqiang
  Future<void> reportPlayDuration() async {
    int? recordId = _recordId;
    if (recordId == null) return; // 没有播放记录id，无法上报
    int playDuration = _playedDuration;
    if (playDuration <= 0) {
      // 兜底：直接取当前播放进度（例如播放中退出 App）
      try {
        Duration? position = await _player.getCurrentPosition();
        playDuration = position?.inSeconds ?? 0;
      } catch (e) {
        playDuration = 0;
      }
    }
    _recordId = null; // 一条播放记录只上报一次
    if (playDuration <= 0) return;
    updateMusicRecordPlayDurationService(recordId, playDuration);
  }

  ///  @desc 获取详情并播放当前歌曲（试听歌曲的 localPlayUrl 就是试听地址）
  ///  @return false 表示当前歌曲不可播放，调用方应切下一首
  Future<bool> playCurrentMusic() async {
    MusicModel? music = _musicModel;
    if (music == null) return false;
    bool ok = await loadMusicDetail();
    if (!ok) return false;
    _playing = true;
    _insertMusicRecord(music); // 插入播放记录
    LocalStorageUtils.setPlayMusic(music);
    _player.play(UrlSource(HOST + _localPlayUrl));
    notifyListeners();
    return true;
  }

  ///  @desc 设置正在播放额音乐
  ///  @data 2023-11-15 21:51
  ///  @author wuwenqiang
  void setPlayMusic(MusicModel musicModel, bool playing) {
    reportPlayDuration(); // 切歌：先上报上一首的播放时长
    _musicModel = musicModel;
    _playing = playing;
    _resetMusicDetail(); // 换歌后重新获取详情
    if (_musicList.isNotEmpty) {
      // 正在播放的列表
      _playIndex = _musicList.indexWhere((element) => element.id == _musicModel?.id);
    }
    _playMusicList = <MusicModel>[];
    removeMusic();
    // 播放记录在真正取到详情并播放时插入（playCurrentMusic / repeatPlayMusic）
    LocalStorageUtils.setPlayMusic(_musicModel!);
    notifyListeners();
  }

  ///  @desc 插入一首歌曲
  ///  @data 2024-07-09 23:54
  ///  @author wuwenqiang
  insertMusic(MusicModel musicModel,int playIndex){
    if(_playIndex == playIndex){
      _musicModel = musicModel;
    }
    _musicList.insert(playIndex, musicModel);
  }

  ///  @desc 设置音乐是否收藏
  ///  @data 2023-11-15 21:51
  ///  @author wuwenqiang
  void setFavorite(int isLike) {
    _musicModel?.isLike = isLike;
    LocalStorageUtils.setPlayMusic(_musicModel!);
    notifyListeners();
  }

  ///  @desc 设置分类音乐
  ///  @data 2024-07-18 23:55
  ///  @author wuwenqiang
  void setClassifyMusic(List<MusicModel> musicList,MusicModel musicItem,int index,String classifyName){
    reportPlayDuration(); // 切歌：先上报上一首的播放时长
    _musicModel = musicItem;
    _musicList = musicList;
    _classifyName = classifyName;
    _playMusicList = [];
    _unPlayMusicList =  List.from(musicList);
    _playing = true;
    _playIndex = index;
    _resetMusicDetail(); // 换歌后重新获取详情
    LocalStorageUtils.setPlayMusic(_musicModel!);
    LocalStorageUtils.setMusicList(_musicList);
    LocalStorageUtils.setClassifyName(_classifyName);
    notifyListeners();
  }

  ///  @desc 通过缓存参数获取上次播放的音乐列表
  ///  @data 2023-11-15 21:51
  ///  @author wuwenqiang
  void setMusicList(List<MusicModel> musicList) {
    _musicList = musicList;
    _playMusicList = <MusicModel>[];
    _unPlayMusicList = List.from(musicList);
    LocalStorageUtils.setMusicList(_musicList);
    if (_musicModel == null) return;
    int playIndex = musicList.indexWhere((element) => element.id == _musicModel?.id);
    _playIndex = playIndex != -1 ? playIndex : _playIndex;
    removeMusic();
    notifyListeners();
  }

  void removeMusic(){
    int playIndex = _unPlayMusicList.indexWhere((element) => element.id == _musicModel?.id);
    if(playIndex != -1){
      MusicModel playMusicModel = _unPlayMusicList.removeAt(playIndex);
      if(!_playMusicList.contains((item) => item.id == _unPlayMusicList[playIndex].id)){
        _playMusicList.add(playMusicModel);
      }
    }
  }

  void setPlaying(bool playing) {
    _playing = playing;
    notifyListeners();
  }

  ///  @desc 切换歌曲（不直接播放，由播放页 usePlay 取详情后播放）
  ///  @data 2023-11-17 21:47
  ///  @author wuwenqiang
  void setPlayIndex(int playIndex){
    if(playIndex <= _musicList.length - 1 && playIndex >= 0){
      reportPlayDuration(); // 切歌：先上报上一首的播放时长
      _musicModel = _musicList[playIndex];
      _playIndex = playIndex;
      _resetMusicDetail(); // 新歌需要重新请求 getMusicDetail
      LocalStorageUtils.setPlayMusic(_musicModel!);
      removeMusic();
      notifyListeners();
    }
  }

  void setLoopMode(LoopModeEnum loopMode){
    _loopMode = loopMode;
    notifyListeners();
  }

  ///  @desc 单曲循环：重新播放当前歌曲，并再上报一次播放记录
  ///  @data 2026-11-20 21:30
  ///  @author wuwenqiang
  void repeatPlayMusic(){
    // 重复播放当前歌曲：直接用已缓存的播放地址，不再请求 getMusicDetail
    if(_musicModel == null || _localPlayUrl.isEmpty) return;
    reportPlayDuration(); // 播放完成/重播：先上报上一次播放的时长
    _playing = true;
    _insertMusicRecord(_musicModel!); // 插入播放记录
    LocalStorageUtils.setPlayMusic(_musicModel!);
    _player.play(UrlSource(HOST + _localPlayUrl));
    notifyListeners();
  }

  get classifyName => _classifyName;

  get playing => _playing;

  get musicModel => _musicModel;

  get player => _player;

  get playIndex => _playIndex;

  get musicList => _musicList;

  get loopMode => _loopMode;

  get localPlayUrl => _localPlayUrl;

  get duration => _duration;

  get isPreview => _isPreview;

  get unPlayMusicList => _unPlayMusicList;

  get playMusicList => _playMusicList;

  get version => _version;

  get device => _device;
}
