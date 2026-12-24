import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';
import './provider/UserInfoProvider.dart';
import './provider/TokenProvider.dart';
import './provider/PlayerMusicProvider.dart';
import './router/index.dart';
import './pages/LaunchPage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // 确保绑定被初始化
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: TokenProvider("")), //初始化默认值
        ChangeNotifierProvider.value(value: UserInfoProvider(null)), //初始化默认值
        ChangeNotifierProvider.value(value: PlayerMusicProvider(null)), //初始化默认值
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  static final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
  MyApp() {
    Routes.initRoutes();
  }
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // 监听 App 前后台切换（退出 App 上报播放时长）
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  ///  @desc 播放中退出 App（切后台/销毁）时上报本次播放时长
  ///  @date: 2026-12-25 10:00
  ///  @author wuwenqiang
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      try {
        Provider.of<PlayerMusicProvider>(context, listen: false)
            .reportPlayDuration();
      } catch (e) {
        print('ERROR:======>${e}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        navigatorObservers: [MyApp.routeObserver],
        onGenerateRoute: Routes.router.generator,
        title: 'Flutter bottomNavigationBar',
        debugShowCheckedModeBanner:false,
        theme: ThemeData.light(),
        builder: EasyLoading.init(),
        home: const LaunchPage());
  }
}
