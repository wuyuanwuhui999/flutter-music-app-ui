import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_easyrefresh/easy_refresh.dart';
import '../component/MusicListComponent.dart';
import "package:shared_preferences/shared_preferences.dart";
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../theme/ThemeColors.dart';
import '../router/index.dart';
import '../theme/ThemeStyle.dart';
import '../theme/ThemeSize.dart';
import '../model/MusicModel.dart';
import '../component/TitleComponent.dart';
import '../service/serverMethod.dart';
import '../common/constant.dart';
import '../provider/PlayerMusicProvider.dart';
import '../model/AiModel.dart';
import '../component/SelectDialogComponent.dart';


class MusicSearchPage extends StatefulWidget {
  final String keyword;

  const MusicSearchPage({super.key,required this.keyword});

  @override
  _SearchMusicPageState createState() => _SearchMusicPageState();
}

class _SearchMusicPageState extends State<MusicSearchPage> {
  bool searching = false;
  bool loading = false;
  bool showClearIcon = false;
  int pageNum = 1;
  int pageSize = 20;
  int total = 0;
  List<MusicModel> musicList = [];
  List<Widget> myHistoryLabels = [];
  List<String> myHistoryLabelsName = [];
  TextEditingController keywordController = TextEditingController();
  EasyRefreshController easyRefreshController = EasyRefreshController();
  late PlayerMusicProvider provider;
  String searchMode = 'normal'; // 搜索模式：normal=普通搜索，smart=智能搜索
  List<AiModel> modelList = []; // 智能搜索可选的模型列表
  AiModel? activeModel; // 当前选中的模型
  @override
  void initState() {
    super.initState();
    getHistory();
    useModelList();
  }

  ///@author: wuwenqiang
  ///@description: 获取智能搜索的模型列表，第一条作为默认模型
  ///@date: 2026-12-18 22:10
  useModelList() {
    if (modelList.isNotEmpty) return;
    getModelListService().then((res) {
      if (!mounted) return;
      List<AiModel> models =
          res.data.map((item) => AiModel.fromJson(item)).toList();
      setState(() {
        modelList = models;
        activeModel = models.isNotEmpty ? models.first : null;
      });
    });
  }

  ///@author: wuwenqiang
  ///@description: 点击标题选择搜索模式（普通搜索 / 智能搜索）
  ///@date: 2026-12-18 22:10
  useSearchMode() {
    BottomSelectionDialog.show(
      context: context,
      options: ['普通搜索', '智能搜索'],
      onTap: (String option, int index) {
        setState(() {
          searchMode = index == 1 ? 'smart' : 'normal';
        });
        if (searchMode == 'smart') useModelList();
      },
    );
  }

  ///@author: wuwenqiang
  ///@description: 点击模型名称选择模型
  ///@date: 2026-12-18 22:10
  useModel() {
    if (modelList.isEmpty) {
      Fluttertoast.showToast(msg: "模型加载中，请稍后");
      useModelList();
      return;
    }
    BottomSelectionDialog.show(
      context: context,
      options: modelList.map((item) => item.modelName).toList(),
      onTap: (String option, int index) {
        setState(() {
          activeModel = modelList[index];
        });
      },
    );
  }

