import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:flutter_template/features/onboarding/data/onboarding_helper.dart';

class OnboardingView extends StatelessWidget {
  final VoidCallback onDone;

  OnboardingView(this.onDone);

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      safeAreaList: [false, false, false, true],
      pages: OnboardingHelper.shared.getOnboardingPages(context),
      showSkipButton: true,
      controlsPadding: EdgeInsets.symmetric(vertical: 20),
      globalBackgroundColor: Theme.of(context).primaryColor,
      done: Text('Done'),
      skip: Text('Skip'),
      next: Text('Next'),
      onDone: onDone,
      nextFlex: 1,
      skipOrBackFlex: 1,
      dotsFlex: 2,
      dotsDecorator: DotsDecorator(
        color: Colors.white,
        spacing: EdgeInsets.symmetric(horizontal: 2),
      ),
      scrollPhysics: ClampingScrollPhysics(),
    );
  }
}
