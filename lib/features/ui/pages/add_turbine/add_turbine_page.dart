import 'package:material_ui/material_ui.dart' hide BackButton;
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
import 'package:windenergy/features/ui/core/widgets/custom_card.dart';
import 'package:windenergy/features/ui/core/widgets/custom_form_label.dart';
import 'package:windenergy/features/ui/core/widgets/custom_text_form_field.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';

class AddTurbinePage extends StatefulWidget{
  const AddTurbinePage({super.key});

  @override
  State<AddTurbinePage> createState() => _AddTurbinePageState();
}

class _AddTurbinePageState extends State<AddTurbinePage> {
  final loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DefaultColors.background,
      body: loading? _buildLoader():_buildForm(),
    );
  }

  Widget _buildLoader(){
    return Center(
      child: SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: DefaultColors.accent),
      ),
    );
  }

  Widget _buildForm() {
    return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 72),
              child: Form(
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BackButton(),
                      const SizedBox(height: 16),
                      Header2(text: "Add a new turbine"),
                      const SizedBox(height: 16),
                      HintLabel1(text: "Enter the serial number found on your wind turbine's nameplate."),
                      const SizedBox(height: 32),
                      CustomFormLabel(text: "Serial number"),
                      const SizedBox(height: 6),
                      StringFormField(hintText: "Serial number"),
                      const SizedBox(height: 6),
                      HintLabel3(text:"serial number on turbine's nameplate"),
                      const SizedBox(height: 20),
                      CustomFormLabel(text: "Custom name"),
                      const SizedBox(height: 6),
                      StringFormField(hintText: "Custom name",),
                      const SizedBox(height: 20),
                      DefaultOutlinedButton(label: "Scan QR code", onPressed: (){}),
                      const SizedBox(height: 20),
                      CustomFormLabel(text: "Localization"),
                      const SizedBox(height: 6),
                      DefaultOutlinedButton(label: "Locate turbine", icon:Icons.place_outlined, onPressed: (){}),
                      const SizedBox(height: 6),
                      HintLabel3(text:"use your device position"),
                      const SizedBox(height: 32),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const CustomCard(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Text(
                              'Once added, the wind turbine appears in your list, and its measurements are reported automatically.',
                              style: TextStyle(fontSize: 14, height: 1.5, color: DefaultColors.muted),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),
                      CustomFilledButton(text: "Add turbine", onPressed: (){},),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
    );
  }
}