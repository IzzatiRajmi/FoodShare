import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';
import '../models/campus_location.dart';
import '../l10n/l10n_helpers.dart';
import '../services/cloudinary_service.dart';
import '../services/notification_service.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  String _category = 'Free Food';
  CampusLocation _selectedLocation = otherLocation;
  double? _gpsLat;
  double? _gpsLng;
  bool _gettingLocation = false;
  String _expiryOption = '2 hours';
  File? _imageFile;
  DateTime? _customExpiry;
  bool _isLoading = false;
  String? _errorMessage;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

    Future<void> _pickCustomExpiry() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final initial =
        (_customExpiry != null && !_customExpiry!.isBefore(today))
            ? _customExpiry!
            : now;

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(Duration(days: 7)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _customExpiry ?? now.add(Duration(hours: 1)),
      ),
    );
    if (time == null) return;

    setState(() {
      _customExpiry = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  String _formatDateTime(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}  $hh:$min';
  }

  Timestamp _calculateExpiry() {
    final now = DateTime.now();
    switch (_expiryOption) {
      case '2 hours':
        return Timestamp.fromDate(now.add(Duration(hours: 2)));
      case '4 hours':
        return Timestamp.fromDate(now.add(Duration(hours: 4)));
      case 'End of today':
        return Timestamp.fromDate(
          DateTime(now.year, now.month, now.day, 23, 59),
        );
            case 'Custom':
        return Timestamp.fromDate(
          _customExpiry ?? now.add(Duration(hours: 6)),
        );
      default:
        return Timestamp.fromDate(now.add(Duration(hours: 2)));
    }
  }

  // A preset place with coordinates wins; otherwise use the GPS pin if taken.
  double? get _pinLat =>
      _selectedLocation.hasCoordinates ? _selectedLocation.lat : _gpsLat;
  double? get _pinLng =>
      _selectedLocation.hasCoordinates ? _selectedLocation.lng : _gpsLng;

  void _showLocationMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _useCurrentLocation() async {
    final t = AppLocalizations.of(context)!;
    setState(() => _gettingLocation = true);

    try {
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        _showLocationMessage(t.errLocationOff);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showLocationMessage(t.errLocationDenied);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      if (!mounted) return;
      setState(() {
        _gpsLat = position.latitude;
        _gpsLng = position.longitude;
      });
    } catch (e) {
      _showLocationMessage(t.errLocationFailed);
    } finally {
      if (mounted) setState(() => _gettingLocation = false);
    }
  }

  String _buildLocationText() {
    final note = _locationController.text.trim();
    if (_selectedLocation == otherLocation) return note;
    if (note.isEmpty) return _selectedLocation.name;
    return '${_selectedLocation.name} - $note';
  }

  Future<void> _handleSubmit() async {
    final t = AppLocalizations.of(context)!;

    if (_titleController.text.trim().isEmpty ||
        (_selectedLocation == otherLocation &&
            _locationController.text.trim().isEmpty)) {
      setState(() {
        _errorMessage = t.errTitleLocation;
      });
      return;
    }

    double price = 0;
    if (_category == 'Discount Food') {
      final parsed = double.tryParse(_priceController.text.trim());
      if (parsed == null || parsed <= 0) {
        setState(() {
          _errorMessage = t.errPriceRequired;
        });
        return;
      }
      price = parsed;
    }

        if (_expiryOption == 'Custom') {
      if (_customExpiry == null) {
        setState(() {
          _errorMessage = t.errCustomExpiryRequired;
        });
        return;
      }
      if (!_customExpiry!.isAfter(DateTime.now().add(Duration(minutes: 10)))) {
        setState(() {
          _errorMessage = t.errCustomExpiryPast;
        });
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      String imageUrl = '';
      if (_imageFile != null) {
        final uploadedUrl = await CloudinaryService.uploadImage(_imageFile!);
        if (uploadedUrl == null) {
          if (mounted) {
            setState(() {
              _isLoading = false;
              _errorMessage = t.errImageUpload;
            });
          }
          return;
        }
        imageUrl = uploadedUrl;
      }

      final ref = await FirebaseFirestore.instance.collection('posts').add({
        'title': _titleController.text.trim(),
        'category': _category,
        'status': 'Available',
        'location': _buildLocationText(),
        if (_pinLat != null && _pinLng != null) 'latitude': _pinLat!,
        if (_pinLat != null && _pinLng != null) 'longitude': _pinLng!,
        'imageUrl': imageUrl,
        'postedBy': FirebaseAuth.instance.currentUser?.uid ?? '',
        'expiryTime': _calculateExpiry(),
        'createdAt': FieldValue.serverTimestamp(),
        'reportCount': 0,
        'price': price,
        'isHidden': false,
      });

    NotificationService.announcePost(ref.id);

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = t.errUnknown;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(t.shareFood),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(_imageFile!, fit: BoxFit.cover),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              size: 36, color: Colors.green),
                          SizedBox(height: 8),
                          Text(t.addPhoto,
                              style: TextStyle(color: Colors.green[700])),
                        ],
                      ),
              ),
            ),
            SizedBox(height: 20),

            Text(t.labelCategory,
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Row(
              children: [
                _categoryChip('Free Food'),
                SizedBox(width: 12),
                _categoryChip('Discount Food'),
              ],
            ),
            SizedBox(height: 20),

            if (_category == 'Discount Food') ...[
              Text(t.labelPrice,
                  style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: t.priceHint,
                  prefixText: "RM ",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],

            Text(t.labelTitle, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: t.titleHint,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: 20),

            Text(t.pickupLocation,
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            DropdownButtonFormField<CampusLocation>(
              value: _selectedLocation,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: [
                ...campusLocations.map(
                  (place) => DropdownMenuItem<CampusLocation>(
                    value: place,
                    child: Text(place.name),
                  ),
                ),
                DropdownMenuItem<CampusLocation>(
                  value: otherLocation,
                  child: Text(t.locationOther),
                ),
              ],
              onChanged: (place) {
                if (place != null) setState(() => _selectedLocation = place);
              },
            ),
            SizedBox(height: 10),
            TextField(
              controller: _locationController,
              decoration: InputDecoration(
                hintText: _selectedLocation == otherLocation
                    ? t.locationHint
                    : t.locationNoteHint,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (!_selectedLocation.hasCoordinates) ...[
              SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _gettingLocation ? null : _useCurrentLocation,
                icon: _gettingLocation
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(_gpsLat == null
                        ? Icons.my_location
                        : Icons.check_circle_outline),
                label: Text(
                    _gpsLat == null ? t.useMyLocation : t.locationPinned),
              ),
              SizedBox(height: 4),
              Text(
                t.gpsPrivacyNote,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            SizedBox(height: 20),

            Text(t.labelExpiry, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: ['2 hours', '4 hours', 'End of today', 'Custom']
                  .map((option) => _expiryChip(option))
                  .toList(),
            ),
                        if (_expiryOption == 'Custom') ...[
              SizedBox(height: 12),
              InkWell(
                onTap: _pickCustomExpiry,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.event, color: Colors.green),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _customExpiry == null
                              ? t.pickDateTime
                              : _formatDateTime(_customExpiry!),
                        ),
                      ),
                      Icon(Icons.edit_outlined, size: 18, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            ],
            SizedBox(height: 24),

            if (_errorMessage != null)
              Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red[700]),
                  textAlign: TextAlign.center,
                ),
              ),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isLoading ? null : _handleSubmit,
                child: _isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        t.postButton,
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(String value) {
    final t = AppLocalizations.of(context)!;
    final isSelected = _category == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _category = value),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.green : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? Colors.green : Colors.grey[300]!,
            ),
          ),
          child: Text(
            t.categoryLabel(value),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _expiryChip(String value) {
    final t = AppLocalizations.of(context)!;
    final isSelected = _expiryOption == value;
    return GestureDetector(
    onTap: () {
    setState(() => _expiryOption = value);
    if (value == 'Custom') _pickCustomExpiry();
    },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey[300]!,
          ),
        ),
        child: Text(
          t.expiryOptionLabel(value),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}