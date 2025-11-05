import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:frontend/widgets/custom_button.dart';

class PersonalChallengeContainer extends StatefulWidget {
  @override
  _PersonalChallengeContainerState createState() => _PersonalChallengeContainerState();
}

class _PersonalChallengeContainerState extends State<PersonalChallengeContainer> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 30),
      width: 350,
      height: 190,
      decoration: BoxDecoration(
        color: Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(17.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4), // shadow color
            spreadRadius: 1, // how much the shadow spreads
            blurRadius: 2, // blur effect
            offset: Offset(0, 3), // x and y offset
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Padding(
            padding: EdgeInsets.only(right:120),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset("assets/icons/personal.svg"),
                Text(
                  '  Personal Challenge',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Text('Ask someone what they do for work or study. '),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                height: 50,
                width: 200,
                decoration: BoxDecoration(
                  color: Color(0xFFE4D9FF),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4), // shadow color
                      spreadRadius: 1, // how much the shadow spreads
                      blurRadius: 2, // blur effect
                      offset: Offset(0, 3), // x and y offset
                    ),
                  ],
                ),
                alignment: Alignment.center, // center the text
                child: Text(
                  "23:59:59",
                  style: TextStyle(
                    fontSize: 17,
                    color: Colors.black, // same color as button text
                  ),
                ),
              ),
              CustomButton(text:"Done", textColor:Colors.white, backgroundColor:Color(0xFF2F793A), onPressed:() => print("hello"))
            ],
          ),

        ],
      ),
    );
  }
}
