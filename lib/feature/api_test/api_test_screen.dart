
import 'package:flutter/material.dart';
import '../../core/network/api_service.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  String message = 'Tap the button to test API connection';
  bool isLoading = false;

  Future<void> testApi() async {
    setState(() {
      isLoading = true;
      message = 'Connecting to server...';
    });

    try {
      final result = await ApiService.testConnection();

      setState(() {
        message = result.toString();
      });
    } catch (e) {
      setState(() {
        message = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Connection Test'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: isLoading ? null : testApi,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Test API Connection'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
