// import 'package:flutter/material.dart';
// import 'package:easy_localization/easy_localization.dart';
// import '../database/database_helper.dart';

// class ResultScreen extends StatefulWidget {
//   final String title;
//   final Map<String, dynamic> result;
//   final String type;

//   const ResultScreen({
//     super.key,
//     required this.title,
//     required this.result,
//     required this.type,
//   });

//   @override
//   State<ResultScreen> createState() => _ResultScreenState();
// }

// class _ResultScreenState extends State<ResultScreen> {
//   bool _isSaved = false;

//   @override
//   void initState() {
//     super.initState();
//     if (widget.result['status'] == 'success') {
//       _saveToHistory();
//     }
//   }

//   Future<void> _saveToHistory() async {
//     if (_isSaved) return;
//     _isSaved = true;

//     final dbHelper = DatabaseHelper();

//     Map<String, dynamic> inputData = {};

//     // Extract input data based on type
//     if (widget.type == 'crop') {
//       inputData = widget.result['input_data'] ?? {};
//       await dbHelper.saveRecommendation(
//         type: widget.type,
//         inputData: inputData,
//         result: widget.result,
//         cropName: widget.result['recommended_crop'],
//       );
//     } else if (widget.type == 'fertilizer') {
//       inputData = widget.result['input_data'] ?? {};
//       await dbHelper.saveRecommendation(
//         type: widget.type,
//         inputData: inputData,
//         result: widget.result,
//         fertilizerName: widget.result['recommended_fertilizer'],
//       );
//     } else if (widget.type == 'pesticide') {
//       inputData = {
//         'crop': widget.result['crop'],
//         'problem': widget.result['problem_description'],
//       };
//       await dbHelper.saveRecommendation(
//         type: widget.type,
//         inputData: inputData,
//         result: widget.result,
//         pesticideName: widget.result['recommendation']?['pesticide'],
//       );
//     } else if (widget.type == 'weather') {
//       inputData = {'crop': widget.result['crop'] ?? 'not specified'};
//       await dbHelper.saveRecommendation(
//         type: widget.type,
//         inputData: inputData,
//         result: widget.result,
//         location: widget.result['location'],
//       );
//     }

//     print('✅ ${widget.type} recommendation saved to history');
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.title),
//         backgroundColor: Colors.green,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.history),
//             onPressed: () {
//               Navigator.pushNamed(context, '/history');
//             },
//             tooltip: 'history_screen.title'.tr(),
//           ),
//         ],
//       ),
//       body: widget.result['status'] == 'success'
//           ? SingleChildScrollView(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 children: [
//                   _buildResultCard(),
//                   const SizedBox(height: 20),
//                   _buildRecommendationCard(),
//                   const SizedBox(height: 20),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           onPressed: () => Navigator.pop(context),
//                           icon: const Icon(Icons.arrow_back),
//                           label: Text('result_screen.try_another'.tr()),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.grey,
//                             minimumSize: const Size(double.infinity, 50),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           onPressed: () {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                 content: Text(
//                                   'result_screen.saved_to_history'.tr(),
//                                 ),
//                                 backgroundColor: Colors.green,
//                                 duration: const Duration(seconds: 1),
//                               ),
//                             );
//                           },
//                           icon: const Icon(Icons.save),
//                           label: Text('result_screen.save'.tr()),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.green,
//                             minimumSize: const Size(double.infinity, 50),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             )
//           : Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.error, size: 80, color: Colors.red),
//                   const SizedBox(height: 20),
//                   Text(
//                     widget.result['message'] ?? 'common.error'.tr(),
//                     style: const TextStyle(fontSize: 16),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: Text('common.back'.tr()),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }

//   Widget _buildResultCard() {
//     String mainResult;

//     if (widget.type == 'crop') {
//       mainResult = widget.result['recommended_crop'] ?? 'Not available';
//     } else if (widget.type == 'fertilizer') {
//       mainResult = widget.result['recommended_fertilizer'] ?? 'Not available';
//     } else if (widget.type == 'pesticide') {
//       mainResult =
//           widget.result['recommendation']?['pesticide'] ?? 'Not available';
//     } else {
//       mainResult = widget.result['location'] ?? 'Weather Update';
//     }

