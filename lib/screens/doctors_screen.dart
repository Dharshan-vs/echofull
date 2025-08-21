import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/tesla_theme.dart';
import '../themes/light_theme.dart';
import '../themes/tokens.dart';

class Doctor {
  final String name;
  final String specialty;
  final String location;
  final double rating;
  final String experience;
  final String imageUrl;
  final String availability;
  final String consultationFee;
  final List<String> certifications;

  Doctor({
    required this.name,
    required this.specialty,
    required this.location,
    required this.rating,
    required this.experience,
    required this.imageUrl,
    this.availability = 'Available Today',
    this.consultationFee = '\$150',
    this.certifications = const ['Board Certified', 'Licensed'],
  });
}

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late TextEditingController _searchController;
  
  int _selectedFilter = 0;
  String _searchQuery = '';
  
  final List<String> _filters = ['All', 'Audiologist', 'ENT', 'Hearing Specialist'];
  
  final List<Doctor> _doctors = [
    Doctor(
      name: 'Dr. Sarah Johnson',
      specialty: 'Audiologist',
      location: 'Downtown Medical Center',
      rating: 4.8,
      experience: '15 years',
      imageUrl: 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=150',
      availability: 'Available Today',
      consultationFee: '\$180',
      certifications: ['Board Certified Audiologist', 'PhD in Audiology'],
    ),
    Doctor(
      name: 'Dr. Michael Chen',
      specialty: 'ENT Specialist',
      location: 'University Hospital',
      rating: 4.9,
      experience: '12 years',
      imageUrl: 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16c?w=150',
      availability: 'Next Available: Tomorrow',
      consultationFee: '\$200',
      certifications: ['Board Certified ENT', 'Fellowship Trained'],
    ),
    Doctor(
      name: 'Dr. Emily Rodriguez',
      specialty: 'Hearing Specialist',
      location: 'Community Health Clinic',
      rating: 4.7,
      experience: '8 years',
      imageUrl: 'https://images.unsplash.com/photo-1594824475544-9b5c4c5c5c5c?w=150',
      availability: 'Available Today',
      consultationFee: '\$120',
      certifications: ['Licensed Audiologist', 'Hearing Aid Specialist'],
    ),
    Doctor(
      name: 'Dr. David Thompson',
      specialty: 'Audiologist',
      location: 'Private Practice',
      rating: 4.6,
      experience: '20 years',
      imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      availability: 'Next Available: Friday',
      consultationFee: '\$250',
      certifications: ['Board Certified', 'PhD in Audiology', 'Research Fellow'],
    ),
    Doctor(
      name: 'Dr. Lisa Wang',
      specialty: 'ENT Specialist',
      location: 'Regional Medical Center',
      rating: 4.9,
      experience: '18 years',
      imageUrl: 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=150',
      availability: 'Available Today',
      consultationFee: '\$220',
      certifications: ['Board Certified ENT', 'Pediatric Specialist'],
    ),
  ];

  List<Doctor> get _filteredDoctors {
    var doctors = _doctors;
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      doctors = doctors.where((doctor) =>
        doctor.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        doctor.specialty.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        doctor.location.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    // Apply category filter
    if (_selectedFilter > 0) {
      final filterType = _filters[_selectedFilter];
      doctors = doctors.where((doctor) => doctor.specialty == filterType).toList();
    }
    
    return doctors;
  }

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _searchController = TextEditingController();
    
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _slideController.forward();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? TeslaTheme.background : LightTheme.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: _buildHeader(isDark),
            ),
            
            // Search bar
            SliverToBoxAdapter(
              child: _buildSearchBar(isDark),
            ),
            
            // Filter tabs
            SliverToBoxAdapter(
              child: _buildFilterTabs(isDark),
            ),
            
            // Doctors list
            SliverToBoxAdapter(
              child: _buildDoctorsList(isDark),
            ),
            
            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? TeslaTheme.surface : LightTheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back,
                color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                size: 24,
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          Text(
            'Find Doctors',
            style: isDark ? TeslaTheme.textTheme.displaySmall : LightTheme.textTheme.displaySmall,
          ).animate(controller: _fadeController).fadeIn(),
          
          const SizedBox(height: 8),
          
          Text(
            'Connect with hearing health specialists near you',
            style: (isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge)?.copyWith(
              color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            ),
          ).animate(controller: _fadeController).fadeIn(
            delay: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: isDark ? TeslaTheme.textTheme.bodyLarge : LightTheme.textTheme.bodyLarge,
        decoration: InputDecoration(
          hintText: 'Search doctors by name, specialty, or location...',
          hintStyle: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
            color: isDark ? TeslaTheme.textTertiary : LightTheme.textTertiary,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
            size: 24,
          ),
          filled: true,
          fillColor: isDark ? TeslaTheme.surface : LightTheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: isDark ? TeslaTheme.border : LightTheme.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: isDark ? TeslaTheme.border : LightTheme.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: isDark ? TeslaTheme.primary : LightTheme.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    ).animate(controller: _slideController).slideY(begin: 0.3, end: 0);
  }

  Widget _buildFilterTabs(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? TeslaTheme.surface : LightTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? TeslaTheme.border : LightTheme.border),
      ),
      child: Row(
        children: List.generate(
          _filters.length,
          (index) => Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedFilter == index 
                    ? (isDark ? TeslaTheme.primary : LightTheme.primary)
                    : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _filters[index],
                  textAlign: TextAlign.center,
                  style: (isDark ? TeslaTheme.textTheme.labelMedium : LightTheme.textTheme.labelMedium)?.copyWith(
                    color: _selectedFilter == index 
                      ? Colors.white 
                      : (isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary),
                    fontWeight: _selectedFilter == index 
                      ? FontWeight.w600 
                      : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorsList(bool isDark) {
    final doctors = _filteredDoctors;
    
    if (doctors.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(48),
        child: Column(
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: isDark ? TeslaTheme.textTertiary : LightTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'No doctors found',
              style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
                color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filters',
              style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                color: isDark ? TeslaTheme.textTertiary : LightTheme.textTertiary,
              ),
            ),
          ],
        ),
      );
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: doctors.map((doctor) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildDoctorCard(doctor, isDark),
        )).toList(),
      ),
    );
  }

  Widget _buildDoctorCard(Doctor doctor, bool isDark) {
    final tokens = Theme.of(context).extension<AppTokens>();
    
    return Container(
      margin: EdgeInsets.only(bottom: tokens?.space16 ?? 16),
        decoration: BoxDecoration(
        gradient: isDark 
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  TeslaTheme.card,
                  TeslaTheme.card.withValues(alpha: 0.8),
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  Colors.grey.shade50,
                ],
              ),
        borderRadius: BorderRadius.circular(tokens?.radius24 ?? 24),
        border: Border.all(
          color: isDark 
              ? TeslaTheme.border.withValues(alpha: 0.3)
              : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                  spreadRadius: 0,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                  spreadRadius: 0,
                ),
              ],
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens?.space24 ?? 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with doctor image and basic info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Doctor image with premium styling
            Container(
                  width: 100,
                  height: 100,
              decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(tokens?.radius16 ?? 16),
                    border: Border.all(
                      color: isDark 
                          ? TeslaTheme.border.withValues(alpha: 0.2)
                          : Colors.grey.shade300,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(tokens?.radius12 ?? 12),
                    child: Image.network(
                      doctor.imageUrl,
                  fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                isDark ? TeslaTheme.primary : LightTheme.primary,
                                isDark ? TeslaTheme.secondary : LightTheme.secondary,
                              ],
                            ),
                          ),
                          child: Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.white,
                          ),
                        );
                      },
                ),
              ),
            ),
            
                SizedBox(width: tokens?.space16 ?? 16),
            
            // Doctor info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                      // Name and specialty
                  Text(
                    doctor.name,
                        style: (isDark ? TeslaTheme.textTheme.headlineSmall : LightTheme.textTheme.headlineSmall)?.copyWith(
                          fontWeight: FontWeight.w700,
                      color: isDark ? TeslaTheme.textPrimary : LightTheme.textPrimary,
                    ),
                  ),
                      SizedBox(height: tokens?.space4 ?? 4),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens?.space8 ?? 8,
                          vertical: tokens?.space4 ?? 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              isDark ? TeslaTheme.primary : LightTheme.primary,
                              isDark ? TeslaTheme.primary.withValues(alpha: 0.8) : LightTheme.primary.withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(tokens?.radius8 ?? 8),
                        ),
                        child: Text(
                    doctor.specialty,
                          style: (isDark ? TeslaTheme.textTheme.labelMedium : LightTheme.textTheme.labelMedium)?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: tokens?.space8 ?? 8),
                      
                      // Location and availability
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                          ),
                          SizedBox(width: tokens?.space4 ?? 4),
                          Expanded(
                            child: Text(
                    doctor.location,
                    style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                      color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                    ),
                  ),
                          ),
                        ],
                      ),
                      SizedBox(height: tokens?.space4 ?? 4),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 16,
                            color: isDark ? TeslaTheme.success : LightTheme.success,
                          ),
                          SizedBox(width: tokens?.space4 ?? 4),
                          Text(
                            doctor.availability,
                            style: (isDark ? TeslaTheme.textTheme.bodyMedium : LightTheme.textTheme.bodyMedium)?.copyWith(
                              color: isDark ? TeslaTheme.success : LightTheme.success,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Rating and experience
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens?.space8 ?? 8,
                        vertical: tokens?.space4 ?? 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(tokens?.radius8 ?? 8),
                        border: Border.all(
                          color: Colors.amber.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 16,
                      ),
                          SizedBox(width: tokens?.space4 ?? 4),
                      Text(
                        '${doctor.rating}',
                            style: (isDark ? TeslaTheme.textTheme.labelLarge : LightTheme.textTheme.labelLarge)?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.amber.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: tokens?.space8 ?? 8),
                      Text(
                      doctor.experience,
                        style: (isDark ? TeslaTheme.textTheme.bodySmall : LightTheme.textTheme.bodySmall)?.copyWith(
                          color: isDark ? TeslaTheme.textTertiary : LightTheme.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            
            SizedBox(height: tokens?.space16 ?? 16),
            
            // Certifications
            Wrap(
              spacing: tokens?.space8 ?? 8,
              runSpacing: tokens?.space4 ?? 4,
              children: doctor.certifications.map((cert) => Container(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens?.space8 ?? 8,
                  vertical: tokens?.space4 ?? 4,
                ),
                decoration: BoxDecoration(
                  color: isDark 
                      ? TeslaTheme.surface.withValues(alpha: 0.5)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(tokens?.radius8 ?? 8),
                  border: Border.all(
                    color: isDark 
                        ? TeslaTheme.border.withValues(alpha: 0.2)
                        : Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Text(
                  cert,
                  style: (isDark ? TeslaTheme.textTheme.labelSmall : LightTheme.textTheme.labelSmall)?.copyWith(
                    color: isDark ? TeslaTheme.textSecondary : LightTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )).toList(),
            ),
            
            SizedBox(height: tokens?.space16 ?? 16),
            
            // Footer with consultation fee and booking
            Row(
              children: [
                // Consultation fee
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens?.space12 ?? 12,
                    vertical: tokens?.space8 ?? 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        isDark ? TeslaTheme.secondary : LightTheme.secondary,
                        isDark ? TeslaTheme.secondary.withValues(alpha: 0.8) : LightTheme.secondary.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(tokens?.radius8 ?? 8),
                  ),
                  child: Text(
                    doctor.consultationFee,
                    style: (isDark ? TeslaTheme.textTheme.titleMedium : LightTheme.textTheme.titleMedium)?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                
                const Spacer(),
                
                // Book appointment button
            Container(
              decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        isDark ? TeslaTheme.primary : LightTheme.primary,
                        isDark ? TeslaTheme.primary.withValues(alpha: 0.8) : LightTheme.primary.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(tokens?.radius12 ?? 12),
                    boxShadow: [
                      BoxShadow(
                        color: (isDark ? TeslaTheme.primary : LightTheme.primary).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                  // Book appointment
                },
                      borderRadius: BorderRadius.circular(tokens?.radius12 ?? 12),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens?.space16 ?? 16,
                          vertical: tokens?.space12 ?? 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                  Icons.calendar_today,
                  color: Colors.white,
                              size: 18,
                            ),
                            SizedBox(width: tokens?.space8 ?? 8),
                            Text(
                              'Book Now',
                              style: (isDark ? TeslaTheme.textTheme.labelLarge : LightTheme.textTheme.labelLarge)?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate()
      .fade(duration: 600.ms)
      .slideY(begin: 0.2, end: 0, duration: 800.ms, curve: Curves.easeOutCubic);
  }
}
