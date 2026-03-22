import 'package:broadcast/modules/updates/create_notice/widgets/notice_form_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../constant/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/buttons/app_primary_button.dart';
import '../navigation/updates_navigator.dart';
import 'create_notice_controller.dart';
import 'widgets/notice_input_field.dart';
import 'widgets/notice_type_section.dart';
import 'widgets/notice_settings_section.dart';

class CreateNoticeView extends StatelessWidget {
  final CreateNoticeController controller;
  const CreateNoticeView({super.key, required this.controller});


  @override
  Widget build(BuildContext context) {
    return GetBuilder<CreateNoticeController>(
      init: controller,
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.background,

          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,

            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),

            title: const Text("Create Notice"),

          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const SizedBox(height: 20),

                NoticeInputField(
                  controller: controller.titleController,
                  hint: "Type Your Notice Title",
                ),

                const SizedBox(height: 16),

                NoticeInputField(
                  controller: controller.messageController,
                  hint: "Type Your Notice Msg",
                  maxLines: 5,
                ),

                const SizedBox(height: 24),

                /// FORM CARD
                const NoticeSectionCard(
                  child: Column(
                    children: [

                      NoticeTypeSection(),

                      SizedBox(height: 12),

                      Divider(),

                      SizedBox(height: 12),

                      NoticeSettingsSection(),

                    ],
                  ),
                ),

                const SizedBox(height: 30),

                AppPrimaryButton(
                  title: "Send Notice",
                  onTap: controller.sendNotice,
                ),

                const SizedBox(height: 30),

              ],
            ),
          ),
        );
      },
    );
  }
}