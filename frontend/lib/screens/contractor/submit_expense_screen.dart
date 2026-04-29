import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/expense_provider.dart';
import '../../config/theme_config.dart';

class SubmitExpenseScreen extends StatefulWidget {
  final String projectId;
  final String contractorId;

  const SubmitExpenseScreen({
    Key? key,
    required this.projectId,
    required this.contractorId,
  }) : super(key: key);

  @override
  State<SubmitExpenseScreen> createState() => _SubmitExpenseScreenState();
}

class _SubmitExpenseScreenState extends State<SubmitExpenseScreen> {
  late TextEditingController _itemNameController;
  late TextEditingController _quantityController;
  late TextEditingController _pricePerUnitController;
  late TextEditingController _descriptionController;
  
  // Category-specific controllers
  late TextEditingController _workersController;
  late TextEditingController _daysController;
  late TextEditingController _wageController;
  late TextEditingController _distanceController;
  late TextEditingController _vehicleController;
  late TextEditingController _equipmentController;
  late TextEditingController _rentalDaysController;

  String _selectedCategory = 'Material';
  bool _isLoading = false;

  final List<String> _categories = [
    'Material',
    'Labor',
    'Transport',
    'Equipment',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _itemNameController = TextEditingController();
    _quantityController = TextEditingController();
    _pricePerUnitController = TextEditingController();
    _descriptionController = TextEditingController();
    _workersController = TextEditingController();
    _daysController = TextEditingController();
    _wageController = TextEditingController();
    _distanceController = TextEditingController();
    _vehicleController = TextEditingController();
    _equipmentController = TextEditingController();
    _rentalDaysController = TextEditingController();
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _quantityController.dispose();
    _pricePerUnitController.dispose();
    _descriptionController.dispose();
    _workersController.dispose();
    _daysController.dispose();
    _wageController.dispose();
    _distanceController.dispose();
    _vehicleController.dispose();
    _equipmentController.dispose();
    _rentalDaysController.dispose();
    super.dispose();
  }

