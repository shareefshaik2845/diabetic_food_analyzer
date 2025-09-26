import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_analysis.dart';
import '../utils/constants.dart';

class GeminiService {
  static Future<FoodAnalysis> analyzeFood(String ingredients) async {
    final prompt = '''
You are a diabetic nutritionist AI. Analyze the following food ingredients/nutritional information for a diabetic patient:

"$ingredients"

Analyze based on:
1. Sugar levels
2. Carbohydrates (especially refined carbs)
3. Glycemic index potential
4. Harmful additives for diabetics (corn syrup, maltodextrin, dextrose, etc.)
5. Fiber and protein balance
6. Overall calorie density

Respond ONLY in this exact JSON format:
{
  "safetyLevel": "safe" | "moderation" | "avoid",
  "recommendation": "✅ Safe for diabetic patient" | "⚠️ Consume in moderation" | "❌ Avoid for diabetic patient",
  "explanation": "5-7 lines explanation in simple language",
  "healthierAlternative": "suggest alternative if risky, or null if safe",
  "concerns": ["list of specific concerns found"]
}

Be strict about diabetic safety. Consider high sugar, refined carbs, and harmful additives as major red flags.
    ''';

    try {
  final url = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${Constants.geminiApiKey}';
      
      print('Making request to: $url'); // Debug log
      
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.1,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 2048,
          },
          'safetySettings': [
            {
              'category': 'HARM_CATEGORY_HARASSMENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_HATE_SPEECH',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            }
          ]
        }),
      );

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['candidates'] == null || data['candidates'].isEmpty) {
          throw Exception('No response generated from Gemini API');
        }
        
        final generatedText = data['candidates'][0]['content']['parts'][0]['text'];
        
        // Clean the response to extract JSON
        String cleanedResponse = generatedText.trim();
        
        // Remove markdown code blocks if present
        if (cleanedResponse.contains('```json')) {
          cleanedResponse = cleanedResponse.substring(
            cleanedResponse.indexOf('```json') + 7,
          );
        }
        if (cleanedResponse.contains('```')) {
          cleanedResponse = cleanedResponse.substring(
            0,
            cleanedResponse.lastIndexOf('```')
          );
        }
        
        cleanedResponse = cleanedResponse.trim();
        
        try {
          final analysisJson = jsonDecode(cleanedResponse);
          return FoodAnalysis.fromJson(analysisJson);
        } catch (jsonError) {
          // If JSON parsing fails, create a fallback response
          print('JSON parsing error: $jsonError');
          print('Raw response: $cleanedResponse');
          
          return _createFallbackAnalysis(ingredients, generatedText);
        }
        
      } else {
        final errorBody = response.body;
        print('API Error: ${response.statusCode} - $errorBody');
        throw Exception('Gemini API Error: ${response.statusCode}\n$errorBody');
      }
    } catch (e) {
      print('Service error: $e');
      throw Exception('Failed to analyze food: $e');
    }
  }
  
  static FoodAnalysis _createFallbackAnalysis(String ingredients, String rawResponse) {
    // Simple fallback analysis based on common diabetic concerns
    final lowerIngredients = ingredients.toLowerCase();
    
    bool hasSugar = lowerIngredients.contains('sugar') || 
                   lowerIngredients.contains('glucose') ||
                   lowerIngredients.contains('fructose') ||
                   lowerIngredients.contains('corn syrup') ||
                   lowerIngredients.contains('maltodextrin');
                   
    bool hasRefinedCarbs = lowerIngredients.contains('white flour') ||
                          lowerIngredients.contains('wheat flour') ||
                          lowerIngredients.contains('refined');
    
    List<String> concerns = [];
    FoodSafetyLevel safetyLevel;
    String recommendation;
    String explanation;
    
    if (hasSugar || hasRefinedCarbs) {
      safetyLevel = FoodSafetyLevel.avoid;
      recommendation = "❌ Avoid for diabetic patient";
      explanation = "This food contains ingredients that can cause blood sugar spikes. High sugar content and refined carbohydrates are not suitable for diabetic patients.";
      
      if (hasSugar) concerns.add("Contains sugar or sugar derivatives");
      if (hasRefinedCarbs) concerns.add("Contains refined carbohydrates");
    } else {
      safetyLevel = FoodSafetyLevel.moderation;
      recommendation = "⚠️ Consume in moderation";
      explanation = "Unable to fully analyze all ingredients. Please check nutritional facts and consult with healthcare provider for specific dietary guidance.";
      concerns.add("Analysis incomplete - manual review recommended");
    }
    
    return FoodAnalysis(
      safetyLevel: safetyLevel,
      recommendation: recommendation,
      explanation: explanation,
      healthierAlternative: "Choose foods with whole grains, high fiber, and no added sugars",
      concerns: concerns,
    );
  }
}