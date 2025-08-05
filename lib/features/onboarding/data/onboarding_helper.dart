import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:flutter_template/core/helpers/shared_preferences_helper.dart';

class OnboardingHelper {
  static const SHARED_PREFERENCE_KEY_ONBOARDING_DONE = 'onboardingDone';

  static final OnboardingHelper shared = OnboardingHelper();

  Future<bool> isOnboardingDone() async =>
      await SharedPreferencesHelper.shared.getIntDataFromSharedPreferences(
          SHARED_PREFERENCE_KEY_ONBOARDING_DONE) !=
      null;

  void setOnboardingDone() async => SharedPreferencesHelper.shared
      .setIntDataToSharedPreferences(SHARED_PREFERENCE_KEY_ONBOARDING_DONE, 1);

  PageViewModel _createPageViewModel({
    required BuildContext context,
    required String title,
    required String body,
    required String image,
  }) =>
      PageViewModel(
        titleWidget: Text(
          title,
          style: TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        bodyWidget: Text(
          body,
          style: TextStyle(color: Colors.white, fontSize: 16),
          textAlign: TextAlign.center,
        ),
        image: Container(
            margin: EdgeInsets.only(top: 50), child: Image.asset(image)),
      );

  List<PageViewModel> getOnboardingPages(BuildContext context) => [
        _createPageViewModel(
          context: context,
          title: 'Welcome To The Flutter Template App',
          body: 'Here Is A List Of Features That Our App Has To Offer',
          image: 'assets/onboarding/welcome.png',
        ),
        _createPageViewModel(
          context: context,
          title: 'Map',
          body:
              'Offline Map Designed To Help Users Get In Touch With Each Facility And Their Respective Locations And View Their Current Location',
          image: 'assets/onboarding/map.png',
        ),
        _createPageViewModel(
          context: context,
          title: 'Push Notification',
          body:
              'Real-Time Push Notification To Notify Users With Useful Information Or Promotions',
          image: 'assets/onboarding/notification.png',
        ),
        _createPageViewModel(
          context: context,
          title: 'That\'s All!',
          body:
              'You Are All Set To Use The Flutter Template App\n\nPlease Enjoy',
          image: 'assets/onboarding/ready.png',
        ),
      ];
}
