import 'dart:async';
import 'package:flutter/material.dart';
import '../services/balance_service.dart';
import '../providers/language_provider.dart';
import 'package:provider/provider.dart';

class BalanceCard extends StatefulWidget {
  final String sessionId;
  const BalanceCard({super.key, required this.sessionId});

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  bool _isRevealed = false;
  bool _isMasked = false;
  Map<String, dynamic>? _balanceData;
  String? _error;
  
  Timer? _hideTimer;
  int _countdown = 30;

  late AnimationController _numController;
  late Animation<double> _numAnimation;

  @override
  void initState() {
    super.initState();
    _numController = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _numAnimation = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _numController, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _numController.dispose();
    super.dispose();
  }

  void _fetchBalance() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await BalanceService.getBalance(widget.sessionId);
      setState(() {
        _balanceData = data;
        _isLoading = false;
        _isRevealed = true;
        _isMasked = false;
      });
      _numController.forward(from: 0);
      _startTimer();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = "Unable to fetch balance. Please try again.";
      });
    }
  }

  void _startTimer() {
    _hideTimer?.cancel();
    _countdown = 30;
    _hideTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          _hideBalance();
        }
      });
    });
  }

  void _hideBalance() {
    _hideTimer?.cancel();
    setState(() {
      _isRevealed = false;
      _balanceData = null;
    });
  }

  void _toggleMask() {
    setState(() {
      _isMasked = !_isMasked;
    });
    // Reset timer on interaction
    if (_isRevealed) _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final isHi = lang.currentLanguage == 'hi';

    return GestureDetector(
      onTap: (!_isRevealed && !_isLoading) ? _fetchBalance : null,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2563EB), width: 1),
          gradient: const LinearGradient(
            colors: [Color(0xFF0A1628), Color(0xFF1A3A6B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance_wallet, color: Color(0xFFFFD700), size: 24),
                const SizedBox(width: 8),
                Text(
                  isHi ? 'शीघ्र बैलेंस' : 'Quick Balance', 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                ),
                const Spacer(),
                if (_isRevealed)
                  Row(
                    children: [
                      Text(
                        isHi ? '$_countdown सेकंड में छिपाना' : 'Hiding in 00:${_countdown.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: Colors.yellowAccent, fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: Icon(_isMasked ? Icons.visibility : Icons.visibility_off, color: Colors.white70, size: 20),
                        onPressed: _toggleMask,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      )
                    ],
                  )
              ],
            ),
            const SizedBox(height: 16),
            
            if (_isLoading)
              Center(
                child: Column(
                  children: [
                    const CircularProgressIndicator(color: Color(0xFFFFD700)),
                    const SizedBox(height: 10),
                    Text(
                      isHi ? 'बैलेंस प्राप्त हो रहा है...' : 'Fetching balance...',
                      style: const TextStyle(color: Colors.white70),
                    )
                  ],
                ),
              )
            else if (_error != null)
              Center(
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.redAccent),
                  textAlign: TextAlign.center,
                ),
              )
            else if (_isRevealed && _balanceData != null)
              _buildRevealedContent(isHi)
            else
              _buildLockedContent(isHi)
          ],
        ),
      ),
    );
  }

  Widget _buildLockedContent(bool isHi) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.lock_outline, color: Colors.grey, size: 40),
            const SizedBox(height: 8),
            Text(
              isHi ? 'बैलेंस जांचने के लिए टैप करें' : 'Tap to check your balance',
              style: TextStyle(color: Colors.grey[400], fontSize: 13),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildRevealedContent(bool isHi) {
    final balance = _balanceData!['balance'] as double;
    final currency = _balanceData!['currency'];
    
    return AnimatedBuilder(
      animation: _numAnimation,
      builder: (context, child) {
        String displayVal = _isMasked 
            ? '••••••.••' 
            : (balance * _numAnimation.value).toStringAsFixed(2);
            
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_balanceData!['account_type']} ACCOUNT',
                style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '₹ $displayVal',
              style: const TextStyle(color: Color(0xFFFFD700), fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              isHi ? 'उपलब्ध बैलेंस' : 'Available balance',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              isHi ? 'अभी-अभी अपडेट किया गया' : 'Updated just now',
              style: const TextStyle(color: Colors.grey, fontSize: 10),
            )
          ],
        );
      }
    );
  }
}
