import 'dart:async';
import 'package:dio/dio.dart';
import '../model/CircleModel.dart';
import '../common/config.dart';
import '../common/constant.dart';
import '../model/CircleLikeModel.dart';
import '../model/FavoriteDirectoryModel.dart';
import '../model/MusicRecordModel.dart';
import '../api/api.dart';
import '../utils/HttpUtil.dart';
import '../utils/LocalStorageUtils.dart';
import '../utils/crypto.dart';

//获取用户数据
Future<ResponseModel<dynamic>> getUserDataService() async {
  try {
    String token = await LocalStorageUtils.getToken(); //从缓存中获取
    HttpUtil.getInstance().setToken(token);
    Response response = await dio.get(servicePath["getUserData"]!);
    HttpUtil.getInstance().setToken(response.data['token']);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    throw Error();
    // return ResponseModel.fromJson(null);
  }
}


//登录
Future<ResponseModel<dynamic>> loginService(
    String userAccount, String password) async {
  try {
    Response response = await dio.post(servicePath['login']!, data: {'userAccount':userAccount,'password':generateMd5(password)});
    HttpUtil.getInstance().setToken(response.data['token']);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    // 原来这里 throw 之后还跟着一句 return ResponseModel.fromJson(null)，
    // 永远执行不到（dead code），已删除。抛出异常让调用方 catchError 处理。
    throw Error();
  }
}

