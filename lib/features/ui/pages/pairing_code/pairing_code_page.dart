import 'dart:math';

import 'package:material_ui/material_ui.dart' hide BackButton;
import 'package:windenergy/features/domain/entities/pairing_code.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/code_boxes.dart';
import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
import 'package:windenergy/features/ui/core/widgets/custom_text_button.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';
import 'package:windenergy/features/ui/core/widgets/pairing_status_card.dart';
import 'package:windenergy/features/ui/core/widgets/pairing_step.dart';

class PairingCodePage extends StatefulWidget{
  const PairingCodePage({super.key});

  @override
  State<PairingCodePage> createState() => _PairingCodePageState();
}

class _PairingCodePageState extends State<PairingCodePage> {
  final loading = false;
  String serialNumber = "WT-AA123ALM65";
  PairingCode pairingCode = PairingCode(codeHash: "OLBM1KLP78");

  String _generatePairingCode(){
    const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890";
    final rnd = Random();
    return String.fromCharCodes(
      Iterable.generate(10, (_)=> alphabet.codeUnitAt(rnd.nextInt(alphabet.length - 1)))
    );
  }

  @override
  void initState() {
    super.initState();
    pairingCode = PairingCode(codeHash: _generatePairingCode());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DefaultColors.background,
      body: SafeArea(child: loading? _buildLoader():_buildForm()),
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
                      Header2(text: "Security code"),
                      const SizedBox(height: 16),
                      HintLabel1(text: "Enter this code on the wind turbine $serialNumber to confirm its association with your account."),
                      const SizedBox(height: 32),
                      CodeBoxes(code: pairingCode.codeHash, dimmed: false),
                      const SizedBox(height: 20),
                      PairingStatusCard(code:pairingCode.codeHash,expiringDelaySec: 240, validation: true,),
                      const SizedBox(height: 20),
                      PairingStep(label: "Code generated", done: true),
                      const SizedBox(height: 20),
                      PairingStep(label: "Validation on turbine",active: true),
                      const SizedBox(height: 20),
                      PairingStep(label: "Turbine has added to your list"),
                      Spacer(),
                      CustomFilledButton(text: "Regenerate security code", onPressed: (){
                        setState(() {
                          pairingCode = PairingCode(codeHash: _generatePairingCode());
                        });
                      },),
                      const SizedBox(height: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CancelTextButton(onPressed: (){},),
                        ],
                      )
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