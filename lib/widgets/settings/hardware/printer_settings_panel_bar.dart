import 'package:ee_pos/widgets/settings/hardware/printer_settings_panel.dart';
import 'package:flutter/material.dart';
// import 'printer_settings_panel_bar.dart';

class BarPrinterSettingsPanel extends StatelessWidget {
  const BarPrinterSettingsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return const PrinterSettingsPanel(
      key: ValueKey('bar.printer.panel'),
      profilePrefix: 'bar.panel',
      titleOverride: 'Bar Printer',
    );
  }
}