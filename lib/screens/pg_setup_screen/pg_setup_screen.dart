import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/screens/pg_configuration_screen/pg_configuration_screen.dart';

class PGSetupScreen extends StatefulWidget {
  final int? pgId;
  final String? pgName;
  final String? address;
  final String? state;
  final String? city;
  final String? pinCode;
  final String? contactNumber;
  final List<String>? pgImages;
  final bool isEditMode;

  const PGSetupScreen({
    super.key,
    this.pgId,
    this.pgName,
    this.address,
    this.state,
    this.city,
    this.pinCode,
    this.contactNumber,
    this.pgImages,
    this.isEditMode = false,
  });

  @override
  State<PGSetupScreen> createState() => _PGSetupScreenState();
}

class _PGSetupScreenState extends State<PGSetupScreen> {
  final TextEditingController pgNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();
  final TextEditingController contactController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  // Stores local file paths or network URLs in edit mode.
  List<String> pgImages = [];

  static const int _maxImages = 5;
  static const Color _screenBackground = Color(0xFFF5F9FF);

  String? selectedState;

  static const List<String> _indianStates = [
    'Andaman and Nicobar Islands',
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chandigarh',
    'Chhattisgarh',
    'Dadra and Nagar Haveli and Daman and Diu',
    'Delhi',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jammu and Kashmir',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Ladakh',
    'Lakshadweep',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Puducherry',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
  ];

