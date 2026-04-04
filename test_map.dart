void main() {
  Map<String, dynamic> dynMap = {"Yell": 1000};
  Map<String, int> intMap = Map<String, int>.from(dynMap);
  print(intMap);
}