  Future<void> _submitExpense() async {
    setState(() => _isLoading = true);

    try {
      Map<String, dynamic>? categoryData;
      double? totalAmount;
      String itemName = '';

      // Build category-specific data
      switch (_selectedCategory.toLowerCase()) {
        case 'labor':
          final workers = int.tryParse(_workersController.text) ?? 0;
          final days = int.tryParse(_daysController.text) ?? 0;
          final wage = double.tryParse(_wageController.text) ?? 0;
          
          if (workers == 0 || days == 0 || wage == 0) {
            _showError('Please fill in workers, days, and wage');
            setState(() => _isLoading = false);
            return;
          }
          
          if (_descriptionController.text.isEmpty) {
            _showError('Please fill in description');
            setState(() => _isLoading = false);
            return;
          }
          
          itemName = _descriptionController.text;
          totalAmount = workers * days * wage;
          categoryData = {
            'workers': workers,
            'days': days,
            'wage': wage,
          };
          break;

        case 'transport':
          final distance = double.tryParse(_distanceController.text) ?? 0;
          final costPerKm = double.tryParse(_pricePerUnitController.text) ?? 0;
          
          if (distance == 0 || costPerKm == 0) {
            _showError('Please fill in distance and cost per km');
            setState(() => _isLoading = false);
            return;
          }
          
          if (_vehicleController.text.isEmpty) {
            _showError('Please fill in vehicle type');
            setState(() => _isLoading = false);
            return;
          }
          
          itemName = _vehicleController.text;
          totalAmount = distance * costPerKm;
          categoryData = {
            'distance': distance,
            'vehicle': _vehicleController.text,
            'cost_per_km': costPerKm,
          };
          break;

        case 'equipment':
          final rentalDays = int.tryParse(_rentalDaysController.text) ?? 0;
          final dailyRate = double.tryParse(_pricePerUnitController.text) ?? 0;
          
          if (rentalDays == 0 || dailyRate == 0) {
            _showError('Please fill in rental days and daily rate');
            setState(() => _isLoading = false);
            return;
          }
          
          if (_equipmentController.text.isEmpty) {
            _showError('Please fill in equipment name');
            setState(() => _isLoading = false);
            return;
          }
          
          itemName = _equipmentController.text;
          totalAmount = rentalDays * dailyRate;
          categoryData = {
            'equipment': _equipmentController.text,
            'rental_days': rentalDays,
            'daily_rate': dailyRate,
          };
          break;

        case 'material':
        default:
          if (_itemNameController.text.isEmpty) {
            _showError('Please fill in item name');
            setState(() => _isLoading = false);
            return;
          }
          
          final quantity = double.tryParse(_quantityController.text) ?? 0;
          final pricePerUnit = double.tryParse(_pricePerUnitController.text) ?? 0;
          
          if (quantity == 0 || pricePerUnit == 0) {
            _showError('Please fill in quantity and price per unit');
            setState(() => _isLoading = false);
            return;
          }
          
          itemName = _itemNameController.text;
          totalAmount = quantity * pricePerUnit;
          categoryData = {
            'quantity': quantity,
            'price_per_unit': pricePerUnit,
          };
          break;
      }

      await context.read<ExpenseProvider>().submitExpense(
        projectId: widget.projectId,
        contractorId: widget.contractorId,
        type: _selectedCategory,
        description: itemName,
        amount: totalAmount ?? 0,
        categoryData: categoryData ?? {},
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense submitted successfully')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Expense'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Selection
            const Text(
              'Category',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ThemeConfig.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: ThemeConfig.borderColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButton<String>(
                value: _selectedCategory,
                isExpanded: true,
                underline: const SizedBox(),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
            ),
            const SizedBox(height: 24),

            // Category-specific fields
            _buildCategoryFields(),

            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitExpense,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Submit Expense',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFields() {
    switch (_selectedCategory.toLowerCase()) {
      case 'labor':
        return _buildLaborFields();
      case 'transport':
        return _buildTransportFields();
      case 'equipment':
        return _buildEquipmentFields();
      case 'material':
      default:
        return _buildMaterialFields();
    }
  }

  Widget _buildMaterialFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField('Item Name', _itemNameController, 'e.g., Cement, Bricks'),
        const SizedBox(height: 16),
        _buildTextField('Quantity', _quantityController, 'Enter quantity',
            keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTextField('Price Per Unit (₹)', _pricePerUnitController,
            'Enter price per unit',
            keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTotalDisplay(
          double.tryParse(_quantityController.text) ?? 0,
          double.tryParse(_pricePerUnitController.text) ?? 0,
        ),
      ],
    );
  }

  Widget _buildLaborFields() {
    final workers = int.tryParse(_workersController.text) ?? 0;
    final days = int.tryParse(_daysController.text) ?? 0;
    final wage = double.tryParse(_wageController.text) ?? 0;
    final total = workers * days * wage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField('Description', _descriptionController,
            'e.g., Concrete pouring, Brick laying'),
        const SizedBox(height: 16),
        _buildTextField('Number of Workers', _workersController, 'Enter number',
            keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTextField('Number of Days', _daysController, 'Enter days',
            keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTextField('Daily Wage (₹)', _wageController, 'Enter wage per day',
            keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTotalDisplay(workers.toDouble(), days * wage),
      ],
    );
  }

  Widget _buildTransportFields() {
    final distance = double.tryParse(_distanceController.text) ?? 0;
    final costPerKm = double.tryParse(_pricePerUnitController.text) ?? 0;
    final total = distance * costPerKm;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField('Vehicle Type', _vehicleController,
            'e.g., Truck, Auto, Tempo'),
        const SizedBox(height: 16),
        _buildTextField('Distance (km)', _distanceController, 'Enter distance',
            keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTextField('Cost Per km (₹)', _pricePerUnitController,
            'Enter cost per km',
            keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTotalDisplay(distance, costPerKm),
      ],
    );
  }

  Widget _buildEquipmentFields() {
    final rentalDays = int.tryParse(_rentalDaysController.text) ?? 0;
    final dailyRate = double.tryParse(_pricePerUnitController.text) ?? 0;
    final total = rentalDays * dailyRate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField('Equipment Name', _equipmentController,
            'e.g., Excavator, Crane, Mixer'),
        const SizedBox(height: 16),
        _buildTextField('Rental Days', _rentalDaysController, 'Enter days',
            keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTextField('Daily Rate (₹)', _pricePerUnitController,
            'Enter daily rate',
            keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTotalDisplay(rentalDays.toDouble(), dailyRate),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ThemeConfig.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(hintText: hint),
          keyboardType: keyboardType,
          enabled: !_isLoading,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildTotalDisplay(double value1, double value2) {
    final total = value1 * value2;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeConfig.primaryLight,
        border: Border.all(color: ThemeConfig.primaryColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Total Amount',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ThemeConfig.textPrimary,
            ),
          ),
          Text(
            '₹${total.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: ThemeConfig.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
