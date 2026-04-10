import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../theme/app_colors.dart';

class CheckoutWebViewScreen extends StatefulWidget {
  final String checkoutUrl;
  final String title;
  final VoidCallback? onSuccess;
  final VoidCallback? onCancel;

  const CheckoutWebViewScreen({
    super.key,
    required this.checkoutUrl,
    this.title = 'Complete Payment',
    this.onSuccess,
    this.onCancel,
  });

  @override
  State<CheckoutWebViewScreen> createState() => _CheckoutWebViewScreenState();
}

class _CheckoutWebViewScreenState extends State<CheckoutWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  int _progress = 0;
  String _currentUrl = '';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
              _currentUrl = url;
              _progress = 0;
            });
            if (url.contains('success') || url.contains('confirmed')) {
              widget.onSuccess?.call();
            } else if (url.contains('cancel') || url.contains('cancelled')) {
              widget.onCancel?.call();
            }
          },
          onProgress: (p) => setState(() {
            _progress = p.clamp(0, 100);
          }),
          onUrlChange: (change) => setState(() {
            _currentUrl = change.url ?? _currentUrl;
          }),
          onPageFinished: (_) => setState(() => _isLoading = false),
        ),
      )
      ..loadRequest(Uri.parse(widget.checkoutUrl));
  }

  Future<void> _goBackOrClose() async {
    final canGoBack = await _controller.canGoBack();
    if (canGoBack) {
      await _controller.goBack();
      return;
    }
    if (!mounted) return;
    widget.onCancel?.call();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (_currentUrl.trim().isNotEmpty)
              Text(
                _currentUrl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
          ],
        ),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBackOrClose,
        ),
        actions: [
          IconButton(
            tooltip: 'Reload',
            onPressed: () => _controller.reload(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Close',
            onPressed: () {
              widget.onCancel?.call();
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.close),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: AnimatedOpacity(
            opacity: _isLoading ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: LinearProgressIndicator(
              value: (_progress <= 0 || _progress >= 100)
                  ? null
                  : (_progress / 100.0),
              minHeight: 2,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
                child: CircularProgressIndicator(color: AppColors.primary)),
        ],
      ),
    );
  }
}
