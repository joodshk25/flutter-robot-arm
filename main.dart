import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Robot Arm Control Panel',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      home: ControlPanel(),
    );
  }
}

class ControlPanel extends StatefulWidget {
  @override
  _ControlPanelState createState() => _ControlPanelState();
}

class _ControlPanelState extends State<ControlPanel> {
  double motor1 = 0;
  double motor2 = 0;
  double motor3 = 0;
  double motor4 = 0;

  List<Map<String, dynamic>> savedPoses = [];

  // استدعاء الوضعيات المحفوظة
  void fetchSavedPoses() async {
    var url = Uri.parse("http://10.0.2.2/robot_arm_app2/get_poses.php");
    var response = await http.get(url);
    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      setState(() {
        savedPoses = List<Map<String, dynamic>>.from(data);
      });
    }
  }

  // حفظ الوضعية
  void savePose() async {
    var url = Uri.parse("http://10.0.2.2/robot_arm_app2/save_pose.php");
    await http.post(url, body: {
      "motor1": motor1.toInt().toString(),
      "motor2": motor2.toInt().toString(),
      "motor3": motor3.toInt().toString(),
      "motor4": motor4.toInt().toString(),
    });
    fetchSavedPoses();
  }

 Future<void> runPose(int id) async {
  //  أولاً: تصفير جميع الحالات
  await http.get(Uri.parse('http://10.0.2.2/robot_arm_app2/update_status.php'));

  // بعدها: تشغيل الوضعية المطلوبة
  var url = Uri.parse('http://10.0.2.2/robot_arm_app2/run_pose.php');
  await http.post(url, body: {
    'id': id.toString(),
  });
}

  // حذف الوضعية
  void deletePose(int id) async {
    var url = Uri.parse("http://10.0.2.2/robot_arm_app2/delete_pose.php");
    await http.post(url, body: {"id": id.toString()});
    fetchSavedPoses();
  }

  @override
  void initState() {
    super.initState();
    fetchSavedPoses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Robot Arm Control Panel")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            buildSlider("Motor 1", motor1, (val) => setState(() => motor1 = val)),
            buildSlider("Motor 2", motor2, (val) => setState(() => motor2 = val)),
            buildSlider("Motor 3", motor3, (val) => setState(() => motor3 = val)),
            buildSlider("Motor 4", motor4, (val) => setState(() => motor4 = val)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(onPressed: () {
                  setState(() {
                    motor1 = 0;
                    motor2 = 0;
                    motor3 = 0;
                    motor4 = 0;
                  });
                }, child: Text("Reset")),
                ElevatedButton(onPressed: savePose, child: Text("Save Pose")),
              ],
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: savedPoses.length,
                itemBuilder: (context, index) {
                  var pose = savedPoses[index];
                  return ListTile(
                    title: Text("Pose ${pose['id']}: ${pose['motor1']}, ${pose['motor2']}, ${pose['motor3']}, ${pose['motor4']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.play_arrow),
                          onPressed: () => runPose(pose['id']),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () => deletePose(pose['id']),
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget buildSlider(String label, double value, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label: ${value.toInt()}"),
        Slider(
          min: 0,
          max: 180,
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }
}