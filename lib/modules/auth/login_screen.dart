import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_change_over/modules/auth/cubit/login_cubit.dart';
import 'package:quick_change_over/modules/auth/cubit/mqtt_cubit.dart';
import 'package:quick_change_over/modules/auth/cubit/password_cubit.dart';
import 'package:quick_change_over/utils/custom_text_style.dart';
import 'package:quick_change_over/widgets/text_field_widget.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../utils/colors.dart';
import '../../widgets/button_widget.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PasswordCubit(),
        ),
        BlocProvider(
          create: (context) => LoginCubit(),
        ),
        BlocProvider(
          create: (context) => MqttCubit(),
        ),
      ],
      child: const _LoginScreen(),
    );
  }
}

class _LoginScreen extends HookWidget {
  const _LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PasswordCubit>();
    final fCubit = context.read<MqttCubit>();
    final lCubit = context.read<LoginCubit>();

    final TextEditingController emailC = useTextEditingController();
    final TextEditingController passwordC = useTextEditingController();
    final futureVersion = useMemoized(() async {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    });

    return Scaffold(
      backgroundColor: CustomColor.background,
      body: VStack([
        80.heightBox,
        HStack([
          const Icon(
            Boxicons.bx_timer,
            size: 36,
            color: CustomColor.primary,
          ),
          8.widthBox,
          'QUICK CHANGE OVER & EANDON'
              .text
              .textStyle(CustomTextStyle.labelLarge.copyWith(
                  color: CustomColor.primary, fontWeight: FontWeight.w900))
              .align(TextAlign.left)
              .maxLines(2)
              .make()
              .w(120),
        ]),
        80.heightBox,
        VStack(
          [
            'Selamat Datang'
                .text
                .textStyle(CustomTextStyle.headlineSmall)
                .make(),
            8.heightBox,
            'Masukkan NIK dan kata sandi Anda untuk melanjutkan'
                .text
                .textStyle(CustomTextStyle.bodyMedium)
                .color(CustomColor.neutral400)
                .make(),
            52.heightBox,
            CustomTextField(
                controller: emailC,
                onTap: () {},
                onChange: (_) {},
                textInputType: TextInputType.text,
                label: 'NIK',
                hint: 'Masukkan NIK anda'),
            32.heightBox,
            BlocConsumer<PasswordCubit, PasswordState>(
              listener: (context, state) {},
              builder: (context, state) {
                return TextField(
                  controller: passwordC,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: state.obscureStatus.isHidden,
                  onChanged: (value) {},
                  style: CustomTextStyle.bodyLarge,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                    labelText: 'Kata sandi',
                    hintText: 'Masukkan kata sandi',
                    hintStyle: CustomTextStyle.bodyLarge
                        .copyWith(color: CustomColor.neutral300),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 16),
                    suffixIcon: Icon(
                      state.obscureStatus.isHidden
                          ? Boxicons.bxs_show
                          : Boxicons.bxs_hide,
                      color: CustomColor.neutral900,
                      size: 20,
                    ).pOnly(right: 8).onTap(() {
                      cubit.changeObscure(!cubit.state.obscureStatus.isHidden);
                    }),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                            color: CustomColor.neutral100, width: 1)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                            color: CustomColor.neutral100, width: 1)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                            color: CustomColor.primary, width: 1)),
                  ),
                );
              },
            ),
            50.heightBox,
            BlocListener<MqttCubit, MqttState>(
              listener: (context, state) {
                if (state.mqttStatus.isSuccess) {
                  print('Success mqtt setup');
                }
                if (state.mqttStatus.isFailed) {
                  print('Failed mqtt setup');
                }
              },
              child: BlocConsumer<LoginCubit, LoginState>(
                listener: (context, state) {
                  if (state.loginStatus.isSuccess) {
                    if (state.user != null) {
                      CustomToast.showToastSuccess("Success Login");
                      print('settmqq');
                      fCubit.setMqtt(
                          uuid: state.user!.uuid,
                          role: state.user!.roleId.toString());
                    }
                    GoRouter.of(context).goNamed('home');
                  } else if (state.loginStatus.isFailed) {
                    CustomToast.showToastError("Login failed, ${state.response.toString()}");
                    CustomToast.showToastError("Login failed, ${state.response?.statusCode.toString()}");
                    CustomToast.showToastError("Login failed, ${state.response?.message.toString()}");

                    

                    print('failed login:');
                    print(state.response.toString());
                    // CustomToast.showToastError(
                    //     state.response.toString()); //added this
                  } 
                },
                builder: (context, state) {
                  if (state.loginStatus.isLoading) {
                    return const ButtonLoadingWidget();
                  }
                  return ButtonWidget(
                    onPressed: () {
                      lCubit.login(
                        email: emailC.text.trim(),
                        password: passwordC.text.trim(),
                      );
                    },
                    text: 'Login',
                  );
                },
              ),
            ),
            FutureBuilder<String>(
              future: futureVersion,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator()
                      .centered(); // Show a loader while fetching
                } else if (snapshot.hasError) {
                  return 'Error loading version'.text.make();
                } else {
                  return 'Version ${snapshot.data}'
                      .text
                      .color(CustomColor.neutral400)
                      .make()
                      .centered();
                }
              },
            ).pOnly(top: 20),
          ],
          alignment: MainAxisAlignment.center,
        ).expand(),
      ])
          .box
          .px32
          .height(context.screenHeight)
          .bgImage(const DecorationImage(
              image: AssetImage('assets/images/background_login.jpg'),
              fit: BoxFit.fill))
          .make()
          .scrollVertical(),
    );
  }
}
