import 'package:flutter/material.dart';

class DealerMarginScreen extends StatelessWidget {
  final TextEditingController msController = TextEditingController();
  final TextEditingController xp95Controller = TextEditingController();
  final TextEditingController hsdController = TextEditingController();
  final TextEditingController xgController = TextEditingController();
  final TextEditingController cngController = TextEditingController();
  final TextEditingController lpgController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
         
      // padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
        
      
    
          /// MS & XP 95
          Row(
            children: [
              _buildNumberField(label: 'MS', controller: msController),
              SizedBox(width: 12),
              _buildNumberField(label: 'XP 95', controller: xp95Controller),
            ],
          ),
          SizedBox(height: 12),
    
          /// HSD & XG
          Row(
            children: [
              _buildNumberField(label: 'HSD', controller: hsdController),
              SizedBox(width: 12),
              _buildNumberField(label: 'XG', controller: xgController),
            ],
          ),
          SizedBox(height: 12),
    
          /// CNG & LPG
          Row(
            children: [
              _buildNumberField(label: 'CNG', controller: cngController),
              SizedBox(width: 12),
              _buildNumberField(label: 'LPG', controller: lpgController),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberField({required String label, required TextEditingController controller}) {
    return Expanded(
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          hintText: 'Enter Number',
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
