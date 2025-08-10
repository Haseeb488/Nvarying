import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});


  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  late final WebViewController _controller;
  bool isLoading = true; // Track loading state
  int selectedIndex = 0;


  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() => isLoading = true); // start loading
          },
          onPageFinished: (url) async {
            setState(() => isLoading = false); // finished loading

            await _controller.runJavaScript('''
            var btn = document.querySelector('.qlwapp__button');
            if (btn) btn.style.display = 'none';
          ''');
          },
        ),
      )
      ..loadRequest(Uri.parse("https://nvarying.com/"));

    selectedIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [  // Add the WebView to fill the screen
          Positioned.fill(
            child: WebViewWidget(controller: _controller),
          ),

          if (isLoading)
            Container(
              color: Colors.white, // background color during load
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/app_logo.png', // your logo path
                      width: 120,
                      height: 120,
                    ),
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(
                      color: Colors.orange,
                    ),
                  ],
                ),
              ),
            ),
          // WhatsApp Floating Button
          Positioned(
            bottom: 100,
            right: 16,
            child: FloatingActionButton(
              backgroundColor: Colors.green,
              onPressed: () async {
                openWhatsApp(context);
              },
              child: Image.asset(
                'assets/whatsapp.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
          ),


          Positioned(
            bottom: 0,
            left: 0,
            child: Container(
              width: size.width,
              height: 80,
              child: Stack(
                children: [
                  CustomPaint(
                    size: Size(size.width, 80),
                    painter: BNBCustomePainter(),
                  ),
                  Center(
                    heightFactor: 0.6,
                    child: FloatingActionButton(
                      onPressed: (){},
                      backgroundColor: Colors.blue.shade800,
                      child: Image.asset(
                        'assets/cart.png',  // your asset path
                        width: 24,
                        height: 24,
                        color: Colors.white,      // applies color tint to monochrome PNGs
                      ),
                      elevation: 0.1,
                    ),
                  ),
                  Container(
                    width: size.width,
                    height: 80,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(onPressed: (){
                          setState(() {
                            selectedIndex = 0;
                          });

                          _controller.loadRequest(Uri.parse("https://nvarying.com/"));


                        },
                            icon: Icon(Icons.home,  color: selectedIndex == 0 ? Colors.orange : Colors.white,)
                        ),
                        IconButton(
                          onPressed: () {

                            setState(() {
                              selectedIndex = 1; // About Us selected
                            });
                            _controller.loadRequest(
                              Uri.parse("https://nvarying.com/index.php/about-us/"),
                            );

                          },
                          icon: Image.asset(
                            'assets/about_us.png', // your image path
                            color: selectedIndex == 1 ? Colors.orange : Colors.white,
                            width: 24,                   // adjust size as needed
                            height: 24,
                          ),
                        ),
                        Container(width: size.width*.20,),
                        IconButton(
                          onPressed: () {

                            setState(() {
                              selectedIndex = 2;
                            });
                            _controller.loadRequest(
                              Uri.parse("https://nvarying.com/index.php/contact-us/"),
                            );

                          },
                          icon: Icon(Icons.phone, color: selectedIndex == 2 ? Colors.orange : Colors.white,)
                        ),

                        IconButton(onPressed: (){
                          setState(() {
                            selectedIndex = 3;
                            showExitDialog(context);
                          });



                        }, icon: Icon(Icons.login_outlined, color: selectedIndex == 3 ? Colors.orange : Colors.white,)),
                      ],
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}


void showExitDialog(BuildContext context) {

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Container(
              decoration: BoxDecoration(
                color: Colors.orange.shade700,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: const [
                  Text(
                    'Exit',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Do you want to exit the App',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Buttons section
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  TextButton(
                    onPressed: () {
                      if (Platform.isAndroid) {
                        SystemNavigator.pop();
                      } else if (Platform.isIOS) {
                        exit(0);
                      }
                    },
                    child: const Text(
                      'Yes, Exit App',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                      ),
                    ),
                  ),

                  Divider( color: Colors.grey, thickness: 1,),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}



Future<void> openWhatsApp(BuildContext context) async {
  const phoneNumber = '923125141442';
  const message = 'Hi there, I need some information';
  final whatsappUri = Uri.parse("whatsapp://send?phone=$phoneNumber&text=${Uri.encodeComponent(message)}");

  try {
    await launchUrl(whatsappUri);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('WhatsApp is not installed')),
    );
  }
}



class BNBCustomePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.blue.shade800
      ..style = PaintingStyle.fill;
    Path path = Path()..moveTo(0, 20);
    path.quadraticBezierTo(size.width * .20, 0, size.width * .35, 0);
    path.quadraticBezierTo(size.width * .40, 0, size.width * .40, 20);
    path.arcToPoint(Offset(size.width * .60, 20),
        radius: Radius.circular(10.0), clockwise: false);

    path.quadraticBezierTo(size.width * .60, 0, size.width * .65, 0);
    path.quadraticBezierTo(size.width * .80, 0, size.width , 20);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawShadow(path, Colors.black, 5, true);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}