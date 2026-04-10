import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../theme/app_colors.dart';

class CheckoutWebViewScreen extends StatefulWidget {
  final String checkoutUrl;
  final String title;
  final VoidCallback? onSuccess;
  final VoidCallback? onCancel;

  /// When true, closes this route before [onSuccess] (e.g. delete account → login).
  final bool popOnSuccess;

  /// If set, a URL matches success if it contains any of these (case-insensitive).
  /// If null, defaults to payment-style URLs: `success`, `confirmed`.
  final List<String>? successSubstrings;

  /// When set (e.g. delete-account WebView), a JS channel notifies on delete-related clicks.
  /// Call [logoutToLogin] here — WebView is popped first.
  final VoidCallback? onDeleteAccountWebAction;

  const CheckoutWebViewScreen({
    super.key,
    required this.checkoutUrl,
    this.title = 'Complete Payment',
    this.onSuccess,
    this.onCancel,
    this.popOnSuccess = false,
    this.successSubstrings,
    this.onDeleteAccountWebAction,
  });

  @override
  State<CheckoutWebViewScreen> createState() => _CheckoutWebViewScreenState();
}

class _CheckoutWebViewScreenState extends State<CheckoutWebViewScreen> {
  WebViewController? _controller;
  bool _isLoading = true;
  int _progress = 0;
  String _currentUrl = '';
  bool _completionHandled = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    final c = WebViewController();
    await c.setJavaScriptMode(JavaScriptMode.unrestricted);

    if (widget.onDeleteAccountWebAction != null) {
      await c.addJavaScriptChannel(
        'DealynAccountAction',
        onMessageReceived: (JavaScriptMessage message) {
          if (message.message == 'delete' && mounted) {
            _handleDeleteAccountFromWeb();
          }
        },
      );
    }

    await c.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (request) {
          final url = request.url.trim();
          if (url.isEmpty) return NavigationDecision.prevent;

          final uri = Uri.tryParse(url);
          final scheme = (uri?.scheme ?? '').toLowerCase();

          if (scheme == 'http' || scheme == 'https') {
            return NavigationDecision.navigate;
          }

          if (scheme == 'intent') {
            final fallback = _browserFallbackFromIntentUrl(url);
            if (fallback != null && fallback.isNotEmpty) {
              Future.microtask(() async {
                try {
                  await c.loadRequest(Uri.parse(fallback));
                } catch (_) {}
              });
            }
            return NavigationDecision.prevent;
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Blocked external link: $scheme')),
            );
          }
          return NavigationDecision.prevent;
        },
        onPageStarted: (url) {
          setState(() {
            _isLoading = true;
            _currentUrl = url;
            _progress = 0;
          });
          _checkUrlForCompletion(url);
        },
        onProgress: (p) => setState(() {
          _progress = p.clamp(0, 100);
        }),
        onUrlChange: (change) => setState(() {
          _currentUrl = change.url ?? _currentUrl;
          if (change.url != null) {
            _checkUrlForCompletion(change.url!);
          }
        }),
        onPageFinished: (url) async {
          setState(() => _isLoading = false);
          _checkUrlForCompletion(url);
          await _keepNavigationInsideWebView(c);
          if (widget.onDeleteAccountWebAction != null) {
            await _injectDeleteAccountClickBridge(c);
          }
        },
      ),
    );

    await c.loadRequest(Uri.parse(widget.checkoutUrl));

    if (!mounted) return;
    setState(() {
      _controller = c;
    });
  }

  void _handleDeleteAccountFromWeb() {
    if (_completionHandled) return;
    _completionHandled = true;

    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onDeleteAccountWebAction?.call();
    });
  }

  bool _urlMatchesSuccess(String url) {
    final u = url.toLowerCase();
    final patterns = widget.successSubstrings ?? const ['success', 'confirmed'];
    return patterns.any((p) => p.trim().isNotEmpty && u.contains(p.toLowerCase()));
  }

  bool _urlMatchesCancel(String url) {
    final u = url.toLowerCase();
    return u.contains('cancel') || u.contains('cancelled');
  }

  void _checkUrlForCompletion(String url) {
    if (_completionHandled || url.trim().isEmpty) return;

    if (_urlMatchesCancel(url)) {
      _completionHandled = true;
      widget.onCancel?.call();
      return;
    }

    if (!_urlMatchesSuccess(url)) return;
    _completionHandled = true;

    if (widget.popOnSuccess && mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onSuccess?.call();
    });
  }

  Future<void> _keepNavigationInsideWebView(WebViewController c) async {
    const js = r'''
(function() {
  try {
    window.open = function(url) {
      if (url) { window.location.href = url; }
      return null;
    };
    document.querySelectorAll('a[target="_blank"]').forEach(function(a) {
      a.removeAttribute('target');
    });
    document.addEventListener('click', function(e) {
      var a = e.target && e.target.closest && e.target.closest('a');
      if (!a || !a.href) return;
      if (a.target === '_blank') {
        e.preventDefault();
        e.stopPropagation();
        window.location.href = a.href;
      }
    }, true);
  } catch (e) {}
})();
''';
    try {
      await c.runJavaScript(js);
    } catch (_) {}
  }

  /// Notifies Flutter only after the user completes the page (all checkboxes) and taps
  /// the final **Delete My Account** button — not on survey labels or early links.
  Future<void> _injectDeleteAccountClickBridge(WebViewController c) async {
    const js = r'''
(function() {
  try {
    if (window.__dealynDeleteBridge) return;
    window.__dealynDeleteBridge = true;

    function allCheckboxesTicked() {
      var boxes = document.querySelectorAll('input[type="checkbox"]');
      if (!boxes.length) return true;
      for (var i = 0; i < boxes.length; i++) {
        if (boxes[i].disabled) continue;
        if (!boxes[i].checked) return false;
      }
      return true;
    }

    function isFinalDeleteButton(el) {
      var btn = el.closest('button, input[type="submit"], input[type="button"], [role="button"]');
      if (!btn) return false;
      var t = (btn.innerText || btn.textContent || btn.value || '').replace(/\s+/g, ' ').trim().toLowerCase();
      if (t === 'delete my account') return true;
      if (t.indexOf('delete my account') === 0 && t.length < 40) return true;
      return /^delete\s+my\s+account!?$/.test(t);
    }

    document.addEventListener('click', function(e) {
      if (typeof DealynAccountAction === 'undefined') return;
      if (!isFinalDeleteButton(e.target)) return;
      if (!allCheckboxesTicked()) return;
      DealynAccountAction.postMessage('delete');
    }, true);
  } catch (err) {}
})();
''';
    try {
      await c.runJavaScript(js);
    } catch (_) {}
  }

  String? _browserFallbackFromIntentUrl(String intentUrl) {
    final m = RegExp(
      r'S\.browser_fallback_url=([^;]*)',
      caseSensitive: false,
    ).firstMatch(intentUrl);
    if (m == null) return null;
    final raw = m.group(1);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Uri.decodeComponent(raw);
    } catch (_) {
      return raw;
    }
  }

  Future<void> _goBackOrClose() async {
    final ctrl = _controller;
    if (ctrl == null) return;
    final canGoBack = await ctrl.canGoBack();
    if (canGoBack) {
      await ctrl.goBack();
      return;
    }
    if (!mounted) return;
    widget.onCancel?.call();
    Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    if (ctrl == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(widget.title),
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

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
            onPressed: () => ctrl.reload(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Close',
            onPressed: () {
              widget.onCancel?.call();
              Navigator.of(context, rootNavigator: true).pop();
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
          WebViewWidget(controller: ctrl),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}