///@author: wuwenqiang
///@description: 更新用户信息
/// @date: 2021-04-20 23:57
Future<ResponseModel<int>> updateUserData(Map map) async {
  try {
    Response response = await dio.put(servicePath['updateUser']!, data: map);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 更新用户信息
/// @date: 2025-04-05 19:59
Future<ResponseModel<int>>sendEmailVertifyCodeService(String email) async {
  try {
    Response response = await dio.post(servicePath['sendEmailVertifyCode']!,data:{'email':email});
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

Future<ResponseModel<dynamic>>resetPasswordService(String email,String password,String code) async {
  password = generateMd5(password);
  try {
    Response response = await dio.post(servicePath['resetPassword']!,data:{'email':email,'code':code,'password':password});
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 更新密码
/// @date: 2021-04-20 23:57
Future<ResponseModel<int>> updatePasswordService(String oldPassword,String newPassword) async {
  try {
    oldPassword = generateMd5(oldPassword);
    newPassword = generateMd5(newPassword);
    Response response = await dio.put(servicePath['updatePassword']!, data: {"oldPassword":oldPassword,"newPassword":newPassword});
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 更新密码
/// @date: 2021-04-20 23:57
Future<ResponseModel<dynamic>> loginByEmailService(String email,String code) async {
  try {
    Response response = await dio.post(servicePath['loginByEmail']!, data: {"email":email,"code":code});
    HttpUtil.getInstance().setToken(response.data['token']);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取音乐搜索框关键词
/// @date: 2023-05-18 23:32
Future<ResponseModel<dynamic>> getKeyWordMusicService() async {
  try {
    Response response = await dio.get(servicePath['getKeywordMusic']!);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取音乐分类
/// @date: 2023-05-29 22:57
Future<ResponseModel<List>> getMusicClassifyService() async {
  try {
    Response response = await dio.get(servicePath['getMusicClassify']!);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 获取歌曲详情（播放地址、总时长、是否试听）
/// 列表接口已不返回 localPlayUrl/playUrl，播放地址统一走本接口
Future<ResponseModel<dynamic>> getMusicDetailService(int musicId) async {
  try {
    Response response = await dio
        .get("${servicePath['getMusicDetail']}?musicId=$musicId");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 查询当前用户会员情况（套餐/到期时间/是否会员/是否过期）
Future<ResponseModel<dynamic>> getUserVipInfoService() async {
  try {
    Response response = await dio.get(servicePath['getUserVipInfo']!);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 查询会员套餐列表（只返回上架套餐）
Future<ResponseModel<List>> getVipPackageListService() async {
  try {
    Response response = await dio.get(servicePath['getVipPackageList']!);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 创建会员订单（只下单，不改变会员状态）
Future<ResponseModel<dynamic>> createVipOrderService(int packageId) async {
  try {
    Response response =
        await dio.post("${servicePath['createVipOrder']}?packageId=$packageId");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 支付会员订单（mock 支付，支付成功后开通/续费会员）
Future<ResponseModel<dynamic>> payVipOrderService(String orderNo) async {
  try {
    Response response =
        await dio.post("${servicePath['payVipOrder']}?orderNo=$orderNo");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取分类音乐列表
/// @date: 2023-05-25 22:45
/// @params isRedis 已废弃：后端 getMusicListByCategoryId 不再接受该参数
///         （参考 docs/api/music.md 第 42 行差异说明），保留入参仅为兼容调用方。
Future<ResponseModel<List<dynamic>>> getMusicListByClassifyIdService(
    int classifyId, int pageNum, int pageSize, int isRedis) async {
  try {
    // 参数名必须是 categoryId（后端按此名取值），原来传 classifyId 会导致
    // 后端取不到分类 ID 而返回空列表。
    Response response = await dio.get(
        "${servicePath['getMusicListByCategoryId']}?categoryId=$classifyId&pageNum=$pageNum&pageSize=$pageSize");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 猜你喜欢（播放热度榜，分页）
/// @date: 2026-12-26 10:00
Future<ResponseModel<List>> getRecommendMusicService(
    int pageNum, int pageSize) async {
  try {
    Response response = await dio.get(
        "${servicePath['getRecommendMusic']}?pageNum=$pageNum&pageSize=$pageSize");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取分类音乐列表
/// @date: 2023-05-25 22:45
Future<ResponseModel<List>> getMusicAuthorListByCategoryIdService(
    int categoryId, int pageNum, int pageSize) async {
  try {
    Response response = await dio.get(
        "${servicePath['getMusicAuthorListByCategoryId']}?categoryId=$categoryId&pageNum=$pageNum&pageSize=$pageSize");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 根据歌手id获取音乐列表
/// @date: 2024-08-24 11:44
Future<ResponseModel<List>> getMusicListByAuthorIdService(
    String authorId, int pageNum, int pageSize) async {
  try {
    Response response = await dio.get(
        "${servicePath['getMusicListByAuthorId']}?authorId=$authorId&pageNum=$pageNum&pageSize=$pageSize");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取分类音乐列表
/// @date: 2023-05-25 22:45
Future<ResponseModel<List>> getCircleListByTypeService(
    CircleEnum type, int pageNum, int pageSize) async {
  try {
    Response response = await dio.get(
        "${servicePath['getCircleListByType']}?type=${type.toString().split('.').last}&pageNum=${pageNum}&pageSize=${pageSize}");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取我关注的歌手
/// @date: 2023-07-09 11:29
Future<ResponseModel<List>> getFavoriteAuthorService(
    int pageNum, int pageSize) async {
  try {
    Response response = await dio.get(
        "${servicePath['getFavoriteAuthor']}?pageNum=${pageNum}&pageSize=${pageSize}");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 新增我关注的歌手
/// @date: 2025-03-04 00:07
Future<ResponseModel<int>> insertFavoriteAuthorService(String authorId) async {
  try {
    Response response = await dio.post("${servicePath['insertFavoriteAuthor']}$authorId");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 删除我关注的歌手
/// @date: 2025-03-04 00:07
Future<ResponseModel<int>> deleteFavoriteAuthorService(String authorId) async {
  try {
    Response response = await dio.delete("${servicePath['deleteFavoriteAuthor']}$authorId");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 删除我关注的歌手
/// @date: 2025-03-04 00:07
Future<ResponseModel<List>> getMusicLikeService(
    int pageNum, int pageSize) async {
  try {
    Response response = await dio.get(
        "${servicePath['getMusicLike']}?pageNum=${pageNum}&pageSize=${pageSize}");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取我关注的歌手
/// @date: 2023-07-09 11:29
Future<ResponseModel<List>> getMusicRecordService(
    int pageNum, int pageSize) async {
  try {
    Response response = await dio.get(
        "${servicePath['getMusicRecord']}?pageNum=${pageNum}&pageSize=${pageSize}");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 插入播放记录（data 为播放记录 json 对象，从 data.id 取 recordId）
/// @date: 2023-11-20 22:15
Future<ResponseModel<dynamic>> insertMusicRecordService(
    MusicRecordModel musicModel) async {
  try {
    Response response = await dio.post(servicePath['insertMusicRecord']!,
        data: musicModel.toMap());
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 上报播放时长（播放完成 / 切歌 / 退出 App 时调用）
/// @date: 2026-12-25 10:00
Future<ResponseModel<dynamic>> updateMusicRecordPlayDurationService(
    int recordId, int playDuration) async {
  try {
    Response response = await dio.post(
        servicePath['updateMusicRecordPlayDuration']!,
        data: {'recordId': recordId, 'playDuration': playDuration});
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 插入收藏
/// @date: 2024-01-05 22:26
Future<ResponseModel<int>> insertMusicLikeService(int musicId) async {
  try {
    Response response = await dio.post(servicePath['insertMusicLike']! + musicId.toString());
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 删除收藏
/// @date: 2024-01-05 23:44
Future<ResponseModel<int>> deleteMusicLikeService(int musicId) async {
  try {
    Response response =
        await dio.delete(servicePath['deleteMusicLike']! + musicId.toString());
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 删除收藏
/// @date: 2024-01-05 23:44
Future<ResponseModel<List>> queryMusicLikeService(
    int pageNum, int pageSize) async {
  try {
    Response response = await dio.get(
        "${servicePath['queryMusicLike']}?pageNum=${pageNum}&pageSize=${pageSize}");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 搜索
/// @date: 2024-01-27 16:46
Future<ResponseModel<List>> searchMusicService(
    String keyword, int pageNum, int pageSize,
    {String searchMode = 'normal', String? modelId}) async {
  try {
    String url =
        "${servicePath['searchMusic']}?keyword=$keyword&pageNum=${pageNum.toString()}&pageSize=${pageSize.toString()}&searchMode=$searchMode";
    // 智能搜索需要带上模型id
    if (searchMode == 'smart' && modelId != null && modelId.isNotEmpty) {
      url = "$url&modelId=$modelId";
    }
    Response response = await dio.get(url);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取歌手分类
/// @date: 2024-02-27 22:51
Future<ResponseModel<List>> getMusicAuthorCategoryService() async {
  try {
    Response response = await dio.get(servicePath['getMusicAuthorCategory']!);
    return ResponseModel<List>.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 点赞
/// @date: 2024-3-28 22:10
Future<ResponseModel> saveLikeService(CircleLikeModel circleLikeModel) async {
  try {
    Response response =
        await dio.post(servicePath['saveLike']!, data: circleLikeModel.toMap());
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 点赞
/// @date: 2024-3-28 22:10
Future<ResponseModel<int>> deleteLikeService(
    int relationId, CommentEnum type) async {
  try {
    Response response = await dio.delete(
        '${servicePath['deleteLike']}?relationId=${relationId.toString()}&type=${type.toString().split('.').last}');
    return ResponseModel<int>.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 点赞
/// @date: 2024-3-28 22:10
Future<ResponseModel<List>> getFavoriteDirectoryService(int musicId) async {
  try {
    Response response = await dio.get("${servicePath['getFavoriteDirectory']}?musicId=${musicId.toString()}");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 创建收藏夹
///@date: 2024-06-29 11:26
///@author wuwenqiang
Future<ResponseModel<Map>> insertFavoriteDirectoryService (FavoriteDirectoryModel favoriteDirectory)async {
  try {
    Response response = await dio.post(servicePath['insertFavoriteDirectory']!,data: favoriteDirectory.toMap());
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 删除音乐收藏
///@date: 2025-03-04 00:04
///@author wuwenqiang
Future<ResponseModel<int>> deleteFavoriteDirectoryService (int favoriteId)async {
  try {
    // servicePath 已以 "/" 结尾，这里不能再加 "/"，否则路径变成
    // deleteFavoriteDirectory//123，后端匹配不到路由（404）。
    Response response = await dio.delete("${servicePath['deleteFavoriteDirectory']}$favoriteId");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 查询音乐是否已经收藏
///@date: 2024-06-25 22:02
///@author wuwenqiang
Future<ResponseModel<int>> isMusicFavoriteService (int musicId) async {
  try {
    Response response = await dio.get(servicePath['isMusicFavorite']! + musicId.toString());
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}


///@description: 添加音乐收藏
///@date: 2024-06-29 11:26
///@author wuwenqiang
Future<ResponseModel<int>> insertMusicFavoriteService (int musicId,List<int>favoriteList) async {
  try {
    // 后端要求 body 直接是 int 数组 favoriteIds（见 docs/api/music.md #23），
    // 原来传 [{"favoriteId":1}] 对象数组，后端解析失败。
    Response response = await dio.post(servicePath['insertMusicFavorite']! + musicId.toString(),data: favoriteList);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 发表说说
///@date: 2024-07-13 20:42
///@author wuwenqiang
Future<ResponseModel<int>> saveCircleService (CircleModel circleModel)async {
  try {
    Response response = await dio.post(servicePath['insertCircle']!,data: circleModel.toMap());
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@description: 根据收藏夹id查询音乐
///@date: 2024-07-13 20:42
///@author wuwenqiang
Future<ResponseModel<List>> getMusicListByFavoriteIdService (int favoriteId,int pageNum,int pageSize)async {
  try {
    Response response = await dio.get("${servicePath['getMusicListByFavoriteId']}?favoriteId=${favoriteId.toString()}&pageNum=${pageNum.toString()}&pageSize=${pageSize.toString()}");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取一级评论
/// @date: 2021-10-28 22:01
Future<ResponseModel<List>> getTopCommentListService(
    int relationId, CommentEnum type, int pageNum,int pageSize) async {
  try {
    Response response = await dio.get(servicePath['getTopCommentList']!,
        queryParameters: {
          "relationId": relationId,
          "type": type.toString().split('.').last,
          "pageSize": pageSize,
          "pageNum": pageNum
        });
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}


///@author: wuwenqiang
///@description: 新增评论
/// @date: 2021-10-31 10:31
Future<ResponseModel<dynamic>> insertCommentService(Map commentMap) async {
  try {
    Response response =
    await dio.post(servicePath['insertCommentService']!, data: commentMap);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取模型列表
/// @date: 2025-06-08 20:21
Future<ResponseModel<List<dynamic>>> getModelListService(
    {String companyId = COMPANY_ID}) async {
  try {
    Response response = await dio.get(servicePath['getModelList']!,
        queryParameters: {'companyId': companyId});
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    return ResponseModel.fromJson(null);
  }
}

///@author: wuwenqiang
///@description: 获取历史对话
/// @date: 2025-06-09 19:39
Future<ResponseModel<List<dynamic>>> getChatHistoryService(int pageNum,int pageSize) async {
  try {
    Response response =
    await dio.get(servicePath['getChatHistory']!,queryParameters:{"pageNum":pageNum,"pageSize":pageSize});
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    throw Error();
  }
}

///@author: wuwenqiang
///@description: 获取文档列表
/// @date: 2025-06-09 19:39
Future<ResponseModel<List<dynamic>>> getMyDocListService() async {
  try {
    Response response =
    await dio.get(servicePath['getDocList']!);
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    throw Error();
  }
}

///@author: wuwenqiang
///@description: 获取文档列表
/// @date: 2025-06-09 19:39
Future<ResponseModel<void>> deleteMyDocumentService(String docId) async {
  try {
    Response response =
    await dio.delete("${servicePath['getDocList']}$docId");
    return ResponseModel.fromJson(response.data);
  } catch (e) {
    print('ERROR:======>${e}');
    throw Error();
  }
}

