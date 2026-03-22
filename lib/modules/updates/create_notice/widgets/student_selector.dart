import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../data/models/student_model.dart';
import '../../../../constant/app_colors.dart';
import '../../../../constant/app_textstyle.dart';
import '../../../../widgets/buttons/app_primary_button.dart';
import '../create_notice_controller.dart';

class StudentPickerDialog extends StatefulWidget {
  final List<StudentModel> students;

  const StudentPickerDialog({
    super.key,
    required this.students,
  });

  @override
  State<StudentPickerDialog> createState() => _StudentPickerDialogState();
}

class _StudentPickerDialogState extends State<StudentPickerDialog> {

  final controller = Get.find<CreateNoticeController>();
  final TextEditingController searchController = TextEditingController();

  late List<StudentModel> filteredStudents;

  @override
  void initState() {
    super.initState();
    filteredStudents = List.from(widget.students);
  }

  void filter(String value) {

    final query = value.toLowerCase();

    setState(() {
      filteredStudents = widget.students.where((student) {
        return student.name.toLowerCase().contains(query) ||
            student.erpId.toLowerCase().contains(query);
      }).toList();
    });

  }

  void toggleStudent(int id) {

    if (controller.selectedStudentIds.contains(id)) {
      controller.selectedStudentIds.remove(id);
    } else {
      controller.selectedStudentIds.add(id);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),

      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,

        child: Column(
          children: [

            const SizedBox(height: 10),

            /// drag indicator
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "Select Students",
              style: AppTextStyles.headingMedium,
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: searchController,
                onChanged: filter,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  hintText: "Search student...",
                  hintStyle: AppTextStyles.caption,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.lightGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// LIST
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: filteredStudents.length,
                itemBuilder: (context, index) {

                  final student = filteredStudents[index];
                  final selected =
                  controller.selectedStudentIds.contains(student.id);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: ListTile(
                      title: Text(student.name),
                      subtitle: Text("ERP: ${student.erpId}"),
                      trailing: Checkbox(
                        value: selected,
                        activeColor: AppColors.chatPrimary,
                        onChanged: (_) => toggleStudent(student.id),
                      ),
                      onTap: () => toggleStudent(student.id),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: AppPrimaryButton(
                title: "Done",
                onTap: () {
                  controller.update();
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}