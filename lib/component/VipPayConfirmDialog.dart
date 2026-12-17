import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../common/constant.dart';
import '../model/VipOrderModel.dart';
import '../service/serverMethod.dart';
import '../theme/ThemeColors.dart';
import '../theme/ThemeSize.dart';
import '../theme/ThemeStyle.dart';
import '../utils/HttpUtil.dart';
import './DialogComponent.dart';

/// 确认支付弹窗：显示套餐名称和价格，下面是确认支付按钮
class VipPayConfirmDialog extends StatefulWidget {
  final VipOrderModel order;

  const VipPayConfirmDialog({super.key, required this.order});

  @override
  State<VipPayConfirmDialog> createState() => _VipPayConfirmDialogState();
}

class _VipPayConfirmDialogState extends State<VipPayConfirmDialog> {
  bool loading = false;

  ///@author: wuwenqiang
  ///@description: 确认支付，调用 payVipOrder（mock 支付），成功后关闭弹窗并返回 true
  ///@date: 2026-12-17 21:40
  Future<void> usePay() async {
    if (loading) return;
    setState(() {
      loading = true;
    });
    ResponseModel<dynamic> res = await payVipOrderService(widget.order.orderNo);
    if (!mounted) return;
    setState(() {
      loading = false;
    });
    if (res.status != SUCCESS) {
      Fluttertoast.showToast(msg: res.msg ?? '支付失败');
      return;
    }
    Fluttertoast.showToast(msg: res.msg ?? '支付成功');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return DialogComponent(
      title: '确认支付',
      topMarginRatio: 0.55, // 与购买套餐弹窗一致，高度约为屏幕的 45%
      content: Column(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.order.packageName,
                    style: TextStyle(
                        fontSize: ThemeSize.bigFont,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: ThemeSize.smallMargin),
                Text(widget.order.priceText,
                    style: TextStyle(
                        fontSize: ThemeSize.bigFont,
                        fontWeight: FontWeight.bold,
                        color: ThemeColors.primary))
              ],
            ),
          ),
          Padding(
            padding: ThemeStyle.padding,
            child: InkWell(
              onTap: usePay,
              child: Container(
                width: double.infinity,
                height: ThemeSize.buttonHeight,
                alignment: Alignment.center,
                decoration: ThemeStyle.primaryButtonDecoration,
                child: Text(loading ? '支付中...' : '确认支付',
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
