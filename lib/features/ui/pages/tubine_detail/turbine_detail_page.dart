import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/domain/entities/turbine.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';
import 'package:windenergy/features/ui/core/widgets/metric_cards.dart';
import 'package:windenergy/features/ui/core/widgets/orientation_card.dart';
import 'package:windenergy/features/ui/core/widgets/turbine_status_indicator.dart';

class TurbineDetailPage extends StatefulWidget{
  const TurbineDetailPage({super.key});

  @override
  State<TurbineDetailPage> createState() => _TurbineDetailPageState();
}

class _TurbineDetailPageState extends State<TurbineDetailPage> {
  final loading = false;
  final turbine = Turbine(customName: "Test Turbine", serialNumber: "WT-4552156SFSF");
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
                      Row(
                        children: [
                          Column(
                            children: [
                              Header2(text: turbine.customName),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  HintLabel1(text: turbine.serialNumber),
                                  const SizedBox(width: 16),
                                  TurbineStatusIndicator(online: turbine.isOnline, label: turbine.isOnline?"online":"offline"),
                                ],
                              ),
                            ],
                          ),
                          Spacer(),
                          IconButton(
                            tooltip: 'Change the name and location',
                            onPressed: (){},
                            style: IconButton.styleFrom(
                              backgroundColor: DefaultColors.accent,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(44, 44),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(child: MetricCard1(label: "Rotation speed", value: "0.0", unit: "rpm")),
                          const SizedBox(width: 20),
                          Expanded(child: MetricCard1(label: "Power", value: "0.0", unit: "kw")),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const OrientationCard(orientationDeg: 0.0),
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