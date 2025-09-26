import 'package:flutter/material.dart';
import '../models/food_analysis.dart';
import '../utils/constants.dart';

class ResultCard extends StatelessWidget {
  final FoodAnalysis analysis;

  ResultCard({required this.analysis});

  Color _getSafetyColor() {
    switch (analysis.safetyLevel) {
      case FoodSafetyLevel.safe:
        return Constants.safeColor;
      case FoodSafetyLevel.moderation:
        return Constants.moderationColor;
      case FoodSafetyLevel.avoid:
        return Constants.dangerColor;
    }
  }

  IconData _getSafetyIcon() {
    switch (analysis.safetyLevel) {
      case FoodSafetyLevel.safe:
        return Icons.check_circle;
      case FoodSafetyLevel.moderation:
        return Icons.warning;
      case FoodSafetyLevel.avoid:
        return Icons.dangerous;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Safety Status
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getSafetyColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _getSafetyColor(), width: 2),
              ),
              child: Row(
                children: [
                  Icon(
                    _getSafetyIcon(),
                    color: _getSafetyColor(),
                    size: 32,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      analysis.recommendation,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getSafetyColor(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 20),
            
            // Explanation
            Text(
              'Analysis:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Constants.primaryColor,
              ),
            ),
            SizedBox(height: 8),
            Text(
              analysis.explanation,
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
            
            // Concerns
            if (analysis.concerns.isNotEmpty) ...[
              SizedBox(height: 16),
              Text(
                'Concerns Found:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Constants.dangerColor,
                ),
              ),
              SizedBox(height: 8),
              ...analysis.concerns.map((concern) => Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: TextStyle(color: Constants.dangerColor)),
                    Expanded(child: Text(concern, style: TextStyle(fontSize: 14))),
                  ],
                ),
              )),
            ],
            
            // Healthier Alternative
            if (analysis.healthierAlternative != null) ...[
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Constants.safeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Constants.safeColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, color: Constants.safeColor, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Healthier Alternative:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Constants.safeColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      analysis.healthierAlternative!,
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}