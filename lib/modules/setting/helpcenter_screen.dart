
import 'package:flutter/material.dart';

import '../../Core/Constant/app_color.dart';

class HelpcenterScreen extends StatefulWidget {
  const HelpcenterScreen({super.key});

  @override
  State<HelpcenterScreen> createState() => _HelpcenterScreenState();
}

class _HelpcenterScreenState extends State<HelpcenterScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: (){
          Navigator.pop(context);
        }, icon: Icon(
          Icons.arrow_back_ios,
          color: Colors.white,
          size: 16,
        )),
        title: const Text(
          'Help Center',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColor.backgound_u,
        elevation: 0,
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColor.backgound_u,
              AppColor.backgound_l,
            ],
          ),
        ),
        child:
        Text('data'),
      ),
    );
  }
}
