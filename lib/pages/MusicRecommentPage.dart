import 'package:flutter/material.dart';
import 'package:flutter_easyrefresh/easy_refresh.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:audioplayers/audioplayers.dart';
import '../component/MusicAvaterComponent.dart';
import 'package:provider/provider.dart';
import '../router/index.dart';
import '../model/MusicModel.dart';
import '../provider/PlayerMusicProvider.dart';
import '../service/serverMethod.dart';
import '../theme/ThemeStyle.dart';
import '../theme/ThemeSize.dart';
import '../theme/ThemeColors.dart';
import '../common/constant.dart';

class MusicRecommentPage extends StatefulWidget {
  const MusicRecommentPage({super.key});

  @override
  _MusicRecommentPageState createState() => _MusicRecommentPageState();
}

class _MusicRecommentPageState extends State<MusicRecommentPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  /// 推荐页改为走 getRecommendMusic（按播放热度推荐，分页）。
  int pageNum = 2; // 初始化加载两页共20条数据，后面每页加载10条
  int pageSize = 10;
  int total = 0;
  List<MusicModel> musicModelList = [];
  List<String> iconList = [
    "lib/assets/images/icon_no1.png",
    "lib/assets/images/icon_no2.png",
    "lib/assets/images/icon_no3.png"
  ];
  late MusicModel currentPlayingMusicModel;
  late bool playing;
  EasyRefreshController easyRefreshController = EasyRefreshController();

  @override
  void initState() {
    super.initState();
    getRecommendMusicList(1, 20);
    usePlayState();
  }

  /// 获取播放状态
  usePlayState() {
    AudioPlayer player =
        Provider.of<PlayerMusicProvider>(context, listen: false).player;
    player.onPlayerStateChanged.listen((event) {
      setState(() {
        playing = event.index == 1;
      });
    });
  }

  ///@author: wuwenqiang
  ///@description: 获取推荐音乐列表（getRecommendMusic，分页）
  ///@date: 2026-12-26 10:00
  void getRecommendMusicList(int pageNum, pageSize) {
    getRecommendMusicService(pageNum, pageSize).then((res) {
      if (!mounted) return;
      setState(() {
        // total 可能是 null（接口失败时），原来是 res.total! 会崩
        total = res.total ?? 0;
        for (var item in res.data) {
          item['pageNum'] = pageNum;
          item['pageSize'] = pageSize;
          item['isRedis'] = 0;
          musicModelList.add(MusicModel.fromJson(item));
        }
      });
      easyRefreshController.finishLoad(
          success: true, noMore: musicModelList.length >= total);
    });
  }

  // 创建音乐列表项
  Widget buildMusicItem(
      List<MusicModel> musicModelList, MusicModel musicModel, int index) {
    return Container(
        decoration: ThemeStyle.boxDecoration,
        margin: ThemeStyle.margin,
        width:
            MediaQuery.of(context).size.width - ThemeSize.middleGap * 2,
        padding: ThemeStyle.padding,
        child: Row(children: [
          index < iconList.length
              ? Image.asset(iconList[index],
                  width: ThemeSize.middleIcon, height: ThemeSize.middleIcon)
              : SizedBox(
                  width: ThemeSize.middleIcon,
                  height: ThemeSize.middleIcon,
                  child: Center(
                      child: Text(
                    (index + 1).toString(),
                  ))),
          SizedBox(width: ThemeSize.middleGap),
          MusicAvaterComponent(type:'music',name:'',size: ThemeSize.middleAvater,avater:musicModel.cover),
          SizedBox(width: ThemeSize.middleGap),
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(musicModel.songName,
                    softWrap: false,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                SizedBox(height: ThemeSize.smallMargin),
                Text(musicModel.authorName,
                    style: TextStyle(color: ThemeColors.gray)),
              ],
            ),
          ),
          InkWell(
              child: Image.asset(
                  playing && musicModel.id == currentPlayingMusicModel.id
                      ? "lib/assets/images/icon_music_playing_grey.png"
                      : "lib/assets/images/icon_music_play.png",
                  width: ThemeSize.smallIcon,
                  height: ThemeSize.smallIcon),
              onTap: () async {
                PlayerMusicProvider provider = Provider.of<PlayerMusicProvider>(context, listen: false);
                if(provider.classifyName != '推荐歌曲'){
                  await getRecommendMusicService(1, MAX_FAVORITE_NUMBER).then((value){
                    provider.setClassifyMusic(value.data.map((element) => MusicModel.fromJson(element)).toList(),musicModel,index,'推荐歌曲');
                  });
                }else if(musicModel.id != provider.musicModel?.id){
                  provider.setPlayMusic(musicModel, true);
                }
                Routes.router.navigateTo(context, '/MusicPlayerPage');
              }),
          SizedBox(width: ThemeSize.middleGap),
          InkWell(child: Image.asset(
              "lib/assets/images/icon_like${musicModel.isLike == 1 ? "_active" : ""}.png",
              width: ThemeSize.smallIcon,
              height: ThemeSize.smallIcon),onTap: (){
            if(musicModel.isLike == 0){
              insertMusicLikeService(musicModel.id).then((res) => {
                if(res.data > 0){
                  setState(() {
                    musicModel.isLike = 1;
                  })
                }
              });
            }else{
              deleteMusicLikeService(musicModel.id).then((res) => {
                if(res.data > 0){
                  setState(() {
                    musicModel.isLike = 0;
                  })
                }
              });
            }
          }),
          SizedBox(width: ThemeSize.middleGap),
          Image.asset("lib/assets/images/icon_music_menu.png",
              width: ThemeSize.smallIcon, height: ThemeSize.smallIcon),
        ]));
  }

  List<Widget> buildMusicWedgetList() {
    List<Widget> musicWedgetList = [];
    int index = 0;
    musicModelList.forEach((element) {
      musicWedgetList.add(buildMusicItem(musicModelList, element, index));
      index++;
    });
    return musicWedgetList;
  }

  @override
  Widget build(BuildContext context) {
    // AutomaticKeepAliveClientMixin 要求调用，否则 keep-alive 不生效，
    // 切到其他 tab 再回来时页面状态会丢。
    super.build(context);
    currentPlayingMusicModel =
        Provider.of<PlayerMusicProvider>(context).musicModel;
    playing = Provider.of<PlayerMusicProvider>(context).playing;
    return Container(
      width: MediaQuery.of(context).size.width,
      child: EasyRefresh(
        controller: easyRefreshController,
        footer: ClassicalFooter(
          loadText: '上拉加载',
          loadReadyText: '准备加载',
          loadingText: '加载中...',
          loadedText: '加载完成',
          noMoreText: '没有更多',
          bgColor: Colors.transparent,
          textColor: ThemeColors.gray,
        ),
        onLoad: () async {
          pageNum++;
          if (total <= musicModelList.length) {
            Fluttertoast.showToast(
                msg: "已经到底了",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.CENTER,
                timeInSecForIosWeb: 1,
                backgroundColor: ThemeColors.primary,
                textColor: Colors.white,
                fontSize: ThemeSize.middleFont);
          } else {
            getRecommendMusicList(pageNum, pageSize);
          }
        },
        child: Column(
          children: [
            SizedBox(height: MediaQuery.of(context).padding.top + ThemeSize.middleGap),
            ...buildMusicWedgetList()
          ],
        ),
      ),
    );
  }
}
