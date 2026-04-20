import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Dashboard(),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int heart = 0, temp = 0;
  int s1 = 0, s2 = 0;

  Timer? debounce;

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 2), (_) => fetchData());
  }

  Future<void> fetchData() async {
    try {
      final res = await http.get(Uri.parse('http://10.228.203.32/data'));
      final d = jsonDecode(res.body);

      setState(() {
        heart = d["heart"];
        temp = d["temp"];
        s1 = d["s1"];
        s2 = d["s2"];
      });
    } catch (_) {}
  }

  void setServo(String id, int val) {
    if (debounce?.isActive ?? false) debounce!.cancel();

    debounce = Timer(const Duration(milliseconds: 300), () {
      http.get(Uri.parse('http://10.228.203.32/servo?$id=$val'));
    });
  }

  void motor(String dir) {
    http.get(Uri.parse('http://10.228.203.32/motor?dir=$dir'));
  }

  Widget slider(String name, int val) {
    return Column(
      children: [
        Text("$name: $val°"),
        Slider(
          value: val.toDouble(),
          min: 0,
          max: 180,
          onChanged: (v) {
            setState(() => val = v.toInt());
            setServo(name.toLowerCase(), val);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Container(
          width: 320,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Health Monitor",
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),

              const SizedBox(height: 10),

              Text(
                "❤️ Heart: $heart",
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                "🌡 Temp: $temp",
                style: const TextStyle(color: Colors.white),
              ),

              const SizedBox(height: 20),

              slider("S1", s1),
              slider("S2", s2),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () => motor("f"),
                child: const Text("Forward"),
              ),
              ElevatedButton(
                onPressed: () => motor("r"),
                child: const Text("Reverse"),
              ),
              ElevatedButton(
                onPressed: () => motor("s"),
                child: const Text("Stop"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
