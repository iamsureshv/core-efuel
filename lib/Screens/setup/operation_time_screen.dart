import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';

class OperationalHoursPage extends StatefulWidget {
  @override
  _OperationalHoursPageState createState() => _OperationalHoursPageState();
}

class _OperationalHoursPageState extends State<OperationalHoursPage> {
  List<ShiftTime> shiftTimes = List.generate(3, (_) => ShiftTime());

  Future<void> _selectTime(int index, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        if (isStartTime) {
          shiftTimes[index].startTime = picked;
        } else {
          shiftTimes[index].endTime = picked;
        }
      });
    }
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return '__ : __';
    return time.format(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // /// Title
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     Text(
          //       '6. Operational Hours',
          //       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          //     ),
          //     Icon(Icons.remove),
          //   ],
          // ),
          // SizedBox(height: 16),
      
          // /// Shift rows
          ...List.generate(3, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What are the operating hours for the Shift ${index + 1}?',
                    style:AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      /// Start Time
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectTime(index, true),
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: InputDecoration(
                                hintText:
                                    _formatTime(shiftTimes[index].startTime),
                                suffixIcon: Icon(Icons.access_time , color: Constant.BLACK_SECONDARY,),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
      
                      /// End Time
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectTime(index, false),
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: InputDecoration(
                                hintText:
                                    _formatTime(shiftTimes[index].endTime),
                                suffixIcon: Icon(Icons.access_time , color: Constant.BLACK_SECONDARY,),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class ShiftTime {
  TimeOfDay? startTime;
  TimeOfDay? endTime;
}
