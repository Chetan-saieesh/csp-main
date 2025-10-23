# Teacher Grocery Tracker

A Flutter mobile application designed to help teachers track and manage daily grocery usage in schools, with the ability to generate detailed reports for submission to higher authorities.

## Features

### 🔧 Core Functionality
- **Customizable Grocery Items**: Add, edit, or delete grocery items (Rice, Dal, Vegetables, Chikkis, Oil, etc.)
- **Dynamic Daily Entry**: Automatically generates input fields based on your grocery list
- **Offline Support**: Works without internet using local Hive storage
- **Cloud Sync**: Firebase integration for data backup and cross-device access

### 📊 Reports & Analytics
- **Date Range Reports**: Select any date range for detailed analysis
- **Multiple Chart Types**: Bar charts, pie charts, and line graphs
- **PDF Export**: Generate professional reports with tables and charts
- **Summary Statistics**: Total consumption, averages, and trends

### 🎨 User Experience
- **Material 3 Design**: Modern, clean interface optimized for teachers
- **Simple Navigation**: Three main screens for easy access
- **Sample Data**: Get started quickly with pre-loaded examples
- **Responsive Design**: Works on all screen sizes

## Screenshots

The app includes three main screens:
1. **Grocery Items Management** - Add and manage your grocery list
2. **Daily Entry** - Record daily consumption
3. **Reports** - View analytics and export PDFs

## Installation

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Android Studio / VS Code
- Firebase project (optional, for cloud sync)

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd teacher_grocery_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive models**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Firebase Setup (Optional)**
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Download `google-services.json` for Android
   - Download `GoogleService-Info.plist` for iOS
   - Update `lib/firebase_options.dart` with your project configuration

5. **Run the app**
   ```bash
   flutter run
   ```

## Usage

### Getting Started
1. **First Launch**: Choose to start with sample data or begin fresh
2. **Add Grocery Items**: Go to "Grocery Items" tab and add your items
3. **Daily Entry**: Record daily consumption in the "Daily Entry" tab
4. **Generate Reports**: View analytics and export PDFs in the "Reports" tab

### Adding Grocery Items
- Tap the "+" button in the Grocery Items screen
- Enter item name (e.g., "Rice", "Dal", "Vegetables")
- Select or enter unit (kg, pcs, liters, etc.)
- The item will automatically appear in Daily Entry screen

### Recording Daily Usage
- Select the date for entry
- Enter quantities for each grocery item
- Add optional notes
- Save the entry

### Generating Reports
- Select date range for analysis
- View summary statistics
- Switch between different chart types
- Export as PDF for submission

## Technical Details

### Architecture
- **State Management**: Provider pattern
- **Local Storage**: Hive database
- **Backend**: Firebase Firestore
- **Charts**: FL Chart library
- **PDF Generation**: PDF package

### Data Models
- `GroceryItem`: Stores item information (name, unit, timestamps)
- `DailyEntry`: Stores daily consumption data
- `ReportData`: Aggregated data for reports

### Key Services
- `StorageService`: Local data management
- `FirebaseService`: Cloud synchronization
- `ReportService`: Report generation and analytics
- `PDFService`: PDF export functionality

## Customization

### Adding New Chart Types
Extend the `ChartWidget` class to add new visualization options.

### Custom Units
Modify the `_commonUnits` list in `AddEditGroceryDialog` to include school-specific units.

### Report Templates
Customize PDF templates in `PDFService` to match your school's requirements.

## Troubleshooting

### Common Issues

1. **Build Errors**: Run `flutter clean` and `flutter pub get`
2. **Hive Errors**: Regenerate models with `flutter packages pub run build_runner build`
3. **Firebase Issues**: Check your configuration in `firebase_options.dart`

### Performance Tips
- The app works offline by default
- Firebase sync happens in the background
- Large datasets are handled efficiently with pagination

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## Roadmap

- [ ] Multi-language support
- [ ] Advanced analytics
- [ ] Data import/export
- [ ] User authentication
- [ ] Multi-school support
- [ ] Mobile app store deployment

---

**Built with ❤️ for teachers and schools**
