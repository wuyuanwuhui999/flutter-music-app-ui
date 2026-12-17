import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../common/constant.dart';
import '../model/VipOrderModel.dart';
import '../model/VipPackageModel.dart';
import '../service/serverMethod.dart';
import '../theme/ThemeColors.dart';
import '../theme/ThemeSize.dart';
import '../theme/ThemeStyle.dart';
import '../utils/HttpUtil.dart';
import './DialogComponent.dart';
import './VipPayConfirmDialog.dart';

/// 购买套餐弹窗：网格显示套餐，底部购买按钮
class VipPackageDialog extends StatefulWidget {
  const VipPackageDialog({super.key});

  @override
  State<VipPackageDialog> createState() => _VipPackageDialogState();
}

class _VipPackageDialogState extends State<VipPackageDialog> {
  List<VipPackageModel> packageList = []; // 套餐列表
  int selectedId = 0; // 选中的套餐id
  bool loading = false;

  @override
  void initState() {
    super.initState();
    useVipPackageList();
  }

  ///@author: wuwenqiang
  ///@description: 获取套餐列表
  ///@date: 2026-12-17 21:40
  Future<void> useVipPackageList() async {
    await getVipPackageListService().then((value) {
      if (!mounted) return;
      List<VipPackageModel> list = value.data
          .map((item) => VipPackageModel.fromJson(item))
          .toList();
      setState(() {
        packageList = list;
        if (list.isNotEmpty) {
          // 默认选中推荐套餐，没有推荐则选第一个
          selectedId = list
              .firstWhere((item) => item.isRecommend == 1,
                  orElse: () => list.first)
              .id;
        }
      });
    });
  }

  ///@author: wuwenqiang
  ///@description: 套餐卡片
  ///@date: 2026-12-17 21:40
  Widget buildPackageItem(VipPackageModel item) {
    bool selected = item.id == selectedId;
    return InkWell(
      onTap: () {
        setState(() {
          selectedId = item.id;
        });
      },
      child: Container(
        padding: EdgeInsets.all(ThemeSize.miniMargin),
        decoration: BoxDecoration(
          color: selected
              ? ThemeColors.primary.withOpacity(0.1)
              : ThemeColors.white,
          borderRadius: BorderRadius.circular(ThemeSize.middleRadius),
          border: Border.all(
              color: ThemeColors.primary, width: selected ? 2 : 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: ThemeSize.smallFont,
                    fontWeight: FontWeight.bold)),
            Text(item.priceText,
                style: TextStyle(
                    fontSize: ThemeSize.bigFont,
                    fontWeight: FontWeight.bold,
                    color: ThemeColors.primary)),
            Text(item.description ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: ThemeSize.smallFont - 3,
                    color: ThemeColors.subTitle))
          ],
        ),
      ),
    );
  }

  ///@author: wuwenqiang
  ///@description: 点击购买：先调 createVipOrder 下单，再弹确认支付弹窗
  ///@date: 2026-12-17 21:40
  Future<void> useBuy() async {
    if (loading || packageList.isEmpty) return;
    VipPackageModel? selected;
    for (VipPackageModel item in packageList) {
      if (item.id == selectedId) selected = item;
    }
    if (selected == null) return;
    setState(() {
      loading = true;
    });
    EasyLoading.show();
    ResponseModel<dynamic> res = await createVipOrderService(selected.id);
    EasyLoading.dismiss();
    if (!mounted) return;
    setState(() {
      loading = false;
    });
    if (res.status != SUCCESS || res.data == null) {
      Fluttertoast.showToast(msg: res.msg ?? '下单失败');
      return;
    }
    VipOrderModel order = VipOrderModel.fromJson(res.data);
    bool? paid = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => VipPayConfirmDialog(order: order),
    );
    if (paid == true && mounted) {
      // 支付成功，关闭套餐弹窗并返回 true，页面据此刷新会员信息
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DialogComponent(
      title: '购买套餐',
      topMarginRatio: 0.55, // 弹窗高度约为屏幕的 45%，比默认 0.2（80% 高）矮一些
      content: Column(
        children: [
          Expanded(
            child: packageList.isEmpty
                ? Center(
                    child: Text('暂无套餐',
                        style: TextStyle(color: ThemeColors.subTitle)))
                : GridView.count(
                    crossAxisCount: 3, // 三列，后续增加套餐自动换行
                    padding: ThemeStyle.padding,
                    mainAxisSpacing: ThemeSize.middleGap,
                    crossAxisSpacing: ThemeSize.middleGap,
                    childAspectRatio: 0.7,
                    children: packageList
                        .map((item) => buildPackageItem(item))
                        .toList(),
                  ),
          ),
          Padding(
            padding: ThemeStyle.padding,
            child: InkWell(
              onTap: useBuy,
              child: Container(
                width: double.infinity,
                height: ThemeSize.buttonHeight,
                alignment: Alignment.center,
                decoration: ThemeStyle.primaryButtonDecoration,
                child: Text('购买',
                    style: TextStyle(
                        color: ThemeColors.white,
                        fontSize: ThemeSize.middleFont)),
              ),
            ),
          )
        ],
      ),
    );
  }
}
