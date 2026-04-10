part of '../user_setting_screen.dart';

class _AddUserSheet extends StatelessWidget {
  const _AddUserSheet({Key? key, required this.user, required this.roles})
      : super(key: key);
  final User? user;
  final List<Role> roles;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PasswordCubit(),
        ),
        BlocProvider(
          create: (context) => AddUserCubit(),
        ),
      ],
      child: _AddUserSheetWidget(
        user: user,
        roles: roles,
      ),
    );
  }
}

class _AddUserSheetWidget extends HookWidget {
  const _AddUserSheetWidget({Key? key, required this.user, required this.roles})
      : super(key: key);
  final User? user;
  final List<Role> roles;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PasswordCubit>();
    final uCubit = context.read<AddUserCubit>();

    TextEditingController nameController = useTextEditingController();
    TextEditingController emailController = useTextEditingController();
    TextEditingController passwordController = useTextEditingController();
    useEffect(() {
      if (user != null) {
        nameController.text = user!.name;
        emailController.text = user!.email;
        uCubit.addRole(
          role: roles.firstWhere((element) => element.id == user!.roleId),
        );
      }
      return;
    }, [cubit, uCubit]);

    return VStack(
      [
        12.heightBox,
        '${user != null ? 'Edit' : 'Tambah'} user'
            .text
            .textStyle(CustomTextStyle.titleMedium)
            .make(),
        24.heightBox,
        CustomTextField(
            controller: nameController,
            onTap: () {},
            onChange: (value) {
              uCubit.addName(nameController.text);
            },
            textInputType: TextInputType.name,
            label: 'Nama pengguna',
            hint: 'Masukkan nama pengguna'),
        24.heightBox,
        CustomTextField(
            controller: emailController,
            onTap: () {},
            onChange: (value) {
              uCubit.addEmail(emailController.text);
            },
            textInputType: TextInputType.name,
            label: 'NIK',
            hint: 'Masukkan NIK'),
        24.heightBox,
        BlocBuilder<PasswordCubit, PasswordState>(
          builder: (context, state) {
            return TextField(
              controller: passwordController,
              keyboardType: TextInputType.visiblePassword,
              obscureText: state.obscureStatus.isHidden,
              onChanged: (value) {
                if (passwordController.text != '') {
                  uCubit.addPassword(passwordController.text);
                }
              },
              style: CustomTextStyle.bodyLarge,
              textAlignVertical: TextAlignVertical.center,
              onTap: () {},
              decoration: InputDecoration(
                labelText: 'Kata sandi',
                hintText: '*********',
                hintStyle: CustomTextStyle.bodyLarge
                    .copyWith(color: CustomColor.neutral300),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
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
                    borderSide:
                        const BorderSide(color: CustomColor.primary, width: 1)),
              ),
            );
          },
        ),
        user != null
            ? HStack([
                12.widthBox,
                const Icon(
                  Boxicons.bx_info_circle,
                  size: 14,
                  color: CustomColor.neutral900,
                ),
                4.widthBox,
                'Kosongkan untuk tetap menggunakan kata sandi lama'
                    .text
                    .textStyle(CustomTextStyle.bodySmall)
                    .make()
              ]).pOnly(top: 4)
            : Container(),
        24.heightBox,
        BlocBuilder<AddUserCubit, AddUserState>(
          builder: (context, state) {
            return DropdownButtonFormField(
              initialValue: (state.role.id == -1) ? null : state.role,
              items: roles.map((Role role) {
                return DropdownMenuItem<Role>(
                  value: role,
                  child: Text(role.displayName),
                );
              }).toList(),
              decoration: InputDecoration(
                labelText: 'Role',
                hintText: 'Pilih role',
                hintStyle: CustomTextStyle.bodyLarge
                    .copyWith(color: CustomColor.neutral300),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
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
                    borderSide:
                        const BorderSide(color: CustomColor.primary, width: 1)),
              ),
              onChanged: (value) {
                if (value != null) {
                  uCubit.addRole(role: value);
                }
              },
            );
          },
        ),
        24.heightBox,
        BlocConsumer<AddUserCubit, AddUserState>(
          listener: (context, state) {
            if (state.status.isSuccess) {
              if (user != null) {
                CustomToast.showToastSuccess('Berhasil mengubah data user');
                GoRouter.of(context).pop(true);
              } else {
                CustomToast.showToastSuccess(
                    'Pengguna baru berhasil ditambahkan');
                GoRouter.of(context).pop(true);
              }
            }
          },
          builder: (context, state) {
            switch (state.status) {
              case AddUserStatus.failed || AddUserStatus.initial:
                if (nameController.text.isEmptyOrNull ||
                    emailController.text.isEmptyOrNull ||
                    state.role.id == -1) {
                  return ButtonDisabledWidget(
                      text: user != null ? 'Edit user' : 'Tambah user');
                } else {
                  return ButtonWidget(
                    text: user != null ? 'Edit user' : 'Tambah user',
                    onPressed: () {
                      if (user != null) {
                        uCubit.editUser(
                            uuid: user!.uuid,
                            name: state.name,
                            email: state.email,
                            password: passwordController.text.isEmptyOrNull
                                ? null
                                : state.password);
                      } else {
                        uCubit.addUser(
                            name: nameController.text,
                            email: emailController.text,
                            password: passwordController.text);
                      }
                    },
                  );
                }

              case AddUserStatus.loading:
                return const ButtonLoadingWidget();
              default:
                return Container();
            }
          },
        ),
      ],
      axisSize: MainAxisSize.min,
    )
        .box
        .p16
        .color(CustomColor.background)
        .topRounded(value: 16)
        .make()
        .color(Colors.transparent);
  }
}
