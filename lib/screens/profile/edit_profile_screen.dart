import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // 1. Controllers to hold and grab the text from the input boxes
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _positionController = TextEditingController();
  final _districtController = TextEditingController();
  final _footController = TextEditingController(); // Added from your second snippet

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserData();
  }

  // Fetch existing data to pre-fill the TextFields
  Future<void> _loadCurrentUserData() async {
    setState(() => _isLoading = true);
    try {
      final String uid = FirebaseAuth.instance.currentUser!.uid;
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        setState(() {
          _nameController.text = data['name'] ?? '';
          _ageController.text = data['age'] ?? '';
          _positionController.text = data['position'] ?? '';
          _districtController.text = data['district'] ?? '';
          _footController.text = data['preferredFoot'] ?? '';
        });
      }
    } catch (e) {
      debugPrint("Error loading user data: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 2. The function that sends the updated data to Firestore
  Future<void> _updateUserData() async {
    // Basic Validation
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final String uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'name': _nameController.text.trim(),
        'age': _ageController.text.trim(),
        'position': _positionController.text.trim(),
        'district': _districtController.text.trim(),
        'preferredFoot': _footController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile Updated Successfully!')),
        );
        Navigator.pop(context); // Return to ProfileScreen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Edit Profile'),
        actions: [
          if (!_isLoading)
            IconButton(
              icon: const Icon(Icons.check, color: Color(0xFF00E676)),
              onPressed: _updateUserData,
            )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00E676)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Profile Photo Placeholder (Logic for ImagePicker can be added here)
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey,
                    child: Icon(Icons.camera_alt, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 30),

                  // Name Input
                  _buildTextField(_nameController, 'Full Name', Icons.person),
                  const SizedBox(height: 20),

                  // Age Input
                  _buildTextField(_ageController, 'Age', Icons.calendar_today, isNumber: true),
                  const SizedBox(height: 20),

                  // Position Input
                  _buildTextField(_positionController, 'Position (e.g. Striker)', Icons.sports_soccer),
                  const SizedBox(height: 20),

                  // Preferred Foot Input
                  _buildTextField(_footController, 'Preferred Foot', Icons.directions_run),
                  const SizedBox(height: 20),

                  // District Input
                  _buildTextField(_districtController, 'District / Location', Icons.location_on),
                  
                  const SizedBox(height: 40),

                  // Large Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E676),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: _updateUserData,
                      child: const Text(
                        'SAVE PROFILE', 
                        style: TextStyle(fontWeight: FontWeight.bold)
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // Helper widget to keep the UI consistent and clean
  Widget _buildTextField(
    TextEditingController controller, 
    String label, 
    IconData icon, 
    {bool isNumber = false}
  ) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: Colors.grey),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFF00E676)),
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        fillColor: Colors.grey[900],
      ),
    );
  }

  @override
  void dispose() {
    // Clean up controllers when the screen is removed
    _nameController.dispose();
    _ageController.dispose();
    _positionController.dispose();
    _districtController.dispose();
    _footController.dispose();
    super.dispose();
  }
}