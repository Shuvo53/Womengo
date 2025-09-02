import 'package:flutter/material.dart';

class DestinationDialog extends StatelessWidget {
  final TextEditingController destinationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Where would you like to go today?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextFormField(
            initialValue: 'Current Location',
            readOnly: true,
          ),
          TextFormField(
            controller: destinationController,
            decoration: InputDecoration(hintText: 'Enter your destination'),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(destinationController.text),
          child: Text('Next'),
        ),
      ],
    );
  }
}
