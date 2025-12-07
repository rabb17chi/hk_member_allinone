# HK Member All-in-One - Project Roadmap & Guidelines

## 📋 Project Overview

**Vision**: Create a unified mobile application that consolidates multiple Hong Kong membership programs into a single, user-friendly platform, eliminating the need for users to install and manage numerous separate membership apps.

**Problem Statement**: 
- Hong Kong residents are overwhelmed by the number of membership apps on their phones
- Many membership apps use static QR codes for user identification and rewards
- Users struggle to manage and access their memberships efficiently
- Storage and organization of multiple apps creates friction in the user experience

**Solution**: A centralized membership management app that:
- Stores and displays all membership QR codes in one place
- Provides location-based services to show nearby shops/malls
- Offers quick access to membership benefits and information
- Reduces app clutter on users' devices

---

## 🎯 Core Features & Functionality

### Phase 1: Foundation (MVP)
1. **Membership Card Management**
   - Add/import membership cards by selecting QR code images from device photo album
   - Manual entry option for static QR codes (text input)
   - Store membership information (card name, QR code data, membership ID)
   - Display membership cards in a card-based UI
   - Quick access to display QR codes for scanning at shops

2. **QR Code Handling**
   - Image picker to select QR code images from photo gallery/album
   - QR code data extraction from selected images
   - QR code generator/display for membership cards
   - Support for multiple QR code formats (standard QR, Data Matrix, etc.)
   - QR code validation and format detection
   - Store extracted QR code data for quick access

3. **Basic Location Services**
   - GPS permission handling
   - Current location detection
   - Display nearby shops/malls based on location
   - Basic location-based recommendations

4. **Storage & Permissions**
   - Photo library/gallery access permission (READ_EXTERNAL_STORAGE / NSPhotoLibraryUsageDescription)
   - Secure local storage for membership data
   - Permission request flows with user-friendly explanations
   - No camera permission needed (users select from existing photos)

### Phase 2: Enhanced Features
1. **Advanced Location Features**
   - Map integration showing nearby partner locations
   - Location-based notifications for nearby shops
   - Store/mall information display
   - Directions integration

2. **Membership Organization**
   - Categories/tags for memberships (retail, dining, services, etc.)
   - Search and filter functionality
   - Favorites/pinned memberships
   - Membership expiration tracking

3. **User Experience Enhancements**
   - Dark mode support
   - Customizable card designs
   - Quick actions (swipe gestures)
   - Widget support for home screen

### Phase 3: Advanced Features
1. **Integration & Automation**
   - Batch import multiple QR codes from photo album
   - Auto-detect and extract QR codes from selected images
   - Integration with popular Hong Kong membership programs (if APIs available)
   - Push notifications for membership updates
   - Sync across devices (cloud backup)

2. **Analytics & Insights**
   - Usage statistics
   - Most-used memberships
   - Location visit history
   - Rewards tracking

---

## 🏗️ Technical Architecture

### Technology Stack
- **Framework**: Flutter (Cross-platform: iOS & Android)
- **Language**: Dart
- **State Management**: Provider / Riverpod / Bloc (to be decided)
- **Local Storage**: Hive / SQLite / SharedPreferences
- **Location Services**: `geolocator` package
- **QR Code**: `qr_flutter` (for display), `qr_code_tools` or `google_mlkit_barcode_scanning` (for reading from images), `image_picker` (for selecting from gallery)
- **Storage**: `permission_handler`, `path_provider`
- **Maps**: `google_maps_flutter` or `mapbox_maps_flutter`

### Key Dependencies (to be added)
```yaml
dependencies:
  # QR Code Display & Reading
  qr_flutter: ^4.1.0                    # For displaying QR codes
  google_mlkit_barcode_scanning: ^0.9.0 # For reading QR codes from images
  # Alternative: qr_code_tools: ^1.0.0  # Another option for QR reading
  
  # Image Selection
  image_picker: ^1.0.0                  # For selecting images from gallery
  
  # Location
  geolocator: ^11.0.0
  geocoding: ^3.0.0
  
  # Storage & Permissions
  permission_handler: ^11.0.0
  path_provider: ^2.1.0
  shared_preferences: ^2.2.0
  
  # State Management
  provider: ^6.1.0  # or riverpod/bloc
  
  # Maps
  google_maps_flutter: ^2.5.0
  
  # UI
  flutter_svg: ^2.0.0
  cached_network_image: ^3.3.0
```

