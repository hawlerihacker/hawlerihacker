import "package:flutter/material.dart";
import "package:geolocator/geolocator.dart";
import "package:google_maps_flutter/google_maps_flutter.dart";
import "package:buckler_inspector/models/inspection.dart";
import "package:buckler_inspector/services/data_service.dart";
import "package:buckler_inspector/services/gps_service.dart";

class NewInspectionPage extends StatefulWidget {
  const NewInspectionPage({super.key});

  static const routeName = "/new-inspection";

  @override
  State<NewInspectionPage> createState() => _NewInspectionPageState();
}

class _NewInspectionPageState extends State<NewInspectionPage> {
  final _formKey = GlobalKey<FormState>();
  final clientController = TextEditingController();
  final companyController = TextEditingController();
  final locationController = TextEditingController();
  final gpsController = TextEditingController();
  final inspectorController = TextEditingController();
  final pestController = TextEditingController();
  final infestationController = TextEditingController();
  final chemicalController = TextEditingController();
  final treatmentController = TextEditingController();
  final notesController = TextEditingController();
  final List<String> _photoNames = [];
  DateTime? _selectedDate;
  double? _latitude;
  double? _longitude;
  GoogleMapController? _mapController;

  CameraPosition get _initialCameraPosition => const CameraPosition(
        target: LatLng(24.7136, 46.6753),
        zoom: 10,
      );

  Set<Marker> get _markers {
    if (_latitude == null || _longitude == null) {
      return {};
    }
    return {
      Marker(
        markerId: const MarkerId('inspection_location'),
        position: LatLng(_latitude!, _longitude!),
      ),
    };
  }

  @override
  void dispose() {
    clientController.dispose();
    companyController.dispose();
    locationController.dispose();
    gpsController.dispose();
    inspectorController.dispose();
    pestController.dispose();
    infestationController.dispose();
    chemicalController.dispose();
    treatmentController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _fetchGpsLocation() async {
    try {
      final Position position = await GpsService.instance.getCurrentLocation();
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        gpsController.text = '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      });
      await _mapController?.animateCamera(
        CameraUpdate.newLatLng(LatLng(position.latitude, position.longitude)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  void _uploadPhoto() {
    setState(() {
      _photoNames.add('inspection_${DateTime.now().millisecondsSinceEpoch}.jpg');
    });
  }

  void _saveInspection() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final inspection = Inspection(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      clientName: clientController.text.trim(),
      companyName: companyController.text.trim(),
      location: locationController.text.trim(),
      gpsLocation: gpsController.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      inspectionDate: _selectedDate ?? DateTime.now(),
      inspectorName: inspectorController.text.trim(),
      pestType: pestController.text.trim(),
      infestationLevel: infestationController.text.trim(),
      chemicalUsed: chemicalController.text.trim(),
      treatmentMethod: treatmentController.text.trim(),
      notes: notesController.text.trim(),
      photoPaths: _photoNames,
    );

    DataService.instance.addInspection(inspection);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Inspection saved successfully")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Inspection"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(controller: clientController, label: "Client Name", icon: Icons.business),
              const SizedBox(height: 15),
              _buildTextField(controller: companyController, label: "Company Name", icon: Icons.apartment),
              const SizedBox(height: 15),
              _buildTextField(controller: locationController, label: "Location", icon: Icons.location_on),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: _buildTextField(controller: gpsController, label: "GPS Location", icon: Icons.gps_fixed)),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: _fetchGpsLocation,
                    icon: const Icon(Icons.my_location, color: Colors.green),
                    tooltip: 'Get current GPS',
                  ),
                ],
              ),
              const SizedBox(height: 15),
              SizedBox(
                height: 220,
                child: GoogleMap(
                  initialCameraPosition: _initialCameraPosition,
                  markers: _markers,
                  onMapCreated: (controller) => _mapController = controller,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                ),
              ),
              const SizedBox(height: 15),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Inspection Date",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _selectedDate == null
                        ? "Select date"
                        : "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, "0")}-${_selectedDate!.day.toString().padLeft(2, "0")}",
                    style: TextStyle(
                      color: _selectedDate == null ? Colors.grey.shade600 : Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              _buildTextField(controller: inspectorController, label: "Inspector Name", icon: Icons.person),
              const SizedBox(height: 15),
              _buildTextField(controller: pestController, label: "Pest Type", icon: Icons.bug_report),
              const SizedBox(height: 15),
              _buildTextField(controller: infestationController, label: "Infestation Level", icon: Icons.warning),
              const SizedBox(height: 15),
              _buildTextField(controller: chemicalController, label: "Chemical Used", icon: Icons.science),
              const SizedBox(height: 15),
              _buildTextField(controller: treatmentController, label: "Treatment Method", icon: Icons.healing),
              const SizedBox(height: 15),
              TextFormField(
                controller: notesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Notes",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _uploadPhoto,
                      icon: const Icon(Icons.photo_camera),
                      label: const Text("Add Photos"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    ),
                  ),
                ],
              ),
              if (_photoNames.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('Photos added: ${_photoNames.length}'),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveInspection,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text("SAVE INSPECTION"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "Please enter $label";
        }
        return null;
      },
    );
  }
}
