import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../database/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _recommendations = [];
  bool _isLoading = true;
  String _filter = 'all'; // all, crop, fertilizer, pesticide, weather

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh when coming back from other screens
    _loadRecommendations();
  }

  // Toggle language between English and Urdu
  void _toggleLanguage() {
    final currentLocale = context.locale;
    if (currentLocale.languageCode == 'en') {
      context.setLocale(const Locale('ur'));
    } else {
      context.setLocale(const Locale('en'));
    }
  }

  Future<void> _loadRecommendations() async {
    setState(() {
      _isLoading = true;
    });

    final dbHelper = DatabaseHelper();
    List<Map<String, dynamic>> recs;

    if (_filter == 'all') {
      recs = await dbHelper.getAllRecommendations();
    } else {
      recs = await dbHelper.getRecommendationsByType(_filter);
    }

    setState(() {
      _recommendations = recs;
      _isLoading = false;
    });
  }

  Future<void> _deleteRecommendation(int id) async {
    final dbHelper = DatabaseHelper();
    await dbHelper.deleteRecommendation(id);
    _loadRecommendations();

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('history_screen.delete'.tr())));
    }
  }

  Future<void> _clearAllHistory() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('history_screen.clear_all'.tr()),
        content: Text('Are you sure you want to delete all recommendations?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('history_screen.cancel'.tr()),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final dbHelper = DatabaseHelper();
              await dbHelper.deleteAllRecommendations();
              _loadRecommendations();
              if (mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('All history cleared')));
              }
            },
            child: Text(
              'history_screen.delete'.tr(),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(String timestamp) {
    try {
      final date = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 7) {
        return DateFormat('MMM d, yyyy • hh:mm a').format(date);
      } else if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return timestamp;
    }
  }

  String _getRecommendationValue(Map<String, dynamic> rec) {
    final type = rec['type'];

    if (type == 'crop') {
      // Try to get from saved field first
      if (rec['crop_name'] != null && rec['crop_name'] != 'Unknown') {
        return rec['crop_name'];
      }
      // Fallback: extract from result JSON
      try {
        final result = Map<String, dynamic>.from(rec['result'] as Map);
        return result['recommended_crop'] ?? 'Unknown Crop';
      } catch (e) {
        return 'Unknown Crop';
      }
    } else if (type == 'fertilizer') {
      if (rec['fertilizer_name'] != null &&
          rec['fertilizer_name'] != 'Unknown') {
        return rec['fertilizer_name'];
      }
      try {
        final result = Map<String, dynamic>.from(rec['result'] as Map);
        return result['recommended_fertilizer'] ?? 'Unknown Fertilizer';
      } catch (e) {
        return 'Unknown Fertilizer';
      }
    } else if (type == 'pesticide') {
      if (rec['pesticide_name'] != null && rec['pesticide_name'] != 'Unknown') {
        return rec['pesticide_name'];
      }
      try {
        final result = Map<String, dynamic>.from(rec['result'] as Map);
        final recommendation = result['recommendation'];
        if (recommendation is Map) {
          return recommendation['pesticide'] ?? 'Unknown Pesticide';
        }
        return 'Unknown Pesticide';
      } catch (e) {
        return 'Unknown Pesticide';
      }
    } else if (type == 'weather') {
      if (rec['location'] != null && rec['location'] != 'Unknown') {
        return 'Weather: ${rec['location']}';
      }
      try {
        final result = Map<String, dynamic>.from(rec['result'] as Map);
        return 'Weather: ${result['location'] ?? 'Update'}';
      } catch (e) {
        return 'Weather Update';
      }
    }

    return 'Recommendation';
  }

  String _getSubtitleText(Map<String, dynamic> rec) {
    final type = rec['type'];

    if (type == 'crop') {
      return 'crop_screen.title'.tr();
    } else if (type == 'fertilizer') {
      return 'fertilizer_screen.title'.tr();
    } else if (type == 'pesticide') {
      return 'pesticide_screen.title'.tr();
    } else if (type == 'weather') {
      return 'weather_screen.title'.tr();
    }

    return type.toUpperCase();
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'crop':
        return Icons.grass;
      case 'fertilizer':
        return Icons.science;
      case 'pesticide':
        return Icons.bug_report;
      case 'weather':
        return Icons.wb_sunny;
      default:
        return Icons.history;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'crop':
        return Colors.green;
      case 'fertilizer':
        return Colors.orange;
      case 'pesticide':
        return Colors.red;
      case 'weather':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('history_screen.title'.tr()),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          // Language toggle button
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: IconButton(
              icon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    context.locale.languageCode == 'en'
                        ? Icons.g_translate
                        : Icons.language,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    context.locale.languageCode == 'en'
                        ? '🇬🇧 EN'
                        : '🇵🇰 اردو',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              onPressed: _toggleLanguage,
              tooltip: 'Switch Language',
            ),
          ),
          if (_recommendations.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _clearAllHistory,
              tooltip: 'history_screen.clear_all'.tr(),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('All', 'all'),
                  const SizedBox(width: 8),
                  _buildFilterChip('🌾 Crop', 'crop'),
                  const SizedBox(width: 8),
                  _buildFilterChip('🧪 Fertilizer', 'fertilizer'),
                  const SizedBox(width: 8),
                  _buildFilterChip('🐛 Pesticide', 'pesticide'),
                  const SizedBox(width: 8),
                  _buildFilterChip('🌤️ Weather', 'weather'),
                ],
              ),
            ),
          ),

          // Count indicator
          if (_recommendations.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_recommendations.length} ${'history_screen.title'.tr().toLowerCase()}${_recommendations.length > 1 ? 's' : ''}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text(
                    'Swipe left to delete',
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  ),
                ],
              ),
            ),

          // History list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _recommendations.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: _recommendations.length,
                    itemBuilder: (context, index) {
                      final rec = _recommendations[index];
                      return Dismissible(
                        key: Key(rec['id'].toString()),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _deleteRecommendation(rec['id']),
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getTypeColor(
                                rec['type'],
                              ).withOpacity(0.2),
                              child: Icon(
                                _getTypeIcon(rec['type']),
                                color: _getTypeColor(rec['type']),
                              ),
                            ),
                            title: Text(
                              _getRecommendationValue(rec),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  _getSubtitleText(rec),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _getTypeColor(rec['type']),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatTimestamp(rec['timestamp']),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _getTypeColor(
                                  rec['type'],
                                ).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Icon(
                                Icons.chevron_right,
                                color: _getTypeColor(rec['type']),
                              ),
                            ),
                            onTap: () {
                              _showDetailDialog(rec);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String filterValue) {
    return FilterChip(
      label: Text(label),
      selected: _filter == filterValue,
      onSelected: (selected) {
        setState(() => _filter = filterValue);
        _loadRecommendations();
      },
      backgroundColor: Colors.grey[200],
      selectedColor: Colors.green[100],
      checkmarkColor: Colors.green,
      labelStyle: TextStyle(
        color: _filter == filterValue ? Colors.green[800] : Colors.grey[700],
        fontWeight: _filter == filterValue
            ? FontWeight.bold
            : FontWeight.normal,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green[50],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history, size: 60, color: Colors.green[300]),
          ),
          const SizedBox(height: 20),
          Text(
            'history_screen.no_recommendations'.tr(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'history_screen.empty_message'.tr(),
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: Text('history_screen.go_home'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(Map<String, dynamic> rec) {
    final inputData = Map<String, dynamic>.from(rec['input_data'] as Map);
    final result = Map<String, dynamic>.from(rec['result'] as Map);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getTypeColor(rec['type']).withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getTypeIcon(rec['type']),
                color: _getTypeColor(rec['type']),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _getRecommendationValue(rec),
                style: const TextStyle(fontSize: 16),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getTypeColor(rec['type']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getSubtitleText(rec),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getTypeColor(rec['type']),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '📋 ${'result_screen.input_data'.tr()}:',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _formatMap(inputData),
                    style: const TextStyle(fontSize: 12, height: 1.5),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '✅ ${'result_screen.result'.tr()}:',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _formatMap(result),
                    style: const TextStyle(fontSize: 12, height: 1.5),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
                    const SizedBox(width: 6),
                    Text(
                      _formatTimestamp(rec['timestamp']),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: Colors.green),
            child: Text('common.back'.tr()),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _deleteRecommendation(rec['id']);
            },
            icon: const Icon(Icons.delete, size: 18),
            label: Text('common.delete'.tr()),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

  String _formatMap(Map<String, dynamic> map) {
    final buffer = StringBuffer();
    map.forEach((key, value) {
      String displayValue = value.toString();
      // Trim long values
      if (displayValue.length > 50) {
        displayValue = displayValue.substring(0, 50) + '...';
      }
      buffer.writeln('• $key: $displayValue');
    });
    return buffer.toString();
  }
}