### Project Structure
```
lib/
├── main.dart
├── models/
│   ├── membership_card.dart
│   └── location_data.dart
├── services/
│   ├── qr_service.dart              # QR code extraction from images & display
│   ├── image_picker_service.dart    # Handle image selection from gallery
│   ├── location_service.dart
│   ├── storage_service.dart
│   └── permission_service.dart
├── screens/
│   ├── home_screen.dart
│   ├── add_membership_screen.dart
│   ├── membership_detail_screen.dart
│   ├── location_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── membership_card_widget.dart
│   ├── qr_code_display.dart
│   └── location_card.dart
└── utils/
    ├── constants.dart
    └── helpers.dart
```

---

## 📱 Permissions Required

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<!-- For Android 10 (API 29) and below -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32"/>
<!-- For Android 13 (API 33) and above - Photo picker doesn't require permission -->
<!-- Note: image_picker handles permissions automatically, but explicit permission may be needed for older Android versions -->
```

### iOS (`ios/Runner/Info.plist`)
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to show nearby shops and malls</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>We need your location to show nearby shops and malls</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to your photo library to select QR code images from your albums</string>
<!-- Camera permission NOT needed - users select from existing photos -->
```

---

## 🗺️ Development Roadmap

### Sprint 1 (Weeks 1-2): Setup & Core Infrastructure
- [ ] Project setup and dependency installation
- [ ] Permission handling service implementation
- [ ] Basic UI structure and navigation
- [ ] Local storage setup for membership data
- [ ] Basic membership card model

### Sprint 2 (Weeks 3-4): QR Code Functionality
- [ ] Image picker integration (select from photo gallery)
- [ ] QR code extraction from selected images
- [ ] QR code display/generator for membership cards
- [ ] QR code validation and parsing
- [ ] Add membership flow (select image from gallery/manual entry)
- [ ] Handle multiple QR codes in single image (if applicable)

### Sprint 3 (Weeks 5-6): Location Services
- [ ] GPS permission handling
- [ ] Location service implementation
- [ ] Geocoding and reverse geocoding
- [ ] Nearby locations API integration (or mock data)
- [ ] Location-based UI components

### Sprint 4 (Weeks 7-8): UI/UX Polish & Testing
- [ ] Membership card display UI
- [ ] Home screen with all memberships
- [ ] Location screen with map/list view
- [ ] Settings and preferences
- [ ] User testing and feedback collection

### Sprint 5 (Weeks 9-10): Advanced Features
- [ ] Categories and organization
- [ ] Search and filter
- [ ] Favorites functionality
- [ ] Widget support (if time permits)
- [ ] Performance optimization

### Sprint 6 (Weeks 11-12): Polish & Launch Prep
- [ ] Bug fixes and stability improvements
- [ ] UI/UX refinements
- [ ] App store assets and descriptions
- [ ] Beta testing
- [ ] Launch preparation

---

## 💡 Possibilities & Opportunities

### 1. **Partnership Opportunities**
   - **Possibility**: Partner with major Hong Kong retailers, malls, and service providers to integrate their membership programs directly into the app
   - **Benefit**: 
     - Official API integrations for real-time membership data
     - Push notifications for exclusive offers
     - Enhanced user experience with live data
     - Potential revenue streams through partnerships
   - **Implementation**: 
     - Reach out to major chains (ParknShop, Wellcome, MTR, Octopus, etc.)
     - Develop API integration framework
     - Create partnership program

