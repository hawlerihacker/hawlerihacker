import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:buckler_inspector/models/ai_message.dart';
import 'package:buckler_inspector/models/pest_analysis.dart';
import 'package:buckler_inspector/services/ai_service.dart';
import 'package:buckler_inspector/services/gemini_service.dart';

class AiAssistantPage extends StatefulWidget {
  const AiAssistantPage({super.key});

  static const routeName = '/ai-assistant';

  @override
  State<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends State<AiAssistantPage> {
  final TextEditingController _promptController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final List<AiMessage> _messages = [];
  Uint8List? _selectedPhotoBytes;
  PestAnalysis? _analysis;
  bool _isSubmitting = false;
  bool _isAnalyzing = false;

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _sendPrompt() async {
    if (_promptController.text.trim().isEmpty) {
      return;
    }

    final userText = _promptController.text.trim();
    setState(() {
      _messages.add(AiMessage(text: userText, isUser: true));
      _promptController.clear();
      _isSubmitting = true;
    });

    try {
      final assistantText = await AiService.instance.getAssistantResponse(userText);
      setState(() {
        _messages.add(AiMessage(text: assistantText, isUser: false));
      });
    } catch (error) {
      setState(() {
        _messages.add(AiMessage(
          text: 'Unable to process the request right now. ${error.toString()}',
          isUser: false,
        ));
      });
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<void> _pickPhoto() async {
    final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile == null) {
      return;
    }

    final pickedBytes = await pickedFile.readAsBytes();
    setState(() {
      _selectedPhotoBytes = pickedBytes;
      _analysis = null;
    });
  }

  Future<void> _analyzePhoto() async {
    if (_selectedPhotoBytes == null) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysis = null;
    });

    try {
      final result = await GeminiService.instance.analyzePestImage(_selectedPhotoBytes!);
      final analysis = GeminiService.instance.getPestRecommendation(result);
      setState(() {
        _analysis = analysis;
      });
    } catch (error) {
      setState(() {
        _analysis = PestAnalysis(
          pestName: 'Unknown',
          riskLevel: 'Medium',
          recommendedTreatment: 'Review the site and capture a clearer image.',
          followUpAction: 'Retry analysis with a better photo or add photo notes.',
          summary: 'The image analysis failed: ${error.toString()}',
        );
      });
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  const Text(
                    'Ask the AI about pest control, chemicals, or site risk assessment.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text('Chat helper', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 260,
                            child: _messages.isEmpty
                                ? const Center(child: Text('Type a question to start the assistant.'))
                                : ListView.builder(
                                    itemCount: _messages.length,
                                    itemBuilder: (context, index) {
                                      final message = _messages[index];
                                      return Align(
                                        alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(vertical: 6),
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: message.isUser ? Colors.green.shade100 : Colors.grey.shade200,
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Text(message.text),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promptController,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: (_) => _sendPrompt(),
                                  decoration: const InputDecoration(
                                    labelText: 'Ask a pest control question',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _isSubmitting
                                  ? const SizedBox(height: 52, width: 52, child: Center(child: CircularProgressIndicator()))
                                  : IconButton(
                                      onPressed: _sendPrompt,
                                      icon: const Icon(Icons.send, color: Colors.green),
                                      tooltip: 'Send question',
                                    ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('AI Inspection Assistant', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          Text(
                            'Upload a site photo and let the AI suggest a pest name, risk level, treatment and follow-up action.',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _pickPhoto,
                                  icon: const Icon(Icons.photo_library),
                                  label: const Text('Upload Photo'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                ),
                              ),
                              const SizedBox(width: 12),
                              if (_selectedPhotoBytes != null)
                                OutlinedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _selectedPhotoBytes = null;
                                      _analysis = null;
                                    });
                                  },
                                  icon: const Icon(Icons.remove_circle_outline, color: Colors.green),
                                  label: const Text('Remove Image'),
                                ),
                            ],
                          ),
                          if (_selectedPhotoBytes != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(maxHeight: 250),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: Colors.grey.shade200,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.memory(
                                  _selectedPhotoBytes!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Selected image preview', style: TextStyle(fontWeight: FontWeight.bold)),
                                TextButton.icon(
                                  onPressed: _pickPhoto,
                                  icon: const Icon(Icons.swap_horiz, color: Colors.green),
                                  label: const Text('Replace Image', style: TextStyle(color: Colors.green)),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _selectedPhotoBytes == null || _isAnalyzing ? null : _analyzePhoto,
                            icon: const Icon(Icons.analytics),
                            label: const Text('Analyze Image'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          ),
                          if (_isAnalyzing) ...[
                            const SizedBox(height: 12),
                            const LinearProgressIndicator(),
                          ],
                          if (_analysis != null) ...[
                            const SizedBox(height: 16),
                            _buildAnalysisField('Pest', _analysis!.pestName),
                            _buildAnalysisField('Risk level', _analysis!.riskLevel),
                            _buildAnalysisField('Treatment', _analysis!.recommendedTreatment),
                            _buildAnalysisField('Follow-up', _analysis!.followUpAction),
                            const SizedBox(height: 10),
                            Text(_analysis!.summary, style: const TextStyle(color: Colors.black87)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