//     return Card(
//       elevation: 8,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//       color: Colors.green[700],
//       child: Padding(
//         padding: const EdgeInsets.all(25),
//         child: Column(
//           children: [
//             const Icon(Icons.check_circle, size: 60, color: Colors.white),
//             const SizedBox(height: 15),
//             Text(
//               'result_screen.recommended'.tr(),
//               style: const TextStyle(color: Colors.white70, fontSize: 16),
//             ),
//             const SizedBox(height: 5),
//             Text(
//               mainResult,
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontSize: 28,
//                 fontWeight: FontWeight.bold,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRecommendationCard() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 const Icon(Icons.info_outline, color: Colors.green),
//                 const SizedBox(width: 10),
//                 Text(
//                   'result_screen.details'.tr(),
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//             const Divider(),
//             const SizedBox(height: 10),
//             if (widget.type == 'crop') ...[
//               _buildDetailRow(
//                 'result_screen.recommended'.tr(),
//                 widget.result['recommended_crop'],
//               ),
//               if (widget.result['input_data'] != null)
//                 _buildInputDataSection(widget.result['input_data']),
//             ],
//             if (widget.type == 'fertilizer') ...[
//               _buildDetailRow(
//                 'result_screen.recommended'.tr(),
//                 widget.result['recommended_fertilizer'],
//               ),
//               if (widget.result['input_data'] != null)
//                 _buildInputDataSectionFertilizer(widget.result['input_data']),
//             ],
//             if (widget.type == 'pesticide') ...[
//               _buildDetailRow(
//                 'pesticide_screen.crop_name'.tr(),
//                 widget.result['crop'],
//               ),
//               _buildDetailRow(
//                 'pesticide_screen.problem'.tr(),
//                 widget.result['problem_description'],
//               ),
//               const SizedBox(height: 10),
//               _buildPesticideDetails(widget.result['recommendation']),
//             ],
//             if (widget.type == 'weather') ...[
//               _buildDetailRow(
//                 'weather_screen.location'.tr(),
//                 widget.result['location'],
//               ),
//               _buildWeatherSection(
//                 widget.result['weather'],
//                 widget.result['farming_advice'],
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailRow(String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 5),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 130,
//             child: Text(
//               label,
//               style: const TextStyle(fontWeight: FontWeight.w500),
//             ),
//           ),
//           Expanded(child: Text(value?.toString() ?? 'N/A')),
//         ],
//       ),
//     );
//   }

//   Widget _buildInputDataSection(Map<String, dynamic> inputData) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Divider(),
//         const SizedBox(height: 10),
//         Text(
//           'result_screen.input_data'.tr(),
//           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         const SizedBox(height: 10),
//         if (inputData['N'] != null)
//           _buildDetailRow('crop_screen.nitrogen'.tr(), '${inputData['N']}'),
//         if (inputData['P'] != null)
//           _buildDetailRow('crop_screen.phosphorus'.tr(), '${inputData['P']}'),
//         if (inputData['K'] != null)
//           _buildDetailRow('crop_screen.potassium'.tr(), '${inputData['K']}'),
//         if (inputData['temperature'] != null)
//           _buildDetailRow(
//             'crop_screen.temperature'.tr(),
//             '${inputData['temperature']}°C',
//           ),
//         if (inputData['humidity'] != null)
//           _buildDetailRow(
//             'crop_screen.humidity'.tr(),
//             '${inputData['humidity']}%',
//           ),
//         if (inputData['ph'] != null)
//           _buildDetailRow('crop_screen.ph'.tr(), '${inputData['ph']}'),
//         if (inputData['rainfall'] != null)
//           _buildDetailRow(
//             'crop_screen.rainfall'.tr(),
//             '${inputData['rainfall']} mm',
//           ),
//       ],
//     );
//   }

