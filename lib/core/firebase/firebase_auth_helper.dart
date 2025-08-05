import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart' show BuildContext;
import 'package:flutter_template/core/helpers/device_info_helper.dart';
import 'package:flutter_template/features/auth/data/user_profile_helper.dart';

enum FirebaseAuthRequestStatus {
  success,
  half_success,
  failure,
}

class FirebaseAuthErrorMessage {
  final String code;
  final String title;
  final String message;

  FirebaseAuthErrorMessage({
    required this.code,
    required this.title,
    required this.message,
  });
}

class FirebaseAuthResponse {
  final FirebaseAuthRequestStatus status;
  FirebaseAuthErrorMessage? errorMessage = FirebaseAuthErrorMessage(
    code: FirebaseAuthHelper.ERROR_CODE_SOMETHING_WENT_WRONG,
    title: 'An Error Occured',
    message: 'Oops, Something Went Wrong',
  );
  Map<String, dynamic>? extraInfo;

  FirebaseAuthResponse({
    required this.status,
    this.errorMessage,
    this.extraInfo,
  });

  bool isSuccessful() => this.status == FirebaseAuthRequestStatus.success;

  bool isHalfSuccessful() =>
      this.status == FirebaseAuthRequestStatus.half_success;
}

class FirebaseAuthHelper {
  static const String ERROR_CODE_SOMETHING_WENT_WRONG = 'something-went-wrong';

  static const String ERROR_CODE_WEAK_PASSWORD = 'weak-password';
  static const String ERROR_CODE_EMAIL_ALREADY_IN_USE = 'email-already-in-use';
  static const String ERROR_CODE_UNABLE_TO_SEND_VERIFICATION_EMAIL =
      'unable-to-send-verification-email';
  static const String ERROR_CODE_UNABLE_TO_UPDATE_PROFILE =
      'unable-to-update-profile';

  static const String ERROR_CODE_USER_NOT_FOUND = 'user-not-found';
  static const String ERROR_CODE_WRONG_PASSWORD = 'wrong-password';

  static const String ERROR_CODE_NO_USER_SIGNED_IN = 'no-user-signed-in';

  static const String ERROR_CODE_INVALID_EMAIL = 'invalid-email';

  static const String ERROR_CODE_INVALID_PHONE_NUMBER = 'invalid-phone-number';
  static const String ERROR_CODE_TOO_MANY_REQUESTS = 'too-many-requests';
  static const String ERROR_CODE_INVALID_VERIFICATION_CODE =
      'invalid-verification-code';
  static const String ERROR_CODE_CREDENTIAL_ALREADY_IN_USE =
      'credential-already-in-use';

  static const String PHONE_AUTH_VERIFICATION_ID = 'verificationID';

  static final FirebaseAuthHelper shared = FirebaseAuthHelper();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  void setUpFirebaseAuth({
    void Function(User)? onUserSignedIn,
    Function? onUserSignedOut,
  }) {
    _auth.authStateChanges().listen(
      (user) {
        if (user == null) {
          print('---No User---');
          if (onUserSignedOut != null) onUserSignedOut();
        } else {
          print('---This is current user ${user.displayName}---');
          if (onUserSignedIn != null) onUserSignedIn(user);
        }
      },
    );
  }

  bool isUserSignedIn() => _auth.currentUser != null;

  User? getCurrentUser() => _auth.currentUser;

  Future<void> reloadCurrentUser() async => await _auth.currentUser?.reload();

  Future<FirebaseAuthResponse> updateUserInfo({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      print('---Updating User Info---');
      await getCurrentUser()?.updateProfile(
        displayName: displayName,
        photoURL: photoURL,
      );
      print('---Updated User Info Successfully---');

      await reloadCurrentUser();

      return FirebaseAuthResponse(status: FirebaseAuthRequestStatus.success);
    } on FirebaseAuthException catch (error) {
      FirebaseAuthErrorMessage _errorMessage = FirebaseAuthErrorMessage(
        code: error.code,
        title: 'Something Went Wrong',
        message:
            'We Are Unable To Update Your Profile Right Now. Please Try Again Later.',
      );

      print(_errorMessage.title);
      return FirebaseAuthResponse(
        status: FirebaseAuthRequestStatus.failure,
        errorMessage: _errorMessage,
      );
    }
  }

  Future<FirebaseAuthResponse> sendEmailVerificationWithFirebase() async {
    try {
      print('---Sending Email Verification---');
      await getCurrentUser()?.sendEmailVerification();
      print('---Sent Email Verification Successfully---');

      return FirebaseAuthResponse(status: FirebaseAuthRequestStatus.success);
    } on FirebaseAuthException catch (error) {
      FirebaseAuthErrorMessage _errorMessage = FirebaseAuthErrorMessage(
        code: error.code,
        title: 'Something Went Wrong',
        message:
            'We Are Unable To Send A Verification Email Right Now. Please Try Again Later.',
      );

      print(_errorMessage.title);
      return FirebaseAuthResponse(
        status: FirebaseAuthRequestStatus.failure,
        errorMessage: _errorMessage,
      );
    }
  }