### 2. **AI-Powered Features**
   - **Possibility**: Use machine learning to automatically categorize memberships, detect QR code formats, and provide personalized recommendations
   - **Benefit**:
     - Smart organization of memberships
     - Automatic detection of membership type from QR code data
     - Personalized offers based on location and usage patterns
     - Predictive suggestions for nearby benefits
   - **Implementation**:
     - Integrate ML Kit or TensorFlow Lite
     - Train models on common QR code formats
     - Implement recommendation engine

---

## ⚠️ Challenges & Mitigation Strategies

### Challenge 1: **QR Code Extraction from Images**
   - **Problem**: 
     - Extracting QR code data from user-selected images can be challenging if images are low quality, blurry, or contain multiple QR codes
     - Different membership apps use various QR code formats, encoding methods, and data structures
     - Some QR codes may be partially obscured or at angles in screenshots
   - **Impact**: 
     - May fail to extract QR code data from some images
     - Users might need to manually enter some memberships
     - Poor user experience if extraction fails frequently
   - **Mitigation Strategies**:
     - Use robust QR code reading libraries (Google ML Kit, ZXing) that handle various image qualities
     - Implement image preprocessing (contrast enhancement, rotation correction) before extraction
     - Support multiple QR code standards (standard QR, Data Matrix, etc.)
     - Provide clear feedback when QR code cannot be detected
     - Allow users to manually crop/adjust image before extraction
     - Store original QR code images as backup for re-extraction
     - Provide manual entry fallback for unsupported formats
     - Handle multiple QR codes in single image (let user choose which one)

### Challenge 2: **Privacy & Security Concerns**
   - **Problem**: 
     - Users may be hesitant to store all their membership data in one app
     - Location tracking raises privacy concerns
     - Photo library access permission might seem intrusive to some users
     - Risk of data breach affecting all memberships
     - Users may worry about the app accessing other photos beyond QR codes
   - **Impact**:
     - Low user adoption due to trust issues
     - App store rejection if privacy policies are unclear
     - Potential legal issues with data protection regulations (PDPO in Hong Kong)
     - Users may deny photo library permission
   - **Mitigation Strategies**:
     - Implement robust encryption for stored data
     - Clear privacy policy explaining data usage (only QR code images, not entire photo library)
     - Use iOS photo picker / Android photo picker (scoped access) instead of full library access when possible
     - Option for local-only storage (no cloud sync)
     - Transparent permission requests with clear explanations
     - Biometric authentication for app access
     - Process images in-memory without saving to app storage unless user explicitly saves
     - Regular security audits
     - Compliance with Hong Kong Personal Data (Privacy) Ordinance
     - Open-source approach to build trust (if feasible)

---

## 🔒 Security Considerations

1. **Data Encryption**: All membership data should be encrypted at rest
2. **Secure Storage**: Use secure storage solutions (e.g., Flutter Secure Storage)
3. **Biometric Auth**: Optional fingerprint/face ID for app access
4. **No Cloud Sync by Default**: Keep data local unless user explicitly opts in
5. **Privacy-First Design**: Minimize data collection, only what's necessary

---

## 📊 Success Metrics

- **User Adoption**: Number of downloads and active users
- **Engagement**: Average memberships per user, daily active users
- **Retention**: 7-day, 30-day retention rates
- **User Satisfaction**: App store ratings, user feedback
- **Feature Usage**: Most used features, QR codes imported per day, average memberships per user

---

## 🚀 Future Enhancements (Post-MVP)

1. **Social Features**: Share membership benefits with friends
2. **Rewards Tracking**: Track points, stamps, and rewards across memberships
3. **Expiration Reminders**: Notify users about expiring memberships
4. **Offline Mode**: Full functionality without internet connection
5. **Wearable Support**: Apple Watch, Wear OS integration
6. **Web Dashboard**: Manage memberships from web browser
7. **Multi-language Support**: Traditional Chinese, Simplified Chinese, English

---

## 📝 Notes

- Start with MVP focusing on core functionality
- Gather user feedback early and iterate
- Consider Hong Kong-specific UI/UX patterns
- Ensure compliance with local regulations
- Build trust through transparency and security

---

**Last Updated**: [Current Date]
**Version**: 1.0.0
**Status**: Planning Phase

