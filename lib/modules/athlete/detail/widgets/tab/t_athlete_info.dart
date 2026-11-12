import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../shared/widgets/my_dropdown.dart';
import '../../../../../shared/widgets/my_panel.dart';
import '../../../../../shared/widgets/my_text_form_field.dart';
import '../../athlete_detail_controller.dart';

class TAthleteInfo extends StatelessWidget {
  const TAthleteInfo({super.key, required this.controller});

  final AthleteDetailController controller;

  Widget _field(
    TextEditingController txt,
    String label,
    String hint, {
    TextInputType keyboardType = .text,
  }) {
    return MyTextFormField(
      controller: txt,
      label: label,
      hintText: hint,
      keyboardType: keyboardType,
      textInputAction: .next,
    );
  }

  @override
  Widget build(BuildContext context) {
    final phone = _field(
      controller.txtPhone,
      "Nomor WhatsApp",
      "08xx",
      keyboardType: .phone,
    );
    final city = _field(controller.txtCity, "Kota", "Contoh: Bandung");
    final focus = Obx(
      () => MyDropdown(
        label: "Fokus latihan",
        items: (filter, loadProps) => controller.focusOptions,
        selectedItem: controller.trainingFocus.value,
        onChanged: (value) => controller.selectTrainingFocus(value: value),
      ),
    );
    final instagram = _field(controller.txtInstagram, "Instagram", "@username");
    final tiktok = _field(controller.txtTiktok, "TikTok", "@username");
    final youtube = _field(controller.txtYoutube, "YouTube", "@channel");

    return MyPanel(
      child: Column(
        crossAxisAlignment: .start,
        spacing: 14,
        children: [
          MySectionTitle(text: "Informasi"),
          Row(
            crossAxisAlignment: .start,
            spacing: 12,
            children: [
              Expanded(child: phone),
              Expanded(child: city),
            ],
          ),
          Row(
            crossAxisAlignment: .start,
            spacing: 12,
            children: [
              Expanded(child: focus),
              Expanded(child: instagram),
            ],
          ),
          Row(
            crossAxisAlignment: .start,
            spacing: 12,
            children: [
              Expanded(child: tiktok),
              Expanded(child: youtube),
            ],
          ),
        ],
      ),
    );
  }
}