  getHistory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? historyLabels = prefs.getString('historyMusicLabels');
    if (historyLabels != null && historyLabels != '') {
      setState(() {
        myHistoryLabelsName = historyLabels.split(",");
        int length =
            myHistoryLabelsName.length <= 20 ? myHistoryLabelsName.length : 20;
        for (int i = 0; i < length; i++) {
          myHistoryLabels.add(Label(myHistoryLabelsName[i]));
        }
      });
    }
  }

  ///@author: wuwenqiang
  ///@description: 搜索
  /// @date: 2024-01-27 16:46
  goSearch() {
    searchMusicService(
            Uri.encodeComponent(keywordController.text), pageNum, pageSize,
            searchMode: searchMode,
            modelId: searchMode == 'smart' ? activeModel?.id : null)
        .then((res) {
      setState(() {
        loading = false;
        total = res.total ?? 0;
        for (var item in res.data) {
          musicList.add(MusicModel.fromJson(item));
        } // 顶部轮播组件数
      });
      easyRefreshController.finishLoad(success: true,noMore: musicList.length == total);
    }).catchError((err) {
      setState(() {
        loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    provider = Provider.of<PlayerMusicProvider>(context,listen: true);
    return Scaffold(
      backgroundColor: ThemeColors.background,
      body: SafeArea(
        top: true,
        child: Column(
          children: [
            buildTitleWidget(),
            Expanded(
              child: Container(
                  padding: ThemeStyle.paddingBox,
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
                if (total > musicList.length) {
                  pageNum++;
                  goSearch();
                } else {
                  Fluttertoast.showToast(
                      msg: "已经到底了",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.CENTER,
                      timeInSecForIosWeb: 1,
                      backgroundColor: ThemeColors.primary,
                      textColor: Colors.white,
                      fontSize: ThemeSize.middleFont);
                }
              },
              child: Column(
                children: [
                  buildSearchInputWidget(),
                  this.searching
                      ? (this.loading ? SizedBox() :
                  MusicListComponent(musicList: musicList,classifyName: MUSIC_SEARCH_NAME ,onPlayMusic:(MusicModel musicModel,int index){
                    usePlayRouter(musicModel,index);
                  }))
                      : Column(
                          children: [buildHistorySearchWidget()],
                        )
                ],
              ),
                  ),
                ),
            ),
          ],
        ),
      ),
    );
  }

  ///@author: wuwenqiang
  ///@description: 标题栏：返回 + 搜索模式（智能搜索时后面显示｜模型名称）
  ///@date: 2026-12-18 22:10
  Widget buildTitleWidget() {
    return Container(
      padding: ThemeStyle.padding,
      decoration: BoxDecoration(color: ThemeColors.white),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: Image.asset("lib/assets/images/icon_back.png",
                width: ThemeSize.smallIcon, height: ThemeSize.smallIcon),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 搜索模式（点击弹出 普通搜索 / 智能搜索）
                InkWell(
                  onTap: useSearchMode,
                  child: Row(
                    children: [
                      Text(searchMode == 'smart' ? '智能搜索' : '普通搜索',
                          style: TextStyle(fontSize: ThemeSize.middleFont)),
                      SizedBox(width: ThemeSize.miniMargin),
                      // 与模型名称右边的箭头保持一致：icon_arrow.png 顺时针旋转90度
                      RotatedBox(
                          quarterTurns: 1,
                          child: Image.asset(
                              "lib/assets/images/icon_arrow.png",
                              width: ThemeSize.smallIcon,
                              height: ThemeSize.smallIcon))
                    ],
                  ),
                ),
                // 智能搜索时显示「｜ 模型名称」
                if (searchMode == 'smart') ...[
                  SizedBox(width: ThemeSize.miniMargin),
                  Text('｜',
                      style: TextStyle(
                          fontSize: ThemeSize.middleFont,
                          color: ThemeColors.subTitle)),
                  SizedBox(width: ThemeSize.miniMargin),
                  InkWell(
                    onTap: useModel,
                    child: Row(
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 120),
                          child: Text(
                            activeModel?.modelName ?? '模型加载中',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: ThemeSize.smallFont),
                          ),
                        ),
                        SizedBox(width: ThemeSize.miniMargin),
                        // icon_arrow.png 本身是向右的，顺时针旋转90度变成向下
                        RotatedBox(
                            quarterTurns: 1,
                            child: Image.asset(
                                "lib/assets/images/icon_arrow.png",
                                width: ThemeSize.smallIcon,
                                height: ThemeSize.smallIcon))
                      ],
                    ),
                  )
                ]
              ],
            ),
          ),
          SizedBox(width: ThemeSize.smallIcon, height: ThemeSize.smallIcon)
        ],
      ),
    );
  }

  void usePlayRouter(MusicModel musicItem,int index){
    if(musicItem.id != provider.musicModel?.id){
      provider.insertMusic(musicItem, provider.playIndex);
    }
    Routes.router.navigateTo(context, '/MusicPlayerPage');
  }

  Widget buildSearchInputWidget() {
    return Container(
      decoration: ThemeStyle.boxDecoration,
      padding: ThemeStyle.padding,
      margin: EdgeInsets.only(bottom: ThemeSize.middleGap,top: ThemeSize.middleGap),
      child: Row(
        children: <Widget>[
          Expanded(
              flex: 1,
              child: Container(
                  height: ThemeSize.buttonHeight,
                  //修饰黑色背景与圆角
                  decoration: new BoxDecoration(
                    color: ThemeColors.background,
                    borderRadius: new BorderRadius.all(
                        new Radius.circular(ThemeSize.buttonHeight / 2)),
                  ),
                  alignment: Alignment.center,
                  padding: EdgeInsets.only(left: ThemeSize.smallMargin * 2),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                          flex: 1,
                          child: TextField(
                              controller: keywordController,
                              cursorColor: ThemeColors.grey, //设置光标
                              decoration: InputDecoration(
                                hintText: widget.keyword,
                                hintStyle: TextStyle(
                                    fontSize: ThemeSize.smallFont,
                                    color: ThemeColors.grey),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.only(
                                    bottom: ThemeSize.smallMargin),
                              ))),
                      showClearIcon
                          ? InkWell(
                              onTap: () {
                                setState(() {
                                  keywordController.text = ""; //清除输入框的值
                                  searching = false;
                                  showClearIcon = false;
                                });
                              },
                              child: Image.asset(
                                "lib/assets/images/icon_clear.png",
                                height: ThemeSize.smallIcon,
                                width: ThemeSize.smallIcon,
                              ))
                          : SizedBox(),
                      SizedBox(width: ThemeSize.smallMargin)
                    ],
                  ))),
          SizedBox(width: ThemeSize.smallMargin),
          Container(
              height: ThemeSize.buttonHeight,
              child: ElevatedButton(
                onPressed: () async {
                  if (loading) return;
                  if (keywordController.text == "") {
                    keywordController.text = widget.keyword;
                  }
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  int index =
                      myHistoryLabelsName.indexOf(keywordController.text);
                  if (index != -1) {
                    myHistoryLabelsName.removeAt(index);
                    myHistoryLabelsName.insert(0, keywordController.text);
                  } else {
                    myHistoryLabelsName.add(keywordController.text);
                  }
                  prefs.setString(
                      "historyMusicLabels", myHistoryLabelsName.join(","));
                  setState(() {
                    pageNum = 1;
                    showClearIcon = true;
                    myHistoryLabels.insert(0, Label(keywordController.text));
                    searching = loading = true;
                    musicList = [];
                  });
                  goSearch();
                },

                ///圆角
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(ThemeColors.primary), // 按扭背景颜色
                  foregroundColor: WidgetStateProperty.all(Colors.white), // 按钮文本颜色
                  shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(ThemeSize.bigRadius))), // 圆角
                ),
                child: Text(
                  '搜索',
                  style: TextStyle(
                      fontSize: ThemeSize.middleFont, color: Colors.white),
                ),
              ))
        ],
      ),
    );
  }

  Widget Label(String text) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          keywordController.text = text;
          loading = searching = true;
          showClearIcon = true;
          musicList = [];
        });
        goSearch();
      },

      ///圆角
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all(ThemeColors.primary), // 按扭背景颜色
        foregroundColor: WidgetStateProperty.all(Colors.white), // 按钮文本颜色
        shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(ThemeSize.bigRadius))), // 圆角
      ),
      child: Text(
        text,
        style: TextStyle(color: ThemeColors.grey),
      ),
    );
  }

  Widget buildHistorySearchWidget() {
    return Container(
      decoration: ThemeStyle.boxDecoration,
      padding: ThemeStyle.padding,
      margin: ThemeStyle.margin,
      alignment: Alignment.centerLeft,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const TitleComponent(title: "历史搜索"),
            myHistoryLabels.isNotEmpty
                ? Wrap(
                    spacing: ThemeSize.smallMargin,
                    children: myHistoryLabels,
                  )
                : Container(
                    height: 80,
                    alignment: Alignment.center,
                    child: const Text("暂无搜索记录"),
                  )
          ]),
    );
  }
}
