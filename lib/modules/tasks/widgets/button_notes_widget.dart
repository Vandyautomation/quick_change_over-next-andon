part of '../task_detail_screen.dart';

class _ButtonNotesWidget extends HookWidget {
  const _ButtonNotesWidget(
      {Key? key,
      required this.subtasks,
      required this.taskUuid,
      required this.taskName,
      required this.taskNote})
      : super(key: key);
  final List<UserSubTask> subtasks;
  final String taskUuid;
  final String taskName;
  final String taskNote;

  @override
  Widget build(BuildContext context) {
    final tCubit = context.read<TaskDetailCubit>();
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        if (state.userStatus.isSuccess) {
          if (state.user != null) {
            final user = state.user;
            final subtaskList = subtasks.where((element) {
              return element.roleId == state.user!.roleId;
            }).toList();
            late UserSubTask subtask;

            if (subtaskList.isEmpty) {
              subtask = UserSubTask();
            } else {
              if (subtaskList.length > 1) {
                for (var i = 0; i < subtaskList.length; i++) {
                  subtask = UserSubTask();
                  if (subtaskList[i].endedAt.isEmptyOrNull) {
                    subtask = subtaskList[i];
                    break;
                  }
                }
              } else {
                subtask = subtaskList.first;
              }
            }

            bool isEdit = subtask.note.isNotEmptyAndNotNull;
            if (user!.roleId == 1) {
              isEdit = taskNote.isNotEmptyAndNotNull;
            }

            return BlocBuilder<TaskDetailCubit, TaskDetailState>(
              builder: (context, state) {
                if (state.editStatus.isLoading) {
                  return const ButtonLoadingWidget();
                }
                if (subtask.id == -1 && user.roleId != 1) {
                  return Container();
                } else {
                  return ButtonWidget(
                    onPressed: () {
                      showModalBottomSheet(
                          backgroundColor: Colors.transparent,
                          useSafeArea: true,
                          context: context,
                          isScrollControlled: true,
                          builder: (context) {
                            return _NoteFieldWidget(
                              roleId: user.roleId,
                              isEdit: isEdit,
                              subtask: subtask,
                              taskNote: taskNote,
                            );
                          }).then((value) {
                        if (value != null) {
                          tCubit.addNote(
                              taskUuid: taskUuid,
                              subTaskUuid: subtask.uuid,
                              note: value,
                              roleId: user.roleId);
                        }
                      });
                    },
                    text: '${isEdit ? 'Edit' : 'Tambah'} catatan',
                  );
                }
              },
            ).p12();
          }
        }
        return Container();
      },
    );
  }
}

class _NoteFieldWidget extends HookWidget {
  const _NoteFieldWidget(
      {Key? key,
      required this.isEdit,
      required this.subtask,
      required this.roleId,
      required this.taskNote})
      : super(key: key);
  final bool isEdit;
  final UserSubTask subtask;
  final int roleId;
  final String taskNote;

  @override
  Widget build(BuildContext context) {
    final TextEditingController noteC = useTextEditingController();

    String displayName = '';
    if (roleId == 1) {
      displayName = 'Admin';
      if (isEdit) {
        noteC.text = taskNote;
      }
    } else {
      if (subtask.role != null) {
        displayName = subtask.name;
      }
      if (isEdit) {
        noteC.text = subtask.note;
      }
    }

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: VStack([
        '${isEdit ? 'Edit' : 'Tambah'} Catatan'
            .text
            .textStyle(CustomTextStyle.titleMedium)
            .make(),
        8.heightBox,
        displayName.text
            .textStyle(CustomTextStyle.labelMedium)
            .color(CustomColor.warning400)
            .make()
            .pSymmetric(v: 6, h: 12)
            .box
            .withRounded(value: 50)
            .color(CustomColor.warning50)
            .make(),
        24.heightBox,
        TextField(
          controller: noteC,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Tuliskan catatan jika diperlukan',
            hintStyle: CustomTextStyle.bodyLarge
                .copyWith(color: CustomColor.neutral300),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: CustomColor.neutral100, width: 1)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: CustomColor.neutral100, width: 1)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: CustomColor.primary, width: 1)),
          ),
        ),
        24.heightBox,
        ButtonWidget(
            onPressed: () {
              if (noteC.text.isEmptyOrNull) {
                CustomToast.showToastError('Catatan tidak boleh kosong');
              } else {
                GoRouter.of(context).pop(noteC.text);
              }
            },
            text: '${isEdit ? 'Edit' : 'Tambah'} catatan')
      ]).box.p16.topRounded(value: 16).color(CustomColor.background).make(),
    );
  }
}
