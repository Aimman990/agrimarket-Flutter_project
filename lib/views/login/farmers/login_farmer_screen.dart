import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';

class FarmerForm extends StatefulWidget {
  @override
  _FarmerFormState createState() => _FarmerFormState();
}

class _FarmerFormState extends State<FarmerForm> {
  final _formKey = GlobalKey<FormState>();
  String username = '';
  String farmerName = '';
  String farmerPhone = '';
  String password = '';
  String farmName = '';
  String farmRegistry = '';
  List<XFile>? _imageFiles;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages() async {
    final List<XFile>? selectedImages = await _picker.pickMultiImage();
    if (selectedImages != null) {
      setState(() {
        _imageFiles = selectedImages;
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://localhost:8000/api/farmers'),
      );

      // إضافة الحقول العادية
      request.fields['username'] = username;
      request.fields['farmer_name'] = farmerName;
      request.fields['farmer_phone'] = farmerPhone;
      request.fields['password'] = password;
      request.fields['farm_name'] = farmName;
      request.fields['farm_registry'] = farmRegistry;
      request.fields['role_id'] = '1'; // إضافة role_id

      // إضافة الصور
      if (_imageFiles != null) {
        for (var file in _imageFiles!) {
          request.files.add(await http.MultipartFile.fromPath(
            'proof_images[]', // اسم الحقل للصور
            file.path,
          ));
        }
      }

      try {
        final response = await request.send();

        if (response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Farmer registered successfully!')),
          );
        } else {
          // إذا كان هناك خطأ، اقرأ محتوى الاستجابة
          final responseBody = await response.stream.bytesToString();
          Map<String, dynamic> errors = json.decode(responseBody);

          // تحقق من وجود أخطاء في الحقول
          String errorMessage = '';
          if (errors.containsKey('errors')) {
            // إذا كانت الأخطاء موجودة في الخادم
            Map<String, dynamic> fieldErrors = errors['errors'];
            fieldErrors.forEach((field, messages) {
              errorMessage += '${messages[0]}\n'; // عرض أول رسالة خطأ لكل حقل
            });
          } else {
            errorMessage = 'Something went wrong.';
          }

          // عرض رسالة الخطأ
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage.trim())),
          );
        }
      } catch (e) {
        print(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An error occurred. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Register Farmer'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  decoration: InputDecoration(labelText: 'Username'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a username';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    username = value;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Farmer Name'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter the farmer name';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    farmerName = value;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Farmer Phone'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter the farmer phone';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    farmerPhone = value;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a password';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    password = value;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Farm Name'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter the farm name';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    farmName = value;
                  },
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Farm Registry'),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter the farm registry';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    farmRegistry = value;
                  },
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _pickImages,
                  child: Text('Pick Images'),
                ),
                SizedBox(height: 20),
                _imageFiles != null && _imageFiles!.isNotEmpty
                    ? Wrap(
                        spacing: 8.0,
                        children: _imageFiles!.map((file) {
                          return Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: FileImage(File(file.path)),
                                fit: BoxFit.cover,
                              ),
                              border: Border.all(color: Colors.grey),
                            ),
                          );
                        }).toList(),
                      )
                    : Container(),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _submitForm,
                  child: Text('Submit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
