import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:todo_bloc_app/bloc/login_page/login_page_bloc.dart';

import '../app/routes/app_routes.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  @override
  Widget build(BuildContext context) {
    final loginBloc = context.read<LoginPageBloc>();
    TextEditingController usernameController = TextEditingController();
    TextEditingController passwordController = TextEditingController();

    return BlocConsumer<LoginPageBloc, LoginPageState>(
      listener: (context, state) {
        if (state is LoginPageSuccess) {
          Navigator.pushNamed(
            context,
            AppRoutes.todoDashboard,
            arguments: {
              'username': usernameController.text.trim(),
              'token': state.loginResponse.token,
              'id': state.loginResponse.userId,
            },
          );
        } else if (state is LoginPageError) {
          _showErrorDialog(context, state.error);
        }
      },
      builder: (context, state) {
        // if (state is LoginPageLoading) {
        //   return Scaffold(
        //     body: Column(
        //       children: [
        //         // Skeleton AppBar
        //         Shimmer.fromColors(
        //           baseColor: Colors.grey[300]!,
        //           highlightColor: Colors.grey[100]!,
        //           child: Container(
        //             height: kToolbarHeight, // standard AppBar height
        //             width: double.infinity,
        //             color: Colors.white,
        //           ),
        //         ),
        //
        //         // Body shimmer grid
        //         Expanded(
        //           child: GridView.count(
        //             crossAxisCount: 2,
        //             childAspectRatio: 1,
        //             padding: const EdgeInsets.all(8),
        //             mainAxisSpacing: 8,
        //             crossAxisSpacing: 8,
        //             children: List.generate(8, (index) {
        //               return Shimmer.fromColors(
        //                 baseColor: Colors.grey[300]!,
        //                 highlightColor: Colors.grey[100]!,
        //                 child: Container(
        //                   decoration: BoxDecoration(
        //                     color: Colors.white,
        //                     borderRadius: BorderRadius.circular(4),
        //                   ),
        //                 ),
        //               );
        //             }),
        //           ),
        //         ),
        //       ],
        //     ),
        //   );
        //   // return Center(child: CircularProgressIndicator());
        // }
        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: Column(
            children: [
              ClipPath(
                clipper: WaveClipper(),
                child: Container(
                  height: 600,
                  width: double.infinity,
                  color: Colors.purple[200],
                  child: Center(
                    child: SizedBox(
                      height: 400,
                      width: 400,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'LOGIN',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: TextField(
                              controller: usernameController,
                              decoration: InputDecoration(
                                prefixIcon: Icon(Icons.person_2_outlined),
                                hintText: 'Enter Username',
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(
                                    color: Colors.black,
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(
                                    color: Colors.purple,
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: TextField(
                              obscureText: true,
                              controller: passwordController,
                              decoration: InputDecoration(
                                prefixIcon: Icon(Icons.lock_outline_rounded),
                                hintText: 'Enter Password',
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(
                                    color: Colors.black,
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  borderSide: BorderSide(
                                    color: Colors.purple,
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              final username = usernameController.text.trim();
                              final password = passwordController.text.trim();
                              loginBloc.add(
                                LoginButtonClicked(
                                  username: username,
                                  password: password,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple[600],
                              minimumSize: Size(370, 60),
                            ),
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 25,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Forgot your password?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      Text(
                        '---------- or connect with ----------',
                        style: TextStyle(fontSize: 15),
                      ),
                      SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple[600],
                              foregroundColor: Colors.white,
                            ),
                            icon: FaIcon(FontAwesomeIcons.google, size: 20),
                            label: Text('Google'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple[600],
                              foregroundColor: Colors.white,
                            ),
                            icon: FaIcon(FontAwesomeIcons.facebookF, size: 20),
                            label: Text('Facebook'),
                          ),
                        ],
                      ),
                      SizedBox(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Do not have account?',
                            style: TextStyle(fontSize: 15),
                          ),
                          SizedBox(width: 20),
                          InkWell(
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.signUp);
                            },
                            child: Text(
                              'Sign up',
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showErrorDialog(BuildContext context, String message) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
            // TextButton(
            //   onPressed: () {
            //     Navigator.of(context).pop();
            //   },
            //   child: const Text('Cancel'),
            // ),
          ],
        );
      },
    );
  }
}

// Custom Clipper for Wave
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 40);

    var firstControlPoint = Offset(size.width / 4, size.height);
    var firstEndPoint = Offset(size.width / 2, size.height - 30);
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );

    var secondControlPoint = Offset(size.width * 3 / 4, size.height - 90);
    var secondEndPoint = Offset(size.width, size.height - 40);
    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondEndPoint.dx,
      secondEndPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
