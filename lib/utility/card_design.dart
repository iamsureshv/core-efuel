// import 'package:efuelsoft/Screens/Customer_Attedent.dart/Customer_attedent.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/dashborad_card_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';


class AddCardScreen extends StatelessWidget {
  final List<DashboardCard> cards;

  const AddCardScreen({
    super.key,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      crossAxisCount: Constant.MAX_LINE_2,
      children: cards.map((card) {
        return Utils.cardDisplayContainers(
          context,
          card.title,
          card.icon,
          card.destinationScreen,
          card.backgroundColor,
        );
      }).toList(),
    );
  }
}
