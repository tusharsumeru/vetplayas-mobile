import 'package:flutter/material.dart';

class BottomSheetDropdown extends StatefulWidget {
  final String label;
  final String? value;
  final List<String> options;
  final Function(String?) onChanged;
  final String hint;
  final String? searchHint;

  const BottomSheetDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    required this.hint,
    this.searchHint,
  });

  @override
  State<BottomSheetDropdown> createState() => _BottomSheetDropdownState();
}

class _BottomSheetDropdownState extends State<BottomSheetDropdown> {
  late TextEditingController _searchController;
  late List<String> _filteredOptions;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredOptions = List.from(widget.options);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterOptions(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredOptions = List.from(widget.options);
      } else {
        _filteredOptions = widget.options
            .where(
              (option) => option.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    });
  }

  void _showBottomSheet(BuildContext context) {
    _searchController.clear();
    _filteredOptions = List.from(widget.options);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            // Calculate dynamic height based on content
            // Each option item is roughly 60px (56px + 4px divider)
            // Search field is 60px if shown
            // Header is 56px
            final bool hasSearch = widget.options.length > 5;
            final double headerHeight = 56.0;
            final double searchHeight = hasSearch ? 76.0 : 0;
            final double itemHeight = 56.0;
            final double dividerHeight = 1.0;

            // Calculate total content height
            final double itemsTotal = _filteredOptions.isEmpty
                ? 80.0 // Empty state height
                : (_filteredOptions.length * itemHeight) +
                      ((_filteredOptions.length - 1) * dividerHeight);

            final double totalHeight =
                headerHeight + searchHeight + itemsTotal + 16;

            // Set min/max heights
            final double minHeight = 250.0; // Minimum height for 3 items
            final double maxHeight =
                MediaQuery.of(context).size.height * 0.75; // Max 75% of screen

            final double sheetHeight = totalHeight.clamp(minHeight, maxHeight);

            return Container(
              height: sheetHeight,
              color: Colors.white,
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Select ${widget.label}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                  // Search field
                  if (hasSearch)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setModalState(() {
                            _filterOptions(value);
                          });
                        },
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText:
                              widget.searchHint ?? 'Search ${widget.label}',
                          hintStyle: TextStyle(color: Colors.grey.shade400),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.grey.shade600,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFF4E6BDF),
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  // Options list
                  Expanded(
                    child: _filteredOptions.isEmpty
                        ? Center(
                            child: Text(
                              'No ${widget.label.toLowerCase()} found',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          )
                        : ListView.separated(
                            physics: const ClampingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: _filteredOptions.length,
                            separatorBuilder: (context, index) => Divider(
                              height: 1,
                              color: Colors.grey.shade200,
                              indent: 16,
                              endIndent: 16,
                            ),
                            itemBuilder: (context, index) {
                              final option = _filteredOptions[index];
                              final isSelected = widget.value == option;

                              return GestureDetector(
                                onTap: () {
                                  widget.onChanged(option);
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  color: isSelected
                                      ? const Color(0xFFF0F4FF)
                                      : Colors.white,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          option,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? const Color(0xFF4E6BDF)
                                                : Colors.black87,
                                          ),
                                        ),
                                      ),
                                      if (isSelected)
                                        const Icon(
                                          Icons.check_circle,
                                          color: Color(0xFF4E6BDF),
                                          size: 24,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Parse label to separate main label from "(optional)" and asterisk
    final RegExp optionalRegex = RegExp(r'\s*\(optional\)', caseSensitive: false);
    final bool isOptional = optionalRegex.hasMatch(widget.label);
    final bool hasAsterisk = widget.label.trim().endsWith('*');
    
    String mainLabel = widget.label;
    if (isOptional) {
      mainLabel = mainLabel.replaceAll(optionalRegex, '').trim();
    }
    if (hasAsterisk) {
      mainLabel = mainLabel.replaceAll(RegExp(r'\s*\*$'), '').trim();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              mainLabel,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.blueGrey.shade700,
              ),
            ),
            if (hasAsterisk) ...[
              const SizedBox(width: 4),
              const Text(
                '*',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ] else if (isOptional) ...[
              const SizedBox(width: 4),
              Text(
                '(optional)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _showBottomSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade50,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.value ?? widget.hint,
                    style: TextStyle(
                      fontSize: 14,
                      color: widget.value != null
                          ? Colors.black87
                          : Colors.grey.shade400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.expand_more, color: Colors.grey.shade600, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
