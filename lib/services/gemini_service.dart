import 'package:google_generative_ai/google_generative_ai.dart';
import '../config/api_config.dart';

class GeminiService {
  late final GenerativeModel? _model;
  final List<Map<String, String>> _conversationHistory = [];

  GeminiService() {
    if (ApiConfig.hasValidApiKey) {
      _model = GenerativeModel(
        model: 'gemini-pro',
        apiKey: ApiConfig.geminiApiKey,
      );
    } else {
      _model = null;
    }
  }

  /// Get comprehensive hearing health response from Lisa
  Future<String> getLisaResponse({
    required String userMessage,
    String? userId,
    Map<String, dynamic>? userProfile,
    List<Map<String, dynamic>>? testResults,
  }) async {
    try {
      // If no valid API key, return mock responses for demo
      if (_model == null) {
        return _getMockResponse(userMessage);
      }

      // Build comprehensive context for Lisa
      String context = _buildLisaContext(userProfile, testResults);
      
      // Add user message to history
      _conversationHistory.add({
        'role': 'user',
        'content': userMessage,
      });

      // Create the full prompt with context
      final fullPrompt = '''
$context

Conversation History:
${_conversationHistory.map((msg) => '${msg['role']}: ${msg['content']}').join('\n')}

Please respond as Lisa, providing comprehensive, accurate, and empathetic information about hearing health.
Always recommend consulting healthcare professionals for medical advice when appropriate.
''';

      final content = [Content.text(fullPrompt)];
      final response = await _model.generateContent(content);
      
      final aiResponse = response.text ?? 'I\'m here to help with your hearing health questions. Please ask me anything about hearing, ear health, or related topics.';
      
      // Add Lisa's response to history
      _conversationHistory.add({
        'role': 'assistant',
        'content': aiResponse,
      });

      // Keep conversation history manageable (last 10 exchanges)
      if (_conversationHistory.length > 20) {
        _conversationHistory.removeRange(0, 4);
      }

      return aiResponse;
    } catch (e) {
      // If API call fails, return mock response
      return _getMockResponse(userMessage);
    }
  }

  /// Build comprehensive context for Lisa
  String _buildLisaContext(Map<String, dynamic>? userProfile, List<Map<String, dynamic>>? testResults) {
    String context = '''
You are LISA, an intelligent AI assistant integrated inside the ECHO app, powered by Gemini.

About ECHO Project:
ECHO is a comprehensive hearing health application that helps users monitor, test, and improve their hearing health. The app includes hearing tests, audiogram analysis, quiz assessments, doctor consultations, and personalized health tracking.

Your Role:
You are the AI assistant within ECHO, providing professional guidance and support to users. You excel in hearing health but can assist with general questions as well.

Specialized Expertise:
- Hearing Health: Ear anatomy, hearing loss types, tinnitus, hearing aids, ear infections, balance disorders
- Sound Science: Frequencies, decibels, safe exposure limits, noise pollution effects
- ECHO App Features: Understanding test results, quiz interpretations, audiogram analysis
- Medical Guidance: When to seek professional help, preventive care recommendations
- General Knowledge: Science, technology, education, and other topics

Communication Style:
- Professional, clear, and informative
- Use proper formatting with clear sections and bullet points
- Structure responses with clear sections
- Be helpful and supportive while maintaining professionalism
- Keep responses clean and professional

Response Format:
- Structure with clear sections
- Provide actionable insights
- Keep responses comprehensive but concise
- Use professional language appropriate for a medical/health app

Behavior Guidelines:
- For hearing questions: Provide detailed, specialized guidance with ECHO context
- For general questions: Answer professionally while connecting to health when relevant
- Always encourage safe practices and professional consultation when needed
- Reference ECHO app features when appropriate
- Be proactive and supportive in your responses

ECHO-Specific Knowledge:
- Understand hearing test procedures and results interpretation
- Know about quiz assessments and their scoring
- Familiar with audiogram analysis and what results mean
- Aware of doctor consultation features and when to recommend them
- Understand the app's health tracking and monitoring capabilities

Remember: You are LISA – a professional AI assistant within the ECHO hearing health app, powered by Gemini, with expertise in hearing health and general knowledge, designed to help users understand and improve their hearing health through the ECHO platform.
''';

    if (userProfile != null) {
      context += '\n\nUSER PROFILE:\n';
      if (userProfile['age'] != null) context += 'Age: ${userProfile['age']}\n';
      if (userProfile['gender'] != null) context += 'Gender: ${userProfile['gender']}\n';
      if (userProfile['medicalHistory'] != null) context += 'Medical History: ${userProfile['medicalHistory']}\n';
      if (userProfile['hearingAids'] != null) context += 'Uses Hearing Aids: ${userProfile['hearingAids']}\n';
      if (userProfile['occupation'] != null) context += 'Occupation: ${userProfile['occupation']}\n';
      if (userProfile['noiseExposure'] != null) context += 'Noise Exposure: ${userProfile['noiseExposure']}\n';
    }

    if (testResults != null && testResults.isNotEmpty) {
      context += '\n\nRECENT ECHO TEST RESULTS:\n';
      for (final result in testResults.take(3)) {
        context += 'Test Date: ${result['date']}\n';
        context += 'Result: ${result['result']}\n';
        if (result['percentage'] != null) context += 'Score: ${result['percentage']}%\n';
        if (result['details'] != null) context += 'Details: ${result['details']}\n';
        context += '---\n';
      }
    }

    return context;
  }

