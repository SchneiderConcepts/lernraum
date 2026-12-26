import 'practice_sheet.dart';

import 'package:flutter/material.dart';

import '../controller/number_discovery_controller.dart';
import '../model/number_discovery.dart';
import '../model/number_discovery_text.dart';
import 'learning_layout.dart';
import 'number_discovery_material.dart';
import 'number_discovery_practice.dart';

class NumberDiscoveryPage extends StatefulWidget {
  const NumberDiscoveryPage({super.key, required this.grade});

  final int grade;

  @override
  State<NumberDiscoveryPage> createState() => _NumberDiscoveryPageState();
}

class _NumberDiscoveryPageState extends State<NumberDiscoveryPage> {
  late final _controller = NumberDiscoveryController(widget.grade);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Text(NumberDiscoveryText.station(_controller.station)),
        actions: [
          PracticeSwitch(
            children: [
              for (final station in NumberStation.values.where(
                (station) =>
                    station != NumberStation.stories || widget.grade >= 3,
              ))
                PracticeOption(
                  NumberDiscoveryText.station(station),
                  () => _controller.open(station),
                  selected: station == _controller.station,
                ),
            ],
          ),
        ],
      ),
      body: PracticeSheet(
        tip: _controller.station.name,
        activity: 'quantity',
        child: ListView(
          shrinkWrap: true,
          key: ValueKey(_controller.station),
          padding: learningPagePadding(context),
          children: [
            switch (_controller.station) {
              NumberStation.table => DiscoveryTable(_controller),
              NumberStation.line => DiscoveryLine(_controller),
              NumberStation.neighbors => DiscoveryNeighbors(_controller),
              NumberStation.house => DiscoveryHouse(_controller),
              NumberStation.strategies => DiscoveryStrategies(_controller),
              NumberStation.everyday => DiscoveryEveryday(widget.grade),
              NumberStation.stories => DiscoveryStories(_controller),
            },
          ],
        ),
      ),
    ),
  );
}
