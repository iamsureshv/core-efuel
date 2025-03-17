import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class SalesDetailsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: CustomAppBar(
          leading: IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            onPressed: () {
              NavUtil.onBackPressed(context);
            },
          ),
          title: Text("Sales Details"),
          // centerTitle: true,
        ),
        body: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("10/10/2024", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total Amount", style: TextStyle(fontSize: 16)),
                    Text("₹ 750", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  ChoiceChip(
                    label: Text("Lubricant"),
                    selected: true,
                  ),
                  SizedBox(width: 8),
                  ChoiceChip(
                    label: Text("Snack"),
                    selected: false,
                  ),
                ],
              ),
              SizedBox(height: 10),
              Theme(
                    data: Theme.of(context)
                                  .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text("1. Castrol"),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Align( alignment: Alignment.centerLeft,  child: Text("Details about Castrol")),
                    ),
                  ],
                ),
              ),
              ExpansionTile(
                title: Text("2. Motul (2)"),
                children: [
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Align( alignment: Alignment.centerLeft,   child: Text("Details about Motul")),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