  static const List<String> _indianCities = [
    'Adilabad',
    'Agartala',
    'Agatti',
    'Agra',
    'Ahmedabad',
    'Ahmednagar',
    'Aizawl',
    'Ajmer',
    'Akola',
    'Alappuzha',
    'Aligarh',
    'Alwar',
    'Ambala',
    'Ambikapur',
    'Amravati',
    'Amritsar',
    'Anand',
    'Anantapur',
    'Anantnag',
    'Andrott',
    'Arrah',
    'Asansol',
    'Ayodhya',
    'Baharampur',
    'Bahraich',
    'Balasore',
    'Ballari',
    'Bankura',
    'Baramati',
    'Baramulla',
    'Bareilly',
    'Baripada',
    'Bathinda',
    'Beed',
    'Begusarai',
    'Belagavi',
    'Bengaluru',
    'Berhampur',
    'Bhagalpur',
    'Bharatpur',
    'Bharuch',
    'Bhavnagar',
    'Bhilai',
    'Bhilwara',
    'Bhiwandi',
    'Bhiwani',
    'Bhopal',
    'Bhubaneswar',
    'Bhusawal',
    'Bidar',
    'Bihar Sharif',
    'Bikaner',
    'Bilaspur',
    'Bishnupur',
    'Bokaro',
    'Bomdila',
    'Burhanpur',
    'Chandigarh',
    'Chandrapur',
    'Champhai',
    'Chennai',
    'Chhatrapati Sambhajinagar',
    'Chhindwara',
    'Chitradurga',
    'Churachandpur',
    'Coimbatore',
    'Cooch Behar',
    'Cuddalore',
    'Cuttack',
    'Daman',
    'Darbhanga',
    'Davangere',
    'Deoghar',
    'Dehradun',
    'Delhi',
    'Dhanbad',
    'Dharamshala',
    'Dharashiv',
    'Dharmanagar',
    'Dhule',
    'Dibrugarh',
    'Diglipur',
    'Dimapur',
    'Dindigul',
    'Diu',
    'Durg',
    'Durgapur',
    'Eluru',
    'Ernakulam',
    'Erode',
    'Etawah',
    'Faridabad',
    'Firozabad',
    'Firozpur',
    'Gandhinagar',
    'Gangtok',
    'Gaya',
    'Ghaziabad',
    'Giridih',
    'Gondia',
    'Gorakhpur',
    'Guntur',
    'Gurugram',
    'Guwahati',
    'Gwalior',
    'Gyalshing',
    'Haldia',
    'Haldwani',
    'Hamirpur',
    'Haridwar',
    'Hassan',
    'Hazaribagh',
    'Hingoli',
    'Hisar',
    'Hosapete',
    'Hosur',
    'Howrah',
    'Hubballi',
    'Hyderabad',
    'Ichalkaranji',
    'Imphal',
    'Indore',
    'Itanagar',
    'Jabalpur',
    'Jagdalpur',
    'Jaipur',
    'Jaisalmer',
    'Jalandhar',
    'Jalgaon',
    'Jalna',
    'Jalpaiguri',
    'Jammu',
    'Jamnagar',
    'Jamshedpur',
    'Jhansi',
    'Jodhpur',
    'Jorhat',
    'Jowai',
    'Junagadh',
    'Kakinada',
    'Kalaburagi',
    'Kalyan-Dombivli',
    'Kanchipuram',
    'Kangra',
    'Kannur',
    'Kanpur',
    'Karad',
    'Karaikal',
    'Kargil',
    'Karimnagar',
    'Karnal',
    'Karur',
    'Kashipur',
    'Kasaragod',
    'Kathua',
    'Kavaratti',
    'Khammam',
    'Khandwa',
    'Kochi',
    'Kohima',
    'Kolhapur',
    'Kolkata',
    'Kollam',
    'Korba',
    'Kota',
    'Kottayam',
    'Kozhikode',
    'Krishnanagar',
    'Kullu',
    'Kurnool',
    'Latur',
    'Leh',
    'Lucknow',
    'Ludhiana',
    'Lunglei',
    'Madurai',
    'Mahe',
    'Malappuram',
    'Malda',
    'Malegaon',
    'Manali',
    'Mandi',
    'Mandya',
    'Mangaluru',
    'Mangan',
    'Mapusa',
    'Margao',
    'Mathura',
    'Mayabunder',
    'Meerut',
    'Mehsana',
    'Minicoy',
    'Mira-Bhayandar',
    'Mirzapur',
    'Moga',
    'Mohali',
    'Mokokchung',
    'Moradabad',
    'Morbi',
    'Mumbai',
    'Munger',
    'Muzaffarnagar',
    'Muzaffarpur',
    'Mysuru',
    'Nagercoil',
    'Nagpur',
    'Naharlagun',
    'Nalgonda',
    'Namakkal',
    'Namchi',
    'Nanded',
    'Nandurbar',
    'Nashik',
    'Navi Mumbai',
    'Navsari',
    'Nellore',
    'New Delhi',
    'Nizamabad',
    'Noida',
    'Nongpoh',
    'Ongole',
    'Pali',
    'Palakkad',
    'Palghar',
    'Panaji',
    'Panipat',
    'Panvel',
    'Parbhani',
    'Pasighat',
    'Patiala',
    'Pathankot',
    'Pathanamthitta',
    'Patna',
    'Pimpri-Chinchwad',
    'Ponda',
    'Porbandar',
    'Port Blair',
    'Prayagraj',
    'Puducherry',
    'Pune',
    'Puri',
    'Raichur',
    'Raigarh',
    'Raipur',
    'Rajahmundry',
    'Rajkot',
    'Rajnandgaon',
    'Rangat',
    'Ranchi',
    'Ratlam',
    'Ratnagiri',
    'Rewa',
    'Rohtak',
    'Roorkee',
    'Rourkela',
    'Rudrapur',
    'Sagar',
    'Saharanpur',
    'Salem',
    'Sambalpur',
    'Sangli',
    'Satara',
    'Satna',
    'Serchhip',
    'Shahjahanpur',
    'Shillong',
    'Shimla',
    'Shivamogga',
    'Siddipet',
    'Sikar',
    'Silchar',
    'Siliguri',
    'Silvassa',
    'Sindhudurg',
    'Singrauli',
    'Solan',
    'Solapur',
    'Sonipat',
    'Sopore',
    'Sri Ganganagar',
    'Srinagar',
    'Sultanpur',
    'Surat',
    'Tawang',
    'Tezpur',
    'Thane',
    'Thanjavur',
    'Thiruvananthapuram',
    'Thoothukudi',
    'Thoubal',
    'Thrissur',
    'Tinsukia',
    'Tiruchirappalli',
    'Tirunelveli',
    'Tirupati',
    'Tiruppur',
    'Tonk',
    'Tumakuru',
    'Tura',
    'Udaipur',
    'Udhampur',
    'Udupi',
    'Ujjain',
    'Una',
    'Vadodara',
    'Vapi',
    'Varanasi',
    'Vasai-Virar',
    'Vasco da Gama',
    'Vellore',
    'Vijayawada',
    'Visakhapatnam',
    'Warangal',
    'Wardha',
    'Washim',
    'Wokha',
    'Yamunanagar',
    'Yanam',
    'Yavatmal',
    'Ziro',
  ];