//   Widget _buildInputDataSectionFertilizer(Map<String, dynamic> inputData) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Divider(),
//         const SizedBox(height: 10),
//         Text(
//           'result_screen.input_data'.tr(),
//           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         const SizedBox(height: 10),
//         if (inputData['Temparature'] != null)
//           _buildDetailRow(
//             'fertilizer_screen.temperature'.tr(),
//             '${inputData['Temparature']}°C',
//           ),
//         if (inputData['Humidity '] != null)
//           _buildDetailRow(
//             'fertilizer_screen.humidity'.tr(),
//             '${inputData['Humidity ']}%',
//           ),
//         if (inputData['Moisture'] != null)
//           _buildDetailRow(
//             'fertilizer_screen.moisture'.tr(),
//             '${inputData['Moisture']}%',
//           ),
//         if (inputData['Soil Type'] != null)
//           _buildDetailRow(
//             'fertilizer_screen.soil_type'.tr(),
//             inputData['Soil Type'],
//           ),
//         if (inputData['Crop Type'] != null)
//           _buildDetailRow(
//             'fertilizer_screen.crop_type'.tr(),
//             inputData['Crop Type'],
//           ),
//         if (inputData['Nitrogen'] != null)
//           _buildDetailRow(
//             'fertilizer_screen.nitrogen'.tr(),
//             '${inputData['Nitrogen']}',
//           ),
//         if (inputData['Potassium'] != null)
//           _buildDetailRow(
//             'fertilizer_screen.potassium'.tr(),
//             '${inputData['Potassium']}',
//           ),
//         if (inputData['Phosphorous'] != null)
//           _buildDetailRow(
//             'fertilizer_screen.phosphorous'.tr(),
//             '${inputData['Phosphorous']}',
//           ),
//       ],
//     );
//   }

//   Widget _buildPesticideDetails(Map<String, dynamic>? recommendation) {
//     if (recommendation == null) return const SizedBox.shrink();

//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.red[50],
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'result_screen.application_details'.tr(),
//             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//           ),
//           const SizedBox(height: 8),
//           _buildDetailRow('Pesticide', recommendation['pesticide']),
//           _buildDetailRow('Dosage', recommendation['dosage']),
//           _buildDetailRow('Method', recommendation['method']),
//           _buildDetailRow('Frequency', recommendation['frequency']),
//           if (recommendation['note'] != null)
//             _buildDetailRow('Note', recommendation['note']),
//         ],
//       ),
//     );
//   }

//   Widget _buildWeatherSection(Map<String, dynamic>? weather, String advice) {
//     if (weather == null) return const SizedBox.shrink();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Divider(),
//         const SizedBox(height: 10),
//         Text(
//           'weather_screen.location'.tr(),
//           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         const SizedBox(height: 10),
//         _buildDetailRow(
//           'weather_screen.temperature'.tr(),
//           '${weather['temperature']}°C',
//         ),
//         _buildDetailRow(
//           'weather_screen.humidity'.tr(),
//           '${weather['humidity']}%',
//         ),
//         _buildDetailRow(
//           'weather_screen.conditions'.tr(),
//           weather['conditions'],
//         ),
//         _buildDetailRow(
//           'weather_screen.wind_speed'.tr(),
//           '${weather['wind_speed']} m/s',
//         ),
//         const Divider(),
//         const SizedBox(height: 10),
//         Text(
//           'result_screen.details'.tr(),
//           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         const SizedBox(height: 10),
//         Container(
//           padding: const EdgeInsets.all(15),
//           decoration: BoxDecoration(
//             color: Colors.green[50],
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Text(advice, style: const TextStyle(height: 1.5)),
//         ),
//       ],
//     );
//   }
// }


//after fix
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../database/database_helper.dart';

class ResultScreen extends StatefulWidget {
  final String title;
  final Map<String, dynamic> result;
  final String type;

