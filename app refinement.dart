import 'package:flutter/material.dart';

// ------------------- Entry Point -------------------
void main() {
  runApp(const MyApp());
}

// ------------------- Root App -------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UI Refinement App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ------------------- Home Page -------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();

  String? _selectedOption;
  bool _isSwitched = false;

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => SuccessPage(
            recipient: _recipientController.text,
            amount: _amountController.text,
          ),
          transitionsBuilder: (_, animation, __, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("UI Refinement App")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  "Welcome! Please complete the form",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),

              // Recipient Name Field
              CustomCard(
                child: TextFormField(
                  controller: _recipientController,
                  decoration: const InputDecoration(labelText: "Recipient Name"),
                  validator: (value) =>
                      value == null || value.isEmpty ? "Enter recipient name" : null,
                ),
              ),

              const SizedBox(height: 15),

              // Amount Field
              CustomCard(
                child: TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(labelText: "Amount"),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Enter amount";
                    if (double.tryParse(value) == null) return "Enter valid number";
                    return null;
                  },
                ),
              ),

              const SizedBox(height: 15),

              // Dropdown
              CustomCard(
                child: DropdownButtonFormField<String>(
                  value: _selectedOption,
                  decoration: const InputDecoration(labelText: "Select Option"),
                  items: ["Option A", "Option B", "Option C"]
                      .map((option) =>
                          DropdownMenuItem(value: option, child: Text(option)))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedOption = value),
                  validator: (value) =>
                      value == null ? "Please select an option" : null,
                ),
              ),

              const SizedBox(height: 15),

              // Switch
              CustomCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Enable Notifications"),
                    Switch(
                      value: _isSwitched,
                      onChanged: (value) {
                        setState(() => _isSwitched = value);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Submit Button
              CustomButton(
                text: "Submit",
                onPressed: _submitForm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------- Success Page -------------------
class SuccessPage extends StatefulWidget {
  final String recipient;
  final String amount;

  const SuccessPage({
    super.key,
    required this.recipient,
    required this.amount,
  });

  @override
  State<SuccessPage> createState() => _SuccessPageState();
}

class _SuccessPageState extends State<SuccessPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _scaleAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Success")),
      body: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 80),
              const SizedBox(height: 20),
              Text(
                "Transaction Successful!",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text("Recipient: ${widget.recipient}"),
              Text("Amount: ${widget.amount}"),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------- Custom Widgets -------------------
class CustomCard extends StatelessWidget {
  final Widget child;
  const CustomCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    );
  }
}

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  const CustomButton({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      child: Text(text, style: const TextStyle(fontSize: 16)),
    );
  }
}
