import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../create_notice_controller.dart';
import 'notice_toggle_tile.dart';
import 'notice_datetime_field.dart';

class NoticeSettingsSection extends GetView<CreateNoticeController> {
  const NoticeSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CreateNoticeController>(
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            NoticeToggleTile(
              icon: Icons.warning_amber_rounded,
              title: "High Priority",
              value: controller.highPriority,
              onChanged: controller.togglePriority,
            ),

            const SizedBox(height: 12),

            NoticeToggleTile(
              icon: Icons.push_pin,
              title: "Pin Message",
              value: controller.pinMessage,
              onChanged: controller.togglePin,
            ),

            const SizedBox(height: 20),

            // ✅ red hint label if date not picked
            if (controller.selectedDate == null)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  "Expiry date is required",
                  style: TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ),

            NoticeDateTimeField(
              controller: controller.dateController,
              hint: "DD-MM-YYYY",
              icon: Icons.calendar_today,
              onTap: () => controller.pickDate(context),
            ),

            const SizedBox(height: 16),

            // ✅ red hint label if time not picked
            if (controller.selectedTime == null)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  "Expiry time is required",
                  style: TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ),

            NoticeDateTimeField(
              controller: controller.timeController,
              hint: "Select Time",
              icon: Icons.access_time,
              onTap: () => controller.pickTime(context),
            ),

          ],
        );
      },
    );
  }
}