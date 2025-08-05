import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_config/flutter_config.dart';
import 'package:flutter_template/core/firebase/firebase_cloud_messaging_helper.dart';
import 'package:flutter_template/core/functions/material_color_helper.dart';
import 'package:flutter_template/core/views/error/something_went_wrong_view.dart';
import 'package:flutter_template/core/views/main_view_controller.dart';
import 'package:flutter_template/features/onboarding/data/onboarding_helper.dart';
import 'package:flutter_template/features/onboarding/view/onboarding_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await FlutterConfig.loadEnvVariables();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Future<bool> setUpApp() async {
    await Firebase.initializeApp();
    FirebaseCloudMessagingHelper.shared.requestPushNotificationsPermission();

    final bool _onBoardingDone =
        await OnboardingHelper.shared.isOnboardingDone();

    return _onBoardingDone;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Template',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.grey.shade100,
        primaryColor: Color.fromRGBO(1, 117, 194, 1),
        primarySwatch: createMaterialColor(Color.fromRGBO(1, 117, 194, 1)),
      ),
      home: FutureBuilder<bool>(
        future: setUpApp(),
        builder: (context, snapshot) {
          switch (snapshot.connectionState) {
            case ConnectionState.done:
              if (snapshot.hasError)
                return SomethingWentWrongView();
              else if (snapshot.hasData) {
                final bool _onBoardingDone = snapshot.data!;

                if (_onBoardingDone)
                  return MainViewController();
                else
                  return OnboardingView(() {
                    OnboardingHelper.shared.setOnboardingDone();
                    setState(() {});
                  });
              } else
                return SomethingWentWrongView();
            default:
              return Container(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Center(child: CircularProgressIndicator()),
              );
          }
        },
      ),
    );
  }
}
