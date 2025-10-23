import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:todo_bloc_app/bloc/user_profile_page/user_profile_page_bloc.dart';

import '../bloc/user_profile_page/user_profile_page_event.dart';
import '../bloc/user_profile_page/user_profile_page_state.dart';
import '../model/medicine.dart';
import '../services/document_service.dart';
import '../utils/doc_open_share.dart';
import 'gallery_screen.dart';
import 'medicine_search_bar.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  State<StatefulWidget> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  int _activeStepIndex = 0;
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  late TextEditingController medController = TextEditingController();
  final TextEditingController fromTimeController = TextEditingController();
  final TextEditingController toTimeController = TextEditingController();
  String name = '';
  String number = '';
  String address = '';
  String from = '';
  String to = '';

  final List<String> status = ['Alone', 'Family', 'Single', 'Married'];

  final List<String> days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final List<String> languages = [
    'Hindi',
    'English',
    'Gujarati',
    'Marathi',
    'Tamil',
    'Kannada',
    'Urdu',
    'Bengali',
  ];

  final service = DocumentService.asset(
    'assets/docs/DataFlowDiagramForDP.pdf', // TODAY: local
    fileName: 'Prescription_123.pdf',
  );
  final service1 = DocumentService.asset(
    'assets/docs/1ST SEM.jpg', // TODAY: local
    fileName: 'Img_1.jpg',
  );
  final service2 = DocumentService.asset(
    'assets/docs/2ND SEM.jpg', // TODAY: local
    fileName: 'Img_2.jpg',
  );
  final service3 = DocumentService.asset(
    'assets/docs/3rd sem.jpg', // TODAY: local
    fileName: 'Img_3.jpg',
  );
  final service4 = DocumentService.asset(
    'assets/docs/4th SEM.jpg', // TODAY: local
    fileName: 'Img_4.jpg',
  );
  final service5 = DocumentService.asset(
    'assets/docs/5TH SEM.png', // TODAY: local
    fileName: 'Img_5.png',
  );
  // LATER: switch to network without touching the UI
  // final service = DocumentService.network(
  //   Uri.parse('https://api.example.com/docs/123'),
  //   fileName: 'Prescription_123.pdf',
  // );

  late final docs = <DocumentService>[
    service, // pdf
    service1, // jpg
    service2, // jpg
    service3, // jpg
    service4, // jpg
    service5, // png
  ];

  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';
  List<stt.LocaleName> _locales = [];
  String _currentLocaleId = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }
  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize(
      onStatus: (status) => print('Speech status: $status'),
      onError: (error) => print('Speech error: $error'),
    );

    if (_speechEnabled) {
      _locales = await _speechToText.locales();

      // Await systemLocale
      final systemLocale = await _speechToText.systemLocale();
      _currentLocaleId = systemLocale?.localeId ?? _locales.first.localeId;

      setState(() {});
    }
  }

  /// Initialize speech recognition and fetch supported languages
  // void _initSpeech() async {
  //   _speechEnabled = await _speechToText.initialize(
  //     onStatus: (status) => print('Speech status: $status'),
  //     onError: (error) => print('Speech error: $error'),
  //   );
  //
  //   if (_speechEnabled) {
  //     _locales = await _speechToText.locales();
  //     // Force English (U.S.) locale
  //     final enLocale = _locales.firstWhere(
  //           (l) => l.localeId.startsWith('hi'), // matches en_US, en_GB, etc
  //       orElse: () => _locales.first,
  //     );
  //     _currentLocaleId = enLocale.localeId;
  //     setState(() {});
  //   }
  // }

  // void _initSpeech() async {
  //   _speechEnabled = await _speechToText.initialize(
  //     onStatus: (status) => print('Speech status: $status'),
  //     onError: (error) => print('Speech error: $error'),
  //   );
  //
  //   if (_speechEnabled) {
  //     _locales = await _speechToText.locales();
  //     if (_locales.isNotEmpty) {
  //       _currentLocaleId = _locales.first.localeId;
  //     }
  //     setState(() {});
  //   }
  // }

  /// Toggle listening on/off
  void _toggleListening() async {
    if (!_speechToText.isListening) {
      await _speechToText.listen(
        onResult: _onSpeechResult,
        localeId: _currentLocaleId, // optional, default device locale
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 3),
      );
    } else {
      await _speechToText.stop();
    }
    setState(() {});
  }

  /// Called whenever speech recognition returns results
  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = result.recognizedWords;
    });
  }

  /// Widget to display supported languages
  Widget _buildSupportedLanguages() {
    if (_locales.isEmpty) return const Text('Loading languages...');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Supported Languages:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: _locales
              .map((locale) => Chip(label: Text(locale.name)))
              .toList(),
        ),
      ],
    );
  }

  /// Example UI inside Step 2 (Preferences)
  Widget _buildSpeechInput() {
    // Create a controller initialized with _lastWords
    final TextEditingController speechController = TextEditingController(
      text: _lastWords,
    );

    // Update _lastWords whenever text changes
    speechController.addListener(() {
      _lastWords = speechController.text;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Voice Input:'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
                child: TextField(
                  controller: speechController,
                  maxLines: null,
                  decoration: InputDecoration(
                    hintText: 'Tap the microphone to start listening...',
                    border: OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
              // child: Container(
              //   padding: const EdgeInsets.all(12),
              //   decoration: BoxDecoration(
              //     border: Border.all(color: Colors.grey),
              //     borderRadius: BorderRadius.circular(8),
              //   ),
                //             child:
                // Text(
                //               _lastWords.isNotEmpty
                //                   ? _lastWords
                //                   : 'Tap the microphone to start listening...',
                //             ),
              // ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(
                _speechToText.isListening ? Icons.mic : Icons.mic_off,
                // Icons.mic : Icons.mic_none,
                color: _speechToText.isListening ? Colors.green : Colors.black,
                size: 30,
              ),
              onPressed: _speechEnabled ? _toggleListening : null,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildSupportedLanguages(),
      ],
    );
  }

  bool isImageName(String name) {
    final n = name.toLowerCase();
    return n.endsWith('.jpg') ||
        n.endsWith('.jpeg') ||
        n.endsWith('.png') ||
        n.endsWith('.webp') ||
        n.endsWith('.gif') ||
        n.endsWith('.heic');
  }

  void _openGalleryAll(BuildContext context) {
    final images = docs.where((d) => isImageName(d.fileName)).toList();
    if (images.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No images to show')));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageGalleryScreen(items: images, initialIndex: 0),
      ),
    );
  }

  void _openGalleryIfImage(BuildContext context, DocumentService tapped) {
    // Keep only image docs
    final images = docs.where((d) => isImageName(d.fileName)).toList();
    // Where is the tapped one among the image-only list?
    final initialIndex = images.indexWhere(
      (d) => d.fileName == tapped.fileName,
    );
    if (initialIndex < 0) {
      // Not an image → fall back to your single-file open
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This item is not an image')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ImageGalleryScreen(items: images, initialIndex: initialIndex),
      ),
    );
  }

  List<Step> stepsList() => [
    Step(
      state: _activeStepIndex > 0 ? StepState.complete : StepState.indexed,
      isActive: _activeStepIndex >= 0,
      title: const Text(''),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Information',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.purple[800],
            ),
          ),
          const SizedBox(height: 15),
          // Username
          BlocBuilder<UserProfilePageBloc, UserProfilePageState>(
            builder: (context, state) {
              final bloc = context.read<UserProfilePageBloc>();
              // Update controller only if value is different to prevent loops
              if (fullNameController.text != state.fullName) {
                fullNameController.text = state.fullName;
              }
              return TextField(
                controller: fullNameController,
                decoration: InputDecoration(
                  labelText: 'Enter Full Name',
                  prefixIcon: const Icon(Icons.person),
                  border: const OutlineInputBorder(),
                  errorText: state.fullNameError,
                ),
                onChanged: (value) => bloc.add(FullNameChanged(value)),
              );
            },
          ),
          const SizedBox(height: 10),

          // Gender
          Text('Gender', style: TextStyle(fontWeight: FontWeight.w600)),
          BlocBuilder<UserProfilePageBloc, UserProfilePageState>(
            builder: (context, state) {
              final bloc = context.read<UserProfilePageBloc>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Male'),
                          value: "Male",
                          groupValue: state.gender,
                          onChanged: (value) => bloc.add(GenderChanged(value!)),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Female'),
                          value: "Female",
                          groupValue: state.gender,
                          onChanged: (value) => bloc.add(GenderChanged(value!)),
                        ),
                      ),
                    ],
                  ),
                  // Display error text
                  if (state.genderError != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        state.genderError!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),

          // Mobile
          BlocBuilder<UserProfilePageBloc, UserProfilePageState>(
            builder: (context, state) {
              final bloc = context.read<UserProfilePageBloc>();
              // Update controller only if value is different to prevent loops
              if (mobileController.text != state.mobile) {
                mobileController.text = state.mobile;
              }
              return TextField(
                controller: mobileController,
                decoration: InputDecoration(
                  labelText: 'Enter Mobile Number',
                  prefixIcon: const Icon(Icons.phone),
                  border: const OutlineInputBorder(),
                  errorText: state.mobileError,
                ),
                onChanged: (value) => bloc.add(MobileChanged(value)),
              );
            },
          ),
          const SizedBox(height: 10),

          // Address
          BlocBuilder<UserProfilePageBloc, UserProfilePageState>(
            builder: (context, state) {
              final bloc = context.read<UserProfilePageBloc>();
              // Update controller only if value is different to prevent loops
              if (addressController.text != state.address) {
                addressController.text = state.address;
              }
              return TextField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: 'Enter Address',
                  prefixIcon: const Icon(Icons.home),
                  border: const OutlineInputBorder(),
                  errorText: state.addressError,
                ),
                onChanged: (value) => bloc.add(AddressChanged(value)),
              );
            },
          ),
          const SizedBox(height: 10),

          // Living Status
          BlocBuilder<UserProfilePageBloc, UserProfilePageState>(
            builder: (context, state) {
              final bloc = context.read<UserProfilePageBloc>();
              // Ensure the value is valid
              final validValue = status.contains(state.livingStatus)
                  ? state.livingStatus
                  : null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: validValue,
                    items: status.map((String living) {
                      return DropdownMenuItem<String>(
                        value: living,
                        child: Text(living),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      bloc.add(LivingStatusChanged(newValue!));
                    },
                    decoration: InputDecoration(
                      labelText: 'Choose Living Status',
                      errorText: state.livingStatusError,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          // BlocBuilder<UserProfilePageBloc, UserProfilePageState>(
          //   builder: (context, state) {
          //     final bloc = context.read<UserProfilePageBloc>();
          //
          //     return Autocomplete<String>(
          //       optionsBuilder: (TextEditingValue textEditingValue) {
          //         if (textEditingValue.text.isEmpty) {
          //           return const Iterable<String>.empty();
          //         }
          //         return state.medicineSuggestions
          //             .where((medicine) => medicine.medicineName
          //             .toLowerCase()
          //             .startsWith(textEditingValue.text.toLowerCase()))
          //             .map((e) => e.medicineName);
          //       },
          //       fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
          //         medController = controller; // Use the same controller
          //         return TextField(
          //           controller: controller,
          //           focusNode: focusNode,
          //           decoration: InputDecoration(
          //             labelText: 'Enter Medicine Name',
          //             prefixIcon: const Icon(Icons.medical_services_sharp),
          //             border: const OutlineInputBorder(),
          //             errorText: state.medicineError,
          //           ),
          //           onChanged: (value) => bloc.add(MedicineNameChanged(value)),
          //         );
          //       },
          //       onSelected: (String selection) {
          //         bloc.add(MedicineNameChanged(selection));
          //       },
          //     );
          //   },
          // )
      BlocBuilder<UserProfilePageBloc, UserProfilePageState>(
          builder: (context, state) {
            final bloc = context.read<UserProfilePageBloc>();
            return MedicineSearchBar(
              apiUrl: 'http://10.91.125.93:3002/meds',
              hintText: 'Search for a new medication...',

              // OPTIONAL: Implement the callback to handle selection
              onSuggestionSelected: (Medicine medicine) {
                bloc.add(MedicineNameChanged(medicine.medicineName));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Selected: ${medicine.medicineName}')),
                );
              },
            );
          }
      )
        ],
      ),
    ),
    Step(
      state: _activeStepIndex > 1 ? StepState.complete : StepState.indexed,
      isActive: _activeStepIndex >= 1,
      title: const Text(''),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set Preferences',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.purple[800],
            ),
          ),
          SizedBox(height: 15),
          BlocBuilder<SetPreferencesPageBloc, SetPreferencesPageState>(
            builder: (context, state) {
              final bloc = context.read<SetPreferencesPageBloc>();
              return GestureDetector(
                onTap: () async {
                  final List<String>? results = await showDialog<List<String>>(
                    context: context,
                    builder: (context) {
                      List<String> selected = List.from(state.availability);
                      return AlertDialog(
                        title: const Text("Select availability"),
                        content: StatefulBuilder(
                          builder: (context, setStateDialog) {
                            return SingleChildScrollView(
                              child: Column(
                                children: days.map((day) {
                                  return CheckboxListTile(
                                    title: Text(day),
                                    value: selected.contains(day),
                                    onChanged: (checked) {
                                      setStateDialog(() {
                                        if (checked == true) {
                                          selected.add(day);
                                        } else {
                                          selected.remove(day);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            );
                          },
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, selected),
                            child: const Text("OK"),
                          ),
                        ],
                      );
                    },
                  );

                  if (results != null) {
                    bloc.add(AvailabilityChanged(results));
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Select availability',
                    border: const OutlineInputBorder(),
                    errorText: state.availabilityError,
                  ),
                  child: Text(
                    state.availability.isNotEmpty
                        ? state.availability.join(", ")
                        : "Select options",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 10),
          Text('Time', style: TextStyle(fontWeight: FontWeight.w600)),
          SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: BlocBuilder<SetPreferencesPageBloc, SetPreferencesPageState>(
                  builder: (context, state) {
                    final bloc = context.read<SetPreferencesPageBloc>();
                    // Update controller only if value is different to prevent loops
                    if (fromTimeController.text != state.fromTime) {
                      fromTimeController.text = state.fromTime;
                    }
                    return TextField(
                      controller: fromTimeController,
                      decoration: InputDecoration(
                        labelText: 'From Time',
                        border: OutlineInputBorder(),
                        errorText: state.fromTimeError,
                      ),
                      onChanged: (value) => bloc.add(FromTimeChanged(value)),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BlocBuilder<SetPreferencesPageBloc, SetPreferencesPageState>(
                  builder: (context, state) {
                    final bloc = context.read<SetPreferencesPageBloc>();
                    // Update controller only if value is different to prevent loops
                    if (toTimeController.text != state.toTime) {
                      toTimeController.text = state.toTime;
                    }
                    return TextField(
                      controller: toTimeController,
                      decoration: InputDecoration(
                        labelText: 'To',
                        border: OutlineInputBorder(),
                        errorText: state.toTimeError,
                      ),
                      onChanged: (value) => bloc.add(ToTimeChanged(value)),
                    );
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          BlocBuilder<SetPreferencesPageBloc, SetPreferencesPageState>(
            builder: (context, state) {
              final bloc = context.read<SetPreferencesPageBloc>();
              return GestureDetector(
                onTap: () async {
                  final List<String>? results = await showDialog<List<String>>(
                    context: context,
                    builder: (context) {
                      List<String> selected = List.from(state.languages);
                      return AlertDialog(
                        title: const Text("Choose Languages"),
                        content: StatefulBuilder(
                          builder: (context, setStateDialog) {
                            return SingleChildScrollView(
                              child: Column(
                                children: languages.map((lang) {
                                  return CheckboxListTile(
                                    title: Text(lang),
                                    value: selected.contains(lang),
                                    onChanged: (checked) {
                                      setStateDialog(() {
                                        if (checked == true) {
                                          selected.add(lang);
                                        } else {
                                          selected.remove(lang);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            );
                          },
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, selected),
                            child: const Text("OK"),
                          ),
                        ],
                      );
                    },
                  );
                  if (results != null && results.isNotEmpty) {
                    bloc.add(LanguagesChanged(results));
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Choose Languages',
                    border: const OutlineInputBorder(),
                    errorText: state.languagesError,
                  ),
                  child: Text(
                    state.languages.isNotEmpty
                        ? state.languages.join(", ")
                        : "Select options",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 10),
          _buildSpeechInput(),
        ],
      ),
    ),
    Step(
      state: _activeStepIndex > 2 ? StepState.complete : StepState.indexed,
      isActive: _activeStepIndex >= 2,
      title: const Text(''),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review Your Details',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 20),

          // Step 1 Data Card
          BlocBuilder<UserProfilePageBloc, UserProfilePageState>(
            builder: (context, state) {
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.person, color: Colors.deepPurple),
                          SizedBox(width: 8),
                          Text(
                            "Profile Information",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      _buildSummaryRow("👤 Full Name", state.fullName),
                      _buildSummaryRow("🚻 Gender", state.gender),
                      _buildSummaryRow("📱 Mobile", state.mobile),
                      _buildSummaryRow("🏠 Address", state.address),
                      _buildSummaryRow("💡 Living Status", state.livingStatus),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 15),

          // Step 2 Data Card
          BlocBuilder<SetPreferencesPageBloc, SetPreferencesPageState>(
            builder: (context, state) {
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.settings, color: Colors.deepPurple),
                          SizedBox(width: 8),
                          Text(
                            "Preferences",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      _buildSummaryRow(
                        "📅 Availability",
                        state.availability.join(', '),
                      ),
                      _buildSummaryRow(
                        "⏰ Time",
                        "${state.fromTime} - ${state.toTime}",
                      ),
                      _buildSummaryRow(
                        "🗣️ Languages",
                        state.languages.join(', '),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 10),
        ],
      ),
    ),
    Step(
      state: StepState.complete,
      isActive: _activeStepIndex >= 3,
      title: const Text(''),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Document',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              try {
                final file = await service.fetchToFile();
                await openFile(file);
              } catch (e) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Failed to open: $e')));
              }
            },
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf),
                title: const Text('Prescription_123.pdf'),
                subtitle: const Text('Tap to view or share'),
                // trailing: Wrap(
                //   spacing: 8,
                //   children: [
                //     ElevatedButton.icon(
                //       icon: const Icon(Icons.remove_red_eye),
                //       label: const Text('View'),
                //       onPressed: () async {
                //         try {
                //           final file = await service.fetchToFile();
                //           await openFile(file);
                //         } catch (e) {
                //           ScaffoldMessenger.of(context).showSnackBar(
                //             SnackBar(content: Text('Failed to open: $e')),
                //           );
                //         }
                //       },
                //     ),
                //
                trailing: InkWell(
                  onTap: () async {
                    try {
                      final file = await service.fetchToFile();
                      await shareFile(
                        file,
                        filename: service.fileName,
                        message: 'Please see the attached document.',
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to share: $e')),
                      );
                    }
                  },
                  child: Icon(Icons.share),
                ),
              ),
              //   ],
              // ),
            ),
          ),
          InkWell(
            onTap: () => _openGalleryIfImage(context, service1),
            // onTap: () async {
            //   try {
            //     final file = await service1.fetchToFile();
            //     await openFile(file);
            //   } catch (e) {
            //     ScaffoldMessenger.of(
            //       context,
            //     ).showSnackBar(SnackBar(content: Text('Failed to open: $e')));
            //   }
            // },
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.image),
                title: const Text('Img_1.jpg'),
                subtitle: const Text('Tap to view or share'),
                trailing: InkWell(
                  onTap: () async {
                    try {
                      final file = await service1.fetchToFile();
                      await shareFile(
                        file,
                        filename: service1.fileName,
                        message: 'Please see the attached document.',
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to share: $e')),
                      );
                    }
                  },
                  child: Icon(Icons.share),
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () => _openGalleryIfImage(context, service2),
            // onTap: () async {
            //   try {
            //     final file = await service2.fetchToFile();
            //     await openFile(file);
            //   } catch (e) {
            //     ScaffoldMessenger.of(
            //       context,
            //     ).showSnackBar(SnackBar(content: Text('Failed to open: $e')));
            //   }
            // },
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.image),
                title: const Text('Img_2.jpg'),
                subtitle: const Text('Tap to view or share'),
                trailing: InkWell(
                  onTap: () async {
                    try {
                      final file = await service2.fetchToFile();
                      await shareFile(
                        file,
                        filename: service2.fileName,
                        message: 'Please see the attached document.',
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to share: $e')),
                      );
                    }
                  },
                  child: Icon(Icons.share),
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () => _openGalleryIfImage(context, service3),
            // onTap: () async {
            //   try {
            //     final file = await service3.fetchToFile();
            //     await openFile(file);
            //   } catch (e) {
            //     ScaffoldMessenger.of(
            //       context,
            //     ).showSnackBar(SnackBar(content: Text('Failed to open: $e')));
            //   }
            // },
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.image),
                title: const Text('Img_3.jpg'),
                subtitle: const Text('Tap to view or share'),
                trailing: InkWell(
                  onTap: () async {
                    try {
                      final file = await service3.fetchToFile();
                      await shareFile(
                        file,
                        filename: service3.fileName,
                        message: 'Please see the attached document.',
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to share: $e')),
                      );
                    }
                  },
                  child: Icon(Icons.share),
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () => _openGalleryIfImage(context, service4),
            // onTap: () async {
            //   try {
            //     final file = await service4.fetchToFile();
            //     await openFile(file);
            //   } catch (e) {
            //     ScaffoldMessenger.of(
            //       context,
            //     ).showSnackBar(SnackBar(content: Text('Failed to open: $e')));
            //   }
            // },
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.image),
                title: const Text('Img_4.jpg'),
                subtitle: const Text('Tap to view or share'),
                trailing: InkWell(
                  onTap: () async {
                    try {
                      final file = await service4.fetchToFile();
                      await shareFile(
                        file,
                        filename: service4.fileName,
                        message: 'Please see the attached document.',
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to share: $e')),
                      );
                    }
                  },
                  child: Icon(Icons.share),
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () => _openGalleryIfImage(context, service5),
            // onTap: () async {
            //   try {
            //     final file = await service5.fetchToFile();
            //     await openFile(file);
            //   } catch (e) {
            //     ScaffoldMessenger.of(
            //       context,
            //     ).showSnackBar(SnackBar(content: Text('Failed to open: $e')));
            //   }
            // },
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.image),
                title: const Text('Img_5.png'),
                subtitle: const Text('Tap to view or share'),
                trailing: InkWell(
                  onTap: () async {
                    try {
                      final file = await service5.fetchToFile();
                      await shareFile(
                        file,
                        filename: service5.fileName,
                        message: 'Please see the attached document.',
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to share: $e')),
                      );
                    }
                  },
                  child: Icon(Icons.share),
                ),
              ),
            ),
          ),
          InkWell(
            onTap: () => _openGalleryAll(context),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.image),
                title: const Text('Images'),
                subtitle: const Text('Tap to view or share'),
                trailing: InkWell(
                  onTap: () async {
                    try {
                      final file = await service5.fetchToFile();
                      await shareFile(
                        file,
                        filename: service5.fileName,
                        message: 'Please see the attached document.',
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to share: $e')),
                      );
                    }
                  },
                  child: Icon(Icons.share),
                ),
              ),
            ),
          ),
          // Wrap(
          //   spacing: 8,
          //   children: [
          //     ElevatedButton.icon(
          //       icon: const Icon(Icons.remove_red_eye),
          //       label: const Text('View'),
          //       onPressed: () async {
          //         try {
          //           final file = await service.fetchToFile();
          //           await openFile(file);
          //         } catch (e) {
          //           ScaffoldMessenger.of(context).showSnackBar(
          //             SnackBar(content: Text('Failed to open: $e')),
          //           );
          //         }
          //       },
          //     ),
          //
          //     ElevatedButton.icon(
          //       icon: const Icon(Icons.share),
          //       label: const Text('Share'),
          //       onPressed: () async {
          //         try {
          //           final file = await service.fetchToFile();
          //           await shareFile(
          //             file,
          //             filename: service.fileName,
          //             message: 'Please see the attached document.',
          //           );
          //         } catch (e) {
          //           ScaffoldMessenger.of(context).showSnackBar(
          //             SnackBar(content: Text('Failed to share: $e')),
          //           );
          //         }
          //       },
          //     ),
          //   ],
          // ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              // Force a crash for testing Crashlytics
              FirebaseCrashlytics.instance.crash();
              // ScaffoldMessenger.of(
              //   context,
              // ).showSnackBar(const SnackBar(content: Text('Continue tapped')));
            },
            child: const Text('Continue'),
          ),
        ],
      ),
      // ElevatedButton(
      //   onPressed: () {
      //     ScaffoldMessenger.of(
      //       context,
      //     ).showSnackBar(SnackBar(content: Text("Can't move forward")));
      //   },
      //   child: Text('Continue'),
      // ),
    ),
  ];

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value.isNotEmpty ? value : "—",
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile Setup'),
        backgroundColor: Colors.purple[200],
      ),
      body: Stepper(
        steps: stepsList(),
        type: StepperType.horizontal,
        currentStep: _activeStepIndex,
        onStepContinue: () {
          // if (_activeStepIndex < stepsList().length - 1) {
          if (_activeStepIndex == 0) {
            context.read<UserProfilePageBloc>().add(ValidateStep1());
          } else if (_activeStepIndex == 1) {
            context.read<SetPreferencesPageBloc>().add(ValidateStep2());
          } else {
            setState(() {
              _activeStepIndex += 1;
            });
          }
          // }
        },
        onStepCancel: () {
          if (_activeStepIndex > 0) {
            setState(() => _activeStepIndex -= 1);
            if (_activeStepIndex == 0) {
              context.read<UserProfilePageBloc>().add(ValidateStep1());
              // context.read<UserProfilePageBloc>().add(ResetValidation());
            } else if (_activeStepIndex == 1) {
              context.read<SetPreferencesPageBloc>().add(ValidateStep2());
              // context.read<SetPreferencesPageBloc>().add(ResetValidation2());
            }
          }
        },
        // controlsBuilder: (context, details) {
        //   // final isLastStep = _activeStepIndex == stepsList().length - 1;
        //   // return Row(
        //   //   children: [
        //   //     if (!isLastStep)
        //   //       ElevatedButton(
        //   //         onPressed: details.onStepContinue,
        //   //         child: Text(
        //   //           _activeStepIndex == stepsList().length - 2
        //   //               ? 'Save'
        //   //               : 'Next',
        //   //         ),
        //   //       ),
        //   //     if (_activeStepIndex > 0 && _activeStepIndex <= 2)
        //   //       TextButton(
        //   //         onPressed: details.onStepCancel,
        //   //         child: const Text('Back'),
        //   //       ),
        //   //   ],
        //   // );
        //   return Row(
        //     children: [
        //       if (_activeStepIndex == 0) ...[
        //         ElevatedButton(
        //           // onPressed: details.onStepContinue,
        //           onPressed: () {
        //             context.read<UserProfilePageBloc>().add(ValidateStep1());
        //           },
        //           child: const Text('Next'),
        //         ),
        //       ],
        //       if (_activeStepIndex == 1) ...[
        //         Row(
        //           children: [
        //             ElevatedButton(
        //               onPressed: details.onStepCancel,
        //               child: const Text('Back'),
        //             ),
        //             SizedBox(width: 16),
        //             ElevatedButton(
        //               // onPressed: details.onStepContinue,
        //               onPressed: () {
        //                 context.read<SetPreferencesPageBloc>().add(
        //                   ValidateStep2(),
        //                 );
        //               },
        //               child: const Text('Next'),
        //             ),
        //           ],
        //         ),
        //       ],
        //       if (_activeStepIndex == 2) ...[
        //         Row(
        //           children: [
        //             ElevatedButton(
        //               onPressed: details.onStepCancel,
        //               child: const Text('Back'),
        //             ),
        //             SizedBox(width: 16),
        //             ElevatedButton(
        //               onPressed: details.onStepContinue,
        //               child: const Text('Save'),
        //             ),
        //           ],
        //         ),
        //       ],
        //       // if (_activeStepIndex == 3) ...[
        //       //   ElevatedButton(
        //       //     onPressed: () {},
        //       //     child: const Text('Continue'),
        //       //   ),
        //       // ],
        //     ],
        //   );
        // },
        controlsBuilder: (context, details) {
          if (_activeStepIndex == 0) {
            return BlocBuilder<UserProfilePageBloc, UserProfilePageState>(
              builder: (context, state) {
                return ElevatedButton(
                  onPressed: state.isStepValid
                      ? () {
                          setState(() => _activeStepIndex += 1);
                          context.read<UserProfilePageBloc>().add(
                            ValidateStep1(),
                          );
                        }
                      : null, // disables button
                  child: const Text('Next'),
                );
              },
            );
          }

          if (_activeStepIndex == 1) {
            return BlocBuilder<SetPreferencesPageBloc, SetPreferencesPageState>(
              builder: (context, state) {
                return Row(
                  children: [
                    ElevatedButton(
                      onPressed: details.onStepCancel,
                      child: const Text('Back'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: state.isStepValid
                          ? () {
                              setState(() => _activeStepIndex += 1);
                              context.read<SetPreferencesPageBloc>().add(
                                ValidateStep2(),
                              );
                            }
                          : null,
                      child: const Text('Next'),
                    ),
                  ],
                );
              },
            );
          }

          // Step 2 (review step) can always be enabled
          if (_activeStepIndex == 2) {
            return Row(
              children: [
                ElevatedButton(
                  onPressed: details.onStepCancel,
                  child: const Text('Back'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: const Text('Save'),
                ),
              ],
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}
