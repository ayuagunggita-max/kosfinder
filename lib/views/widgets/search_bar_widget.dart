import 'package:flutter/material.dart';

/// Widget kolom pencarian lokasi kos (US02-AC1).
class SearchBarWidget extends StatefulWidget {
  final String initialQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback? onClear;

  const SearchBarWidget({
    super.key,
    this.initialQuery = '',
    required this.onSearchChanged,
    this.onClear,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleClear() {
    _controller.clear();
    setState(() {});
    widget.onSearchChanged('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: (value) {
          setState(() {});
          widget.onSearchChanged(value);
        },
        onSubmitted: widget.onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Cari lokasi kos (mis. Jimbaran, Denpasar)...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear),
            tooltip: 'Hapus pencarian',
            onPressed: _handleClear,
          )
              : null,
          filled: true,
          fillColor: Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }
}