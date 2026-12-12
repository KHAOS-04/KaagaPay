import 'package:flutter/material.dart';

class Verification extends StatelessWidget {
  const Verification({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            children: [
              SizedBox(height: 40),
              Text(
                'Verification',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2055A5),
                ),
              ),
              Container(
                height: 2,
                color: Color(0xFF2055A5),
                margin: EdgeInsets.only(top: 5),
              ),
              SizedBox(height: 20),
              Icon(
                Icons.lock_outline,
                size: 65,
                color: Color(0xFF2055A5),
              ),
              SizedBox(height: 5),
              Text(
                'Enter Pin',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF2055A5),
                ),
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(0xFFEEF3FA),
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(0xFFEEF3FA),
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(0xFFEEF3FA),
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(0xFFEEF3FA),
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(0xFFEEF3FA),
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(0xFFEEF3FA),
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 34),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 100,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '1',
                      style: TextStyle(
                        fontSize: 25,
                        color: Color(0xFF2055A5),
                      ),
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '2',
                      style: TextStyle(
                        fontSize: 25,
                        color: Color(0xFF2055A5),
                      ),
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '3',
                      style: TextStyle(
                        fontSize: 25,
                        color: Color(0xFF2055A5),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 100,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '4',
                      style: TextStyle(
                        fontSize: 25,
                        color: Color(0xFF2055A5),
                      ),
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '5',
                      style: TextStyle(
                        fontSize: 25,
                        color: Color(0xFF2055A5),
                      ),
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '6',
                      style: TextStyle(
                        fontSize: 25,
                        color: Color(0xFF2055A5),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 100,
                    height: 88,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.fingerprint,
                      size: 45,
                      color: Color(0xFF2055A5),
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Color(0xFF2055A5),
                      ),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '0',
                      style: TextStyle(
                        fontSize: 25,
                        color: Color(0xFF2055A5),
                      ),
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 88,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.backspace_outlined,
                      size: 45,
                      color: Color(0xFF2055A5),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 34),
              Container(
                width: 253,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Color(0xFF2055A5),
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black38,
                      blurRadius: 7,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'ENTER',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}