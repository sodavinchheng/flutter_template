import 'package:flutter/material.dart';
import 'package:flutter_template/core/widgets/card_helper.dart';
import 'package:flutter_template/core/widgets/ink_well_helper.dart';

enum AreaTypes {
  accommodation,
  attraction,
  eatery,
  school,
  waterfall,
}

AreaTypes _getAreaType(String type) {
  switch (type) {
    case 'Accommodation':
      return AreaTypes.accommodation;
    case 'Attraction':
      return AreaTypes.attraction;
    case 'Eatery':
      return AreaTypes.eatery;
    case 'School':
      return AreaTypes.school;
    case 'Waterfall':
      return AreaTypes.waterfall;
    default:
      return AreaTypes.attraction;
  }
}

class AreaTypeIndicators extends StatelessWidget {
  final void Function(AreaTypes, bool) filterAreaType;

  AreaTypeIndicators(this.filterAreaType);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 50),
      height: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              'Accommodation',
              'Attraction',
              'Eatery',
              'School',
              'Waterfall'
            ]
                .map((type) =>
                    _AreaTypeItem(type: type, filterAreaType: filterAreaType))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _AreaTypeItem extends StatefulWidget {
  final String type;
  final void Function(AreaTypes, bool) filterAreaType;

  _AreaTypeItem({required this.type, required this.filterAreaType});

  @override
  __AreaTypeItemState createState() => __AreaTypeItemState();
}

class __AreaTypeItemState extends State<_AreaTypeItem> {
  bool _isSelected = false;

  @override
  Widget build(BuildContext context) {
    return createCard(
      backgroundColor: _isSelected ? Colors.grey.shade400 : Colors.white,
      borderRadius: 25,
      margin: EdgeInsets.symmetric(vertical: 2),
      view: createInkWell(
        onTap: () {
          widget.filterAreaType(_getAreaType(widget.type), !_isSelected);
          setState(() => _isSelected = !_isSelected);
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          child: Row(
            children: [
              Text(
                widget.type,
                style: TextStyle(fontSize: 12),
              ),
              SizedBox(width: 5),
              Image.asset(
                'assets/map/icons/${widget.type.toLowerCase()}.png',
                width: 30,
                height: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
