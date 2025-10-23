// keep your existing imports
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../model/medicine.dart';

// class Medicine {
//   final String name;
//   final String type;
//   Medicine({required this.name, required this.type});
//   factory Medicine.fromJson(Map<String, dynamic> json) {
//     return Medicine(
//       // Assuming your backend returns 'medicine_name' and 'medicine_type'
//       name: json['medicine_name'] as String,
//       type: json['medicine_type'] as String,
//     );
//   }
// }

class MedicineSearchBar extends StatefulWidget {
  final String apiUrl;
  final Function(Medicine)? onSuggestionSelected;
  final String hintText;

  const MedicineSearchBar({
    super.key,
    required this.apiUrl,
    this.onSuggestionSelected,
    this.hintText = 'Search for a medicine...',
  });

  @override
  State<MedicineSearchBar> createState() => _MedicineSearchBarState();
}

class Debouncer {
  final int milliseconds;
  Timer? _timer;
  Debouncer({required this.milliseconds});
  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }
}

class _MedicineSearchBarState extends State<MedicineSearchBar> {
  final _debouncer = Debouncer(milliseconds: 500);
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();

  OverlayEntry? _overlayEntry;
  bool _isLoading = false; // true for any network call (initial or pagination)
  String _query = '';
  List<Medicine> _results = [];
  final ScrollController _overlayScrollController = ScrollController();

