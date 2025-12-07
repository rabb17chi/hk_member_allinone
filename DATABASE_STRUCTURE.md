# Database Structure Documentation

## Overview

The app uses **Hive** (a lightweight, fast NoSQL database) for local storage of membership cards. Hive is perfect for this use case as it's:
- Fast and efficient
- No external dependencies
- Works offline
- Easy to use

## Data Model

### MembershipCard Model

Located in: `lib/models/membership_card.dart`

**Fields:**
- `id` (String): Unique identifier for the membership card
- `appName` (String): Name of the membership app (e.g., "The Point", "yuu", "MoneyBack")
- `qrCodeData` (String): The QR code data extracted from the image
- `classification` (String): Category/type of membership (e.g., "Mall & Shopping", "Dining & Food")
- `qrCodeImagePath` (String?): Optional path to the original QR code image file
- `createdAt` (DateTime): When the membership was added
- `updatedAt` (DateTime): When the membership was last updated

## Default Data

### App Classifications

Located in: `lib/utils/app_classifications.dart`

**Available Categories:**
- Mall & Shopping
- Dining & Food
- Fashion & Dressing
- Supermarket
- Convenience Store
- Pharmacy & Health
- Entertainment
- Transport
- Other

### Default Hong Kong Membership Apps

Located in: `lib/utils/default_apps.dart`

**Pre-configured apps with default classifications:**

#### Mall & Shopping (20+ apps)
- The Point
- MoneyBack
- yuu
- Harbour City
- Times Square
- APM
- Festival Walk
- IFC Mall
- Landmark
- Pacific Place
- Elements
- Citygate Outlets
- K11
- Langham Place
- MegaBox
- New Town Plaza
- Telford Plaza
- Tuen Mun Town Plaza
- YOHO Mall
- D2 Place

#### Supermarket (10+ apps)
- ParknShop
- Wellcome
- Market Place
- Fusion
- Taste
- 3hreesixty
- AEON
- Don Don Donki
- City'super
- Great

#### Convenience Stores
- 7-Eleven
- Circle K
- OK便利店

#### Dining & Food (15+ apps)
- OpenRice
- Deliveroo
- Foodpanda
- KFC
- McDonald's
- Pizza Hut
- Starbucks
- Pacific Coffee
- Chatime
- Gong Cha
- KOI Thé
- Tiger Sugar
- Genki Sushi
- Sushi Express
- Pepper Lunch
- Yoshinoya
- Ajisen Ramen

#### Fashion & Dressing (10+ apps)
- UNIQLO
- H&M
- ZARA
- GAP
- Mango
- COS
- MUJI
- I.T
- Lane Crawford
- DFS

#### Pharmacy & Health
- Watsons
- Mannings
- Guardian
- Sasa
- Bonjour

#### Entertainment
- UA Cinemas
- Broadway Cinemas
- MCL Cinemas
- AMC Cinemas
- Cinema City

#### Transport
- MTR
- Octopus
- Citybus
- KMB
- New World First Bus

## Usage

### Service: MembershipService

Located in: `lib/services/membership_service.dart`

**Key Methods:**

```dart
// Initialize (called in main.dart)
await MembershipService.init();

// Add a new membership
await MembershipService.addMembership(
  appName: 'The Point',
  qrCodeData: 'QR_CODE_DATA_HERE',
  classification: 'Mall & Shopping', // Optional, will auto-detect if not provided
  qrCodeImagePath: '/path/to/image.jpg', // Optional
);

// Get all memberships
List<MembershipCard> allCards = MembershipService.getAllMemberships();

// Get membership by ID
MembershipCard? card = MembershipService.getMembershipById('123456');

// Update membership
await MembershipService.updateMembership(updatedCard);

// Delete membership
await MembershipService.deleteMembership('123456');

// Get memberships by classification
List<MembershipCard> shoppingCards = 
    MembershipService.getMembershipsByClassification('Mall & Shopping');

// Search memberships
List<MembershipCard> results = 
    MembershipService.searchMemberships('The Point');

// Get count
int count = MembershipService.getMembershipCount();
```

### Auto-Classification

When adding a membership, if you don't specify a classification, the system will automatically assign one based on the app name using `DefaultApps.getClassificationForApp()`.

**Example:**
```dart
// This will automatically classify as "Mall & Shopping"
await MembershipService.addMembership(
  appName: 'The Point',
  qrCodeData: 'QR_CODE_DATA',
);
```

### Searching Default Apps

```dart
// Get all default app names
List<String> allApps = DefaultApps.allAppNames;

// Search apps by name
List<String> results = DefaultApps.searchApps('Point');
// Returns: ['The Point']

// Get classification for an app
String classification = DefaultApps.getClassificationForApp('The Point');
// Returns: 'Mall & Shopping'
```

## Adding New Default Apps

To add more default apps, edit `lib/utils/default_apps.dart`:

```dart
static Map<String, String> get defaultAppClassifications => {
  // Add your new app here
  'New App Name': AppClassifications.mallShopping,
  // ... existing apps
};
```

## Storage Location

Hive stores data locally on the device:
- **Android**: `/data/data/com.example.hk_member_allinone/app_flutter/`
- **iOS**: App's Documents directory

The data is encrypted and stored in binary format for performance.

## Notes

- All data is stored locally on the device
- No cloud sync by default (can be added later)
- Data persists across app restarts
- The database is automatically initialized when the app starts
- Membership cards are stored in a Hive Box named `membership_cards`

