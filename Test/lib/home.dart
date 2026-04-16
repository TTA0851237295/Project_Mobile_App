import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Form Validation Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const Home(),
    );
  }
}

class Order {
  String? item;
  int? quantity;

  Order({this.item, this.quantity});
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final GlobalKey<FormState> _formStateKey = GlobalKey<FormState>();

  Order _order = Order();

  String? _validateItemRequired(String? value) {
    return (value == null || value.isEmpty) ? 'Item Required' : null;
  }

  String? _validateItemCount(String? value) {
    int? _valueAsInteger = (value == null || value.isEmpty) ? 0 : int.tryParse(value);

    if (_valueAsInteger == null || _valueAsInteger <= 0) {
      return 'At least one Item is Required';
    }
    return null;
  }

  void _submitOrder() {
    if (_formStateKey.currentState!.validate()) {
      _formStateKey.currentState!.save();
      print('Order Item: ${_order.item}');
      print('Order Quantity: ${_order.quantity}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order: ${_order.item}, Qty: ${_order.quantity}')),
      );
    } else {
      print('Form is invalid');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Validation'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Form(
                key: _formStateKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(
                          hintText: 'Espresso',
                          labelText: 'Item',
                        ),
                        validator: (value) => _validateItemRequired(value),
                        onSaved: (value) => _order.item = value,
                      ),
                      const SizedBox(height: 16.0),
                      TextFormField(
                        decoration: const InputDecoration(
                          hintText: '3',
                          labelText: 'Quantity',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) => _validateItemCount(value),
                        onSaved: (value) => _order.quantity = int.tryParse(value ?? '0'),
                      ),
                      const Divider(height: 32.0),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightGreen,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => _submitOrder(),
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}