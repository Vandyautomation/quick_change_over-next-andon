import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boxicons/flutter_boxicons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:velocity_x/velocity_x.dart';

import '../../utils/colors.dart';
import '../../utils/custom_text_style.dart';
import '../../utils/custom_toast.dart';
import '../../widgets/basic_dialog.dart';
import '../../widgets/custom_loading_widget.dart';
import '../../widgets/search_field.dart';
import 'cubit/category_cubit.dart';
import 'widgets/category_sheet_widget.dart';
import 'widgets/category_tile_widget.dart';

class CategorySettingScreen extends StatelessWidget {
  const CategorySettingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CategoryCubit(),
      child: const _CategorySettingScreen(),
    );
  }
}

class _CategorySettingScreen extends HookWidget {
  const _CategorySettingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoryCubit>();

    final TextEditingController searchC = useTextEditingController();

    // final isLoadMore = useState(false);
    // ScrollController scrollC = useScrollControllerLoadMore(
    //     isLoadMore: isLoadMore,
    //     callback: () async => await cubit.loadMore(
    //           search: searchC.text,
    //         ));

    useEffect(() {
      cubit.initialLoad();
      return;
    }, [cubit]);

    return Scaffold(
      backgroundColor: CustomColor.blue50,
      floatingActionButton: FloatingActionButton(
        backgroundColor: CustomColor.primary,
        onPressed: () async {
          showModalBottomSheet(
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              useSafeArea: true,
              context: context,
              builder: (context) {
                return Padding(
                  padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom),
                  child: const CategorySheet(),
                );
              }).then((value) {
            cubit.initialLoad(search: value);
          });
        },
        child: const Icon(
          Boxicons.bx_plus,
          color: CustomColor.background,
        ),
      ),
      body: SafeArea(
        child: VStack([
          HStack([
            const Icon(
              Boxicons.bx_chevron_left,
              size: 20,
              color: CustomColor.neutral500,
            ).p16().color(CustomColor.blue50).onTap(() {
              GoRouter.of(context).pop();
            }),
            'Pengaturan category'
                .text
                .textStyle(CustomTextStyle.titleMedium)
                .color(CustomColor.text)
                .make()
                .py16()
                .expand(),
            16.widthBox,
          ]),
          VStack([
            24.heightBox,
            SearchField(
              controller: searchC,
              onChanged: (value) {
                cubit.onSearchChanged(value);
              },
              onComplete: () {
                cubit.onSearchChanged(searchC.text);
              },
            ),
            16.heightBox,
            ZStack([
              Positioned.fill(
                  child: BlocConsumer<CategoryCubit, CategoryState>(
                listener: (context, state) {
                  switch (state.categoryUpdate) {
                    case CategoryUpdate.loading:
                      showDialog(
                          context: context,
                          builder: (context) {
                            return const CustomLoadingWidget();
                          });
                      break;
                    case CategoryUpdate.failed:
                      GoRouter.of(context).pop();
                      CustomToast.showToastError(
                          'Terjadi kesalahan, mohon coba beberapa saat lagi');
                      break;
                    case CategoryUpdate.updated:
                      GoRouter.of(context).pop();
                      CustomToast.showToastSuccess(
                          'Berhasil menghapus category');
                      searchC.text = '';
                      cubit.initialLoad();
                      break;
                    default:
                  }
                },
                builder: (context, state) {
                  switch (state.status) {
                    case CategoryStatus.initial:
                      return Container();
                    case CategoryStatus.failed:
                      return Container();
                    case CategoryStatus.loading:
                      return const CustomLoadingWidget().centered();
                    default:
                      return ListView.builder(
                        itemCount: state.categoryList.length,
                        // controller: scrollC,
                        itemBuilder: (context, index) {
                          return CategoryTile(
                            category: state.categoryList[index],
                            onEditTap: () async {
                              GoRouter.of(context)
                                  .pushNamed('add_category', pathParameters: {
                                'uuid': state.categoryList[index].uuid,
                              }, queryParameters: {
                                'isEdit': 'true'
                              }).then((value) => cubit.initialLoad());
                            },
                            onDeleteTap: () async {
                              showDialog(
                                  context: context,
                                  builder: (context) {
                                    return BasicDialog(
                                      title: 'Hapus kategori',
                                      desc:
                                          'Apakah anda yakin akan menghapus kategori ${state.categoryList[index].name} dari daftar kategori?',
                                      onOk: () {
                                        cubit.deleteCategory(
                                            uuid:
                                                state.categoryList[index].uuid);
                                        GoRouter.of(context).pop();
                                      },
                                      okButtonText: 'Hapus',
                                    );
                                  });
                            },
                          ).pOnly(bottom: 16);
                        },
                      );
                  }
                },
              )),
              Positioned(
                bottom: 16,
                child: BlocBuilder<CategoryCubit, CategoryState>(
                  builder: (context, state) {
                    if (state.paginationStatus.isLoading) {
                      return const CustomLoadingPaginationWidget()
                          .centered()
                          .w(context.screenWidth);
                    }
                    return Container();
                  },
                ),
              ),
            ]).expand(),
          ])
              .box
              .px16
              .width(context.screenWidth)
              .topRounded(value: 24)
              .color(CustomColor.background)
              .make()
              .expand(),
        ]).h(context.screenHeight),
      ),
    );
  }
}
