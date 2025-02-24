import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:flutter/material.dart';

class ShiftDetailsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var width=MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: const Text("On Shift"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
           
            NavUtil.onBackPressed(context);
          },
          
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding:  EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildShiftSection(
              context,
              title: "Shift Start",
              data: [
                {"Pump SNo": "2100107"},
                {"Date": "09-Oct-2024"},
                {"Time": "06:01 am"},
                {"Day": "Wednesday"},
              ],
              viewPhotos: true,
            ),
             SizedBox(height: Constant.CONTAINER_SIZE_16),
            _buildShiftSection(
              context,
              title: "Shift End",
              data: [
                {"Date": "09-Oct-2024"},
                {"Time": "03:01 pm"},
                {"Day": "Wednesday"},
                {"Nozzle No 1 Sale": "6869.920"},
                {"Nozzle No 2 Sale": "4590.000"},
                {"Lubricant Sale": "10"},
              ],
              viewPhotos: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShiftSection(
    BuildContext context, {
    required String title,
    required List<Map<String, String>> data,
    bool viewPhotos = false,
    
  }) {
     var width=MediaQuery.of(context).size.width;
    return Container(
      padding:  EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      decoration: BoxDecoration(
        color: Constant.greycolor,
        borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
        boxShadow: [
          BoxShadow(
            color: Constant.black.withOpacity(0.1),
            blurRadius: Constant.SIZE_08,
            offset: Offset(Constant.SIZE_00, Constant.SIZE_02),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style:  TextStyle(
                  fontSize: Constant.CONTAINER_SIZE_18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (viewPhotos)
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    "View Photos",
                    style: TextStyle(color: Constant.black),
                  ),
                ),
            ],
          ),
           SizedBox(height: Constant.SIZE_08),
          ...data.map((entry) {
            final key = entry.keys.first;
            final value = entry.values.first;
            return Column(
              children: [
                Padding(
                  padding:  EdgeInsets.symmetric(vertical: Constant.SIZE_04), 
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: Constant.MAX_LINE_3,
                        child: Text(
                          key,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      SizedBox(width:width/5),
                      const Text(" : "),
                      Expanded(
                        flex: Constant.MAX_LINE_5,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(value)),
                      ),
                    ],
                  ),
                ),
                const Divider(),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }
}
