import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'package:hive/hive.dart';

class SystemDialogScreen extends StatefulWidget {
  const SystemDialogScreen({super.key});

  @override
  State<SystemDialogScreen> createState() => _SystemDialogScreenState();
}

class _SystemDialogScreenState extends State<SystemDialogScreen> {
  final TextEditingController _controller = TextEditingController();
  final Box _logBox = Hive.box('system_logs');
  final ScrollController _scrollController = ScrollController();
  bool _canType = false; // Only if pending reflection

  @override
  void initState() {
    super.initState();
    // Check if we need a reflection? 
    // Logic: If the last log was a penalty and has no user response? 
    // Or just "System opens chat only after events".
    // For now, allow typing if triggered?
    // User said: "Max 1 response per day... Stored locally... Read-only after submit".
    _canType = true; // Simplified for now, or check dates.
  }

  void _submit() {
    if (_controller.text.isEmpty) return;
    if (_controller.text.length > 120) return; // Enforce limit UI side too

    // Log User Response
    _logBox.add({
      'date': DateTime.now().toIso8601String(),
      'text': "> ${_controller.text}",
      'type': 'user',
    });
    
    _controller.clear();
    setState(() {
      _canType = false; 
    });
    
    // Dismiss after delay? Or user manually exits.
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Load logs to display history
    final logs = _logBox.values.toList().cast<Map>();
    
    return Scaffold(
      backgroundColor: Colors.black, // Stark
      appBar: AppBar(
        title: Text("SYSTEM DIALOG", style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        backgroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false, // Locked until interaction?
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                final isUser = log['type'] == 'user';
                final text = log['text'] ?? '';
                final date = DateTime.tryParse(log['date'] ?? '') ?? DateTime.now();
                
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}",
                        style: GoogleFonts.jetBrainsMono(color: Colors.grey[800], fontSize: 10),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isUser ? Colors.grey[900] : Colors.transparent,
                          border: Border.all(color: isUser ? Colors.grey[700]! : Colors.redAccent.withOpacity(0.5)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          text,
                          style: GoogleFonts.jetBrainsMono(
                            color: isUser ? Colors.white : Colors.redAccent,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (_canType)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[900]!)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLength: 120,
                      style: GoogleFonts.jetBrainsMono(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Reason...",
                        hintStyle: GoogleFonts.jetBrainsMono(color: Colors.grey[700]),
                        border: InputBorder.none,
                        counterText: "",
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
             if (!_canType)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  "LINK CLOSED", 
                  style: GoogleFonts.jetBrainsMono(color: Colors.grey[600]),
                ),
              )
        ],
      ),
    );
  }
}
