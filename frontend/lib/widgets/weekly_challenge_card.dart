import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:frontend/styles/colors.dart';
import 'package:frontend/models/weekly_challenge_item.dart';
import 'package:frontend/widgets/custom_button.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class WeeklyChallengeCard extends StatefulWidget {
  final List<WeeklyChallengeItem> data;
  final int initialIndex;
  final ValueChanged<int> onClickDone;
  final ValueChanged<int> onIndexChanged;

  const WeeklyChallengeCard(this.data,
      this.initialIndex,
      this.onClickDone,
      this.onIndexChanged, {
        super.key,
      });

  @override
  _WeeklyChallengeCardState createState() => _WeeklyChallengeCardState();
}

class _WeeklyChallengeCardState extends State<WeeklyChallengeCard> {
  late int currentIndex;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _pageController = new PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    late int completedChallengesCount = widget.data
        .where((c) => c.isCompleted)
        .length;

    return Container(
      margin: const EdgeInsets.only(bottom: 30),
      width: 350,
      height: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // HEADER -------------------------------------------------------
          Padding(
            padding: EdgeInsets.only(left: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SvgPicture.asset("assets/icons/personal.svg"),
                const SizedBox(width: 20),
                Text(
                  "Weekly Challenge ${currentIndex + 1}/${widget.data.length}",
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // PAGEVIEW ----------------------------------------------------
          SizedBox(
            height: 70,
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.data.length,
              onPageChanged: (index) {
                setState(() {
                  currentIndex = index;
                });
                widget.onIndexChanged(index);
              },
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    widget.data[index].title,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    style: const TextStyle(fontSize: 20),
                  ),
                );
              },
            ),
          ),

          // BUTTON ROW --------------------------------------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                  height: 50,
                  width: 200,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4D9FF),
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
                  alignment: Alignment.center,
                  child:
                  Padding(
                    padding:EdgeInsets.symmetric(horizontal: 20)
                    , child:
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      spacing: 20,
                      children: [
                        SvgPicture.asset("assets/icons/calendar.svg"),
                        Text(
                          "${completedChallengesCount}/${widget.data
                              .length} Complete",
                          style: const TextStyle(fontSize: 17),
                        ),
                      ],
                    ),)
              ),

              CustomButton(
                text: "Done",
                textColor: Colors.white,
                backgroundColor: const Color(0xFF2F793A),
                onPressed: () {
                  setState(() {
                    //widget.onClickDone(widget.data[currentIndex].id);
                  });
                },
              ),
            ],
          ),

          // INDICATORS ---------------------------------------------------
          AnimatedSmoothIndicator(
            activeIndex: currentIndex,
            count: widget.data.length,
            effect: CustomizableEffect(
              activeDotDecoration: DotDecoration(
                width: 70,
                height: 12,
                color: Colors.grey,
                borderRadius: BorderRadius.circular(8),
              ),
              dotDecoration: DotDecoration(
                width: 70,
                height: 12,
                color: appColors.lightGrey,
                borderRadius: BorderRadius.circular(8),
              ),
              inActiveColorOverride: (i) {
                return widget.data[i].isCompleted
                    ? appColors.green
                    : appColors.lightGrey;
              },
            ),
          ),
        ],
      ),
    );
  }
}
