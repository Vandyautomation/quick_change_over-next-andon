part of '../task_detail_screen.dart';

class _DetailBarWidget extends StatelessWidget {
  const _DetailBarWidget({Key? key, required this.index}) : super(key: key);
  final int index;

  @override
  Widget build(BuildContext context) {
    switch (index) {
      case 0:
        return const HStack([
          _ActiveBar(title: 'Catatan waktu'),
          _NotActiveBar(index: 1, title: 'Note'),
        ])
            .px16()
            .box
            .color(CustomColor.background)
            .width(context.screenWidth)
            .make();
      case 1:
        return const HStack([
          _NotActiveBar(index: 0, title: 'Catatan waktu'),
          _ActiveBar(title: 'Note'),
        ])
            .px16()
            .box
            .color(CustomColor.background)
            .width(context.screenWidth)
            .make();
      default:
        return Container();
    }
  }
}

class _NotActiveBar extends StatelessWidget {
  const _NotActiveBar({Key? key, required this.index, required this.title})
      : super(key: key);
  final int index;
  final String title;

  @override
  Widget build(BuildContext context) {
    final iCubit = context.read<ScreenIndexCubit>();

    return VStack(
      [
        title.text
            .align(TextAlign.center)
            .color(CustomColor.neutral200)
            .textStyle(CustomTextStyle.labelMedium)
            .make()
            .pOnly(top: 12, bottom: 10),
        VxBox().height(1).color(CustomColor.neutral200).make(),
      ],
      crossAlignment: CrossAxisAlignment.center,
    ).color(CustomColor.background).onTap(() {
      iCubit.changeIndex(index);
    }).expand();
  }
}

class _ActiveBar extends StatelessWidget {
  const _ActiveBar({Key? key, required this.title}) : super(key: key);
  final String title;

  @override
  Widget build(BuildContext context) {
    return VStack(
      [
        title.text
            .textStyle(CustomTextStyle.labelMedium)
            .color(CustomColor.blue500)
            .make()
            .pOnly(top: 12, bottom: 10),
        VxBox().height(2).color(CustomColor.blue500).make(),
      ],
      crossAlignment: CrossAxisAlignment.center,
    ).expand();
  }
}
