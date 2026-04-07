import 'package:flutter/material.dart';

double width(BuildContext context) => MediaQuery.of(context).size.width;
double height(BuildContext context) => MediaQuery.of(context).size.height;

/* HH:MM:SS */
Duration duratonFromString(String d) {
  var splitStr = d.split(":");

  return Duration(
    seconds: int.parse(splitStr.last),
    minutes: splitStr.length > 1 ? int.parse(splitStr[1]) : 0,
    hours: splitStr.length == 2 ? int.parse(splitStr[0]) : 0,
  );
}

String formatDuration(Duration d) {
  final hours = d.inHours;
  final mins = d.inMinutes % 60;
  final secs = d.inSeconds % 60;

  final minutesStr = mins.toString().padLeft(hours > 0 ? 2 : 1, '0');
  final secondsStr = secs.toString().padLeft(2, '0');

  if (hours > 0) {
    return '$hours:$minutesStr:$secondsStr';
  }
  return '$minutesStr:$secondsStr';
}
