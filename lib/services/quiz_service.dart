import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuizService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Store quiz results
  static Future<void> storeQuizResult({
    required String mode,
    required List<int?> answers,
    required double percentage,
    required String result,
    required List<Map<String, dynamic>> questions,
    String? userAge,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      // Use displayName set at signup; fallback to email
      String userName = 'User';
      if (user.displayName != null && user.displayName!.isNotEmpty) {
        userName = user.displayName!;
      } else if (user.email != null) {
        userName = user.email!;
      }

      final quizData = {
        'mode': mode,
        'answers': answers,
        'percentage': percentage,
        'result': result,
        'questions': questions,
        'userAge': userAge,
        'userName': userName,
        'timestamp': FieldValue.serverTimestamp(),
        'clientTimestamp': DateTime.now().millisecondsSinceEpoch,
        'userId': user.uid,
      };

      await _firestore
          .collection('quiz_results')
          .doc(user.uid)
          .collection('results')
          .add(quizData);
    } catch (e) {
      // Swallow in production; callers show user feedback
    }
  }

  // Get all quiz results for current user
  static Future<List<Map<String, dynamic>>> getQuizResults() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return [];

      final querySnapshot = await _firestore
          .collection('quiz_results')
          .doc(user.uid)
          .collection('results')
          .orderBy('clientTimestamp', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          ...data,
          'timestamp': data['timestamp']?.toDate() ??
              (data['clientTimestamp'] != null
                  ? DateTime.fromMillisecondsSinceEpoch(data['clientTimestamp'])
                  : null),
        };
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Get latest quiz result
  static Future<Map<String, dynamic>?> getLatestQuizResult() async {
    try {
      final results = await getQuizResults();
      if (results.isNotEmpty) {
        return results.first;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Calculate quiz percentage and result
  static Map<String, dynamic> calculateQuizResult(
    List<int?> answers,
    List<Map<String, dynamic>> questions,
  ) {
    // Per-question scoring (Q1..Q12) mapping to risk points (mostly 0..3, some max 2)
    // Index-based (0..11). If fewer answers, missing are treated as 0.
    final List<Map<int, int>> scoreMaps = [
      // Q1 Tinnitus: Never=0, Rarely=1, Often=2, Always=3
      {0: 0, 1: 1, 2: 2, 3: 3},
      // Q2 Loud exposure: Never=0, Occasionally=1, Frequently=2, Daily=3
      {0: 0, 1: 1, 2: 2, 3: 3},
      // Q3 Ear surgery/trauma: No=0, Minor=1, Major=3 (index 2 => 3)
      {0: 0, 1: 1, 2: 3},
      // Q4 Ototoxic meds: No=0, Unsure=1, Yes=3 (index 2 => 3)
      {0: 0, 1: 1, 2: 3},
      // Q5 Dizziness/fullness: Never=0, Occasionally=1, Frequently=2
      {0: 0, 1: 1, 2: 2},
      // Q6 Family history: No=0, Unsure=1, Yes=2
      {0: 0, 1: 1, 2: 2},
      // Q7 One ear worse: No=0, Slight=1, Large=3
      {0: 0, 1: 1, 2: 3},
      // Q8 Ear infections: Never=0, Rarely=1, Occasionally=2, Often=3
      {0: 0, 1: 1, 2: 2, 3: 3},
      // Q9 Raise volume: Never=0, Occasionally=1, Frequently=3
      {0: 0, 1: 1, 2: 3},
      // Q10 Speech in noise: Never=0, Sometimes=1, Often=2, Always=3
      {0: 0, 1: 1, 2: 2, 3: 3},
      // Q11 High-pitched sounds: No=0, Sometimes=1, Yes=3
      {0: 0, 1: 1, 2: 3},
      // Q12 Wax history: Never=0, Occasionally=1, Often=2
      {0: 0, 1: 1, 2: 2},
    ];

    // Per-question maximums implied by score maps
    final List<int> perQuestionMax = scoreMaps.map((m) => m.values.isEmpty ? 0 : m.values.reduce((a, b) => a > b ? a : b)).toList();

    int totalScore = 0;
    int maxScore = 0;

    for (int i = 0; i < scoreMaps.length; i++) {
      final map = scoreMaps[i];
      final ans = (i < answers.length && answers[i] != null) ? answers[i]! : -1;
      final pts = map[ans] ?? 0;
      totalScore += pts;
      maxScore += perQuestionMax[i];
    }

    // Normalize to percentage out of 100
    final double percentage = maxScore > 0 ? (totalScore / maxScore) * 100.0 : 0.0;

    // Map to risk bands per provided 0–32 scale by scaling our score to 32
    final double scaledTo32 = maxScore > 0 ? (totalScore / maxScore) * 32.0 : 0.0;
    String riskBand;
    if (scaledTo32 <= 7) riskBand = 'Low risk';
    else if (scaledTo32 <= 16) riskBand = 'Moderate risk';
    else riskBand = 'High risk';

    // Optional: weighted risk percent using 0–10 weights (normalize each Q by its max, then weight)
    final List<int> weights = [9, 8, 6, 7, 2, 4, 7, 6, 5, 8, 8, 3];
    final int weightSum = weights.reduce((a, b) => a + b);
    double weightedAccum = 0.0;
    for (int i = 0; i < scoreMaps.length; i++) {
      final map = scoreMaps[i];
      final ans = (i < answers.length && answers[i] != null) ? answers[i]! : -1;
      final pts = map[ans] ?? 0;
      final maxPts = perQuestionMax[i] == 0 ? 1 : perQuestionMax[i];
      final normalized = pts / maxPts; // 0..1
      weightedAccum += normalized * weights[i];
    }
    final double weightedRiskPercent = weightSum > 0 ? (weightedAccum / weightSum) * 100.0 : 0.0;

    // Label
    String resultLabel;
    if (percentage >= 75) resultLabel = 'Excellent';
    else if (percentage >= 55) resultLabel = 'Good';
    else if (percentage >= 35) resultLabel = 'Fair';
    else resultLabel = 'Poor';

    return {
      'percentage': percentage,
      'result': resultLabel,
      'riskBand': riskBand,
      'score': totalScore,
      'maxScore': maxScore,
      'weightedRiskPercent': weightedRiskPercent,
      'scaledRiskScore32': scaledTo32,
    };
  }
}
