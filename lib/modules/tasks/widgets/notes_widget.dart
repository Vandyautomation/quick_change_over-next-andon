part of '../task_detail_screen.dart';

class _NotesWidget extends StatelessWidget {
  const _NotesWidget(
      {Key? key, required this.subtasks, required this.taskNotes})
      : super(key: key);
  final List<UserSubTask> subtasks;
  final String taskNotes;

  @override
  Widget build(BuildContext context) {
    bool isEmpty = true;
    for (var i = 0; i < subtasks.length; i++) {
      if (subtasks[i].note != '') {
        isEmpty = false;
        break;
      }
    }
    return VStack([
      taskNotes.isEmptyOrNull
          ? Container()
          : VStack([
              'Note dari Admin'
                  .text
                  .textStyle(CustomTextStyle.titleMedium)
                  .color(CustomColor.warning400)
                  .make(),
              8.heightBox,
              taskNotes.text
                  .textStyle(CustomTextStyle.bodyMedium)
                  .color(CustomColor.neutral600)
                  .make(),
            ])
              .box
              .color(CustomColor.warning50)
              .withRounded(value: 8)
              .p12
              .width(context.screenWidth)
              .make()
              .pOnly(bottom: 12),
      VStack([
        12.heightBox,
        'Notes'
            .text
            .textStyle(CustomTextStyle.titleMedium)
            .color(CustomColor.warning400)
            .make(),
        12.heightBox,
        isEmpty
            ? 'Belum ada catatan'
                .text
                .textStyle(CustomTextStyle.bodyMedium)
                .color(CustomColor.neutral600)
                .make()
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: subtasks.length,
                itemBuilder: (context, index) {
                  if (subtasks[index].note != '') {
                    return VStack([
                      subtasks[index]
                          .name
                          .text
                          .textStyle(CustomTextStyle.labelLarge)
                          .color(CustomColor.neutral600)
                          .make(),
                      4.heightBox,
                      subtasks[index]
                          .note
                          .text
                          .textStyle(CustomTextStyle.bodyMedium)
                          .color(CustomColor.neutral600)
                          .make(),
                      12.heightBox,
                    ]);
                  } else {
                    return Container();
                  }
                }),
        8.heightBox,
      ])
          .box
          .color(CustomColor.warning50)
          .withRounded(value: 8)
          .px12
          .width(context.screenWidth)
          .make(),
    ]).p12();
  }
}
