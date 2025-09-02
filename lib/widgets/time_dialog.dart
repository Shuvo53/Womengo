import 'package:flutter/material.dart';

class TimeDialog extends StatelessWidget {
  final TextEditingController timeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('When do you want to go?'),
      content: TextFormField(
        controller: timeController,
        decoration: InputDecoration(hintText: 'Enter time'),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(timeController.text),
          child: Text('Confirm'),
        ),
      ],
    );
  }
}
