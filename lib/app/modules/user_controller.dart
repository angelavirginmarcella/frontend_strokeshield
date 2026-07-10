import 'package:get/get.dart';

class UserController extends GetxController {
  var username = ''.obs;
  var userPhoto = ''.obs;

  void setUsername(String name) {
    username.value = name;
  }

  void setUserPhoto(String photoBase64) {
    userPhoto.value = photoBase64;
  }
}
