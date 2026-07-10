import 'package:get/get.dart';

class MakananController extends GetxController {
  var searchQuery = ''.obs;
  var username = 'Angela'.obs;

  // Dummy data untuk artikel edukasi stroke
  final List<Map<String, String>> edukasiList = [
    {
      "image": "https://i.ibb.co/tKwBddL/stroke-1.png",
      "title": "Tips mencegah Penyakit Stroke Sejak Dini",
    },
    {
      "image": "https://i.ibb.co/tKwBddL/stroke-1.png",
      "title": "Tips mencegah Penyakit Stroke Sejak Dini",
    },
    {
      "image": "https://i.ibb.co/tKwBddL/stroke-1.png",
      "title": "Tips mencegah Penyakit Stroke Sejak Dini",
    },
    {
      "image": "https://i.ibb.co/tKwBddL/stroke-1.png",
      "title": "Tips mencegah Penyakit Stroke Sejak Dini",
    },
  ];

  void updateSearch(String value) {
    searchQuery.value = value;
    // TODO: logika pencarian/filter data
  }
}
