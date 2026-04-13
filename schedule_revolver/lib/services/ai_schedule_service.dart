import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/task_model.dart';
import '../models/schedule_analysis.dart';

class AiScheduleService extends ChangeNotifier {
  ScheduleAnalysis? _currentAnalysis;
  bool _isLoading = false;
  String? _errorMessage;

  // Note: Keep your API Key secure
  final String _apiKey = '';

  ScheduleAnalysis? get currentAnalysis => _currentAnalysis;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> analyzeSchedule(List<TaskModel> tasks) async {
    if (_apiKey.isEmpty || tasks.isEmpty) {
      _errorMessage = "No tasks to analyze.";
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Corrected model name
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);

      // Convert tasks to a readable format for the AI
      final taskJson = jsonEncode(tasks.map((t) => t.toJson()).toList());

      // 2. Cleaned and improved prompt with 12-hour time instructions
      final prompt = '''
        You are an expert student scheduling assistant in the Philippines. 
        The user has provided the following tasks:
        $taskJson
        
        Your job:
        - Identify overlaps or conflicts in start and end times.
        - Suggest a balanced schedule based on urgency and importance.
        - IMPORTANT: All times in your response MUST be in 12-hour AM/PM format (e.g., 8:30 AM, 2:00 PM).
        
        Provide exactly these 4 sections:
        
        ### Detected Conflicts
        List any scheduling conflicts or state "None" if there are none.
        
        ### Ranked Tasks
        Rank tasks by priority with a brief reason why.
        
        ### Recommended Schedule
        Provide a revised daily timeline. Ensure you use the 12-hour format for all times.
        
        ### Explanation
        A simple explanation of why this schedule works best for the student.
        
        Do not include extra text or markdown formatting outside of these 4 headers.
       ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (response.text != null && response.text!.isNotEmpty) {
        _currentAnalysis = _parseResponse(response.text!);
      } else {
        _errorMessage = "AI returned an empty response.";
      }

    } catch (e) {
      _errorMessage = 'Failed to connect to AI: $e';
      debugPrint("AI ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 3. Fixed the parsing logic to map data to the correct variables
  ScheduleAnalysis _parseResponse(String fullText) {
    String conflicts = "None";
    String rankedTasks = "";
    String recommendedSchedule = "";
    String explanation = "";

    // Split by the '###' marker
    final sections = fullText.split("###");

    for (var section in sections) {
      final trimmed = section.trim();
      if (trimmed.isEmpty) continue;

      if (trimmed.startsWith('Detected Conflicts')) {
        conflicts = trimmed.replaceFirst('Detected Conflicts', '').trim();
      } else if (trimmed.startsWith("Ranked Tasks")) {
        rankedTasks = trimmed.replaceFirst('Ranked Tasks', '').trim();
      } else if (trimmed.startsWith("Recommended Schedule")) {
        recommendedSchedule = trimmed.replaceFirst('Recommended Schedule', '').trim();
      } else if (trimmed.startsWith("Explanation")) {
        explanation = trimmed.replaceFirst('Explanation', '').trim();
      }
    }

    // Fallback if formatting was weird
    if (rankedTasks.isEmpty && recommendedSchedule.isEmpty) {
      explanation = fullText;
    }

    return ScheduleAnalysis(
      conflicts: conflicts,
      rankedTasks: rankedTasks,
      recommendedSchedule: recommendedSchedule,
      explanation: explanation,
    );
  }
}