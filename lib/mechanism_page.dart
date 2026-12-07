import 'package:flutter/material.dart';

import 'main.dart';
import 'motor_page.dart';
import 'sensor_page.dart';

// ==========================================
// PAGE 2: MECHANISM EDITOR
// ==========================================

class MechanismEditorPage extends StatefulWidget {
  final MechanismModel mechanism;
  const MechanismEditorPage({super.key, required this.mechanism});

  @override
  State<MechanismEditorPage> createState() => _MechanismEditorPageState();
}

class _MechanismEditorPageState extends State<MechanismEditorPage> {
  void _addNewMotor() {
    final newMotor = MotorModel();
    setState(() {
      widget.mechanism.motors.add(newMotor);
      widget.mechanism.settersControlModes[newMotor.name] = ['DUTYCYCLE'];
      widget.mechanism.defaultControlModes[newMotor.name] = 'DUTYCYCLE';
    });
    _openMotorEditor(newMotor);
  }

  void _openMotorEditor(MotorModel motor) async {
    String oldName = motor.name;
    
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MotorEditorPage(motor: motor)),
    );
    
    setState(() {
      if (oldName != motor.name) {
        if (widget.mechanism.settersControlModes.containsKey(oldName)) {
          widget.mechanism.settersControlModes[motor.name] = widget.mechanism.settersControlModes.remove(oldName)!;
        }
        if (widget.mechanism.defaultControlModes.containsKey(oldName)) {
          widget.mechanism.defaultControlModes[motor.name] = widget.mechanism.defaultControlModes.remove(oldName)!;
        }
        for (var state in widget.mechanism.states) {
          if (state.motorValues.containsKey(oldName)) {
            state.motorValues[motor.name] = state.motorValues.remove(oldName)!;
          }
        }
      }
    });
  }

  void _addNewSensor() {
    final newSensor = SensorModel();
    setState(() {
      widget.mechanism.sensors.add(newSensor);
    });
    _openSensorEditor(newSensor);
  }

  void _openSensorEditor(SensorModel sensor) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SensorEditorPage(sensor: sensor)),
    );
    setState(() {});
  }

  Widget _buildTodoFlag({required bool isTodo, required Function(bool) onChanged}) {
    return IconButton(
      icon: Icon(
        isTodo ? Icons.flag : Icons.outlined_flag,
        color: isTodo ? Colors.orange : Colors.grey,
      ),
      tooltip: 'Mark as TODO',
      onPressed: () => onChanged(!isTodo),
      constraints: const BoxConstraints(),
      padding: const EdgeInsets.only(right: 8.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<String> motorNames = widget.mechanism.getMotorNames();
    List<String> limitSwitchNames = widget.mechanism.getLimitSwitchNames();

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit: ${widget.mechanism.name}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          AppTextFormField(
            initialValue: widget.mechanism.name,
            decoration: const InputDecoration(
              labelText: 'Mechanism Name',
              border: OutlineInputBorder(),
            ),
            onChanged: (val) => widget.mechanism.name = val.isEmpty ? 'Unnamed' : val,
            previewTransformer: (text) {
              if (text.isEmpty) return '';
                return JavaCodeGenerator.capitalize(text); 
            },
          ),
          const SizedBox(height: 24),

          // --- MOTORS SECTION ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Motors', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: _addNewMotor,
                icon: const Icon(Icons.add),
                label: const Text('Add Motor'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.mechanism.motors.isEmpty)
             const Text('No motors added yet.', style: TextStyle(color: Colors.grey)),
          ...widget.mechanism.motors.map((motor) => Card(
            color: Colors.grey[850],
            child: ListTile(
              title: Text(motor.name.isEmpty ? 'Unnamed Motor' : motor.name),
              subtitle: Text('${motor.motorType} | ID: ${motor.id} | Bus: ${motor.canBus}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () {
                  setState(() {
                    widget.mechanism.settersControlModes.remove(motor.name);
                    widget.mechanism.defaultControlModes.remove(motor.name);
                    widget.mechanism.motors.remove(motor);
                  });
                },
              ),
              onTap: () => _openMotorEditor(motor),
            ),
          )),

          const SizedBox(height: 32),

          // --- SENSORS SECTION ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sensors', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: _addNewSensor,
                icon: const Icon(Icons.add),
                label: const Text('Add Sensor'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.mechanism.sensors.isEmpty)
             const Text('No sensors added yet.', style: TextStyle(color: Colors.grey)),
          ...widget.mechanism.sensors.map((sensor) => Card(
            color: Colors.grey[850],
            child: ListTile(
              title: Text(sensor.name.isEmpty ? 'Unnamed Sensor' : sensor.name),
              subtitle: Text('${sensor.sensorType} | ID/Port: ${sensor.idOrPort}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () {
                  setState(() {
                    widget.mechanism.sensors.remove(sensor);
                  });
                },
              ),
              onTap: () => _openSensorEditor(sensor),
            ),
          )),
          
          const SizedBox(height: 32),

          // --- STATES ---
          Card(
            color: Colors.grey[900],
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Use States Mechanism', style: TextStyle(fontWeight: FontWeight.bold)),
                  value: widget.mechanism.useStates,
                  onChanged: (val) => setState(() => widget.mechanism.useStates = val),
                ),
                if (widget.mechanism.useStates)
                  ExpansionTile(
                    title: const Text('States Configuration'),
                    initiallyExpanded: true,
                    maintainState: true,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: DropdownButtonFormField<String>(
                          value: widget.mechanism.statesType,
                          decoration: const InputDecoration(labelText: 'States Type', border: OutlineInputBorder()),
                          items: ['fixed states', 'dynamic states']
                              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                              .toList(),
                          onChanged: (val) => setState(() => widget.mechanism.statesType = val!),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 3.0),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 3.0),
                          decoration: BoxDecoration(
                            color: Colors.grey[900],
                            borderRadius: BorderRadius.circular(4.0),
                            border: Border.all(color: Colors.grey.shade700),
                          ),
                          child: const Text(
                            'IDLE',
                            style: TextStyle(color: Colors.grey, fontSize: 16.0),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 3.0),
                          decoration: BoxDecoration(
                            color: Colors.grey[900],
                            borderRadius: BorderRadius.circular(4.0),
                            border: Border.all(color: Colors.grey.shade700),
                          ),
                          child: const Text(
                            'TESTING',
                            style: TextStyle(color: Colors.grey, fontSize: 16.0),
                          ),
                        ),
                      ),
                      ...widget.mechanism.states.map((stateCfg) => Card(
                        color: Colors.grey[850],
                        margin: const EdgeInsets.all(8.0),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: AppTextFormField(
                                      initialValue: stateCfg.name,
                                      decoration: const InputDecoration(labelText: 'State Name', border: OutlineInputBorder(), isDense: true),
                                      onChanged: (val) => stateCfg.name = val,
                                      previewTransformer: (text) {
                                        if (text.isEmpty) return '';
                                          return JavaCodeGenerator.constantize(text); 
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                                    onPressed: () => setState(() => widget.mechanism.states.remove(stateCfg)),
                                  ),
                                ],
                              ),
                              if (widget.mechanism.statesType == 'fixed states' && motorNames.isNotEmpty && motorNames.first != 'No Motors Available') ...[
                                const SizedBox(height: 16),
                                const Text('Motor Values for this State:', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                ...motorNames.map((mName) {
                                  stateCfg.motorValues.putIfAbsent(mName, () => "0.0");
                                  return Padding(
                                    key: ValueKey(mName),
                                    padding: const EdgeInsets.only(bottom: 8.0, left: 16.0),
                                    child: Row(
                                      children: [
                                        Expanded(flex: 2, child: Text(mName)),
                                        _buildTodoFlag(
                                          isTodo: stateCfg.todoMotorValues,
                                          onChanged: (val) => setState(() => stateCfg.todoMotorValues = val),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: DoubleTextFormField(
                                            initialValue: stateCfg.motorValues[mName].toString(),
                                            decoration: const InputDecoration(labelText: 'Value', border: OutlineInputBorder(), isDense: true),
                                            keyboardType: TextInputType.number,
                                            onChanged: (val) => stateCfg.motorValues[mName] = double.tryParse(val) ?? 0.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                        ),
                      )),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: TextButton.icon(
                          onPressed: () => setState(() => widget.mechanism.states.add(StateConfig())), 
                          icon: const Icon(Icons.add), label: const Text('Add State')
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          const Divider(height: 40),
          const Text('Mechanism Configuration', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // --- LIMITS ---
          Card(
            color: Colors.grey[900],
            child: ExpansionTile(
              title: const Text('Limits', style: TextStyle(fontWeight: FontWeight.bold)),
              maintainState: true,
              children: [
                ...widget.mechanism.limits.map((limit) => Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          value: motorNames.contains(limit.motorName) ? limit.motorName : motorNames.first,
                          decoration: const InputDecoration(labelText: 'Motor', border: OutlineInputBorder(), isDense: true),
                          items: motorNames.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                          onChanged: (val) => setState(() => limit.motorName = val!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildTodoFlag(
                        isTodo: limit.todoMinLimit,
                        onChanged: (val) => setState(() => limit.todoMinLimit = val),
                      ),
                      Expanded(
                        child: DoubleTextFormField(
                          initialValue: limit.minLimit.toString(),
                          decoration: const InputDecoration(labelText: 'Min Limit', border: OutlineInputBorder(), isDense: true),
                          keyboardType: TextInputType.number,
                          onChanged: (val) => limit.minLimit = val,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildTodoFlag(
                        isTodo: limit.todoMaxLimit,
                        onChanged: (val) => setState(() => limit.todoMaxLimit = val),
                      ),
                      Expanded(
                        child: DoubleTextFormField(
                          initialValue: limit.maxLimit.toString(),
                          decoration: const InputDecoration(labelText: 'Max Limit', border: OutlineInputBorder(), isDense: true),
                          keyboardType: TextInputType.number,
                          onChanged: (val) => limit.maxLimit = val,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => setState(() => widget.mechanism.limits.remove(limit)),
                      ),
                    ],
                  ),
                )),
                TextButton.icon(
                  onPressed: () => setState(() => widget.mechanism.limits.add(LimitConfig()..motorName = motorNames.first)), 
                  icon: const Icon(Icons.add), label: const Text('Add Limit')
                ),
              ],
            ),
          ),

          // --- IS READY ---
          Card(
            color: Colors.grey[900],
            child: ExpansionTile(
              title: const Text('Is Ready', style: TextStyle(fontWeight: FontWeight.bold)),
              maintainState: true,
              children: [
                ...widget.mechanism.isReadies.map((isReadyConfig) => Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          value: motorNames.contains(isReadyConfig.motorName) ? isReadyConfig.motorName : motorNames.first,
                          decoration: const InputDecoration(labelText: 'Motor', border: OutlineInputBorder(), isDense: true),
                          items: motorNames.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                          onChanged: (val) => setState(() => isReadyConfig.motorName = val!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildTodoFlag(
                        isTodo: isReadyConfig.todoAllowedError,
                        onChanged: (val) => setState(() => isReadyConfig.todoAllowedError = val),
                      ),
                      Expanded(
                        child: DoubleTextFormField(
                          initialValue: isReadyConfig.allowedError,
                          decoration: const InputDecoration(labelText: 'Allowed Error', border: OutlineInputBorder(), isDense: true),
                          keyboardType: TextInputType.number,
                          onChanged: (val) => isReadyConfig.allowedError = val,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => setState(() => widget.mechanism.isReadies.remove(isReadyConfig)),
                      ),
                    ],
                  ),
                )),
                TextButton.icon(
                  onPressed: () => setState(() => widget.mechanism.isReadies.add(IsReadyConfig()..motorName = motorNames.first)), 
                  icon: const Icon(Icons.add), label: const Text('Add Is Ready Config')
                ),
              ],
            ),
          ),

          // --- POWER COMMANDS ---
          Card(
            color: Colors.grey[900],
            child: ExpansionTile(
              title: const Text('Power Commands', style: TextStyle(fontWeight: FontWeight.bold)),
              maintainState: true,
              children: [
                ...widget.mechanism.powerCommands.map((pCmd) => Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          value: motorNames.contains(pCmd.motorName) ? pCmd.motorName : motorNames.first,
                          decoration: const InputDecoration(labelText: 'Motor', border: OutlineInputBorder(), isDense: true),
                          items: motorNames.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                          onChanged: (val) => setState(() => pCmd.motorName = val!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: pCmd.supplier,
                          decoration: const InputDecoration(labelText: 'Supplier', border: OutlineInputBorder(), isDense: true),
                          items: ['Controller rightX', 'Controller rightY', 'Controller leftX', 'Controller leftY', 'Other']
                              .map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                          onChanged: (val) => setState(() => pCmd.supplier = val!),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => setState(() => widget.mechanism.powerCommands.remove(pCmd)),
                      ),
                    ],
                  ),
                )),
                TextButton.icon(
                  onPressed: () => setState(() => widget.mechanism.powerCommands.add(PowerCommandConfig()..motorName = motorNames.first)), 
                  icon: const Icon(Icons.add), label: const Text('Add Power Command')
                ),
              ],
            ),
          ),

          // --- AUTO CALIBRATIONS ---
          Card(
            color: Colors.grey[900],
            child: ExpansionTile(
              title: const Text('Auto Calibrations', style: TextStyle(fontWeight: FontWeight.bold)),
              maintainState: true,
              children: [
                ...widget.mechanism.autoCalibrations.map((autoCalibration) => Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: motorNames.contains(autoCalibration.motorName) ? autoCalibration.motorName : motorNames.first,
                          decoration: const InputDecoration(labelText: 'Motor', border: OutlineInputBorder(), isDense: true),
                          items: motorNames.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                          onChanged: (val) => setState(() => autoCalibration.motorName = val!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: autoCalibration.atResetPosMethod,
                          decoration: const InputDecoration(
                            labelText: 'at ResetPos Method',
                            border: OutlineInputBorder(),
                          ),
                          items: ['when sensor true', 'other']
                              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                              .toList(),
                          onChanged: (val) => setState(() => autoCalibration.atResetPosMethod = val!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (autoCalibration.atResetPosMethod == "when sensor true")
                          Expanded(
                          child: DropdownButtonFormField<String>(
                            value: limitSwitchNames.contains(autoCalibration.sensorName) ? autoCalibration.sensorName : limitSwitchNames.first,
                            decoration: const InputDecoration(labelText: 'Sensor', border: OutlineInputBorder(), isDense: true),
                            items: limitSwitchNames.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                            onChanged: (val) => setState(() => autoCalibration.sensorName = val!),
                          ),
                        ),
                      const SizedBox(width: 8),
                      _buildTodoFlag(
                        isTodo: autoCalibration.todoResetPos,
                        onChanged: (val) => setState(() => autoCalibration.todoResetPos = val),
                      ),
                      Expanded(
                        child: DoubleTextFormField(
                          initialValue: autoCalibration.autoResetPos.toString(),
                          decoration: const InputDecoration(labelText: 'Auto Reset Pos', border: OutlineInputBorder(), isDense: true),
                          keyboardType: TextInputType.number,
                          onChanged: (val) => autoCalibration.autoResetPos = val,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => setState(() => widget.mechanism.autoCalibrations.remove(autoCalibration)),
                      ),
                    ],
                  ),
                )),
                TextButton.icon(
                  onPressed: () => setState(() => widget.mechanism.autoCalibrations.add(AutoCalibrationConfig()..motorName = motorNames.first..sensorName = limitSwitchNames.first)), 
                  icon: const Icon(Icons.add), label: const Text('Add Auto Calibration')
                ),
              ],
            ),
          ),

          // --- CALIBRATION COMMANDS ---
          Card(
            color: Colors.grey[900],
            child: ExpansionTile(
              title: const Text('Calibration Commands', style: TextStyle(fontWeight: FontWeight.bold)),
              maintainState: true,
              children: [
                ...widget.mechanism.calibrationCommands.map((cmd) => Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: motorNames.contains(cmd.motorName) ? cmd.motorName : motorNames.first,
                              decoration: const InputDecoration(labelText: 'Motor', border: OutlineInputBorder(), isDense: true),
                              items: motorNames.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                              onChanged: (val) => setState(() => cmd.motorName = val!),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: cmd.atResetPosMethod,
                              decoration: const InputDecoration(
                                labelText: 'at ResetPos Method',
                                border: OutlineInputBorder(),
                              ),
                              items: ['when sensor true', 'other']
                                  .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                                  .toList(),
                              onChanged: (val) => setState(() => cmd.atResetPosMethod = val!),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (cmd.atResetPosMethod == "when sensor true")
                              Expanded(
                              child: DropdownButtonFormField<String>(
                                value: limitSwitchNames.contains(cmd.sensorName) ? cmd.sensorName : limitSwitchNames.first,
                                decoration: const InputDecoration(labelText: 'Sensor', border: OutlineInputBorder(), isDense: true),
                                items: limitSwitchNames.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                                onChanged: (val) => setState(() => cmd.sensorName = val!),
                              ),
                            ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () => setState(() => widget.mechanism.calibrationCommands.remove(cmd)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildTodoFlag(
                            isTodo: cmd.todoPower,
                            onChanged: (val) => setState(() => cmd.todoPower = val),
                          ),
                          Expanded(
                            child: DoubleTextFormField(
                              initialValue: cmd.power.toString(),
                              decoration: const InputDecoration(labelText: 'Power', border: OutlineInputBorder(), isDense: true),
                              keyboardType: TextInputType.number,
                              onChanged: (val) => cmd.power = val,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildTodoFlag(
                            isTodo: cmd.todoResetPos,
                            onChanged: (val) => setState(() => cmd.todoResetPos = val),
                          ),
                          Expanded(
                            child: DoubleTextFormField(
                              initialValue: cmd.resetPos.toString(),
                              decoration: const InputDecoration(labelText: 'Reset Pos', border: OutlineInputBorder(), isDense: true),
                              keyboardType: TextInputType.number,
                              onChanged: (val) => cmd.resetPos = val,
                            ),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        title: const Text('Use Start Delay'),
                        value: cmd.useStartDelay,
                        onChanged: (val) => setState(() => cmd.useStartDelay = val),
                        contentPadding: EdgeInsets.zero,
                      ),
                      if (cmd.useStartDelay)
                        Row(
                          children: [
                            _buildTodoFlag(
                              isTodo: cmd.todoStartPower,
                              onChanged: (val) => setState(() => cmd.todoStartPower = val),
                            ),
                            Expanded(
                              child: DoubleTextFormField(
                                initialValue: cmd.startPower.toString(),
                                decoration: const InputDecoration(labelText: 'Start Power', border: OutlineInputBorder(), isDense: true),
                                keyboardType: TextInputType.number,
                                onChanged: (val) => cmd.startPower = val,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildTodoFlag(
                              isTodo: cmd.todoStartDelay,
                              onChanged: (val) => setState(() => cmd.todoStartDelay = val),
                            ),
                            Expanded(
                              child: DoubleTextFormField(
                                initialValue: cmd.startDelaySec.toString(),
                                decoration: const InputDecoration(labelText: 'Start Delay (sec)', border: OutlineInputBorder(), isDense: true),
                                keyboardType: TextInputType.number,
                                onChanged: (val) => cmd.startDelaySec = val,
                              ),
                            ),
                          ],
                        ),
                      const Divider(),
                    ],
                  ),
                )),
                TextButton.icon(
                  onPressed: () => setState(() => widget.mechanism.calibrationCommands.add(CalibrationCmdConfig()..motorName = motorNames.first..sensorName = limitSwitchNames.first)), 
                  icon: const Icon(Icons.add), label: const Text('Add Calibration Command')
                ),
              ],
            ),
          ),

          // --- SETTERS AND GETTERS CONFIGURATION ---
          Card(
            color: Colors.grey[900],
            child: ExpansionTile(
              title: const Text('Setters and Getters Configuration'),
              initiallyExpanded: true,
              maintainState: true,
              children: [
                if (motorNames.isEmpty || motorNames.first == 'No Motors Available')
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('Add motors to assign setters.', style: TextStyle(color: Colors.grey)),
                  )
                else
                  ...motorNames.map((mName) {
                    List<String> allModes = [
                      'DUTYCYCLE', 'VOLTAGE', 'VELOCITY', 
                      'POSITION_VOLTAGE', 'MAGIC_MOTION', 'ANGLE'
                    ];
                    List<String> currentModes = widget.mechanism.settersControlModes[mName] ?? [];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 16.0, top: 12.0, bottom: 4.0),
                          child: Text(
                            mName, 
                            style: const TextStyle(
                              fontWeight: FontWeight.bold, 
                              fontSize: 16, 
                              color: Colors.blueAccent
                            )
                          ),
                        ),
                        
                        ...currentModes.asMap().entries.map((modeEntry) {
                          int modeIndex = modeEntry.key;
                          String mode = modeEntry.value;
                          List<String> availableDropdownModes = allModes.where((m) => !currentModes.contains(m) || m == mode).toList();

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: mode,
                                    decoration: const InputDecoration(
                                      labelText: 'Control Mode', 
                                      border: OutlineInputBorder(), 
                                      isDense: true
                                    ),
                                    items: availableDropdownModes.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                                    onChanged: (newMode) {
                                      if (newMode != null) {
                                        setState(() {
                                          if (widget.mechanism.defaultControlModes[mName] == mode) {
                                            widget.mechanism.defaultControlModes[mName] = newMode;
                                          }
                                          widget.mechanism.settersControlModes[mName]![modeIndex] = newMode;
                                        });
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('Default', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                    Radio<String>(
                                      value: mode,
                                      groupValue: widget.mechanism.defaultControlModes[mName] ?? 'DUTYCYCLE',
                                      activeColor: Colors.blueAccent,
                                      onChanged: (String? selectedMode) {
                                        if (selectedMode != null) {
                                          setState(() {
                                            widget.mechanism.defaultControlModes[mName] = selectedMode;
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () {
                                    setState(() {
                                      widget.mechanism.settersControlModes[mName]!.removeAt(modeIndex);
                                      
                                      if (widget.mechanism.settersControlModes[mName]!.isEmpty) {
                                        widget.mechanism.settersControlModes.remove(mName);
                                        widget.mechanism.defaultControlModes[mName] = 'DUTYCYCLE';
                                      } else if (widget.mechanism.defaultControlModes[mName] == mode) {
                                        widget.mechanism.defaultControlModes[mName] = widget.mechanism.settersControlModes[mName]!.first;
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                        
                        if (currentModes.length < allModes.length)
                          Padding(
                            padding: const EdgeInsets.only(left: 16.0, bottom: 12.0),
                            child: TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  String nextMode = allModes.firstWhere((m) => !currentModes.contains(m));
                                  widget.mechanism.settersControlModes.putIfAbsent(mName, () => []).add(nextMode);
                                  widget.mechanism.defaultControlModes.putIfAbsent(mName, () => 'DUTYCYCLE');
                                  
                                  if (widget.mechanism.settersControlModes[mName]!.length == 1) {
                                    widget.mechanism.defaultControlModes[mName] = nextMode;
                                  }
                                });
                              },
                              icon: const Icon(Icons.add),
                              label: Text('Add Setter for $mName'),
                            ),
                          ),
                        const Divider(color: Colors.grey),
                      ],
                    );
                  }),
              ],
            ),
          ),
          
          const SizedBox(height: 400), 
        ],
      ),
    );
  }
}