# Barcode Reader App

A Flutter application that reads barcodes from items in the market and displays detailed product information. Built using MVP architecture with BLoC state management.

## Features

- 📱 Real-time barcode scanning using camera
- 📊 Product information from multiple APIs (OpenFoodFacts, UPCItemDB)
- 🏗️ Clean MVP architecture with BLoC pattern
- 🎨 Modern Material Design 3 UI
- 💡 Flashlight control for low-light scanning
- 📸 Front/back camera switching
- 🔄 Automatic product information fetching

## Architecture

The app follows Clean Architecture principles with MVP (Model-View-Presenter) pattern and BLoC for state management:

```
lib/
├── core/
│   ├── constants/          # App constants
│   ├── errors/             # Error handling
│   ├── utils/              # Utility functions
│   └── di/                 # Dependency injection
├── data/
│   ├── models/             # Data models (extends entities)
│   └── repositories/       # Repository implementations
├── domain/
│   ├── entities/           # Business entities
│   ├── repositories/       # Repository interfaces
│   └── usecases/           # Business use cases
└── presentation/
    ├── blocs/              # BLoC state management
    ├── presenters/         # MVP presenters
    ├── views/              # UI screens
    └── widgets/            # Reusable UI components
```

## Dependencies

- `flutter_bloc`: State management
- `mobile_scanner`: Barcode scanning
- `http`: API requests
- `get_it`: Dependency injection
- `permission_handler`: Permissions management

## Getting Started

### Prerequisites

- Flutter SDK (>=3.9.0)
- Dart SDK
- Android SDK (for Android development)
- Xcode (for iOS development)

### Installation

1. Clone the repository
2. Navigate to the project directory:
   ```bash
   cd bar_code_reader
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

### Permissions

The app requires the following permissions:
- **Camera**: For barcode scanning
- **Internet**: For fetching product information from APIs

## Usage

1. **Welcome Screen**: Launch the app to see the welcome screen with app features
2. **Start Scanning**: Tap "Start Scanning" to open the camera
3. **Scan Barcode**: Point the camera at a barcode until it's detected
4. **View Product**: Automatically navigate to product details screen
5. **Product Information**: View comprehensive product details including:
   - Product name and brand
   - Description and category
   - Price (when available)
   - Product image
   - Additional information

## API Integration

The app integrates with multiple product information APIs:

### OpenFoodFacts API
- Primary source for food products
- Provides nutrition information, ingredients, allergens
- Free and open database

### UPCItemDB API
- General product database
- Covers non-food items
- Free tier available

## MVP Architecture Components

### Models
- `Product`: Domain entity representing a product
- `ProductModel`: Data model with JSON serialization

### Views
- `BarcodeScannerView`: Camera interface for scanning
- `ProductDetailsView`: Product information display

### Presenters
- `BarcodeScannerPresenter`: Handles scanner logic and navigation
- `ProductDetailsPresenter`: Manages product data presentation

### BLoCs
- `BarcodeScannerBloc`: Manages scanner state
- `ProductBloc`: Handles product data fetching and state

## State Management

The app uses BLoC pattern for state management:

### Scanner States
- `ScannerInitial`: Initial state
- `ScannerReady`: Camera ready for scanning
- `BarcodeScanned`: Barcode detected
- `ScannerError`: Error occurred

### Product States
- `ProductInitial`: No product loaded
- `ProductLoading`: Fetching product data
- `ProductLoaded`: Product data available
- `ProductError`: Failed to load product

## Building for Release

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes following the MVP/BLoC architecture
4. Add tests for new functionality
5. Submit a pull request

## License

This project is open source and available under the MIT License.