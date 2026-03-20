List<Timezone> timezones = [
  Timezone("Etc/GMT-14", "UTC+14", 14),
  Timezone("Etc/GMT-13", "UTC+13", 13),
  Timezone("Etc/GMT-12", "UTC+12", 12),
  Timezone("Etc/GMT-11", "UTC+11", 11),
  Timezone("Etc/GMT-10", "UTC+10", 10),
  Timezone("Etc/GMT-9", "UTC+9", 9),
  Timezone("Etc/GMT-8", "UTC+8", 8),
  Timezone("Etc/GMT-7", "UTC+7", 7),
  Timezone("Etc/GMT-6", "UTC+6", 6),
  Timezone("Etc/GMT-5", "UTC+5", 5),
  Timezone("Etc/GMT-4", "UTC+4", 4),
  Timezone("Etc/GMT-3", "UTC+3", 3),
  Timezone("Etc/GMT-2", "UTC+2", 2),
  Timezone("Etc/GMT-1", "UTC+1", 1),
  Timezone("Etc/GMT", "UTC", 0),
  Timezone("Etc/GMT+1", "UTC-1", -1),
  Timezone("Etc/GMT+2", "UTC-2", -2),
  Timezone("Etc/GMT+3", "UTC-3", -3),
  Timezone("Etc/GMT+4", "UTC-4", -4),
  Timezone("Etc/GMT+5", "UTC-5", -5),
  Timezone("Etc/GMT+6", "UTC-6", -6),
  Timezone("Etc/GMT+7", "UTC-7", -7),
  Timezone("Etc/GMT+8", "UTC-8", -8),
  Timezone("Etc/GMT+9", "UTC-9", -9),
  Timezone("Etc/GMT+10", "UTC-10", -10),
  Timezone("Etc/GMT+11", "UTC-11", -11),
  Timezone("Etc/GMT+12", "UTC-12", -12),
];

Map<String, Timezone> get timezonesMap => Map.fromEntries(timezones.map((e) => MapEntry(e.value, e)));

class Timezone {
  String name;
  String value;
  int offset = 0;
  Timezone(this.value, this.name, this.offset);
}
