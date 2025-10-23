
class UserInfo {
  final int? id;
  final int? userId;
  final String fullName;
  final int? birthYear;
  final String? gender;
  final String? mobileNumber;
  final String? otp;
  final String? address;
  final String? pinCode;
  final String? city;
  final String? livingStatus;
  final List<String> availability;
  final String? fromTime;
  final String? toTime;
  final List<String> language;
  final String? imagesPdf;

  UserInfo({
    this.id,
    this.userId,
    required this.fullName,
    this.birthYear,
    this.gender,
    this.mobileNumber,
    this.otp,
    this.address,
    this.pinCode,
    this.city,
    this.livingStatus,
    required this.availability,
    this.fromTime,
    this.toTime,
    required this.language,
    this.imagesPdf,
  });

  //Create a new modified object while keeping the old one unchanged (immutability).
  // UserInfo copyWith({
  //   int? id,
  //   int? userId,
  //   String? fullName,
  //   int? birthYear,
  //   String? gender,
  //   String? mobileNumber,
  //   String? otp,
  //   String? address,
  //   String? pinCode,
  //   String? city,
  //   String? livingStatus,
  //   List<String>? availability,
  //   String? fromTime,
  //   String? toTime,
  //   List<String>? language,
  //   String? imagesPdf,
  // }) {
  //   return UserInfo(
  //     id: id ?? this.id,
  //     userId: userId ?? this.userId,
  //     fullName: fullName ?? this.fullName,
  //     birthYear: birthYear ?? this.birthYear,
  //     gender: gender ?? this.gender,
  //     mobileNumber: mobileNumber ?? this.mobileNumber,
  //     otp: otp ?? this.otp,
  //     address: address ?? this.address,
  //     pinCode: pinCode ?? this.pinCode,
  //     city: city ?? this.city,
  //     livingStatus: livingStatus ?? this.livingStatus,
  //     availability: availability ?? this.availability,
  //     fromTime: fromTime ?? this.fromTime,
  //     toTime: toTime ?? this.toTime,
  //     language: language ?? this.language,
  //     // imagesPdf: imagesPdf != null
  //     //     ? Uint8List.fromList(base64Decode(imagesPdf))
  //     //     : this.imagesPdf,
  //     imagesPdf: imagesPdf ?? this.imagesPdf,
  //   );
  // }

  // To Parse API data
    factory UserInfo.fromJson(Map<String, dynamic> json) {
      return UserInfo(
        id: json['id'],
        userId: json['userId'],
        fullName: json['fullName'] ?? '',
        birthYear: json['birthYear'],
        gender: json['gender'],
        mobileNumber: json['mobileNumber'],
        otp: json['otp'],
        address: json['address'],
        pinCode: json['pinCode'],
        city: json['city'],
        livingStatus: json['livingStatus'],
        availability: (json['availability'] is List)
            ? List<String>.from(json['availability'])
            : [],
        fromTime: json['fromTime'],
        toTime: json['toTime'],
        // language: json['language'] ?? '',
        language: (json['language'] is List)
            ? List<String>.from(json['language'])
            : [],
        // imagesPdf: json['imagesPdf'] != null
        //     ? base64Decode(json['imagesPdf'])
        //     : null,
        imagesPdf: json['imagesPdf'],
      );
    }

    // Map<String, dynamic> toJson() {
    // return {
    //   'id': id,
    //   'userId': userId,
    //   'fullName': fullName,
    //   'birthYear': birthYear,
    //   'gender': gender,
    //   'address': address,
    //   'pinCode': pinCode,
    //   'city': city,
    //   'availability': availability,
    //   'livingStatus': livingStatus,
    //   'language': language,
    //   // "imagesPdf": imagesPdf != null ? base64Encode(imagesPdf!) : null,
    //   'imagesPdf': imagesPdf,
    //   'fromTime': fromTime,
    //   'toTime': toTime,
    //   'otp': otp,
    //   'mobileNumber': mobileNumber,
    // };
  // }
}
