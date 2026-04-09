part of 'bottom_navigator_page.dart';

class _ScreenLoadingPage extends StatelessWidget {
  const _ScreenLoadingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const CustomLoadingWidget()
          .centered()
          .box
          .color(CustomColor.neutral0)
          .height(context.screenHeight)
          .width(context.screenWidth)
          .make(),
    );
  }
}
