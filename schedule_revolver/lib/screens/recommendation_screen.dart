import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ai_schedule_service.dart';

class RecommendationScreen extends StatelessWidget {
  const RecommendationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final aiService = Provider.of<AiScheduleService>(context);
    final analysis = aiService.currentAnalysis;

    // Handle case where no analysis exists
    if (analysis == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("AI Recommendation")),
        body: const Center(child: Text('No Data available. Please run the AI Resolver first.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Schedule Recommendation"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. Detected Conflicts
            _buildSection(context, 'Detected Conflicts', analysis.conflicts,
                Colors.red.shade100, Icons.warning_amber_rounded),

            const SizedBox(height: 16),

            // 2. Ranked Tasks - FIXED: Changed from analysis.conflicts to analysis.rankedTasks
            _buildSection(context, 'Ranked Tasks', analysis.rankedTasks,
                Colors.blue.shade100, Icons.format_list_numbered),

            const SizedBox(height: 16),

            // 3. Recommended Schedule
            _buildSection(context, 'Recommended Schedule', analysis.recommendedSchedule,
                Colors.green.shade100, Icons.calendar_today),

            const SizedBox(height: 16),

            // 4. Explanation
            _buildSection(context, 'Explanation', analysis.explanation,
                Colors.orange.shade100, Icons.light_outlined),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content, Color bgColor, IconData icon) {
    return Card(
      color: bgColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 28, color: Colors.black87),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              ],
            ),
            const Divider(color: Colors.black26),
            const SizedBox(height: 8),
            Text(
              content.isEmpty ? "No data found for this section." : content,
              style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}