  // Pagination state
  final int _take = 10;
  int _skip = 0;
  bool _hasMore = true; // whether server has more results to fetch

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
    _overlayScrollController.addListener(_onOverlayScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _overlayScrollController.removeListener(_onOverlayScroll);
    _overlayScrollController.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus && (_query.isNotEmpty || _results.isNotEmpty)) {
      _showOverlay();
    } else {
      // Delay hiding slightly to allow taps on overlay list tiles
      Future.microtask(_removeOverlay);
    }
  }

  // Triggered when overlay scrolls.
  // When we reach near the bottom, request the next page if available.
  void _onOverlayScroll() {
    if (!_overlayScrollController.hasClients) return;
    final pos = _overlayScrollController.position;
    if (pos.maxScrollExtent <= 0) return; // nothing to scroll
    // threshold before hitting end (in pixels)
    const threshold = 80.0;
    if (pos.pixels >= pos.maxScrollExtent - threshold) {
      // near bottom
      if (!_isLoading && _hasMore) {
        _fetchMedicines(loadMore: true);
      }
    }
  }

  Future<void> _fetchMedicines({bool loadMore = false}) async {
    // If new query (not loadMore) and query empty => clear
    if (!loadMore && _query.isEmpty) {
      setState(() {
        _results = [];
        _isLoading = false;
        _skip = 0;
        _hasMore = true;
      });
      _removeOverlay();
      return;
    }

    // If loadMore but no more items left, skip
    if (loadMore && !_hasMore) return;

    // If already loading, don't start another
    if (_isLoading) return;

    setState(() => _isLoading = true);

    // If this is a fresh query, reset paging
    if (!loadMore) {
      _skip = 0;
      _hasMore = true;
    }

    final uri = Uri.parse(
      '${widget.apiUrl}?name=${Uri.encodeQueryComponent(_query)}&skip=$_skip&take=$_take',
    );

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        // Expecting a JSON array at top-level: [ {..}, {..} ]
        final dynamic decoded = json.decode(response.body);

        // Normalize to a list
        List<dynamic> dataList = [];
        if (decoded is List) {
          dataList = decoded;
        } else if (decoded is Map) {
          // Try common container keys like 'data', 'results', 'items'
          if (decoded['data'] is List)
            dataList = decoded['data'];
          else if (decoded['results'] is List)
            dataList = decoded['results'];
          else if (decoded['items'] is List)
            dataList = decoded['items'];
          else {
            // try finding the first List value
            final firstList = decoded.values.firstWhere(
                  (v) => v is List,
              orElse: () => [],
            );
            if (firstList is List) dataList = firstList;
          }
        }

        // Map raw items to Medicine; ignore non-map entries defensively
        final fetched = dataList
            .where((e) => e is Map<String, dynamic>)
            .map((e) => Medicine.fromJson(e as Map<String, dynamic>))
            .toList();

        setState(() {
          if (loadMore) {
            _results.addAll(fetched);
          } else {
            _results = fetched;
          }
          // If we received a full page, there may be more available
          _hasMore = fetched.length == _take;
          // increment skip only after we've appended this page
          if (fetched.isNotEmpty) _skip += fetched.length;
        });
      } else {
        debugPrint("API Error: ${response.statusCode}");
        if (!loadMore) {
          setState(() {
            _results = [
              Medicine(
                medicineName: 'Error loading results',
                medicineType: 'Check server connection',
              ),
            ];
            _hasMore = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Network Error: $e");
      if (!loadMore) {
        setState(() {
          _results = [
            Medicine(medicineName: 'Network issue', medicineType: 'Could not connect'),
          ];
          _hasMore = false;
        });
      }
    } finally {
      setState(() => _isLoading = false);
      // show overlay when new results arrive (or still loading)
      if (_focusNode.hasFocus && (_results.isNotEmpty || _query.isNotEmpty)) {
        _showOverlay(reposition: true);
      }
    }
  }

  void _onSearchChanged(String value) {
    final trimmed = value.trim();
    // If query changed, reset pagination state so next fetch is a fresh one
    if (trimmed != _query) {
      _query = trimmed;
      _skip = 0;
      _hasMore = true;
    }
    _debouncer.run(() => _fetchMedicines(loadMore: false));
    if (_focusNode.hasFocus) {
      _showOverlay();
    }
  }

  void _onSelectSuggestion(Medicine medicine) {
    _searchController.text = medicine.medicineName;
    widget.onSuggestionSelected?.call(medicine);
    _removeOverlay();
    _focusNode.unfocus();
  }

  // Create the overlay
  OverlayEntry _createOverlayEntry() {
    // compute available space to show dropdown below/above the field
    final renderBox = context.findRenderObject() as RenderBox;
    final fieldSize = renderBox.size;
    final fieldOffset = renderBox.localToGlobal(Offset.zero);
    final screenSize = MediaQuery.of(context).size;
    final bottomInset = MediaQuery.of(
      context,
    ).viewInsets.bottom; // keyboard height when open
    final paddingTop = MediaQuery.of(context).padding.top;

    final availableBelow =
        screenSize.height -
            fieldOffset.dy -
            fieldSize.height -
            bottomInset -
            8.0;
    final availableAbove = fieldOffset.dy - paddingTop - 8.0;

    // Prefer below; if not enough space, show above.
    final maxHeight = (availableBelow >= 150)
        ? (availableBelow.clamp(100.0, 400.0))
        : (availableAbove.clamp(100.0, 400.0));

    return OverlayEntry(
      builder: (context) {
        return Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              _removeOverlay();
              _focusNode.unfocus();
            },
            child: Stack(
              children: [
                // The floating dropdown positioned relative to the field
                CompositedTransformFollower(
                  link: _layerLink,
                  showWhenUnlinked: false,
                  offset: Offset(0, fieldSize.height + 6.0),
                  child: Material(
                    elevation: 8.0,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: maxHeight,
                        minWidth: fieldSize.width,
                        maxWidth:
                        fieldSize.width +
                            100, // allow a little stretch if needed
                      ),
                      child: _overlayContent(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _overlayContent() {
    if (_isLoading && _results.isEmpty) {
      // initial load indicator
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_results.isEmpty && _query.isNotEmpty && !_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: Text('No medicines found.')),
      );
    }

    return NotificationListener<ScrollNotification>(
      // This is an extra safety fallback to detect scroll events from the ListView
      onNotification: (sn) {
        if (sn is ScrollEndNotification) {
          // If we've released near the bottom, check and load
          final metrics = sn.metrics;
          const threshold = 80.0;
          if (metrics.pixels >= metrics.maxScrollExtent - threshold) {
            if (!_isLoading && _hasMore) _fetchMedicines(loadMore: true);
          }
        }
        return false;
      },
      child: ListView.builder(
        controller: _overlayScrollController,
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemCount:
        _results.length + 1, // add a footer loader when fetching more
        itemBuilder: (context, index) {
          if (index < _results.length) {
            final medicine = _results[index];
            return ListTile(
              leading: const Icon(
                Icons.medical_services_outlined,
                color: Colors.teal,
              ),
              title: Text(
                medicine.medicineName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(medicine.medicineType),
              onTap: () => _onSelectSuggestion(medicine),
            );
          } else {
            // footer: show loader when fetching more, otherwise empty space
            if (_isLoading && _hasMore) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            } else {
              return const SizedBox.shrink();
            }
          }
        },
      ),
    );
  }

  void _showOverlay({bool reposition = false}) {
    if (_overlayEntry == null) {
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
    } else if (reposition) {
      // recreate to adjust height/position (e.g., keyboard opened)
      try {
        _overlayEntry!.remove();
      } catch (_) {}
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
    }
  }

  void _removeOverlay() {
    if (_overlayEntry != null) {
      try {
        _overlayEntry!.remove();
      } catch (e) {
        // ignore if already removed
      }
      _overlayEntry = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Wrap TextField with CompositedTransformTarget so the overlay can follow it.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: CompositedTransformTarget(
        link: _layerLink,
        child: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: widget.hintText,
            filled: true,
            fillColor: Colors.teal.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.teal.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.teal, width: 2.0),
            ),
          ),
        ),
      ),
    );
  }
}
