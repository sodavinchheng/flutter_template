import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class MapMarkerDetail extends StatefulWidget {
  final String title;
  final String snippet;
  final List images;

  MapMarkerDetail({
    required this.title,
    required this.snippet,
    required this.images,
  });

  @override
  _MapMarkerDetailState createState() => _MapMarkerDetailState();
}

class _MapMarkerDetailState extends State<MapMarkerDetail> {
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          child: CarouselSlider(
            items: widget.images
                .map(
                  (image) => FadeInImage.assetNetwork(
                    placeholder: 'assets/placeholder.png',
                    image: image,
                    width: MediaQuery.of(context).size.width,
                    fit: BoxFit.cover,
                  ),
                )
                .toList(),
            options: CarouselOptions(
              height: MediaQuery.of(context).size.height * 0.25,
              viewportFraction: 1.0,
              enableInfiniteScroll: false,
              enlargeCenterPage: true,
              onPageChanged: (index, reason) => setState(() => _current = index),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: widget.images
              .map(
                (image) => Container(
                  width: 8.0,
                  height: 8.0,
                  margin: EdgeInsets.symmetric(vertical: 10.0, horizontal: 2.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _current == widget.images.indexOf(image)
                        ? Theme.of(context).primaryColor
                        : Colors.grey.shade400,
                  ),
                ),
              )
              .toList(),
        ),
        Expanded(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 20),
            child: ListView(
              children: [
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),
                Text(
                  widget.snippet,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
