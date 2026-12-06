import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NoticeScreen extends StatefulWidget {
  @override
  _NoticeScreenState createState() => _NoticeScreenState();
}

class _NoticeScreenState extends State<NoticeScreen> {

  TextEditingController controller = TextEditingController();

  sendMessage() async {

    String text = controller.text;

    if(text.isEmpty) return;

    try {

      // Save notice to Firestore
      await FirebaseFirestore.instance.collection("notices").add({

        "message": text,
        "userId": FirebaseAuth.instance.currentUser!.uid,
        "time": Timestamp.now()

      });

      // Send notice to NodeMCU
      var url = Uri.parse("http://192.168.4.1/msg?text=$text");

      await http.get(url);

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Notice Sent"))
      );

      controller.clear();

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error sending notice"))
      );

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Smart Notice Board"),
      ),

      body: Padding(
        padding: EdgeInsets.all(20),

        child: Column(
          children: [

            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: "Enter Message",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: sendMessage,
              child: Text("Send"),
            ),
            SizedBox(height: 20,),


          ],
        ),
      ),
    );
  }
}