import 'package:material_ui/material_ui.dart' hide BackButton;
import 'package:windenergy/features/domain/entities/profile.dart';
import 'package:windenergy/features/domain/entities/telemetry.dart';
import 'package:windenergy/features/domain/entities/turbine.dart';
import 'package:windenergy/features/ui/core/themes/default.dart';
import 'package:windenergy/features/ui/core/widgets/custom_buttons.dart';
import 'package:windenergy/features/ui/core/widgets/headers.dart';
import 'package:windenergy/features/ui/core/widgets/hint_labels.dart';
import 'package:windenergy/features/ui/core/widgets/profile_button.dart';
import 'package:windenergy/features/ui/core/widgets/total_power_card.dart';
import 'package:windenergy/features/ui/core/widgets/turbine_card.dart';
import 'package:windenergy/config/service_locator.dart';
import 'package:windenergy/features/ui/pages/turbines/turbines_page_view_model.dart';
import 'package:windenergy/utils/result.dart';

class TurbinesPage extends StatefulWidget{

  const TurbinesPage({super.key});

  @override
  State<TurbinesPage> createState() => _TurbinesPageState();
}

class _TurbinesPageState extends State<TurbinesPage> {
  var listTurbines = <Turbine>[];
  var listTelemetry = <Telemetry>[];
  var profile = Profile(fullName: "");
  var readCount = 0;

  final turbinesPageModel = sl.get<TurbinesPageViewModel>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: DefaultColors.background,
        body: ListenableBuilder(
            listenable: turbinesPageModel,
            builder: (BuildContext context, Widget? child){
              final result = turbinesPageModel.result;
              if(result is Success<Profile>){
                profile = result.value ?? profile;
              } else if(result is Success<List<Turbine>>){
                listTurbines = result.value ?? listTurbines;
              } else if(result is Success<List<Telemetry>>){
                listTelemetry = result.value ?? listTelemetry;
              } else if(result is Success<int>){
                readCount = result.value ?? readCount;
              }
              return SafeArea(child: turbinesPageModel.running? _buildLoader():_buildForm());
            }
        )
    );
  }

  void _onError(){
    if(!mounted) return;
    final reason = (turbinesPageModel.result as Error).reason;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(reason),
          backgroundColor: DefaultColors.danger,
        )
    );
  }

  void _onSuccess(){

  }

  void _listener(){
    final result = turbinesPageModel.result;

    if(result is Success){
      _onSuccess();
    } else if(result is Error){
      _onError();
    }
  }

  @override
  void initState(){
    super.initState();
    turbinesPageModel.addListener(_listener);
    //turbinesPageModel.readProfile();
    // turbinesPageModel.readCount();
    // turbinesPageModel.readTotalPowerW();
    turbinesPageModel.readTurbines();
    // turbinesPageModel.readTelemetries();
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      child: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BackButton(onPressed: (){
                  turbinesPageModel.signOut();
                  Navigator.of(context).pushReplacementNamed("/");
                },),
                Expanded(child: SizedBox()),
                ProfileButton(profile: profile)
              ],
            ),
            const SizedBox(height: 16),
            Header2(text: "Ny wind turbines"),
            const SizedBox(height: 16),
            HintLabel1(text: "0 turbines monitored."),
            const SizedBox(height: 20),
            TotalPowerCard(kw: 3.4),
            const SizedBox(height: 16),
            Expanded(
                child: listTurbines.isEmpty?
                const Center(
                  child: Text(
                    'No wind turbines for the moment.\nAdd the first one along with its serial number.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: DefaultColors.muted, height: 1.5),
                  ),
                ) : ListView.separated(
                  itemCount: listTurbines.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i){
                    final turbine = listTurbines[i];
                    Telemetry telemetry = Telemetry();
                    if(listTelemetry.isNotEmpty){
                      telemetry = listTelemetry.firstWhere((t)=>t.turbineId == turbine.id);
                    }
                    return TurbineCard(turbine: turbine, telemetry: telemetry);
                  },
                ),
            ),
            const SizedBox(height: 16),
            CustomFilledButton(text: "+ Add a turbine", onPressed: (){
              Navigator.of(context).pushReplacementNamed("/pairing_code");
            },),
          ],
        ),
      ),
    );
  }
}