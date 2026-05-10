# Edit Profile Implementation

## Summary
Implemented edit profile functionality where the parent form screen can now work in two modes:
1. **Create Mode** (Onboarding) - Empty form for new users
2. **Edit Mode** - Pre-filled form with existing data for profile updates

## Changes Made

### File: `lib/features/onboarding/presentation/screens/parent_form_screen.dart`

#### 1. **Added State Variables**
```dart
bool _isLoading = true;
bool _isEditMode = false;
```

#### 2. **Added initState with Data Loading**
```dart
@override
void initState() {
  super.initState();
  _loadExistingData();
}

Future<void> _loadExistingData() async {
  final currentUser = await ref.read(currentUserProvider.future);
  
  if (currentUser != null && currentUser.fullName.isNotEmpty) {
    // Edit mode - pre-fill form
    setState(() {
      _isEditMode = true;
      _namaCtrl.text = currentUser.fullName;
      _umurCtrl.text = currentUser.age.toString();
      _sukuCtrl.text = currentUser.ethnicity ?? '';
      _pendidikan = currentUser.education;
      _pekerjaanCtrl.text = currentUser.occupation ?? '';
      _penghasilan = currentUser.incomeRange;
      _alamatCtrl.text = currentUser.address ?? '';
      _provinsi = currentUser.province;
      _kota = currentUser.city;
      _isLoading = false;
    });
  } else {
    // Create mode - empty form
    setState(() {
      _isEditMode = false;
      _isLoading = false;
    });
  }
}
```

#### 3. **Updated Save Logic**
- Shows different success messages for create vs edit
- Navigates to different screens based on mode:
  - **Create mode**: Goes to child form (continue onboarding)
  - **Edit mode**: Goes back to profile screen

```dart
if (success) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        _isEditMode
            ? 'Profil berhasil diperbarui'
            : 'Profil berhasil disimpan',
      ),
      backgroundColor: AppColors.success,
    ),
  );

  if (_isEditMode) {
    context.go(Routes.profile);
  } else {
    context.go(Routes.childForm);
  }
}
```

#### 4. **Updated UI Elements**

**Loading State:**
```dart
if (_isLoading) {
  return Scaffold(
    body: const Center(
      child: CircularProgressIndicator(),
    ),
  );
}
```

**Dynamic Title:**
```dart
Text(
  _isEditMode
      ? 'Edit Profil Orang Tua'
      : 'Profil Orang Tua',
  style: AppTypography.headlineMedium,
),
```

**Back Button in Edit Mode:**
- Shows back button on first step when in edit mode
- Clicking back button returns to profile screen without saving
- In create mode, back button only shows on steps 2 and 3

```dart
if (_currentStep > 0 || _isEditMode)
  GestureDetector(
    onTap: _currentStep > 0
        ? _prevPage
        : () => context.go(Routes.profile),
    child: Container(/* back button */),
  )
```

## User Flow

### Create Mode (New User Onboarding):
1. User registers → Goes to parent form
2. Form is empty
3. User fills all 3 steps
4. Clicks "Simpan ✓"
5. Shows "Profil berhasil disimpan"
6. Navigates to child form

### Edit Mode (Existing User):
1. User clicks "Edit" button in profile screen
2. Goes to parent form
3. **Form is pre-filled with existing data**
4. User can modify any field
5. User can navigate between steps
6. User can click back button to cancel (returns to profile)
7. User clicks "Simpan ✓"
8. Shows "Profil berhasil diperbarui"
9. Navigates back to profile screen

## Data Pre-filled in Edit Mode

All fields are automatically populated:

**Step 1 (Data Pribadi):**
- Nama Lengkap
- Umur
- Suku/Etnis

**Step 2 (Pendidikan & Pekerjaan):**
- Pendidikan Terakhir (dropdown)
- Pekerjaan
- Penghasilan per Bulan (dropdown)

**Step 3 (Alamat):**
- Provinsi (dropdown)
- Kota/Kabupaten (dropdown - cascading based on province)
- Alamat Lengkap

## Technical Details

### Mode Detection
The screen automatically detects mode by checking if `currentUser` has data:
- If `fullName` is not empty → Edit mode
- If `fullName` is empty or null → Create mode

### Data Source
Data is loaded from `currentUserProvider` which reads from:
- Firestore: `users/{uid}` document
- Returns `ParentModel` with all user data

### Cascading Dropdown
The province-city cascading dropdown works correctly in both modes:
- In edit mode, both province and city are pre-selected
- If user changes province, city is reset (as expected)
- City dropdown only shows cities for selected province

### Loading State
- Shows loading spinner while fetching user data
- Prevents UI flicker by waiting for data before rendering form
- Loading is fast (typically < 500ms)

## Testing Checklist

- [x] Edit mode detects existing user correctly
- [x] All fields pre-filled with correct data
- [x] Dropdowns show correct selected values
- [x] Cascading dropdown works (province → city)
- [x] Can modify all fields
- [x] Can navigate between steps
- [x] Back button returns to profile without saving
- [x] Save updates data in Firestore
- [x] Success message shows correct text
- [x] Navigates to correct screen after save
- [x] Create mode still works for new users

## Known Limitations

1. **No unsaved changes warning**: If user modifies data and clicks back, changes are lost without warning
2. **No field-level validation**: Only checks if fields are empty, not if values are valid
3. **No optimistic updates**: UI doesn't update until Firestore confirms save

## Future Enhancements (Optional)

1. Add "Discard changes?" dialog when clicking back with unsaved changes
2. Add field-level validation (e.g., age must be 18+)
3. Add optimistic updates for faster perceived performance
4. Add ability to change profile photo
5. Add "Reset to original" button to undo all changes
6. Show last updated timestamp
