import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:buckler_inspector/models/company_settings_model.dart';
import 'package:buckler_inspector/services/settings_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  static const routeName = '/settings';

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _appNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _websiteController = TextEditingController();
  final _primaryColorController = TextEditingController();
  final _secondaryColorController = TextEditingController();

  Uint8List? _logoBytes;
  Uint8List? _reportLogoBytes;
  Uint8List? _signatureLogoBytes;
  CompanySettingsModel? _settings;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _appNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _websiteController.dispose();
    _primaryColorController.dispose();
    _secondaryColorController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await SettingsService.instance.getCompanySettings();
    _companyNameController.text = settings.companyName;
    _appNameController.text = settings.appName;
    _phoneController.text = settings.phone;
    _emailController.text = settings.email;
    _addressController.text = settings.address;
    _websiteController.text = settings.website;
    _primaryColorController.text = settings.primaryColor;
    _secondaryColorController.text = settings.secondaryColor;
    setState(() {
      _settings = settings;
    });
  }

  Future<void> _pickImage(ImageSource source, ValueChanged<Uint8List> onPicked) async {
    final file = await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (file == null) {
      return;
    }
    final bytes = await file.readAsBytes();
    onPicked(bytes);
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate() || _settings == null) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final updatedSettings = _settings!.copyWith(
      companyName: _companyNameController.text.trim(),
      appName: _appNameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
      website: _websiteController.text.trim(),
      primaryColor: _primaryColorController.text.trim(),
      secondaryColor: _secondaryColorController.text.trim(),
    );

    await SettingsService.instance.saveCompanySettings(updatedSettings);
    setState(() {
      _settings = updatedSettings;
      _isSaving = false;
    });

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings updated successfully')),
    );
  }

  Widget _buildStatusTile(String title, String subtitle, Color color) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.circle, color: color, size: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: Colors.grey.shade100,
    );
  }

  Widget _buildImagePreview(String title, Uint8List? bytes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey.shade200,
          ),
          child: bytes == null
              ? Center(
                  child: Text(
                    'No image selected',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(bytes, fit: BoxFit.cover, width: double.infinity),
                ),
        ),
      ],
    );
  }

  Widget _buildColorField(String label, TextEditingController controller) {
    return Expanded(
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.green,
      ),
      body: _settings == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    const Text('Company Information', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _companyNameController,
                      decoration: const InputDecoration(
                        labelText: 'Company Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Company name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _appNameController,
                      decoration: const InputDecoration(
                        labelText: 'App Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value == null || value.trim().isEmpty ? 'App name is required' : null,
                    ),
                    const SizedBox(height: 16),
                    const Text('Company Logo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildImagePreview('Logo', _logoBytes),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery, (bytes) => setState(() => _logoBytes = bytes)),
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Upload / Change logo image'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Contact Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Company Phone',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Company Email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!value.contains('@')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                        labelText: 'Company Address',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _websiteController,
                      decoration: const InputDecoration(
                        labelText: 'Company Website',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Branding', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _buildColorField('Primary Color', _primaryColorController),
                        const SizedBox(width: 12),
                        _buildColorField('Secondary Color', _secondaryColorController),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildImagePreview('App Logo', _logoBytes),
                    const SizedBox(height: 12),
                    _buildImagePreview('Report Logo', _reportLogoBytes),
                    const SizedBox(height: 12),
                    _buildImagePreview('Company Signature Image', _signatureLogoBytes),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery, (bytes) => setState(() => _reportLogoBytes = bytes)),
                            icon: const Icon(Icons.photo),
                            label: const Text('Change App / Report Logo'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery, (bytes) => setState(() => _signatureLogoBytes = bytes)),
                            icon: const Icon(Icons.edit, color: Colors.green),
                            label: const Text('Change Signature Image', style: TextStyle(color: Colors.green)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Firebase Status', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _buildStatusTile('Connection Status', 'Ready for Firebase integration', Colors.orange),
                    const SizedBox(height: 8),
                    _buildStatusTile('Database Status', 'Firestore placeholder available', Colors.orange),
                    const SizedBox(height: 8),
                    _buildStatusTile('Storage Status', 'Storage placeholder available', Colors.orange),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveSettings,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: _isSaving
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Save Settings'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
