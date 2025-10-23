import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_bloc_app/model/userinfo.dart';
import '../bloc/userinfo_page/userinfo_page_bloc.dart';
import '../services/image_to_pdf_conversion_service.dart';

class MultiFormScreen extends StatefulWidget {
  final int userId;
  final String username;
  final String token;

  const MultiFormScreen({
    super.key,
    required this.userId,
    required this.token,
    required this.username,
  });

  @override
  State<StatefulWidget> createState() => _MultiFormState();
}

class _MultiFormState extends State<MultiFormScreen> {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController birthYearController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController livingStatusController = TextEditingController();
  final TextEditingController availabilityController = TextEditingController();
  final TextEditingController fromTimeController = TextEditingController();
  final TextEditingController toTimeController = TextEditingController();
  final TextEditingController languageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<UserinfoPageBloc>().add(
      FetchUserInfo(widget.userId, widget.token),
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    birthYearController.dispose();
    genderController.dispose();
    mobileController.dispose();
    otpController.dispose();
    addressController.dispose();
    pinCodeController.dispose();
    cityController.dispose();
    livingStatusController.dispose();
    availabilityController.dispose();
    fromTimeController.dispose();
    toTimeController.dispose();
    languageController.dispose();
    super.dispose();
  }

  final _formKeyStep1 = GlobalKey<FormState>();
  final _formKeyStep2 = GlobalKey<FormState>();
  final _formKeyStep3 = GlobalKey<FormState>();
  bool isExistingUser = false;
  int _activeStepIndex = 0;
  // Account info
  String name = '';
  int? birthYear;
  String gender = 'Male';
  String? mobile;
  String otp = '';
  String address = '';
  String pin = '';
  String city = '';
  String livingStatus = '';
  final ImagePicker picker = ImagePicker();
  List<File> _images = [];
  Uint8List? pdfBytes;
  String? pdfFilePath;
  // set pref
  String availability = 'Weekends';
  // String language = '';
  List<String> selectedLanguages = [];
  String from = '';
  String to = '';
  // payment method
  int selectedPaymentIndex = 0; // 0 = Credit Card, 1 = PayPal
  String cardDetails = '';
  String billTo = '';