  bool get isEditMode {
    return widget.isEditMode ||
        widget.pgName != null ||
        widget.address != null ||
        widget.state != null ||
        widget.city != null ||
        widget.pinCode != null ||
        widget.contactNumber != null;
  }

  @override
  void initState() {
    super.initState();

    if (isEditMode) {
      pgNameController.text = widget.pgName ?? '';
      addressController.text = widget.address ?? '';
      cityController.text = widget.city ?? '';
      pinCodeController.text = widget.pinCode ?? '';
      contactController.text = widget.contactNumber ?? '';

      selectedState = widget.state;
      pgImages = List<String>.from(widget.pgImages ?? []);
    }
  }

  @override
  void dispose() {
    pgNameController.dispose();
    addressController.dispose();
    cityController.dispose();
    pinCodeController.dispose();
    contactController.dispose();

    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      labelStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      floatingLabelStyle: const TextStyle(
        color: AppColors.primaryBlue,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: const TextStyle(
        color: AppColors.textLight,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: AppColors.primaryBlue,
        size: 20,
      ),
      filled: true,
      fillColor: const Color(0xFFF3FAFF),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.primaryBlue,
          width: 1.5,
        ),
      ),
    );
  }

  // Pick PG images.
  Future<void> _pickPgImages() async {
    final remaining = _maxImages - pgImages.length;

    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can add up to 5 photos only'),
        ),
      );
      return;
    }

    try {
      final List<XFile> picked = await _imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      if (picked.isEmpty) return;

      setState(() {
        pgImages.addAll(
          picked
              .take(remaining)
              .map((file) => file.path)
              .where((path) => !pgImages.contains(path)),
        );
      });

      if (picked.length > remaining && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Only 5 photos are allowed'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not pick images. Try again.'),
        ),
      );
    }
  }

  void _removePgImage(int index) {
    setState(() {
      pgImages.removeAt(index);
    });
  }

  // Displays a placeholder when an image cannot be loaded.
  Widget _brokenImagePlaceholder(double size) {
    return Container(
      width: size,
      height: size,
      color: AppColors.border,
      child: const Icon(
        Icons.broken_image_outlined,
        color: AppColors.textLight,
      ),
    );
  }

  // PG images section.
  Widget _buildPgImagesSection() {
    const double thumbSize = 104;

    if (pgImages.isEmpty) {
      return GestureDetector(
        onTap: _pickPgImages,
        child: Container(
          width: double.infinity,
          height: 140,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryBlue.withOpacity(0.10),
                AppColors.primaryBlue.withOpacity(0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.primaryBlue.withOpacity(0.35),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withOpacity(0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add_photo_alternate_rounded,
                  color: AppColors.primaryBlue,
                  size: 26,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Tap to add PG photos',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Up to 5 photos',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.photo_library_rounded,
                    size: 13,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${pgImages.length}/$_maxImages photos',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'First photo is the cover',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: thumbSize + 8,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: pgImages.length +
                (pgImages.length < _maxImages ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              // Add more photos tile.
              if (index == pgImages.length) {
                return GestureDetector(
                  onTap: _pickPgImages,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryBlue.withOpacity(0.10),
                          AppColors.primaryBlue.withOpacity(0.03),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primaryBlue.withOpacity(0.35),
                        width: 1.2,
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          color: AppColors.primaryBlue,
                          size: 28,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Add',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final path = pgImages[index];
              final isNetwork = path.startsWith('http');

              return Container(
                width: thumbSize,
                height: thumbSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withOpacity(0.16),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      isNetwork
                          ? Image.network(
                        path,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _brokenImagePlaceholder(thumbSize),
                      )
                          : Image.file(
                        File(path),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _brokenImagePlaceholder(thumbSize),
                      ),

                      // Cover badge.
                      if (index == 0)
                        Positioned(
                          left: 6,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Cover',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                      // Remove image button.
                      Positioned(
                        top: 6,
                        right: 6,
                        child: GestureDetector(
                          onTap: () => _removePgImage(index),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // State search.
  void _showStateSearch() {
    String searchText = '';
    List<String> filteredStates = List.from(_indianStates);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.82,
              decoration: BoxDecoration(
                color: _screenBackground,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 24,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    children: [
                      Container(
                        width: 46,
                        height: 5,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primaryBlue.withOpacity(0.20),
                                  AppColors.primaryBlue.withOpacity(0.07),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.map_outlined,
                              color: AppColors.primaryBlue,
                              size: 23,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Select State',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkTextBlue,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Search for your state',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        autofocus: true,
                        onChanged: (value) {
                          searchText = value;

                          setModalState(() {
                            filteredStates = _indianStates
                                .where(
                                  (state) => state.toLowerCase().contains(
                                value.toLowerCase(),
                              ),
                            )
                                .toList();
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Search State',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primaryBlue,
                          ),
                          suffixIcon: searchText.isNotEmpty
                              ? IconButton(
                            onPressed: () {
                              searchText = '';

                              setModalState(() {
                                filteredStates =
                                    List.from(_indianStates);
                              });
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                          )
                              : null,
                          filled: true,
                          fillColor: const Color(0xFFF3FAFF),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.primaryBlue,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: filteredStates.isEmpty
                            ? const Center(
                          child: Text(
                            'State not found',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                            : ListView.separated(
                          itemCount: filteredStates.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: AppColors.border,
                          ),
                          itemBuilder: (context, index) {
                            final state = filteredStates[index];

                            return ListTile(
                              contentPadding:
                              const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.primaryBlue
                                          .withOpacity(0.16),
                                      AppColors.primaryBlue
                                          .withOpacity(0.06),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.map_outlined,
                                  color: AppColors.primaryBlue,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                state,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkTextBlue,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14,
                                color: AppColors.textLight,
                              ),
                              onTap: () {
                                setState(() {
                                  selectedState = state;
                                });

                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // City search.
  void _showCitySearch() {
    cityController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        List<String> filteredCities = List.from(_indianCities);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.82,
              decoration: BoxDecoration(
                color: _screenBackground,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 24,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    children: [
                      Container(
                        width: 46,
                        height: 5,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primaryBlue.withOpacity(0.20),
                                  AppColors.primaryBlue.withOpacity(0.07),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.location_city_rounded,
                              color: AppColors.primaryBlue,
                              size: 23,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Select City',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkTextBlue,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Search for your city',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        autofocus: true,
                        controller: cityController,
                        onChanged: (value) {
                          setModalState(() {
                            filteredCities = _indianCities
                                .where(
                                  (city) => city.toLowerCase().contains(
                                value.toLowerCase(),
                              ),
                            )
                                .toList();
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Search City',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primaryBlue,
                          ),
                          suffixIcon: cityController.text.isNotEmpty
                              ? IconButton(
                            onPressed: () {
                              cityController.clear();

                              setModalState(() {
                                filteredCities =
                                    List.from(_indianCities);
                              });
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                          )
                              : null,
                          filled: true,
                          fillColor: const Color(0xFFF3FAFF),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.primaryBlue,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: filteredCities.isEmpty
                            ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_off_outlined,
                                size: 45,
                                color: AppColors.textLight,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'City not found',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Try searching with another name',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ],
                          ),
                        )
                            : ListView.separated(
                          itemCount: filteredCities.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: AppColors.border,
                          ),
                          itemBuilder: (context, index) {
                            final city = filteredCities[index];

                            return ListTile(
                              contentPadding:
                              const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppColors.primaryBlue
                                          .withOpacity(0.16),
                                      AppColors.primaryBlue
                                          .withOpacity(0.06),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.location_city_rounded,
                                  color: AppColors.primaryBlue,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                city,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkTextBlue,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14,
                                color: AppColors.textLight,
                              ),
                              onTap: () {
                                cityController.text = city;
                                Navigator.pop(context);
                                setState(() {});
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Section header.
  Widget _sectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryBlue.withOpacity(0.20),
                AppColors.primaryBlue.withOpacity(0.07),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: AppColors.primaryBlue,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkTextBlue,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _screenBackground,
      body: Stack(
        children: [
          // Light blue gradient background.
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFF5F9FF),
                  Color(0xFFF8FAFC),
                  Color(0xFFEAF3FF),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Background decoration.
          Positioned(
            top: -85,
            right: -75,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 270,
            left: -130,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.045),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 22),

                  // Top brand row.
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryBlue.withOpacity(0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.apartment_rounded,
                          color: AppColors.primaryBlue,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ApnaPG',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Property setup',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: AppColors.primaryBlue.withOpacity(0.18),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 14,
                              color: AppColors.primaryBlue,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Email verified',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),

                  // Page heading.
                  Text(
                    isEditMode ? 'Edit PG Details' : 'Set Up Your PG',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: AppColors.darkTextBlue,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    isEditMode
                        ? 'Update your property details below.'
                        : 'Add your property details to get started.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Form card.
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: AppColors.border.withOpacity(0.8),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryBlue.withOpacity(0.10),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeader(
                          title: 'Property details',
                          subtitle: 'Tell us about your PG',
                          icon: Icons.home_work_outlined,
                        ),

                        const SizedBox(height: 22),

                        // PG name.
                        SizedBox(
                          height: 54,
                          child: TextField(
                            controller: pgNameController,
                            keyboardType: TextInputType.text,
                            textCapitalization: TextCapitalization.words,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.darkTextBlue,
                            ),
                            decoration: _inputDecoration(
                              label: 'PG Name',
                              hintText: 'Enter your PG name',
                              icon: Icons.home_work_outlined,
                            ),
                          ),
                        ),

                        const SizedBox(height: 17),

                        // PG address.
                        TextField(
                          controller: addressController,
                          keyboardType: TextInputType.streetAddress,
                          textCapitalization: TextCapitalization.words,
                          minLines: 2,
                          maxLines: 2,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.darkTextBlue,
                          ),
                          decoration: _inputDecoration(
                            label: 'PG Address',
                            hintText: 'Enter your complete PG address',
                            icon: Icons.location_on_outlined,
                          ),
                        ),

                        const SizedBox(height: 22),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 22),

                        _sectionHeader(
                          title: 'Location details',
                          subtitle: 'Where is your PG located?',
                          icon: Icons.location_on_outlined,
                        ),

                        const SizedBox(height: 20),

                        // State search.
                        GestureDetector(
                          onTap: _showStateSearch,
                          child: AbsorbPointer(
                            child: SizedBox(
                              height: 54,
                              child: TextField(
                                controller: TextEditingController(
                                  text: selectedState ?? '',
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.darkTextBlue,
                                ),
                                decoration: _inputDecoration(
                                  label: 'State',
                                  icon: Icons.map_outlined,
                                  hintText: 'Search and select your state',
                                ).copyWith(
                                  suffixIcon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.primaryBlue,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 17),

                        // City search.
                        GestureDetector(
                          onTap: _showCitySearch,
                          child: AbsorbPointer(
                            child: SizedBox(
                              height: 54,
                              child: TextField(
                                controller: cityController,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.darkTextBlue,
                                ),
                                decoration: _inputDecoration(
                                  label: 'City',
                                  hintText: 'Search and select your city',
                                  icon: Icons.location_city_outlined,
                                ).copyWith(
                                  suffixIcon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.primaryBlue,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 17),

                        // PIN code.
                        SizedBox(
                          height: 54,
                          child: TextField(
                            controller: pinCodeController,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.darkTextBlue,
                            ),
                            decoration: _inputDecoration(
                              label: 'Pin Code',
                              hintText: 'Enter 6 digit pin code',
                              icon: Icons.pin_drop_outlined,
                            ).copyWith(counterText: ''),
                          ),
                        ),

                        const SizedBox(height: 22),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 22),

                        _sectionHeader(
                          title: 'Contact details',
                          subtitle: 'How can people contact you?',
                          icon: Icons.contact_phone_outlined,
                        ),

                        const SizedBox(height: 20),

                        // Contact number.
                        SizedBox(
                          height: 54,
                          child: TextField(
                            controller: contactController,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.darkTextBlue,
                            ),
                            decoration: _inputDecoration(
                              label: 'Contact Number',
                              hintText: 'Enter contact number',
                              icon: Icons.phone_outlined,
                            ).copyWith(counterText: ''),
                          ),
                        ),

                        const SizedBox(height: 22),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 22),

                        _sectionHeader(
                          title: 'PG photos',
                          subtitle: 'Optional',
                          icon: Icons.photo_library_outlined,
                        ),

                        const SizedBox(height: 20),

                        _buildPgImagesSection(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Continue or save button.
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryBlue.withOpacity(0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () async {
                          final pgData = {
                            'pgName': pgNameController.text.trim(),
                            'address': addressController.text.trim(),
                            'state': selectedState ?? '',
                            'city': cityController.text.trim(),
                            'pinCode': pinCodeController.text.trim(),
                            'contactNumber': contactController.text.trim(),
                          };

                          // Edit existing PG.
                          if (isEditMode) {
                            if (widget.pgId == null || widget.pgId! <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Valid PG ID is required.'),
                                ),
                              );
                              return;
                            }

                            try {
                              // Keep an existing server image URL if the
                              // selected first image is a local device path.
                              final existingCoverPhoto = widget.pgImages
                                  ?.where(
                                    (image) => image.startsWith('http'),
                              )
                                  .firstOrNull ??
                                  '';

                              final coverPhoto = pgImages.isNotEmpty &&
                                  pgImages.first.startsWith('http')
                                  ? pgImages.first
                                  : existingCoverPhoto;

                              final response = await ApiService.updatePG(
                                pgId: widget.pgId!,
                                pgName: pgData['pgName'] ?? '',
                                address: pgData['address'] ?? '',
                                state: pgData['state'] ?? '',
                                city: pgData['city'] ?? '',
                                pinCode: pgData['pinCode'] ?? '',
                                contactNumber: pgData['contactNumber'] ?? '',
                                coverPhoto: coverPhoto,
                              );

                              if (!mounted) return;

                              if (response['success'] == true) {
                                Navigator.pop(context, {
                                  ...pgData,
                                  'id': widget.pgId,
                                  'pgId': widget.pgId,
                                  'pg_id': widget.pgId,
                                  'pgImages': List<String>.from(pgImages),
                                  'coverPhoto': coverPhoto,
                                });
                              }
                            } catch (e) {
                              if (!mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Unable to update PG: ${e.toString().replaceFirst('Exception: ', '')}',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }

                            return;
                          }

                          // Add a new PG.
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PGConfigurationScreen(
                                pgName: pgData['pgName']!,
                                address: pgData['address']!,
                                state: pgData['state']!,
                                city: pgData['city']!,
                                pinCode: pgData['pinCode']!,
                                contactNumber: pgData['contactNumber']!,
                                pgImages: List<String>.from(pgImages),
                                coverPhoto: pgImages.isNotEmpty
                                    ? pgImages.first
                                    : '',
                              ),
                            ),
                          );

                          // Send complete PG data back to Dashboard.
                          if (result != null && mounted) {
                            if (result is Map) {
                              Navigator.pop(context, {
                                ...result,
                                'pgImages': List<String>.from(pgImages),
                                'coverPhoto': pgImages.isNotEmpty
                                    ? pgImages.first
                                    : '',
                              });
                            } else {
                              Navigator.pop(context, result);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shadowColor: AppColors.primaryBlue.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isEditMode ? 'Save' : 'Continue',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              isEditMode
                                  ? Icons.check_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Security note.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 14,
                        color: AppColors.textSecondary.withOpacity(0.8),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Your property details stay secure',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}