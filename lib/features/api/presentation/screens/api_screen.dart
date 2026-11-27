import 'package:flutter/material.dart';

import '../../data/datasources/api_platform_datasource.dart';
import '../../data/repositories/api_repository_impl.dart';
import '../../domain/usecases/execute_api_request_usecase.dart';
import '../controllers/api_controller.dart';

class ApiScreen extends StatefulWidget {
  final ApiController? controller;

  const ApiScreen({super.key, this.controller});

  @override
  State<ApiScreen> createState() => _ApiScreenState();
}

class _ApiScreenState extends State<ApiScreen> {
  static const Color _primaryGreen = Color(0xFF06B067);

  late final ApiController _controller;
  late final bool _ownsController;
  final TextEditingController _urlController = TextEditingController(
    text: 'https://jsonplaceholder.typicode.com/posts/1',
  );
  final TextEditingController _tokenController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      const ds = ApiPlatformDataSource();
      final repo = ApiRepositoryImpl(ds);
      _controller = ApiController(ExecuteApiRequestUseCase(repo));
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _tokenController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _primaryGreen,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Native API',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF9FAFA),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final response = _controller.response;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _urlController,
                            decoration: InputDecoration(
                              labelText: 'Endpoint URL',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _tokenController,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: 'Bearer Token (optional)',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _controller.isLoading
                                      ? null
                                      : () => _controller.runGet(
                                          url: _urlController.text.trim(),
                                          authToken: _tokenController.text
                                              .trim(),
                                        ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryGreen,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('GET Request'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _controller.isLoading
                                      ? null
                                      : () => _controller.runPost(
                                          url: 'https://jsonplaceholder.typicode.com/posts',
                                          body: const {
                                            'title': 'Flutter Native Demo',
                                            'body': 'Sent via Kotlin OkHttp',
                                            'userId': 1,
                                          },
                                          authToken: _tokenController.text
                                              .trim(),
                                        ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _primaryGreen,
                                    side: const BorderSide(
                                      color: _primaryGreen,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('POST Request'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_controller.isLoading)
                            const Center(child: CircularProgressIndicator())
                          else if (_controller.errorMessage != null)
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEBEE),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                _controller.errorMessage!,
                                style: const TextStyle(
                                  color: Color(0xFFD93025),
                                ),
                              ),
                            )
                          else if (response != null)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x12000000),
                                    blurRadius: 14,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'HTTP ${response.statusCode}',
                                    style: const TextStyle(
                                      color: _primaryGreen,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SelectableText(
                                    response.body,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
