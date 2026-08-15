# Flutter Weather App

A course module teaching HTTP GET requests in Flutter using MVVM + Riverpod.

---

## MVVM Data Flow

```
WeatherScreen (View)
    ↓  ref.watch / ref.read
WeatherViewModel (AsyncNotifier<Weather>)
    ↓  LocationService.getCurrentLocation()     ↓  WeatherRepository.fetchWeather(location)
LocationService                              WeatherRepository
    ↓  Geolocator (GPS or NYC fallback)          ↓  ApiClient.get(url)
                                             ApiClient
                                                 ↓  http.get(Uri.parse(url))
                                             Visual Crossing API
```

Each boundary performs a specific transformation:

- **User input / GPS coordinates → location string → WeatherViewModel**  
  `LocationService` returns either `"lat,lon"` from the device GPS or `"New York City"` as a fallback. Manual search input is trimmed and passed directly by `WeatherScreen`.

- **WeatherViewModel → location string → WeatherRepository.fetchWeather()**  
  The ViewModel calls `_fetch(location)` via `WeatherRepository`, setting `AsyncValue.loading()` first so the UI reacts immediately.

- **WeatherRepository → built URL → ApiClient.get()**  
  The repository constructs the full Visual Crossing URL: `{baseUrl}/{Uri.encodeComponent(location)}?key={apiKey}` and hands it off as a plain string.

- **ApiClient → http.Response → WeatherRepository**  
  `ApiClient` calls `http.get(Uri.parse(url))` and returns the raw `http.Response` unmodified — no status inspection, no parsing.

- **WeatherRepository → jsonDecode + Weather.fromJson → Weather model → WeatherViewModel**  
  On HTTP 200, the repository calls `jsonDecode(response.body)` then `Weather.fromJson(json)` to produce a typed `Weather` object. On any other status code it throws with the numeric code in the message.

- **WeatherViewModel → AsyncValue\<Weather\> → WeatherScreen UI**  
  The ViewModel wraps the result in `AsyncValue.data(weather)` or `AsyncValue.error(e, st)`. `WeatherScreen` uses `.when()` to render the appropriate loading, error, or data widget.

---

## Getting Started

### Prerequisites
- Flutter SDK installed
- A free Visual Crossing API key (sign up at https://www.visualcrossing.com/)

### 1. Install dependencies

```
flutter pub get
```

### 2. Add your API key

Open `lib/core/constants/api_constants.dart` and replace `YOUR_API_KEY` with your real Visual Crossing API key:

```dart
static const String weatherApiKey = 'YOUR_REAL_KEY_HERE'; // Replace this
```

After this change the app will compile and return real weather data.

### 3. Run the app

```
flutter run
```

---

## How the GET Request Works

The teaching path through the codebase follows two files:

1. Open `api_client.dart` — see `http.get(Uri.parse(url))`  
   This is the single line that sends the network request. `Uri.parse` converts the string URL into a structured `Uri` object; `http.get` sends the GET request and returns an `http.Response`.

2. Open `weather_repository.dart` — see `response.statusCode`, `response.body`, `jsonDecode()`, and `Weather.fromJson()`  
   This is where the raw response is examined: the status code gates whether we proceed, `response.body` carries the JSON string, `jsonDecode()` turns it into a Dart `Map`, and `Weather.fromJson()` maps that into a typed model.

These two files show the complete HTTP GET lifecycle: send → receive → check → decode → model.

---

## Location Behavior

- On launch the app requests device GPS permission
- If permission is granted → fetches weather for your GPS coordinates
- If permission is denied → falls back to New York City
- You can always override by typing a city name in the search field

---

## Project Structure

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   └── api_constants.dart        # API key, base URL, fallback location
│   ├── network/
│   │   └── api_client.dart           # Single http.get wrapper
│   └── location/
│       └── location_service.dart     # GPS permission + fallback logic
├── models/
│   ├── weather.dart                  # Top-level API response model
│   ├── weather_day.dart              # Per-day forecast model
│   └── weather_hour.dart             # Per-hour forecast model
├── repositories/
│   └── weather_repository.dart       # URL construction, status check, JSON decode
├── viewmodels/
│   └── weather_view_model.dart       # AsyncNotifier + Riverpod providers
├── views/
│   └── weather/
│       └── weather_screen.dart       # ConsumerWidget UI
└── widgets/
    ├── weather_day_card.dart         # Forecast day card widget
    └── weather_hour_card.dart        # Hourly forecast card widget
```
