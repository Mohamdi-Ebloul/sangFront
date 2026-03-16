import 'package:demna/fix/navigation.dart';
import 'package:demna/pages/raport.dart';
import 'package:flutter/material.dart';
import 'package:demna/login.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api.dart';
import '../applocal.dart';
import '../fix/appbarfix.dart';
import '../fix/drawerfix.dart';
import '../main.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfilePage extends StatefulWidget {
  @override
  const ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String token = '';
  int id = 0;
  String Nom = '';
  String mobile = '';
  String date_naissance = '';
  String bloodgroup = '';
  String address = '';
  String status = '';
  String lastdonat = '';
  int nbr = 0;
  int idnb = 0;

  List postsnbr = [];

  Future getnbr() async {
    var url = '$domain/rapor/$id/';
    var response = await http.get(Uri.parse(url));
    var responsebody = jsonDecode(response.body);
    setState(() {
      postsnbr.addAll(responsebody);
      nbr = postsnbr.length;
    });
  }

  int nbrn = 0;
  int init = 0;
  List posts2 = [];

  Future getnbr2() async {
    var url = '$domain/nbr/$id/';
    var response = await http.get(Uri.parse(url));
    var responsebody = jsonDecode(response.body);
    setState(() {
      nbrn = int.parse(responsebody['nb']);
      init = responsebody['id'];
    });
  }

  @override
  void initState() {
    super.initState();
    getcred();
    getnbr();
    getnbr2();
  }

  void getcred() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    setState(() {
      token = pref.getString("login")!;
      id = pref.getInt("id")!;

      Nom = pref.getString("Nom")!;
      mobile = pref.getString("mobile")!;
      date_naissance = pref.getString("date_naissance")!;
      bloodgroup = pref.getString("bloodgroup")!;
      address = pref.getString("address")!;
      status = pref.getString("status")!;
      lastdonat = pref.getString("lastdonat")!;
      con = pref.getInt("con")!;
    });
  }

  @override
  Widget build(BuildContext context) {
    // final arg = ModalRoute.of(context)!.settings.arguments as dataf;
    // int index = int.parse(arg as String);

    return Scaffold(
      appBar: appbarfix(
          title: '${getLang(context, "Donneur")} ',
          i: nbr - nbrn,
          idnb: id,
          nb: nbr,
          init: init),
      drawer: drawerfix(),
      bottomNavigationBar: navigation(),
      body: Column(
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(20.0),
            child: Column(
              children: <Widget>[
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        children: [
                          Icon(Icons.person, size: 30.0),
                          Text('    $Nom', style: TextStyle(fontSize: 18.0)),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.0),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        children: [
                          Icon(Icons.mobile_friendly, size: 30.0),
                          Text('    $mobile',
                              style: TextStyle(fontSize: 18.0))
                        ],
                      ),
                      Row(
                        children: [
                          Icon(Icons.edit),
                        ],
                      )
                    ],
                  ),
                ),
                SizedBox(height: 10.0),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: <Widget>[
                          Icon(Icons.bloodtype, size: 30.0),
                          SizedBox(width: 10.0),
                          Text('    $bloodgroup',
                              style: TextStyle(fontSize: 18.0))
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.0),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: <Widget>[
                          Icon(Icons.date_range, size: 30.0),
                          Text('    $date_naissance',
                              style: TextStyle(fontSize: 18.0))
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.0),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: <Widget>[
                          Icon(Icons.place, size: 30.0),
                          Text('    $address',
                              style: TextStyle(fontSize: 18.0))
                        ],
                      ),
                      Row(
                        children: [
                          Icon(Icons.edit),
                        ],
                      )
                    ],
                  ),
                ),
                SizedBox(height: 10.0),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: <Widget>[
                          Icon(Icons.autorenew, size: 30.0),
                          Text('    $status',
                              style: TextStyle(fontSize: 18.0))
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.0),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: <Widget>[
                          Icon(Icons.date_range, size: 30.0),
                          Text('    $lastdonat',
                              style: TextStyle(fontSize: 18.0))
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.0),
                InkWell(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            bottomRight: Radius.circular(20))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: <Widget>[
                            Icon(Icons.article, size: 30.0),
                            Text('${getLang(context, "Raports_Médicaux")} ',
                                style: TextStyle(fontSize: 18.0))
                          ],
                        ),
                      ],
                    ),
                  ),
                  onTap: () async {
                    SharedPreferences pref =
                        await SharedPreferences.getInstance();
                    await pref.setInt("id", id);
                    Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => raport()),
                        (route) => false);
                  },
                )
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              SharedPreferences pref = await SharedPreferences.getInstance();
              await pref.clear();
              await pref.setInt("con", 0);
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => LoginPage()),
                  (route) => false);
            },
            icon: Icon(
              Icons.login,
              color: Colors.white,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromARGB(255, 199, 13, 0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18.0),
              ),
            ),
            label: Text(
              '${getLang(context, "Logout")}  ',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.0,
              ),
            ),
          )
        ],
      ),
    );
  }
}
