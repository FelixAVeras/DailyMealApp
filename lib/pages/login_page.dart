import 'package:dailymeal/pages/home_page.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  @override
  _loginPageState createState() => _loginPageState();
}

class _loginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool hidePassword = true;

  bool isRemember = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
      child: Stack(
        children: [
          Column(
            children: [
              // _loginBackground(context),
              const SizedBox(height: 80.0),
              Text('DailyMeal',
                style: TextStyle(
                  fontSize: 42.0,
                  fontWeight: FontWeight.w600,
                  color: Colors.green[900]
                )
              ),
              const SizedBox(height: 10.0),
              const Text('Eat well, eat smarter.',
                style: TextStyle(
                  fontSize: 22.0,
                  fontWeight: FontWeight.w600,
                  fontStyle: FontStyle.italic)
              ),
              Container(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(),
                                  prefixIcon: Icon(
                                    Icons.alternate_email,
                                    color: Colors.green[900],
                                  ),
                                  labelText: 'Correo Electronico',
                                  hintText: 'ejemplo@ejemplo.com'),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Introduzca un correo electronico valido';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18.0),
                            TextFormField(
                              obscureText: hidePassword,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(),
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    color:  Colors.green[900],
                                  ),
                                  labelText: 'Contraseña',
                                  suffix: InkWell(
                                    onTap: togglePasswordView,
                                    child: Icon(hidePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off),
                                  )),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Introduzca una contraseña';
                                }
                                return null;
                              },
                            ),
                            // SizedBox(height: 14.0),
                            // SwitchListTile(
                            //   value: isRemember,
                            //   onChanged: (value) {
                            //     setState(() {
                            //       isRemember = value;
                            //     });
                            //   },
                            //   title: Text('Recordar mis Datos'),
                            // ),
                            const SizedBox(height: 28.0),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                elevation: 2,
                                backgroundColor: Color(0xFF317039),
                                // backgroundColor: Colors.amber.shade300,
                                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 120)),
                              onPressed: () {
                                // if (validatedForm()) {
                                //   Navigator.push(context, MaterialPageRoute(builder: (context) => HomePage()));
                                // }
                              },
                              child: const Text('Entrar', style: TextStyle(color: Color(0xFFF8EDD9), fontWeight: FontWeight.w600, fontSize: 16),),
                            ),
                          ],
                        )),
                    const SizedBox(height: 15.0),
                    TextButton(
                      child: const Text('Registrar Usuario', style: TextStyle(color: Color(0xFF000814), fontWeight: FontWeight.w600, fontSize: 16)),
                      onPressed: () {
                        // Navigator.push(
                        //     context,
                        //     MaterialPageRoute(
                        //         builder: (contex) => RegisterPage()));
                      },
                    ),
                    const SizedBox(height: 15.0),
                    TextButton(
                      child: const Text('Continuar sin registro', style: TextStyle(color: Colors.lightGreen, fontWeight: FontWeight.w600, fontSize: 16)),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HomePage()))
                    )
                  ],
                ),
              )
            ],
          ),
        ],
      ),
    ));
  }

  // void togglePasswordView() {
  //   setState(() {
  //     hidePassword = !hidePassword;
  //   });
  // }

  Widget _loginBackground(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
        height: size.height * 0.36,
        width: double.infinity,
        decoration: BoxDecoration(
          // color: Color(0xFFF8EDD9),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20.0),
            bottomRight: Radius.circular(20.0),
          ),
          // border: Border(
          //   bottom: BorderSide(
          //     color: Color(0xFF317039), // Color del borde inferior
          //     width: 2.0, // Grosor del borde inferior
          //   ),
          // ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 25.0),
            // Image.asset('assets/logo.png', width: 80.0),
            // Image.asset('assets/login_logo.png', width: 164.0),
            const SizedBox(height: 20.0),
            const Text(
              'Daily Meal',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 28.0,
                  // color: Color(0xFF000814)),
                  color: Colors.black),
            )
          ],
        ));
  }

  bool validatedForm() {
    final form = _formKey.currentState;

    if (form!.validate()) {
      form.save();

      return true;
    }

    return false;
  }

  void togglePasswordView() {
    setState(() {
      hidePassword = !hidePassword;
    });
  }
}