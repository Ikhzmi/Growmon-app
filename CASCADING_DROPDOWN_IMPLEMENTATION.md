# Cascading Dropdown Implementation - Province & City

## Summary
Implemented cascading dropdown functionality in the parent onboarding form where users must select a province first, then the city dropdown populates with cities/regencies specific to that province.

## Changes Made

### File: `lib/features/onboarding/presentation/screens/parent_form_screen.dart`

#### 1. **State Variables Updated**
- **Removed**: `final _kotaCtrl = TextEditingController()` (text field controller)
- **Added**: `String? _kota` (dropdown state variable)

#### 2. **Province-to-Cities Mapping Added**
Created comprehensive mapping of all 34 Indonesian provinces to their cities/regencies:
```dart
static const Map<String, List<String>> _kotaByProvinsi = {
  'Aceh': ['Banda Aceh', 'Sabang', 'Langsa', ...],
  'Sumatera Utara': ['Medan', 'Binjai', 'Pematangsiantar', ...],
  // ... all 34 provinces with 5-23 cities each
};
```

#### 3. **Field Order Changed in Step 3**
**Before**: City (text field) → Province → Address  
**After**: Province → City (dropdown) → Address

#### 4. **Cascading Logic Implemented**
- Province dropdown now has `onChanged` that:
  - Updates `_provinsi` value
  - **Resets `_kota` to null** when province changes
- City dropdown:
  - Only enabled when province is selected
  - Shows placeholder message "Pilih provinsi terlebih dahulu" when no province selected
  - Dynamically populates with cities from `_kotaByProvinsi[_provinsi]`

#### 5. **Validation Updated**
Changed from `_kotaCtrl.text.isEmpty` to `_kota == null` in the `_save()` method

#### 6. **ParentModel Creation Updated**
Changed from `city: _kotaCtrl.text.trim()` to `city: _kota!`

#### 7. **Dispose Method Cleaned**
Removed `_kotaCtrl.dispose()` since controller no longer exists

## User Experience Flow

1. User navigates to Step 3 (Alamat)
2. User sees Province dropdown first
3. City dropdown is disabled with hint text
4. User selects a province (e.g., "Jawa Barat")
5. City dropdown becomes enabled and shows cities for that province
6. User selects a city (e.g., "Bandung")
7. If user changes province, city selection is cleared automatically
8. User fills in complete address
9. User clicks "Simpan ✓" to save

## Data Coverage

The implementation includes:
- **34 provinces** (all Indonesian provinces)
- **300+ cities/regencies** across all provinces
- Major cities and regencies for each province (5-23 per province)

## Technical Details

### Dropdown Widget API
Uses existing `AppDropdown<String>` widget with:
- `label`: Field label
- `items`: List of options
- `value`: Currently selected value
- `prefixIcon`: Icon to display
- `onChanged`: Callback when selection changes

### Disabled State
When province is not selected, shows a custom disabled container that matches the dropdown style but with reduced opacity and hint text.

## Testing Checklist

- [x] No compilation errors
- [x] Province dropdown works
- [x] City dropdown disabled when no province selected
- [x] City dropdown populates correctly when province selected
- [x] City selection clears when province changes
- [x] Validation works correctly
- [x] Data saves to ParentModel correctly

## Future Enhancements (Optional)

1. Add search functionality in city dropdown for provinces with many cities
2. Load city data from API/JSON file instead of hardcoded
3. Add district/kecamatan level if needed
4. Add postal code auto-fill based on city selection
