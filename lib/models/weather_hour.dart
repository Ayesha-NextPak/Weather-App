class WeatherHour {
  final String datetime;
  final double temp;
  final double feelslike;
  final double humidity;
  final double precipprob;
  final double windspeed;
  final String conditions;
  final String icon;
  final List<String>? preciptype;

  WeatherHour({
    required this.datetime,
    required this.temp,
    required this.feelslike,
    required this.humidity,
    required this.precipprob,
    required this.windspeed,
    required this.conditions,
    required this.icon,
    this.preciptype,
  });

  factory WeatherHour.fromJson(Map<String, dynamic> json) {
    return WeatherHour(
      datetime: json['datetime'] as String,
      temp: (json['temp'] as num).toDouble(),
      feelslike: (json['feelslike'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      precipprob: (json['precipprob'] as num).toDouble(),
      windspeed: (json['windspeed'] as num).toDouble(),
      conditions: json['conditions'] as String,
      icon: json['icon'] as String,
      preciptype: (json['preciptype'] as List?)?.cast<String>(),
    );
  }
}
