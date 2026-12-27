/// Where no better clock can be reached, the date and time have to do.
Duration uptime() =>
    Duration(microseconds: DateTime.now().microsecondsSinceEpoch);

String? bootId() => null;
