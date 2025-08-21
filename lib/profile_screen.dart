import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // For Firebase Firestore
import 'package:intl/intl.dart'; // For date formatting
import 'package:image_picker/image_picker.dart'; // For image picker
import 'dart:io'; // For file handling

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String? firstName, lastName, email, gender, mobileNumber, profilePhotoUrl;
  int? age;
  DateTime? dateOfBirth; // Renamed field for Date of Birth
  File? profilePhoto; // For storing the selected profile photo

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = _auth.currentUser;

    if (user != null) {
      try {
        final userData = await _firestore.collection('users').doc(user.uid).get();

        setState(() {
          firstName = userData['firstName'];
          lastName = userData['lastName'];
          dateOfBirth = (userData['dateOfBirth'] as Timestamp?)?.toDate();
          gender = userData['gender'];
          email = userData['email'] ?? user.email;
          mobileNumber = userData['mobileNumber'];
          profilePhotoUrl = userData['profilePhotoUrl'];
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error loading user data')),
        );
      }
    }
  }

  Future<void> _saveUserData() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();
    final user = _auth.currentUser;

    if (user != null) {
      try {
        // If a new profile photo is selected, upload it to Firebase Storage (optional)
        String? photoUrl;
        if (profilePhoto != null) {
          // You can upload the image to Firebase Storage and get the URL.
          // For now, we'll just store the image URL or path (add your upload logic here)
          photoUrl = "profile-photo-url"; // Replace this with the actual photo URL
        }

        await _firestore.collection('users').doc(user.uid).set({
          'firstName': firstName,
          'lastName': lastName,
          'age': age,
          'dateOfBirth': dateOfBirth,
          'gender': gender,
          'email': email,
          'mobileNumber': mobileNumber,
          'profilePhotoUrl': photoUrl,
        }, SetOptions(merge: true));

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error saving user data')),
        );
      }
    }
  }

  Future<void> _pickProfilePhoto() async {
    final ImagePicker picker = ImagePicker();

    // Show the bottom sheet with options
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Use Camera'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? pickedFile = await picker.pickImage(source: ImageSource.camera);
                  if (pickedFile != null) {
                    setState(() {
                      profilePhoto = File(pickedFile.path);
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text('Upload from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) {
                    setState(() {
                      profilePhoto = File(pickedFile.path);
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.blue.shade900,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Profile photo
              GestureDetector(
                onTap: _pickProfilePhoto,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: profilePhoto != null
                      ? FileImage(profilePhoto!)
                      : profilePhotoUrl != null
                          ? NetworkImage(profilePhotoUrl!)
                          : null,
                  child: profilePhoto == null && profilePhotoUrl == null
                      ? const Icon(Icons.camera_alt, color: Colors.white, size: 30)
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // First Name
              _buildTextField(
                label: 'First Name',
                initialValue: firstName,
                onSaved: (value) => firstName = value,
              ),
              const SizedBox(height: 16),

              // Last Name
              _buildTextField(
                label: 'Last Name',
                initialValue: lastName,
                onSaved: (value) => lastName = value,
              ),
              const SizedBox(height: 16),

              // Age (manual input)
              _buildTextField(
                label: 'Age',
                initialValue: age?.toString(),
                keyboardType: TextInputType.number,
                onSaved: (value) => age = int.tryParse(value ?? ''),
              ),
              const SizedBox(height: 16),

              // Date of Birth
              _buildDateField(
                label: 'Date of Birth',
                selectedDate: dateOfBirth,
                onDateSelected: (date) => dateOfBirth = date,
              ),
              const SizedBox(height: 16),

              // Gender Dropdown
              _buildDropdownField(
                label: 'Gender',
                value: gender,
                items: ['Male', 'Female', 'Other'],
                onChanged: (value) => setState(() {
                  gender = value;
                }),
              ),
              const SizedBox(height: 16),

              // Email
              _buildTextField(
                label: 'Email',
                initialValue: email,
                onSaved: (value) => email = value,
              ),
              const SizedBox(height: 16),

              // Mobile Number
              _buildTextField(
                label: 'Mobile Number',
                initialValue: mobileNumber,
                keyboardType: TextInputType.phone,
                onSaved: (value) => mobileNumber = value,
              ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: _saveUserData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                ),
                child: const Text(
                  'Save Profile',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String? initialValue,
    TextInputType keyboardType = TextInputType.text,
    required Function(String?) onSaved,
  }) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onSaved: onSaved,
    );
  }

  Widget _buildDateField({
    required String label,
    DateTime? selectedDate,
    required Function(DateTime) onDateSelected,
  }) {
    return GestureDetector(
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (pickedDate != null) {
          onDateSelected(pickedDate);
        }
      },
      child: AbsorbPointer(
        child: TextFormField(
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          controller: TextEditingController(
            text: selectedDate != null
                ? DateFormat.yMMMd().format(selectedDate)
                : '',
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