  Future<FirebaseAuthResponse> signUpWithFirebase({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      print('---Signing Up---');
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('---Signed Up Successfully---');

      FirebaseAuthResponse _userInfoUpdated =
          await updateUserInfo(displayName: username);

      FirebaseAuthResponse _verificationEmailSent =
          await FirebaseAuthHelper.shared.sendEmailVerificationWithFirebase();

      if (_userInfoUpdated.isSuccessful()) {
        if (_verificationEmailSent.isSuccessful())
          return FirebaseAuthResponse(
              status: FirebaseAuthRequestStatus.success);
        else
          throw FirebaseAuthException(
              code: ERROR_CODE_UNABLE_TO_SEND_VERIFICATION_EMAIL);
      } else
        throw FirebaseAuthException(code: ERROR_CODE_UNABLE_TO_UPDATE_PROFILE);
    } on FirebaseAuthException catch (error) {
      FirebaseAuthRequestStatus _status = FirebaseAuthRequestStatus.failure;
      FirebaseAuthErrorMessage _errorMessage;

      if (error.code == ERROR_CODE_WEAK_PASSWORD) {
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Password Too Weak',
          message: 'Please Enter A Strong Password For Better Security.',
        );
      } else if (error.code == ERROR_CODE_EMAIL_ALREADY_IN_USE) {
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Email Already In Use',
          message:
              'This Email Is Alreasy In Use. Please Sign In To Continue or Reset Your Password If You Have Forgotten.',
        );
      } else if (error.code == ERROR_CODE_UNABLE_TO_UPDATE_PROFILE) {
        _status = FirebaseAuthRequestStatus.half_success;
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Unable To Set Username',
          message:
              'You Have Signed Up Successfully, But We Were Unable To Set Your Username. Please Try Setting It Later.',
        );
      } else if (error.code == ERROR_CODE_UNABLE_TO_SEND_VERIFICATION_EMAIL) {
        _status = FirebaseAuthRequestStatus.half_success;
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Unable To Send Verification',
          message:
              'You Have Signed Up Successfully, But We Were Unable To Send A Verfication Email To You. Please Try Again Later.',
        );
      } else {
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Something Went Wrong',
          message:
              'We Are Unable To Sign You Up Right Now. Please Try Again Later.',
        );
      }

      print(_errorMessage.title);
      return FirebaseAuthResponse(
        status: _status,
        errorMessage: _errorMessage,
      );
    }
  }

  Future<FirebaseAuthResponse> signInWithFirebase({
    required String email,
    required String password,
  }) async {
    try {
      print('---Signing In---');
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      print('---Signed In Successfully---');

      return FirebaseAuthResponse(status: FirebaseAuthRequestStatus.success);
    } on FirebaseAuthException catch (error) {
      FirebaseAuthErrorMessage _errorMessage;

      // if (error.code == ERROR_CODE_USER_NOT_FOUND)
      //   _errorMessage = FirebaseAuthErrorMessage(
      //     code: error.code,
      //     title: 'User Not Found',
      //     message: 'Please Enter A Registered Email Address or Sign Up Now.',
      //   );
      // else if (error.code == ERROR_CODE_WRONG_PASSWORD)
      //   _errorMessage = FirebaseAuthErrorMessage(
      //     code: error.code,
      //     title: 'Wrong Password',
      //     message: 'The Password You Have Entered Is Incorrect. Please Try Again.',
      //   );
      if (error.code == ERROR_CODE_USER_NOT_FOUND ||
          error.code == ERROR_CODE_WRONG_PASSWORD)
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Invalid Credentials',
          message:
              'The Email Or Password You\'ve Entered Is Incorrect. Please Try Again.',
        );
      else
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Something Went Wrong',
          message:
              'We Are Unable To Sign You In Right Now. Please Try Again Later.',
        );

      print(_errorMessage.title);
      return FirebaseAuthResponse(
        status: FirebaseAuthRequestStatus.failure,
        errorMessage: _errorMessage,
      );
    }
  }

  Future<FirebaseAuthResponse> signOutFromFirebase(BuildContext context) async {
    if (getCurrentUser() != null) {
      await DeviceInfoHelper.shared.removeDeviceInfoFromFirestore(context);
      try {
        print('---Signing Out---');
        await _auth.signOut();
        print('---Signed Out Successfully---');

        return FirebaseAuthResponse(status: FirebaseAuthRequestStatus.success);
      } on FirebaseAuthException catch (error) {
        FirebaseAuthErrorMessage _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Something Went Wrong',
          message:
              'We Are Unable To Sign You Out Right Now. Please Try Again Later.',
        );

        print(_errorMessage.title);
        return FirebaseAuthResponse(
          status: FirebaseAuthRequestStatus.failure,
          errorMessage: _errorMessage,
        );
      }
    } else
      return FirebaseAuthResponse(
        status: FirebaseAuthRequestStatus.failure,
        errorMessage: FirebaseAuthErrorMessage(
          code: ERROR_CODE_NO_USER_SIGNED_IN,
          title: 'No User Signed In',
          message: 'There Is Currently No User Signed In Right Now',
        ),
      );
  }

  Future<FirebaseAuthResponse> resetPasswordWithFirebase(
      {required String email}) async {
    try {
      print('---Sending Email To Reset Password---');
      await _auth.sendPasswordResetEmail(email: email);
      print('---Reset Password Email Sent---');

      return FirebaseAuthResponse(status: FirebaseAuthRequestStatus.success);
    } on FirebaseAuthException catch (error) {
      FirebaseAuthErrorMessage _errorMessage;

      if (error.code == ERROR_CODE_INVALID_EMAIL)
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'User Not Found',
          message: 'Please Enter A Registered Email Address.',
        );
      else
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Something Went Wrong',
          message:
              'We Are Unable To Reset Your Password Right Now. Please Try Again Later.',
        );

      print(_errorMessage.title);
      return FirebaseAuthResponse(
        status: FirebaseAuthRequestStatus.failure,
        errorMessage: _errorMessage,
      );
    }
  }

  void Function(PhoneAuthCredential)? onAutoVerificationComplete;

  Future<void> linkUserWithPhoneNumber({
    required String phoneNumber,
    required void Function(FirebaseAuthResponse) onCodeSent,
    required void Function(FirebaseAuthResponse) onVerificationComplete,
    required void Function(FirebaseAuthResponse) onVerificationFailed,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (credentials) async {
        FirebaseAuthResponse? _result;

        print('---Linking With Phone Number---');
        _result = await verifyPhoneNumberWithSmsCode(
          verificationId: credentials.verificationId ?? '',
          smsCode: credentials.smsCode ?? '',
        );
        print('---Successfully Linked With Phone Number---');

        if (onAutoVerificationComplete != null)
          onAutoVerificationComplete!(credentials);
        else
          onVerificationComplete(_result);
      },
      verificationFailed: (error) {
        FirebaseAuthResponse? _result;
        FirebaseAuthErrorMessage _errorMessage;

        if (error.code == ERROR_CODE_INVALID_PHONE_NUMBER)
          _errorMessage = FirebaseAuthErrorMessage(
            code: error.code,
            title: 'Invalid Phone Number',
            message: 'Please Enter A Valid Phone Number',
          );
        else if (error.code == ERROR_CODE_TOO_MANY_REQUESTS)
          _errorMessage = FirebaseAuthErrorMessage(
            code: error.code,
            title: 'Too Many Requests',
            message:
                'There Have Been Too Many Request Sent To This Phone Number In A Short Amount Of Time. Please Try Again Later',
          );
        else
          _errorMessage = FirebaseAuthErrorMessage(
            code: error.code,
            title: 'Something Went Wrong',
            message:
                'We Are Unable To Link Your Phone Number Right Now. Please Try Again Later',
          );

        _result = FirebaseAuthResponse(
          status: FirebaseAuthRequestStatus.failure,
          errorMessage: _errorMessage,
        );

        onVerificationFailed(_result);
      },
      codeSent: (id, token) {
        print('---Code Sent---');

        FirebaseAuthResponse? _result;
        _result = FirebaseAuthResponse(
          status: FirebaseAuthRequestStatus.half_success,
          extraInfo: {PHONE_AUTH_VERIFICATION_ID: id},
        );

        onCodeSent(_result);
      },
      codeAutoRetrievalTimeout: (id) {
        print('---Timeout For Auto Verification---');

        FirebaseAuthResponse? _result;
        _result = FirebaseAuthResponse(
          status: FirebaseAuthRequestStatus.half_success,
          extraInfo: {PHONE_AUTH_VERIFICATION_ID: id},
        );

        onCodeSent(_result);
      },
    );
  }

  Future<FirebaseAuthResponse> verifyPhoneNumberWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    PhoneAuthCredential _credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    FirebaseAuthResponse _result;
    final User? _user = getCurrentUser();

    try {
      print('---Linking With Phone Number---');
      await _user!.linkWithCredential(_credential);
      print('---Successfully Linked With Phone Number---');

      await reloadCurrentUser();

      await UserProfileHelper.shared.updateUserProfile(
        user: _user,
        field: UserProfileFieldName.phoneNumber,
        value: getCurrentUser()!.phoneNumber!,
      );

      _result = FirebaseAuthResponse(status: FirebaseAuthRequestStatus.success);
    } on FirebaseAuthException catch (error) {
      FirebaseAuthErrorMessage _errorMessage;

      if (error.code == ERROR_CODE_INVALID_VERIFICATION_CODE)
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Invalid Code',
          message: 'Please Provide The Code Sent To Your Number Via SMS',
        );
      else if (error.code == ERROR_CODE_CREDENTIAL_ALREADY_IN_USE)
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Phone Number Already In Use',
          message:
              'The Phone Number You Have Entered Is Already In Use With Another Account',
        );
      else
        _errorMessage = FirebaseAuthErrorMessage(
          code: error.code,
          title: 'Something Went Wrong',
          message:
              'We Are Unable To Link Your Phone Number Right Now. Please Try Again Later',
        );

      _result = FirebaseAuthResponse(
        status: FirebaseAuthRequestStatus.failure,
        errorMessage: _errorMessage,
      );
    }

    return _result;
  }
}
