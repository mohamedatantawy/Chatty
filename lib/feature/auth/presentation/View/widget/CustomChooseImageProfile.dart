import 'dart:io';

import 'package:chatty/core/constants/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CustomChooseImageProfile extends StatefulWidget {
  const CustomChooseImageProfile({super.key});

  @override
  State<CustomChooseImageProfile> createState() =>
      _CustomChooseImageProfileState();
}

class _CustomChooseImageProfileState extends State<CustomChooseImageProfile> {
  final ImagePicker picker = ImagePicker();
  File? selectedImage;
  Future<void> pickImageFormGallery() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> pickImageFormCamera() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: 150,
          child: GestureDetector(
            onTap: () {
              pickImageFormGallery();
            },
            child: CircleAvatar(
              radius: 50,
              backgroundImage: selectedImage != null
                  ? FileImage(selectedImage!)
                  : null,
              child: selectedImage == null
                  ? Icon(
                      Icons.add_photo_alternate_rounded,
                      size: 30,
                      color: Appcolors.kblueverydarkColor,
                    )
                  : null,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 2,
          child: Container(
            height: 40,
            width: 40,

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(200),
              color: Appcolors.kblueverydarkColor,
            ),
            child: IconButton(
              onPressed: () => setState(() {
                pickImageFormCamera();
              }),
              icon: Icon(Icons.camera_alt, size: 23, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
//flutterfire configure --project=took-6cf64