import 'package:material_ui/material_ui.dart';
import 'package:windenergy/features/ui/pages/pairing_code/pairing_code_page.dart';
import 'package:windenergy/features/ui/pages/signin/signin_page.dart';
import 'package:windenergy/features/ui/pages/signup/signup_page.dart';
import 'package:windenergy/features/ui/pages/tubine_detail/turbine_detail_page.dart';
import 'package:windenergy/features/ui/pages/turbines/turbines_page.dart';
import 'package:windenergy/config/service_locator.dart';

void main() async {
  await initSl();
  runApp(MaterialApp(
    title: "windenergy",
    routes: {
      "/": (BuildContext context)=> SigninPage(),
      "/signup": (BuildContext context) => SignupPage(),
      "/turbines": (BuildContext context) => TurbinesPage(),
      "/turbine_detail": (BuildContext context) => TurbineDetailPage(),
      "/pairing_code": (BuildContext context) => PairingCodePage(),
      "/profile": (BuildContext context) => Container()
    },
  ));
}