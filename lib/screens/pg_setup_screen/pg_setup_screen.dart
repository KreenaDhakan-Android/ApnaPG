
import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';

class PgSetupScreen extends StatefulWidget {
  const PgSetupScreen({super.key});

  @override
  State<PgSetupScreen> createState() => _PgSetupScreenState();
}

class _PgSetupScreenState extends State<PgSetupScreen> {
  final TextEditingController pgNameController = TextEditingController();
  final TextEditingController pgAddressController = TextEditingController();
  final TextEditingController contactController = TextEditingController();

  String selectedState = '';
  String selectedCity = '';

  final List<String> states = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    'Andaman and Nicobar Islands',
    'Chandigarh',
    'Dadra and Nagar Haveli and Daman and Diu',
    'Delhi',
    'Jammu and Kashmir',
    'Ladakh',
    'Lakshadweep',
    'Puducherry',
  ];

  // Common cities for each state and union territory.
  final Map<String, List<String>> cityOptions = {
    'Andhra Pradesh': [
      'Visakhapatnam', 'Vijayawada', 'Guntur', 'Tirupati',
      'Nellore', 'Kurnool', 'Rajahmundry', 'Kakinada',
      'Anantapur', 'Amaravati',
    ],
    'Arunachal Pradesh': [
      'Itanagar', 'Naharlagun', 'Tawang', 'Pasighat',
      'Ziro', 'Bomdila',
    ],
    'Assam': [
      'Guwahati', 'Silchar', 'Dibrugarh', 'Jorhat',
      'Tezpur', 'Nagaon', 'Tinsukia',
    ],
    'Bihar': [
      'Patna', 'Gaya', 'Bhagalpur', 'Muzaffarpur',
      'Darbhanga', 'Purnia', 'Bihar Sharif',
    ],
    'Chhattisgarh': [
      'Raipur', 'Bhilai', 'Bilaspur', 'Korba',
      'Durg', 'Rajnandgaon', 'Jagdalpur',
    ],
    'Goa': [
      'Panaji', 'Margao', 'Vasco da Gama', 'Mapusa',
      'Ponda', 'Bicholim',
    ],
    'Gujarat': [
      'Ahmedabad', 'Surat', 'Vadodara', 'Rajkot',
      'Gandhinagar', 'Bhavnagar', 'Jamnagar', 'Junagadh',
      'Anand', 'Morbi',
    ],
    'Haryana': [
      'Gurugram', 'Faridabad', 'Panipat', 'Ambala',
      'Hisar', 'Karnal', 'Rohtak', 'Sonipat',
    ],
    'Himachal Pradesh': [
      'Shimla', 'Dharamshala', 'Manali', 'Solan',
      'Mandi', 'Kullu', 'Hamirpur',
    ],
    'Jharkhand': [
      'Ranchi', 'Jamshedpur', 'Dhanbad', 'Bokaro',
      'Deoghar', 'Hazaribagh', 'Giridih',
    ],
    'Karnataka': [
      'Bengaluru', 'Mysuru', 'Mangaluru', 'Hubballi',
      'Belagavi', 'Kalaburagi', 'Davangere', 'Shivamogga',
      'Tumakuru', 'Udupi',
    ],
    'Kerala': [
      'Thiruvananthapuram', 'Kochi', 'Kozhikode',
      'Thrissur', 'Kollam', 'Kannur', 'Kottayam',
      'Palakkad', 'Alappuzha',
    ],
    'Madhya Pradesh': [
      'Indore', 'Bhopal', 'Jabalpur', 'Gwalior',
      'Ujjain', 'Sagar', 'Dewas', 'Satna',
      'Rewa', 'Ratlam',
    ],
    'Maharashtra': [
      'Mumbai', 'Pune', 'Thane', 'Navi Mumbai',
      'Nashik', 'Nagpur', 'Chhatrapati Sambhajinagar',
      'Solapur', 'Kolhapur', 'Amravati', 'Nanded',
      'Jalgaon', 'Vasai-Virar', 'Palghar',
    ],
    'Manipur': [
      'Imphal', 'Thoubal', 'Bishnupur', 'Churachandpur',
    ],
    'Meghalaya': [
      'Shillong', 'Tura', 'Jowai', 'Nongpoh',
    ],
    'Mizoram': [
      'Aizawl', 'Lunglei', 'Champhai', 'Serchhip',
    ],
    'Nagaland': [
      'Kohima', 'Dimapur', 'Mokokchung', 'Wokha',
    ],
    'Odisha': [
      'Bhubaneswar', 'Cuttack', 'Rourkela', 'Puri',
      'Sambalpur', 'Berhampur', 'Balasore',
    ],
    'Punjab': [
      'Ludhiana', 'Amritsar', 'Jalandhar', 'Patiala',
      'Bathinda', 'Mohali', 'Pathankot', 'Hoshiarpur',
    ],
    'Rajasthan': [
      'Jaipur', 'Jodhpur', 'Udaipur', 'Kota',
      'Ajmer', 'Bikaner', 'Alwar', 'Bharatpur',
      'Sikar', 'Jaisalmer',
    ],
    'Sikkim': [
      'Gangtok', 'Namchi', 'Gyalshing', 'Mangan',
    ],
    'Tamil Nadu': [
      'Chennai', 'Coimbatore', 'Madurai', 'Tiruchirappalli',
      'Salem', 'Tiruppur', 'Erode', 'Vellore',
      'Thoothukudi', 'Thanjavur',
    ],
    'Telangana': [
      'Hyderabad', 'Warangal', 'Karimnagar', 'Nizamabad',
      'Khammam', 'Mahbubnagar', 'Siddipet',
    ],
    'Tripura': [
      'Agartala', 'Udaipur', 'Dharmanagar', 'Kailashahar',
    ],
    'Uttar Pradesh': [
      'Lucknow', 'Noida', 'Ghaziabad', 'Kanpur',
      'Agra', 'Varanasi', 'Prayagraj', 'Meerut',
      'Gorakhpur', 'Bareilly', 'Mathura', 'Jhansi',
    ],
    'Uttarakhand': [
      'Dehradun', 'Haridwar', 'Rishikesh', 'Haldwani',
      'Roorkee', 'Rudrapur', 'Kashipur',
    ],
    'West Bengal': [
      'Kolkata', 'Howrah', 'Siliguri', 'Durgapur',
      'Asansol', 'Darjeeling', 'Kharagpur', 'Bardhaman',
    ],
    'Andaman and Nicobar Islands': [
      'Port Blair', 'Diglipur', 'Rangat', 'Mayabunder',
    ],
    'Chandigarh': [
      'Chandigarh',
    ],
    'Dadra and Nagar Haveli and Daman and Diu': [
      'Daman', 'Diu', 'Silvassa',
    ],
    'Delhi': [
      'New Delhi', 'Dwarka', 'Rohini', 'Saket',
      'Karol Bagh', 'Shahdara',
    ],
    'Jammu and Kashmir': [
      'Srinagar', 'Jammu', 'Anantnag', 'Baramulla',
      'Udhampur', 'Kathua',
    ],
    'Ladakh': [
      'Leh', 'Kargil',
    ],
    'Lakshadweep': [
      'Kavaratti', 'Agatti', 'Minicoy', 'Andrott',
    ],
    'Puducherry': [
      'Puducherry', 'Karaikal', 'Mahe', 'Yanam',
    ],
  };

  @override
  void dispose() {
    pgNameController.dispose();
    pgAddressController.dispose();
    contactController.dispose();
    super.dispose();
  }

  // Opens a searchable selection dialog.
  Future<String?> _showSearchDialog({
    required String title,
    required List<String> options,
  }) async {
    final TextEditingController searchController =
    TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final filteredOptions = options.where((option) {
              return option.toLowerCase().contains(
                searchController.text.trim().toLowerCase(),
              );
            }).toList();

            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  color: AppColors.darkTextBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 350,
                child: Column(
                  children: [
                    TextField(
                      controller: searchController,
                      autofocus: true,
                      style: const TextStyle(
                        color: AppColors.darkTextBlue,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search $title...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.primaryBlue,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.border,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.primaryBlue,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onChanged: (value) {
                        setDialogState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: filteredOptions.isEmpty
                          ? const Center(
                        child: Text(
                          'No results found',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      )
                          : ListView.builder(
                        itemCount: filteredOptions.length,
                        itemBuilder: (context, index) {
                          final option = filteredOptions[index];

                          return ListTile(
                            dense: true,
                            title: Text(
                              option,
                              style: const TextStyle(
                                color: AppColors.darkTextBlue,
                                fontSize: 14,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(dialogContext, option);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    searchController.dispose();
    return result;
  }

  Future<void> _selectState() async {
    final state = await _showSearchDialog(
      title: 'Select State',
      options: states,
    );

    if (state != null && mounted) {
      setState(() {
        selectedState = state;
        selectedCity = '';
      });
    }
  }

  Future<void> _selectCity() async {
    if (selectedState.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a state first'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final cities = cityOptions[selectedState] ?? [];

    final city = await _showSearchDialog(
      title: 'Select City',
      options: cities,
    );

    if (city != null && mounted) {
      setState(() {
        selectedCity = city;
      });
    }
  }

  // CONTINUE BUTTON
  void _continue() {
    final pgName = pgNameController.text.trim();
    final pgAddress = pgAddressController.text.trim();
    final contact = contactController.text.trim();

    if (pgName.isEmpty ||
        pgAddress.isEmpty ||
        selectedState.isEmpty ||
        selectedCity.isEmpty ||
        contact.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!RegExp(r'^[0-9]{10}$').hasMatch(contact)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit contact number'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('PG details completed successfully!'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Add navigation to the next screen here.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.darkTextBlue,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Set Up Your PG',
          style: TextStyle(
            color: AppColors.darkTextBlue,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primaryBlue,
                      AppColors.darkBlue,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withOpacity(0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.apartment_rounded,
                      color: AppColors.white,
                      size: 38,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Let’s set up your PG!',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Enter your property details to get started '
                          'with ApnaPG.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'PG Details',
                style: TextStyle(
                  color: AppColors.darkTextBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Provide the basic information about your property.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 22),

              // PG NAME
              _buildLabel('PG Name'),
              const SizedBox(height: 9),
              _buildTextField(
                controller: pgNameController,
                hintText: 'Enter your PG name',
                icon: Icons.business_outlined,
              ),

              const SizedBox(height: 20),

              // PG ADDRESS
              _buildLabel('PG Address'),
              const SizedBox(height: 9),
              _buildTextField(
                controller: pgAddressController,
                hintText: 'Enter complete PG address',
                icon: Icons.location_on_outlined,
                maxLines: 3,
              ),

              const SizedBox(height: 20),

              // STATE AND CITY
              _buildLabel('State and City'),
              const SizedBox(height: 9),

              _buildSearchDropdown(
                hintText: 'Select State',
                selectedValue: selectedState,
                icon: Icons.map_outlined,
                onTap: _selectState,
              ),

              const SizedBox(height: 12),

              _buildSearchDropdown(
                hintText: 'Select City',
                selectedValue: selectedCity,
                icon: Icons.location_city_outlined,
                onTap: _selectCity,
              ),

              const SizedBox(height: 20),

              // CONTACT NUMBER
              _buildLabel('Contact Number'),
              const SizedBox(height: 9),
              _buildTextField(
                controller: contactController,
                hintText: 'Enter 10-digit mobile number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                maxLength: 10,
              ),

              const SizedBox(height: 30),

              // CONTINUE BUTTON
              SizedBox(
                width: double.infinity,
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.primaryBlue,
                        AppColors.darkBlue,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withOpacity(0.22),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _continue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: AppColors.white,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 9),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              const Center(
                child: Text(
                  'You can manage your PG details later.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // FIELD LABEL
  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.darkTextBlue,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // SEARCHABLE DROPDOWN FIELD
  Widget _buildSearchDropdown({
    required String hintText,
    required String selectedValue,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 17,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: AppColors.border.withOpacity(0.75),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppColors.primaryBlue,
              size: 21,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selectedValue.isEmpty ? hintText : selectedValue,
                style: TextStyle(
                  color: selectedValue.isEmpty
                      ? AppColors.textLight
                      : AppColors.darkTextBlue,
                  fontSize: 13,
                  fontWeight: selectedValue.isEmpty
                      ? FontWeight.normal
                      : FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.textSecondary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  // REUSABLE TEXT FIELD
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      style: const TextStyle(
        color: AppColors.darkTextBlue,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: AppColors.textLight,
          fontSize: 13,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 14, right: 10),
          child: Icon(
            icon,
            color: AppColors.primaryBlue,
            size: 21,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 45,
          minHeight: 45,
        ),
        filled: true,
        fillColor: AppColors.surface,
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: AppColors.border.withOpacity(0.65),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: AppColors.border.withOpacity(0.75),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