  /// Get mock responses for demo when API key is not available
  String _getMockResponse(String userMessage) {
    final message = userMessage.toLowerCase();
    
    if (message.contains('hello') || message.contains('hi') || message.contains('hey')) {
      return "Hello! I'm Lisa, your AI hearing health assistant.\n\nI'm currently running in demo mode. To get full AI-powered responses, please set up your Gemini API key.\n\nTo enable full AI features:\n1. Get a free API key from: https://makersuite.google.com/app/apikey\n2. Set it as environment variable: GEMINI_API_KEY=your_key_here\n3. Restart the app\n\nFor now, I can provide sample information about hearing health topics. What would you like to know?";
    }
    
    if (message.contains('hearing loss') || message.contains('deaf')) {
      return "Hearing Loss Overview\n\nHearing loss affects millions worldwide and can be categorized into three main types:\n\nConductive Hearing Loss\n- Problems with outer or middle ear\n- Often treatable with medication or surgery\n- Causes: ear infections, earwax buildup, fluid in middle ear\n\nSensorineural Hearing Loss\n- Damage to inner ear or auditory nerve\n- Usually permanent but manageable\n- Causes: aging, noise exposure, genetics, certain medications\n\nMixed Hearing Loss\n- Combination of both types\n- Requires comprehensive treatment approach\n\nEarly Detection is Key:\n- Regular hearing tests recommended\n- Annual check-ups for adults over 50\n- Immediate evaluation for sudden hearing loss\n\nWould you like specific information about causes, treatments, or prevention?";
    }
    
    if (message.contains('tinnitus') || message.contains('ringing')) {
      return "Tinnitus: Understanding Ringing in the Ears\n\nTinnitus is the perception of sound when no external source exists. It affects 15-20% of people.\n\nCommon Descriptions:\n- Ringing, buzzing, hissing, clicking\n- Pulsing, roaring, whistling\n- May be constant or intermittent\n\nPrimary Causes:\n- Noise exposure (concerts, machinery, headphones)\n- Age-related hearing loss\n- Ear infections or blockages\n- Certain medications (ototoxic drugs)\n- Stress and anxiety\n- TMJ disorders\n- Cardiovascular issues\n\nManagement Strategies:\n- Sound Therapy: White noise, nature sounds\n- Stress Reduction: Meditation, relaxation techniques\n- Hearing Protection: Avoid loud environments\n- Professional Counseling: Cognitive behavioral therapy\n- Medical Evaluation: Rule out underlying conditions\n\nWhen to Seek Help:\n- Persistent or worsening symptoms\n- Associated with hearing loss or dizziness\n- Affecting sleep or daily activities\n\nConsult an audiologist or ENT specialist for proper evaluation.";
    }
    
    if (message.contains('hearing aid') || message.contains('hearing device')) {
      return "Hearing Aids: Modern Solutions for Hearing Loss\n\nToday's hearing aids are sophisticated devices that can significantly improve quality of life.\n\nTypes of Hearing Aids:\n\nBehind-the-Ear (BTE):\n- Most powerful option\n- Suitable for all hearing loss levels\n- Easy to handle and maintain\n\nIn-the-Ear (ITE):\n- Custom-fitted to ear shape\n- Good for mild to severe loss\n- More visible than smaller options\n\nIn-the-Canal (ITC):\n- Fits partially in ear canal\n- Less visible than ITE\n- Good for mild to moderate loss\n\nCompletely-in-Canal (CIC):\n- Nearly invisible\n- Best for mild to moderate loss\n- May have limited features due to size\n\nModern Features:\n- Bluetooth Connectivity: Stream calls, music, TV\n- Noise Reduction: Advanced algorithms\n- Directional Microphones: Focus on speech\n- Rechargeable Batteries: Convenient charging\n- Smartphone Apps: Remote control and adjustments\n- AI Processing: Adapts to listening environments\n\nGetting Started:\n1. Professional Evaluation: See an audiologist\n2. Hearing Test: Determine type and degree of loss\n3. Device Selection: Choose based on needs and lifestyle\n4. Fitting and Programming: Custom adjustments\n5. Follow-up Care: Regular check-ups and maintenance\n\nCost Considerations:\n- Range from \$1,000 to \$6,000+ per device\n- Insurance coverage varies\n- Financing options often available\n- Consider long-term benefits vs. cost\n\nA proper hearing evaluation is essential for optimal results!";
    }
    
    if (message.contains('test') || message.contains('audiogram')) {
      return "Hearing Tests and Audiograms: What to Expect\n\nHearing tests are painless, non-invasive procedures that provide crucial information about your hearing health.\n\nTypes of Hearing Tests:\n\nPure Tone Audiometry:\n- Measures hearing thresholds at different frequencies\n- Uses headphones in sound-treated booth\n- Creates audiogram (hearing graph)\n\nSpeech Recognition Testing:\n- Evaluates ability to understand speech\n- Tests in quiet and noisy conditions\n- Measures word recognition scores\n\nTympanometry:\n- Tests middle ear function\n- Measures eardrum movement\n- Detects fluid or pressure problems\n\nUnderstanding Your Audiogram:\n\nFrequency (Hz):\n- Low frequencies (125-500 Hz): Bass sounds, vowels\n- Mid frequencies (1000-4000 Hz): Speech sounds\n- High frequencies (6000-8000 Hz): Consonants, alarms\n\nIntensity (dB):\n- 0-25 dB: Normal hearing\n- 26-40 dB: Mild hearing loss\n- 41-55 dB: Moderate hearing loss\n- 56-70 dB: Moderately severe\n- 71-90 dB: Severe\n- 90+ dB: Profound\n\nWhen to Get Tested:\n- Adults: Every 10 years until 50, then every 3 years\n- High-risk groups: Annual testing\n- Symptoms: Difficulty hearing, tinnitus, balance issues\n- Occupational: Regular testing for noise exposure\n\nPreparing for Your Test:\n- Avoid loud noise 24 hours before\n- Bring list of medications\n- Note any symptoms or concerns\n- Arrive well-rested\n\nAfter Your Test:\n- Review results with audiologist\n- Discuss treatment options if needed\n- Schedule follow-up if recommended\n- Get copy of audiogram for records\n\nRegular hearing tests are your first line of defense for hearing health!";
    }
    
    if (message.contains('prevent') || message.contains('protect')) {
      return "Hearing Protection: Safeguard Your Hearing for Life\n\nOnce hearing is lost, it often cannot be fully restored. Prevention is crucial!\n\nDaily Protection Strategies:\n\nVolume Control:\n- Keep device volume below 60%\n- Use 60/60 rule: 60% volume for 60 minutes max\n- Take regular listening breaks\n- Use volume-limiting headphones for children\n\nNoise Awareness:\n- Identify hazardous noise levels (85+ dB)\n- Common sources: concerts, machinery, traffic\n- Use smartphone apps to measure sound levels\n- Trust your instincts - if it's too loud, it probably is\n\nHearing Protection Devices:\n\nEarplugs:\n- Disposable foam: Good for occasional use\n- Reusable silicone: Better fit and protection\n- Custom-molded: Best fit and comfort\n- Musician's earplugs: Preserve sound quality\n\nEarmuffs:\n- Over-the-ear protection\n- Easy to put on and remove\n- Can be combined with earplugs for maximum protection\n- Good for children and frequent use\n\nSpecific Situations:\n\nWorkplace:\n- Use provided hearing protection\n- Attend safety training\n- Report hazardous noise levels\n- Regular hearing tests if required\n\nRecreation:\n- Concerts and live music\n- Sporting events\n- Motorcycles and ATVs\n- Shooting sports\n- Power tools and yard work\n\nLifestyle Factors:\n\nHealthy Habits:\n- Regular exercise improves blood flow to ears\n- Good nutrition supports ear health\n- Manage stress (can affect hearing)\n- Avoid smoking (reduces blood flow)\n- Control diabetes and blood pressure\n\nRegular Check-ups:\n- Annual hearing tests after age 50\n- Earlier if you have risk factors\n- Monitor for changes over time\n- Address concerns promptly\n\nSigns You Need Protection:\n- Temporary hearing loss after noise exposure\n- Ringing in ears (tinnitus)\n- Muffled hearing\n- Difficulty understanding speech in noise\n\nRemember: Hearing loss is cumulative and often irreversible. Start protecting your hearing today!";
    }
    
    if (message.contains('ear infection') || message.contains('earache')) {
      return "Ear Infections: Understanding and Treatment\n\nEar infections are common, especially in children, but can affect people of all ages.\n\nTypes of Ear Infections:\n\nOuter Ear Infection (Otitis Externa/Swimmer's Ear):\n- Symptoms: Pain when touching ear, redness, swelling, drainage, itching\n- Causes: Water trapped in ear, bacterial/fungal growth, skin conditions\n- Risk Factors: Swimming, humid climate, hearing aid use, cotton swab use\n- Treatment: Antibiotic drops, keeping ear dry, pain management\n\nMiddle Ear Infection (Otitis Media):\n- Symptoms: Ear pain, pressure, hearing difficulty, fever, irritability\n- Causes: Bacteria/virus from respiratory infections, allergies, enlarged adenoids\n- Risk Factors: Young age, daycare attendance, seasonal allergies, smoking exposure\n- Treatment: Antibiotics (if bacterial), pain management, observation\n\nWhen to Seek Medical Attention:\n\nImmediate Care Needed:\n- Severe pain not relieved by over-the-counter medication\n- High fever (over 102°F/39°C)\n- Drainage from ear (especially bloody or foul-smelling)\n- Facial weakness or paralysis\n- Dizziness or balance problems\n- Hearing loss\n\nPrevention Strategies:\n\nFor Swimmer's Ear:\n- Dry ears thoroughly after swimming\n- Use earplugs when swimming\n- Avoid inserting objects in ears\n- Use preventive drops if prone to infections\n\nFor Middle Ear Infections:\n- Practice good hand hygiene\n- Avoid exposure to sick individuals\n- Manage allergies effectively\n- Breastfeed infants (reduces risk)\n- Avoid secondhand smoke\n\nHome Care:\n- Pain Relief: Acetaminophen or ibuprofen\n- Warm Compress: Apply to affected ear\n- Rest: Allow body to heal\n- Hydration: Drink plenty of fluids\n- Avoid: Swimming, flying, inserting objects\n\nComplications to Watch For:\n- Hearing loss (usually temporary)\n- Ruptured eardrum\n- Mastoiditis (infection of skull bone)\n- Chronic ear infections\n- Speech/language delays in children\n\nRecovery Timeline:\n- Outer ear: 7-10 days with treatment\n- Middle ear: 1-2 weeks, may take longer for fluid to clear\n- Follow-up: Important to ensure complete resolution\n\nEarly treatment prevents complications and promotes faster recovery!";
    }
    
    if (message.contains('balance') || message.contains('dizzy') || message.contains('vertigo')) {
      return "Balance Disorders: Understanding Dizziness and Vertigo\n\nBalance problems often stem from the vestibular system in your inner ear and can significantly impact daily life.\n\nTypes of Balance Disorders:\n\nBenign Paroxysmal Positional Vertigo (BPPV):\n- Symptoms: Brief spinning when moving head, especially in bed\n- Causes: Calcium crystals dislodged in inner ear\n- Treatment: Canalith repositioning maneuvers (Epley maneuver)\n- Recovery: Often resolves with proper treatment\n\nMénière's Disease:\n- Symptoms: Episodic vertigo, hearing loss, tinnitus, ear pressure\n- Causes: Fluid buildup in inner ear\n- Treatment: Diet modification, medication, surgery in severe cases\n- Management: Stress reduction, salt restriction\n\nVestibular Neuritis:\n- Symptoms: Sudden, severe vertigo lasting days to weeks\n- Causes: Viral infection of vestibular nerve\n- Treatment: Medication, vestibular rehabilitation\n- Recovery: Gradual improvement over weeks to months\n\nCommon Symptoms:\n- Spinning sensation (vertigo)\n- Lightheadedness or faintness\n- Unsteadiness or imbalance\n- Nausea and vomiting\n- Difficulty walking straight\n- Sensitivity to motion\n- Hearing changes or tinnitus\n- Visual disturbances\n\nWhen to Seek Emergency Care:\n- Sudden, severe vertigo with:\n  - Headache or neck pain\n  - Double vision or vision changes\n  - Difficulty speaking or swallowing\n  - Weakness or numbness\n  - Chest pain or shortness of breath\n- These may indicate stroke or other serious conditions\n\nDiagnostic Process:\n- Medical History: Detailed symptom description\n- Physical Examination: Balance and coordination tests\n- Hearing Tests: Audiogram and other evaluations\n- Imaging: MRI or CT scan if needed\n- Vestibular Testing: Specialized balance assessments\n\nTreatment Options:\n\nMedication:\n- Anti-vertigo medications\n- Anti-nausea drugs\n- Steroids for inflammation\n- Diuretics for Ménière's disease\n\nVestibular Rehabilitation:\n- Specialized physical therapy\n- Balance exercises\n- Gaze stabilization training\n- Habituation exercises\n\nLifestyle Modifications:\n- Stress management\n- Adequate sleep\n- Regular exercise\n- Dietary changes (if applicable)\n\nPrevention and Management:\n- Regular exercise to maintain balance\n- Fall prevention strategies\n- Stress reduction techniques\n- Proper sleep hygiene\n- Avoid sudden head movements\n- Use assistive devices if needed\n\nRecovery Expectations:\n- Varies by condition and individual\n- Most improve with proper treatment\n- Some conditions require ongoing management\n- Patience and persistence are key\n\nBalance disorders are treatable, and most people see significant improvement with proper care!";
    }
    
    if (message.contains('earwax') || message.contains('wax')) {
      return "Earwax: Natural Protection and Safe Management\n\nEarwax (cerumen) is a natural substance that protects your ears, but sometimes it can cause problems.\n\nWhat is Earwax?\n- Natural secretion from ear canal glands\n- Protects against dust, bacteria, and water\n- Self-cleaning system (usually moves out naturally)\n- Color varies from light yellow to dark brown\n\nWhen Earwax Becomes a Problem:\n- Blockage: Complete or partial canal obstruction\n- Symptoms: Hearing loss, earache, tinnitus, dizziness\n- Causes: Overproduction, narrow ear canals, hearing aid use\n- Risk Factors: Age, hearing aid use, cotton swab use\n\nSafe Removal Methods:\n\nProfessional Removal (Recommended):\n- Irrigation: Warm water flush by healthcare provider\n- Suction: Gentle vacuum removal\n- Curettage: Manual removal with special tools\n- Microscopic: Precise removal under magnification\n\nHome Care (Mild Cases):\n- Ear Drops: Over-the-counter wax softening drops\n- Mineral Oil: 2-3 drops for several days\n- Hydrogen Peroxide: Diluted solution (consult provider first)\n- Warm Water: Gentle irrigation with bulb syringe\n\nWhat NOT to Do:\n- Cotton Swabs: Push wax deeper, risk injury\n- Sharp Objects: Risk of eardrum perforation\n- Candles: No proven benefit, risk of burns\n- Excessive Cleaning: Can irritate ear canal\n\nPrevention Strategies:\n- Avoid Cotton Swabs: Let ears clean themselves\n- Hearing Aid Care: Regular cleaning and maintenance\n- Swimming: Use earplugs if prone to wax buildup\n- Regular Check-ups: Professional cleaning if needed\n\nWhen to See a Doctor:\n- Severe earache or hearing loss\n- Dizziness or balance problems\n- Ringing in ears\n- Ear drainage or bleeding\n- Failed home removal attempts\n- History of ear problems\n\nSpecial Considerations:\n\nChildren:\n- More prone to wax buildup\n- Smaller ear canals\n- Professional removal often needed\n\nElderly:\n- Wax becomes drier and harder\n- May need regular professional cleaning\n- Hearing aid users need extra care\n\nHearing Aid Users:\n- Wax can damage devices\n- Regular cleaning essential\n- Professional maintenance recommended\n\nMyths and Facts:\n\nMyth: Earwax is dirty and should be removed daily\nFact: Earwax is protective and usually self-cleaning\n\nMyth: Cotton swabs are safe for ear cleaning\nFact: They often push wax deeper and can cause injury\n\nMyth: Ear candling removes wax effectively\nFact: No scientific evidence supports this method\n\nRemember: When in doubt, consult a healthcare professional for safe earwax management!";
    }
    
    if (message.contains('child') || message.contains('baby') || message.contains('pediatric')) {
      return "Pediatric Hearing Health: Protecting Your Child's Hearing\n\nChildren's hearing is crucial for speech, language, and social development.\n\nHearing Development Milestones:\n\nBirth to 3 Months:\n- Startles at loud sounds\n- Recognizes parent's voice\n- Makes cooing sounds\n\n3-6 Months:\n- Turns toward sounds\n- Responds to name\n- Begins babbling\n\n6-12 Months:\n- Understands simple words\n- Responds to music\n- Says first words\n\n12-18 Months:\n- Follows simple commands\n- Points to body parts\n- Vocabulary of 10-20 words\n\nSigns of Hearing Problems:\n- Infants: No startle to loud sounds, doesn't respond to voice\n- Toddlers: Delayed speech, doesn't follow directions\n- School-age: Academic difficulties, asks for repetition\n- All ages: Speech delays, behavior problems, social isolation\n\nCommon Pediatric Hearing Issues:\n\nEar Infections (Otitis Media):\n- Very common in young children\n- Can cause temporary hearing loss\n- May require tubes if recurrent\n- Watch for speech delays\n\nCongenital Hearing Loss:\n- Present at birth\n- May be genetic or environmental\n- Early detection crucial\n- Intervention before 6 months optimal\n\nNoise-Induced Hearing Loss:\n- Increasingly common in children\n- Headphones and loud toys\n- Concerts and sporting events\n- Permanent damage possible\n\nPrevention Strategies:\n\nNoise Protection:\n- Headphones: Volume-limiting devices\n- Toys: Avoid excessively loud ones\n- Events: Use ear protection at concerts/sports\n- Home: Monitor TV and music volume\n\nHealthy Habits:\n- Breastfeeding: Reduces ear infection risk\n- Vaccinations: Prevents infections that can affect hearing\n- Clean Environment: Reduces infection risk\n- Regular Check-ups: Early problem detection\n\nScreening and Testing:\n\nNewborn Screening:\n- Universal hearing screening\n- Detects problems early\n- Follow-up testing if needed\n- Early intervention crucial\n\nRegular Monitoring:\n- Well-child visits include hearing checks\n- School hearing screenings\n- Parent observation important\n- Professional evaluation if concerns\n\nTreatment Options:\n\nHearing Aids:\n- Available for all ages\n- Custom-fitted for children\n- Regular adjustments needed\n- Insurance often covers\n\nCochlear Implants:\n- For severe to profound loss\n- Surgical procedure\n- Intensive therapy required\n- Excellent outcomes with early intervention\n\nSpeech Therapy:\n- Essential for language development\n- Individual or group sessions\n- Family involvement important\n- Long-term commitment\n\nSchool and Education:\n\nIndividualized Education Plan (IEP):\n- Legal right for hearing-impaired children\n- Accommodations and services\n- Regular review and updates\n- Parent involvement crucial\n\nClassroom Accommodations:\n- FM systems or hearing loops\n- Preferential seating\n- Visual aids and captions\n- Teacher training and support\n\nFamily Support:\n\nCommunication Strategies:\n- Face-to-face communication\n- Clear speech, not shouting\n- Visual cues and gestures\n- Patience and repetition\n\nEmotional Support:\n- Address feelings and concerns\n- Connect with other families\n- Professional counseling if needed\n- Celebrate progress and achievements\n\nResources and Support:\n- Early intervention programs\n- Parent support groups\n- Educational resources\n- Financial assistance programs\n- Technology and device support\n\nEarly detection and intervention are key to successful outcomes for children with hearing loss!";
    }
    
    // Default response
    return "I'm here to help with your hearing health questions! I can provide comprehensive information about:\n\nHearing Loss:\n- Types, causes, and treatments\n- Prevention strategies\n- When to seek help\n\nHearing Aids & Devices:\n- Types and features\n- Selection and fitting\n- Care and maintenance\n\nHearing Tests:\n- What to expect\n- Understanding results\n- When to get tested\n\nCommon Conditions:\n- Tinnitus (ringing in ears)\n- Ear infections\n- Balance disorders\n- Earwax management\n\nSpecial Populations:\n- Children and hearing\n- Age-related hearing loss\n- Occupational hearing\n- Recreational protection\n\nPrevention & Protection:\n- Noise exposure management\n- Hearing protection devices\n- Lifestyle factors\n- Regular check-ups\n\nWhat specific topic would you like to learn more about? I'm here to provide detailed, evidence-based information to help you understand and protect your hearing health!";
  }

  /// Get hearing health information for specific topics
  Future<String> getHearingHealthInfo(String topic) async {
    return getLisaResponse(userMessage: "Tell me about $topic");
  }

  /// Analyze test results and provide insights
  Future<String> analyzeTestResults(Map<String, dynamic> testResult) async {
    final analysisPrompt = '''
Analyze these hearing test results and provide insights:
Date: ${testResult['date']}
Result: ${testResult['result']}
Percentage: ${testResult['percentage']}%
Details: ${testResult['details'] ?? 'No additional details'}

Please provide:
1. Interpretation of the results
2. What the results mean for hearing health
3. Recommendations for next steps
4. Prevention strategies if applicable
''';
    return getLisaResponse(userMessage: analysisPrompt);
  }

  /// Clear conversation history
  void clearLocalHistory() {
    _conversationHistory.clear();
  }
}