  const ResultScreen({
    super.key,
    required this.title,
    required this.result,
    required this.type,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    if (widget.result['status'] == 'success') {
      _saveToHistory();
    }
  }

  Future<void> _saveToHistory() async {
    if (_isSaved) return;
    _isSaved = true;

    final dbHelper = DatabaseHelper();

    Map<String, dynamic> inputData = {};

    // Extract input data based on type
    if (widget.type == 'crop') {
      inputData = widget.result['input_data'] ?? {};
      await dbHelper.saveRecommendation(
        type: widget.type,
        inputData: inputData,
        result: widget.result,
        cropName: widget.result['recommended_crop'],
      );
    } else if (widget.type == 'fertilizer') {
      inputData = widget.result['input_data'] ?? {};
      await dbHelper.saveRecommendation(
        type: widget.type,
        inputData: inputData,
        result: widget.result,
        fertilizerName: widget.result['recommended_fertilizer'],
      );
    } else if (widget.type == 'pesticide') {
      inputData = {
        'crop': widget.result['crop'],
        'problem': widget.result['problem_description'],
      };
      await dbHelper.saveRecommendation(
        type: widget.type,
        inputData: inputData,
        result: widget.result,
        pesticideName: widget.result['recommendation']?['pesticide'],
      );
    } else if (widget.type == 'weather') {
      inputData = {'crop': widget.result['crop'] ?? 'not specified'};
      await dbHelper.saveRecommendation(
        type: widget.type,
        inputData: inputData,
        result: widget.result,
        location: widget.result['location'],
      );
    }

    print('✅ ${widget.type} recommendation saved to history');
  }

  @override
  Widget build(BuildContext context) {
    // Get bottom padding for navigation bar
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.pushNamed(context, '/history');
            },
            tooltip: 'history_screen.title'.tr(),
          ),
        ],
      ),
      body: widget.result['status'] == 'success'
          ? SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: bottomPadding + 20, // Add bottom padding for navigation bar
              ),
              child: Column(
                children: [
                  _buildResultCard(),
                  const SizedBox(height: 20),
                  _buildRecommendationCard(),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                          label: Text('result_screen.try_another'.tr()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'result_screen.saved_to_history'.tr(),
                                ),
                                backgroundColor: Colors.green,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          icon: const Icon(Icons.save),
                          label: Text('result_screen.save'.tr()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Extra bottom space to ensure buttons are above navigation bar
                  const SizedBox(height: 10),
                ],
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 80, color: Colors.red),
                  const SizedBox(height: 20),
                  Text(
                    widget.result['message'] ?? 'common.error'.tr(),
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('common.back'.tr()),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildResultCard() {
    String mainResult;

    if (widget.type == 'crop') {
      mainResult = widget.result['recommended_crop'] ?? 'Not available';
    } else if (widget.type == 'fertilizer') {
      mainResult = widget.result['recommended_fertilizer'] ?? 'Not available';
    } else if (widget.type == 'pesticide') {
      mainResult =
          widget.result['recommendation']?['pesticide'] ?? 'Not available';
    } else {
      mainResult = widget.result['location'] ?? 'Weather Update';
    }

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.green[700],
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const Icon(Icons.check_circle, size: 60, color: Colors.white),
            const SizedBox(height: 15),
            Text(
              'result_screen.recommended'.tr(),
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 5),
            Text(
              mainResult,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.green),
                const SizedBox(width: 10),
                Text(
                  'result_screen.details'.tr(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 10),
            if (widget.type == 'crop') ...[
              _buildDetailRow(
                'result_screen.recommended'.tr(),
                widget.result['recommended_crop'],
              ),
              if (widget.result['input_data'] != null)
                _buildInputDataSection(widget.result['input_data']),
            ],
            if (widget.type == 'fertilizer') ...[
              _buildDetailRow(
                'result_screen.recommended'.tr(),
                widget.result['recommended_fertilizer'],
              ),
              if (widget.result['input_data'] != null)
                _buildInputDataSectionFertilizer(widget.result['input_data']),
            ],
            if (widget.type == 'pesticide') ...[
              _buildDetailRow(
                'pesticide_screen.crop_name'.tr(),
                widget.result['crop'],
              ),
              _buildDetailRow(
                'pesticide_screen.problem'.tr(),
                widget.result['problem_description'],
              ),
              const SizedBox(height: 10),
              _buildPesticideDetails(widget.result['recommendation']),
            ],
            if (widget.type == 'weather') ...[
              _buildDetailRow(
                'weather_screen.location'.tr(),
                widget.result['location'],
              ),
              _buildWeatherSection(
                widget.result['weather'],
                widget.result['farming_advice'],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value?.toString() ?? 'N/A')),
        ],
      ),
    );
  }

  Widget _buildInputDataSection(Map<String, dynamic> inputData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: 10),
        Text(
          'result_screen.input_data'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 10),
        if (inputData['N'] != null)
          _buildDetailRow('crop_screen.nitrogen'.tr(), '${inputData['N']}'),
        if (inputData['P'] != null)
          _buildDetailRow('crop_screen.phosphorus'.tr(), '${inputData['P']}'),
        if (inputData['K'] != null)
          _buildDetailRow('crop_screen.potassium'.tr(), '${inputData['K']}'),
        if (inputData['temperature'] != null)
          _buildDetailRow(
            'crop_screen.temperature'.tr(),
            '${inputData['temperature']}°C',
          ),
        if (inputData['humidity'] != null)
          _buildDetailRow(
            'crop_screen.humidity'.tr(),
            '${inputData['humidity']}%',
          ),
        if (inputData['ph'] != null)
          _buildDetailRow('crop_screen.ph'.tr(), '${inputData['ph']}'),
        if (inputData['rainfall'] != null)
          _buildDetailRow(
            'crop_screen.rainfall'.tr(),
            '${inputData['rainfall']} mm',
          ),
      ],
    );
  }

  Widget _buildInputDataSectionFertilizer(Map<String, dynamic> inputData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: 10),
        Text(
          'result_screen.input_data'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 10),
        if (inputData['Temparature'] != null)
          _buildDetailRow(
            'fertilizer_screen.temperature'.tr(),
            '${inputData['Temparature']}°C',
          ),
        if (inputData['Humidity '] != null)
          _buildDetailRow(
            'fertilizer_screen.humidity'.tr(),
            '${inputData['Humidity ']}%',
          ),
        if (inputData['Moisture'] != null)
          _buildDetailRow(
            'fertilizer_screen.moisture'.tr(),
            '${inputData['Moisture']}%',
          ),
        if (inputData['Soil Type'] != null)
          _buildDetailRow(
            'fertilizer_screen.soil_type'.tr(),
            inputData['Soil Type'],
          ),
        if (inputData['Crop Type'] != null)
          _buildDetailRow(
            'fertilizer_screen.crop_type'.tr(),
            inputData['Crop Type'],
          ),
        if (inputData['Nitrogen'] != null)
          _buildDetailRow(
            'fertilizer_screen.nitrogen'.tr(),
            '${inputData['Nitrogen']}',
          ),
        if (inputData['Potassium'] != null)
          _buildDetailRow(
            'fertilizer_screen.potassium'.tr(),
            '${inputData['Potassium']}',
          ),
        if (inputData['Phosphorous'] != null)
          _buildDetailRow(
            'fertilizer_screen.phosphorous'.tr(),
            '${inputData['Phosphorous']}',
          ),
      ],
    );
  }

  Widget _buildPesticideDetails(Map<String, dynamic>? recommendation) {
    if (recommendation == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'result_screen.application_details'.tr(),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          _buildDetailRow('Pesticide', recommendation['pesticide']),
          _buildDetailRow('Dosage', recommendation['dosage']),
          _buildDetailRow('Method', recommendation['method']),
          _buildDetailRow('Frequency', recommendation['frequency']),
          if (recommendation['note'] != null)
            _buildDetailRow('Note', recommendation['note']),
        ],
      ),
    );
  }

  Widget _buildWeatherSection(Map<String, dynamic>? weather, String advice) {
    if (weather == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: 10),
        Text(
          'weather_screen.location'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 10),
        _buildDetailRow(
          'weather_screen.temperature'.tr(),
          '${weather['temperature']}°C',
        ),
        _buildDetailRow(
          'weather_screen.humidity'.tr(),
          '${weather['humidity']}%',
        ),
        _buildDetailRow(
          'weather_screen.conditions'.tr(),
          weather['conditions'],
        ),
        _buildDetailRow(
          'weather_screen.wind_speed'.tr(),
          '${weather['wind_speed']} m/s',
        ),
        const Divider(),
        const SizedBox(height: 10),
        Text(
          'result_screen.details'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(advice, style: const TextStyle(height: 1.5)),
        ),
      ],
    );
  }
}