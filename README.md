# 📍 Flutter Location & Navigation App

A Flutter application that helps users explore maps, detect their current location, find destination addresses, and navigate between places.

The app uses **Geolocator**, **OpenStreetMap**, and **OSRM Routing API** to provide location tracking, reverse geocoding, and route visualization.

## ✨ Features

- 📍 **Current Location:** Detect the user's real-time location using GPS.
- 🗺️ **Interactive Map:** Display an interactive map using OpenStreetMap.
- 🔎 **Reverse Geocoding:** Convert latitude and longitude into readable addresses.
- 📌 **Destination Selection:** Tap anywhere on the map to select a destination.
- 🛣️ **Route Visualization:** Display the route between the current location and destination.
- 🚗 **Google Maps Navigation:** Open Google Maps to navigate to the selected destination.
- 🔄 **Live Location Updates:** Track location changes using Geolocator.
- ⚠️ **Permission Handling:** Handle location permissions and GPS availability.

## 🛠️ Technologies & Packages

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Programming language |
| Geolocator | GPS and location tracking |
| Flutter Map | Interactive map interface |
| OpenStreetMap | Map tiles and reverse geocoding |
| LatLong2 | Geographic coordinates |
| OSRM | Route calculation |
| HTTP | API requests |
| URL Launcher | Open Google Maps |

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_map: ^8.2.1
  geolocator: ^14.0.2
  latlong2: ^0.9.1
  http: ^1.4.0
  url_launcher: ^6.3.2
```

## 🚀 Getting Started

### 1. Clone the repository

```bash
git clone YOUR_REPOSITORY_URL
```

### 2. Navigate to the project directory

```bash
cd your_project_name
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Configure location permissions

For Android, add the following permissions to `android/app/src/main/AndroidManifest.xml`, above the `<application>` tag:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
```

For Flutter Web, allow location access in your browser. Geolocation requires HTTPS or localhost.

### 5. Run the application

```bash
flutter run
```

To run on Chrome:

```bash
flutter run -d chrome
```

## 🗺️ APIs & Services

- **OpenStreetMap:** Provides map tiles and geographic data.
- **Nominatim:** Converts geographic coordinates into readable addresses.
- **OSRM:** Calculates driving routes between two locations.
- **Google Maps:** Provides external navigation.

## 📱 How to Use

1. Open the application and allow location permissions.
2. Wait for the app to detect your current location.
3. View your position on the interactive map.
4. Tap anywhere on the map to select a destination.
5. View the destination address and suggested route.
6. Press **Navigate** to open Google Maps.

## ⚠️ Important Notes

- An active internet connection is required for map tiles, address lookup, and route calculation.
- GPS availability depends on the device and its location settings.
- Public Nominatim and OSRM services have usage limitations and are not intended for unlimited production traffic.
- Browser CORS restrictions may affect direct Nominatim requests from Flutter Web. A backend proxy may be needed.

## 👨‍💻 Author

**Abdulrahman**

- GitHub: [Abdulrhman566](https://github.com/Abdulrhman566)

---

⭐ If you find this project useful, consider giving it a star!