  List<String> selectedDays = [];
  final List<String> availabilityList = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];
  // final List<String> weekdaysList = [
  //   "Monday",
  //   "Tuesday",
  //   "Wednesday",
  //   "Thursday",
  //   "Friday",
  // ];
  //
  // final List<String> weekendsList = ["Saturday", "Sunday"];

  // void toggleDay(String day) {
  //   setState(() {
  //     if (selectedDays.contains(day)) {
  //       selectedDays.remove(day);
  //     } else {
  //       selectedDays.add(day);
  //     }
  //   });
  // }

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

  final List<String> status = ['Alone', 'Family', 'Single', 'Married'];

  List<Step> stepsList() => [
    Step(
      state: _activeStepIndex > 0 ? StepState.complete : StepState.indexed,
      isActive: _activeStepIndex >= 0,
      title: const Text(''),
      content: Form(
        key: _formKeyStep1,
        child: Column(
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
            const SizedBox(height: 16),
            TextFormField(
              controller: fullNameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Required' : null,
              onSaved: (value) => name = value ?? '',
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: birthYearController,
              decoration: const InputDecoration(
                labelText: 'Birth Year',
                prefixIcon: Icon(Icons.calendar_month),
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Required' : null,
              onSaved: (value) => birthYear = int.tryParse(value!) ?? birthYear,
            ),
            const SizedBox(height: 10),
            Text('Gender', style: const TextStyle(fontWeight: FontWeight.w600)),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text("Male"),
                    value: "Male",
                    groupValue: gender,
                    onChanged: (value) => setState(() => gender = value!),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text("Female"),
                    value: "Female",
                    groupValue: gender,
                    onChanged: (value) => setState(() => gender = value!),
                  ),
                ),
              ],
            ),
            // BlocBuilder<MultiFormBloc, MultiFormState>(
            //   builder: (context, state) {
            //     return Row(
            //       children: [
            //         Expanded(
            //           child: RadioListTile<String>(
            //             title: const Text("Male"),
            //             value: "Male",
            //             groupValue: state.gender,
            //             onChanged: (value) {
            //               context.read<MultiFormBloc>().add(
            //                 UpdateGender(value!),
            //               );
            //             },
            //           ),
            //         ),
            //         Expanded(
            //           child: RadioListTile<String>(
            //             title: const Text("Female"),
            //             value: "Female",
            //             groupValue: state.gender,
            //             onChanged: (value) {
            //               context.read<MultiFormBloc>().add(
            //                 UpdateGender(value!),
            //               );
            //             },
            //           ),
            //         ),
            //       ],
            //     );
            //   },
            // ),
            const SizedBox(height: 10),
            TextFormField(
              controller: mobileController,
              decoration: const InputDecoration(
                labelText: 'Mobile Number',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Required' : null,
              onSaved: (value) => mobile = value,
              // onSaved: (value) =>
              //     (value) => mobile = mobile,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: otpController,
              decoration: const InputDecoration(
                labelText: 'OTP',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Required' : null,
              onSaved: (value) => otp = value!,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.home),
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Required' : null,
              onSaved: (value) => address = value!,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: pinCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Pin Code',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                    onSaved: (value) => pin = value!,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: cityController,
                    decoration: const InputDecoration(
                      labelText: 'City',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                    onSaved: (value) => city = value ?? '',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Living Status',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            // BlocBuilder<MultiFormBloc, MultiFormState>(
            //   builder: (context, state) {
            //     return
                DropdownButtonFormField<String>(
                  value: livingStatus.isNotEmpty
                      ? livingStatus
                      : null, // null at start
                  items: status.map((String living) {
                    return DropdownMenuItem<String>(
                      value: living,
                      child: Text(living),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    // context.read<MultiFormBloc>().add(
                    //   UpdateLivingStatus(newValue ?? ''),
                    // );
                    setState(() {
                      livingStatus = newValue ?? '';
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Choose Living Status',
                    border: OutlineInputBorder(),
                  ),
                ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () async {
                final List<XFile> pickedFiles = await picker.pickMultiImage();

                if (pickedFiles.isNotEmpty) {
                  setState(() {
                    _images = pickedFiles
                        .map((xfile) => File(xfile.path))
                        .toList();
                  });

                  final pdfFile = await mergeImagesToPdf(
                    _images,
                    widget.username,
                  );
                  pdfBytes = await pdfFile.readAsBytes();
                  pdfFilePath = pdfFile.path;
                  log("PDF generated at: ${pdfFile.path}");
                }
              },
              icon: const Icon(Icons.photo_camera),
              label: const Text(
                "Upload Photo (mandatory)",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    ),
    Step(
      state: _activeStepIndex > 1 ? StepState.complete : StepState.indexed,
      isActive: _activeStepIndex >= 1,
      title: const Text(''),
      content: Form(
        key: _formKeyStep2,
        child: Column(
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
            const SizedBox(height: 16),
            Text(
              'Availability',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            // Row(
            //   children: [
            //     Expanded(
            //       child: RadioListTile<String>(
            //         title: const Text(
            //           "Weekends",
            //           style: TextStyle(fontSize: 14),
            //         ),
            //         value: "Weekends",
            //         groupValue: availability,
            //         onChanged: (value) {
            //           setState(() {
            //             availability = value!;
            //             selectedDays.clear(); // Clear weekday selection
            //           });
            //         },
            //       ),
            //     ),
            //     Expanded(
            //       child: RadioListTile<String>(
            //         title: const Text(
            //           "Weekdays",
            //           style: TextStyle(fontSize: 14),
            //         ),
            //         value: "Weekdays",
            //         groupValue: availability,
            //         onChanged: (value) {
            //           setState(() {
            //             availability = value!;
            //             selectedDays.clear();
            //           });
            //         },
            //       ),
            //     ),
            //   ],
            // ),
            //
            // // Show Weekdays List if selected
            // if (availability == "Weekdays")
            //   Column(
            //     children: weekdaysList.map((day) {
            //       return CheckboxListTile(
            //         title: Text(day),
            //         value: selectedDays.contains(day),
            //         onChanged: (bool? isChecked) {
            //           toggleDay(day);
            //         },
            //       );
            //     }).toList(),
            //   ),
            // if (availability == "Weekends")
            //   Column(
            //     children: weekendsList.map((day) {
            //       return CheckboxListTile(
            //         title: Text(day),
            //         value: selectedDays.contains(day),
            //         onChanged: (bool? isChecked) {
            //           toggleDay(day);
            //         },
            //       );
            //     }).toList(),
            //   ),
            GestureDetector(
              onTap: () async {
                final List<String> results = await showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text("Select availability"),
                      content: StatefulBuilder(
                        builder: (context, setStateDialog) {
                          return SingleChildScrollView(
                            child: Column(
                              children: availabilityList.map((available) {
                                return CheckboxListTile(
                                  title: Text(available),
                                  value: selectedDays.contains(available),
                                  onChanged: (bool? checked) {
                                    setStateDialog(() {
                                      if (checked == true) {
                                        selectedDays.add(available);
                                      } else {
                                        selectedDays.remove(available);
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
                          onPressed: () => Navigator.pop(context, selectedDays),
                          child: const Text("OK"),
                        ),
                      ],
                    );
                  },
                );
                if (!context.mounted) return;
                if (results.isNotEmpty) {
                  // context.read<MultiFormBloc>().add(
                  //   UpdateSelectedDays(results),
                  // );
                  setState(() {
                    selectedDays = results;
                  });
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Select availability',
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  selectedDays.isNotEmpty
                      ? selectedDays.join(", ")
                      : "Select options",
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text('Time', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: fromTimeController,
                    decoration: const InputDecoration(
                      labelText: "From",
                      border: OutlineInputBorder(),
                    ),
                    // keyboardType: TextInputType.number,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                    onSaved: (value) => from = value ?? '',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: toTimeController,
                    decoration: const InputDecoration(
                      labelText: "To",
                      border: OutlineInputBorder(),
                    ),
                    // keyboardType: TextInputType.number,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Required' : null,
                    onSaved: (value) => to = value ?? '',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Language',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            // DropdownButtonFormField<String>(
            //   value: language.isNotEmpty ? language : null,
            //   items: languages.map((String language) {
            //     return DropdownMenuItem<String>(
            //       value: language,
            //       child: Text(language),
            //     );
            //   }).toList(),
            //   onChanged: (String? newValue) {
            //     setState(() {
            //       language = newValue ?? '';
            //     });
            //   },
            //   decoration: const InputDecoration(
            //     labelText: 'Choose Language',
            //     border: OutlineInputBorder(),
            //   ),
            // ),
            GestureDetector(
              onTap: () async {
                final List<String> results = await showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text("Choose Languages"),
                      content: StatefulBuilder(
                        builder: (context, setStateDialog) {
                          return SingleChildScrollView(
                            child: Column(
                              children: languages.map((lang) {
                                return CheckboxListTile(
                                  title: Text(lang),
                                  value: selectedLanguages.contains(lang),
                                  onChanged: (bool? checked) {
                                    setStateDialog(() {
                                      if (checked == true) {
                                        selectedLanguages.add(lang);
                                      } else {
                                        selectedLanguages.remove(lang);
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
                          onPressed: () =>
                              Navigator.pop(context, selectedLanguages),
                          child: const Text("OK"),
                        ),
                      ],
                    );
                  },
                );
                if (!context.mounted) return;

                if (results.isNotEmpty) {
                  // context.read<MultiFormBloc>().add(
                  //   UpdateSelectedLanguages(results),
                  // );
                  setState(() {
                    selectedLanguages = results;
                  });
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Choose Languages',
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  selectedLanguages.isNotEmpty
                      ? selectedLanguages.join(", ")
                      : "Select options",
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    ),
    Step(
      state: _activeStepIndex > 2 ? StepState.complete : StepState.indexed,
      isActive: _activeStepIndex >= 2,
      title: const Text(''),
      content: Form(
        key: _formKeyStep3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.purple[800],
              ),
            ),
            const SizedBox(height: 16),

            // Payment Method Toggle
            ToggleButtons(
              color: Colors.grey.shade700, // text/icon color for unselected
              selectedColor: Colors.purple, // text/icon color for selected
              isSelected: [
                selectedPaymentIndex == 0,
                selectedPaymentIndex == 1,
              ],
              constraints: const BoxConstraints(minWidth: 165, minHeight: 60),
              onPressed: (index) {
                // context.read<MultiFormBloc>().add(UpdatePaymentIndex(index));
                setState(() {
                  selectedPaymentIndex = index;
                });
              },
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.credit_card, size: 28),
                    Text(
                      'CREDIT CARD',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.paypal, size: 28),
                    Text(
                      'PAYPAL/CREDIT',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Conditionally show form
            if (selectedPaymentIndex == 0) ...[
              // CREDIT CARD FORM
              Container(
                padding: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  children: [
                    Text(
                      'Credit Card Details',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.purple[800],
                      ),
                    ),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Credit/Debit Card Number',
                        suffixIcon: Icon(Icons.credit_card),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                      onSaved: (value) => cardDetails = value ?? '',
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(labelText: "Exp Month"),
                            items: List.generate(12, (index) {
                              final month = (index + 1).toString().padLeft(
                                2,
                                '0',
                              );
                              return DropdownMenuItem(
                                value: month,
                                child: Text(month),
                              );
                            }),
                            onChanged: (_) {},
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(labelText: "Year"),
                            items: List.generate(10, (index) {
                              final year = (DateTime.now().year + index)
                                  .toString();
                              return DropdownMenuItem(
                                value: year,
                                child: Text(year),
                              );
                            }),
                            onChanged: (_) {},
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            decoration: InputDecoration(
                              labelText: "CID",
                              suffixIcon: const Icon(Icons.help_outline),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'BILL TO:',
                        suffixIcon: Icon(Icons.edit),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                      onSaved: (value) => billTo = value ?? '',
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple[800],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      onPressed: () {},
                      child: const Text(
                        'Use This Card',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Apply a B&H gift/reward card',
                  border: OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.add),
                ),
              ),
            ] else ...[
              // PAYPAL FORM
              Container(
                padding: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  children: [
                    Text(
                      'UPI, Cards & Other Methods',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.purple[800],
                      ),
                    ),
                    SizedBox(height: 10),
                    _paymentOption(
                      title: "UPI",
                      subtitle: "Pay with one-tap UPI, apps or choose other",
                    ),
                    _paymentOption(
                      title: "",
                      subtitle: "",
                      icons: [
                        FaIcon(FontAwesomeIcons.googlePay),
                        FaIcon(FontAwesomeIcons.amazonPay),
                        FaIcon(FontAwesomeIcons.paypal),
                        FaIcon(FontAwesomeIcons.applePay),
                      ],
                    ),
                    const Divider(),
                    _paymentOption(
                      title: "Pay using card",
                      subtitle: "All Card Supported",
                      icon: Icons.credit_card,
                    ),
                    const Divider(),
                    _paymentOption(
                      title: "Net banking",
                      subtitle: "All Indian banks",
                      icon: Icons.account_balance,
                    ),
                    const Divider(),
                    _paymentOption(
                      title: "EMI",
                      subtitle: "Card, EarlySalary and more..",
                      icon: Icons.calendar_today,
                      // subtitleStyle: const TextStyle(color: Colors.green),
                    ),
                    const Divider(),
                    _paymentOption(
                      title: "Wallet",
                      subtitle: "Pay from Wallet",
                      icon: Icons.wallet,
                    ),
                    // TextFormField(
                    //   decoration: InputDecoration(
                    //     labelText: 'PayPal Email',
                    //     suffixIcon: Icon(Icons.email_outlined),
                    //   ),
                    //   validator: (value) =>
                    //       value == null || value.isEmpty ? 'Required' : null,
                    // ),
                    // SizedBox(height: 10),
                    // ElevatedButton(
                    //   style: ElevatedButton.styleFrom(
                    //     backgroundColor: Colors.purple[800],
                    //     shape: RoundedRectangleBorder(
                    //       borderRadius: BorderRadius.circular(4),
                    //     ),
                    //   ),
                    //   onPressed: () {},
                    //   child: const Text(
                    //     'Proceed with PayPal',
                    //     style: TextStyle(color: Colors.white, fontSize: 18),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 15),
          ],
        ),
      ),
    ),
    Step(
      state: StepState.complete,
      isActive: _activeStepIndex >= 3,
      title: const Text(''),
      content: Column(
        children: [
          const Center(
            child: Text(
              'Payment Successful!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ),
          SizedBox(height: 15),
        ],
      ),
    ),
  ];

  Widget _paymentOption({
    required String title,
    required String subtitle,
    IconData? icon,
    List<Widget>? icons,
    TextStyle? subtitleStyle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null)
          Icon(icon, size: 28)
        else if (icons != null)
          Wrap(
            spacing: 50,
            children: icons
                .map(
                  (widget) => Padding(
                    padding: const EdgeInsets.only(left: 12, top: 12),
                    child: widget,
                  ),
                )
                .toList(),
          ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style:
                    subtitleStyle ??
                    const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userInfoBloc = context.read<UserinfoPageBloc>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Setup'),
        backgroundColor: Colors.purple[200],
      ),
      body: BlocListener<UserinfoPageBloc, UserinfoPageState>(
        listener: (context, state) {
          if (state is FetchUserinfoPageLoadingSuccess) {
            final user = state.userInfo; // whatever your model is
            fullNameController.text = user.fullName;
            birthYearController.text = user.birthYear?.toString() ?? '';
            gender = user.gender ?? 'Male';
            mobileController.text = user.mobileNumber ?? '';
            otpController.text = user.otp ?? '';
            addressController.text = user.address ?? '';
            pinCodeController.text = user.pinCode ?? '';
            cityController.text = user.city ?? '';
            livingStatus = user.livingStatus ?? '';
            selectedDays = user.availability;
            fromTimeController.text = user.fromTime ?? '';
            toTimeController.text = user.toTime ?? '';
            selectedLanguages = user.language;
            setState(() {
              isExistingUser = (user.fullName.isNotEmpty);
            });
          }
        },
        child: BlocBuilder<UserinfoPageBloc, UserinfoPageState>(
          builder: (context, state) {
            if (state is FetchUserinfoPageLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Stepper(
              type: StepperType.horizontal,
              currentStep: _activeStepIndex,
              steps: stepsList(),
              onStepContinue: () {
                if (_activeStepIndex == 0) {
                  if (_formKeyStep1.currentState!.validate()) {
                    _formKeyStep1.currentState!.save();
                    setState(() => _activeStepIndex += 1);
                  }
                } else if (_activeStepIndex == 1) {
                  if (_formKeyStep2.currentState!.validate()) {
                    _formKeyStep2.currentState!.save();
                    setState(() => _activeStepIndex += 1);
                  }
                } else if (_activeStepIndex == 2) {
                  if (_formKeyStep3.currentState!.validate()) {
                    _formKeyStep3.currentState!.save();
                    setState(() => _activeStepIndex += 1);
                  }
                }
                // if (_activeStepIndex < (stepsList().length - 1)) {
                //   setState(() => _activeStepIndex += 1);
                // }
              },
              onStepCancel: () {
                if (_activeStepIndex > 0) {
                  setState(() => _activeStepIndex -= 1);
                }
              },
              controlsBuilder: (context, details) {
                return Row(
                  children: [
                    // Step 0: Only Next button
                    if (_activeStepIndex == 0) ...[
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple[800],
                          minimumSize: const Size(50, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        onPressed: details.onStepContinue,
                        child: const Text(
                          'Next',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],

                    // Step 1: Back + Next
                    if (_activeStepIndex == 1) ...[
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(50, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        onPressed: details.onStepCancel,
                        child: const Text('Back'),
                      ),
                      const SizedBox(width: 178),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple[800],
                          minimumSize: const Size(50, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        onPressed: details.onStepContinue,
                        child: const Text(
                          'Next',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],

                    // Step 2: Back + Continue to Payment
                    if (_activeStepIndex == 2) ...[
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(50, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        onPressed: details.onStepCancel,
                        child: const Text('Back'),
                      ),
                      const SizedBox(width: 76),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple[800],
                          minimumSize: const Size(50, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        onPressed: details.onStepContinue,
                        child: const Text(
                          'Continue to Payment',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],

                    // Step 3: Confirm only
                    if (_activeStepIndex == 3) ...[
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isExistingUser
                                    ? Colors.blue[800]
                                    : Colors.green[800],
                                // fullNameController.text.isEmpty
                                //     ? Colors.green[800] // Continue
                                //     : Colors.blue[800], // Update
                                minimumSize: const Size(50, 40),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              onPressed: () async {
                                final userDetails = UserInfo(
                                  fullName: name,
                                  birthYear: birthYear,
                                  gender: gender,
                                  mobileNumber: mobile,
                                  otp: otp,
                                  address: address,
                                  pinCode: pin,
                                  city: city,
                                  livingStatus: livingStatus,
                                  imagesPdf:
                                      pdfFilePath, // if your model supports files
                                  availability: selectedDays,
                                  fromTime: from,
                                  toTime: to,
                                  language: selectedLanguages,
                                );
                                final prefs =
                                    await SharedPreferences.getInstance();
                                final token = prefs.getString('token');
                                if (!context.mounted) return;
                                log('User info: $userDetails');
                                log('Token: $token');
                                if (isExistingUser) {
                                  // Existing user → Update
                                  userInfoBloc.add(
                                    UpdateButtonPressed(
                                      userInfo: userDetails,
                                      id: widget.userId,
                                      token: token!,
                                    ),
                                  );
                                } else {
                                  // New user → Continue (Save)
                                  userInfoBloc.add(
                                    SaveButtonPressed(
                                      userInfo: userDetails,
                                      token: token!,
                                    ),
                                  );
                                }
                                // if (fullNameController.text.isEmpty) {
                                //   // New user → Continue (Save)
                                //   userInfoBloc.add(
                                //     SaveButtonPressed(
                                //       userInfo: userDetails,
                                //       token: token!,
                                //     ),
                                //   );
                                // } else {
                                //   // Existing user → Update
                                //   userInfoBloc.add(
                                //     UpdateButtonPressed(
                                //       userInfo: userDetails,
                                //       id: widget.userId,
                                //       token: token!,
                                //     ),
                                //   );
                                // }
                                Navigator.pop(context);
                              },
                              child: Text(
                                isExistingUser ? 'Update' : 'Continue',
                                // fullNameController.text.isEmpty
                                //     ? 'Continue'
                                //     : 'Update',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
