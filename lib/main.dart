import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'home_page.dart';

void main() {
  runApp(const MechanismGeneratorApp());
}

// ==========================================
// DATA MODELS
// ==========================================

class MotorModel {
  String name = '';
  
  String id = '';
  bool todoId = false;
  
  String motorType = 'TalonFX'; 
  
  String canBus = 'Rio'; 
  bool todoCanBus = false;
  
  bool inverted = false;
  bool todoInverted = false;
  
  bool brakeMode = true;
  bool todoBrakeMode = false;
  
  String maxCurrent = '10.0'; 
  bool todoMaxCurrent = false;

  String maxVolt = '12.0'; 
  bool useMaxVolt = false;
  bool todoMaxVolt = false;
  
  String rampUpTime = '0.3'; 
  bool useRampUpTime = false;
  bool todoRampUpTime = false;

  // Grouped Stall Detection
  String highCurrentThreshold = '7.0'; 
  String lowVelocityThreshold = '0.5';
  String stallConfirmSeconds = '0.2';
  String stuckDurationSeconds = '0.5';
  bool useStuckDurationSeconds = false;
  bool todoStallDetection = false;

  bool useRadiansMotor = false;
  String gearRatio = '1.0';
  bool todoGearRatio = false;

  bool useMeterMotor = false;
  String diameter = '1.0';
  bool todoDiameter = false;

  // Grouped PID+FF
  String kP = '0.0';
  String kI = '0.0';
  String kD = '0.0';
  String kS = '0.0';
  String kV = '0.0';
  String kA = '0.0';
  String kG = '0.0';
  String kV2 = '0.0';
  String kCos = '0.0';
  bool usePIDFF = false;
  bool todoPIDFF = false;

  // Grouped Motion Magic
  String maxVelocity = '0.0'; 
  String maxAcceleration = '0.0';
  String maxJerk = '0.0';
  bool useMotionMagic = false;
  bool todoMotionMagic = false;
}

class SensorModel {
  String name = '';
  
  String sensorType = 'Cancoder'; 
  
  String idOrPort = ''; 
  bool todoId = false;
  
  String canBus = 'Rio'; 
  bool todoCanBus = false;
  
  bool inverted = false;
  bool todoInverted = false;
  
  String offset = '0.0'; bool useOffset = false; bool todoOffset = false;
  String fullRange = '6.28318'; bool useFullRange = false; bool todoFullRange = false; 
  String minRange = '0.0'; bool useMinRange = false; bool todoMinRange = false;
  String maxRange = '1.0'; bool useMaxRange = false; bool todoMaxRange = false;
  
  String frequency = '1000.0'; bool useFrequency = false; bool todoFrequency = false;
  
  // Grouped Pigeon Offsets
  String pitchOffset = '0.0'; 
  String rollOffset = '0.0'; 
  String yawOffset = '0.0'; 
  bool useOffsets = false; 
  bool todoOffsets = false;
  
  // Grouped Pigeon Scalars
  String xScalar = '1.0'; 
  String yScalar = '1.0'; 
  String zScalar = '1.0'; 
  bool useScalars = false; 
  bool todoScalars = false;
  
  bool compass = false; bool todoCompass = false;
  bool tempCompensation = false; bool todoTempComp = false;
  bool noMotionCalibration = false; bool todoNoMotionCal = false;
  
  String pingChannel = ''; bool todoPingChannel = false;
}

class PowerCommandConfig {
  String motorName = '';
  String supplier = 'Controller rightX';
}

class LimitConfig {
  String motorName = '';
  String minLimit = 'Math.toRadians(0)';
  bool todoMinLimit = false;
  String maxLimit = 'Math.toRadians(0)';
  bool todoMaxLimit = false;
}

class IsReadyConfig {
  String motorName = '';
  String allowedError = 'Math.toRadians(0)';
  bool todoAllowedError = false;
}

class AutoCalibrationConfig {
  String motorName = '';
  String atResetPosMethod = 'other';
  String sensorName = '';
  String autoResetPos = 'Math.toRadians(0)';
  bool todoResetPos = false;
}

class CalibrationCmdConfig {
  String motorName = '';
  String atResetPosMethod = 'other';
  String sensorName = '';
  String power = '0.0';
  bool todoPower = false;
  String resetPos = 'Math.toRadians(0)';
  bool todoResetPos = false;
  bool useStartDelay = false;
  String startPower = '0.0';
  bool todoStartPower = false;
  String startDelaySec = '0.0';
  bool todoStartDelay = false;
}

class StateConfig {
  String name = '';
  
  Map<String, String> motorValues = {};
  bool todoMotorValues = false;
}

class MechanismModel {
  String name = '';
  List<MotorModel> motors = [];
  List<SensorModel> sensors = [];
  
  List<PowerCommandConfig> powerCommands = [];
  List<LimitConfig> limits = [];
  List<IsReadyConfig> isReadies = [];
  List<AutoCalibrationConfig> autoCalibrations = [];
  List<CalibrationCmdConfig> calibrationCommands = [];

  // --- States ---
  bool useStates = false;
  String statesType = "fixed states";
  List<StateConfig> states = [];

  Map<String, String> defaultControlModes = {};
  Map<String, List<String>> settersControlModes = {};

  List<String> getMotorNames() {
    List<String> names = [];
    for (int i = 0; i < motors.length; i++) {
      String name = motors[i].name.trim();
      names.add(name.isEmpty ? 'Unnamed Motor ${i + 1}' : name);
    }
    return names.isEmpty ? ['No Motors Available'] : names;
  }

  List<String> getLimitSwitchNames() {
    List<String> names = [];
    for (int i = 0; i < sensors.length; i++) {
      if (sensors[i].sensorType == 'Limit Switch') {
        String n = sensors[i].name.trim();
        names.add(n.isEmpty ? 'Unnamed Sensor ${i + 1}' : n);
      }
    }
    return names.isEmpty ? ['No Limit Switch Available'] : names;
  }
}

class ChassisModel {
  bool makeChassis = false;

  String name = 'robot';
  
  String pigeonId = ''; bool todoPigeonId = false;
  String canBus = 'CANIvore'; bool todoCanBus = false;
  String pigeonCanBus = 'CANIvore'; bool todoPigeonCanBus = false;
  
  String? steerGearRatioConstant;
  String steerGearRatio = '287.0 / 11.0'; bool todoSteerGearRatio = false;
  String? driveGearRatioConstant;
  String driveGearRatio = '6.03'; bool todoDriveGearRatio = false;
  String? wheelDiameterConstant;
  String wheelDiameter = '4 * 0.0254'; bool todoWheelDiameter = false;
  String? metersFrom360DegsConstant;
  String metersFrom360Degs = '0.2'; bool todoMetersFrom360Degs = false;

  String maxDriveVelocity = '5'; bool todoMaxDriveVelocity = false;
  String rampTimeSteer = '0.25'; bool todoRampTimeSteer = false;

  bool todoSteerPIDFF = false;
  String steerKP = '0';
  String steerKI = '0';
  String steerKD = '0';
  String steerKS = '0';
  String steerKV = '0';
  String steerKA = '0';

  bool todoDrivePIDFF = false;
  String driveKP = '0';
  String driveKI = '0';
  String driveKD = '0';
  String driveKS = '0';
  String driveKV = '0';
  String driveKA = '0';

  // Locations (X, Y)
  String flX = '0';
  String flY = '0';
  String frX = '0';
  String frY = '0';
  String blX = '0';
  String blY = '0';
  String brX = '0';
  String brY = '0';
  bool todoLocations = true;

  // Offsets
  String flOffset = '0';
  String frOffset = '0';
  String blOffset = '0';
  String brOffset = '0';
  bool todoOffsets = true;
}

class VisionModel {
  List<VisionSourceModel> sources = [];  
}

class VisionSourceModel {
  String name = '';

  String type = 'Limelight 3D';

  String offsetX = '0.0';
  String offsetY = '0.0';
  String offsetZ = '0.0';
  String offsetRoll = '0.0';
  String offsetPitch = '0.0';
  String offsetYaw = '0.0';
  bool todoOffsets = false;

  String stdX = '0.03';
  String stdY = '0.03';
  String stdZ = '0.0';
  bool todoStd = false;
}

class RobotContainerModel {
  bool makeRobotContainer = false;
  String controllerType = 'PS5';
  bool useAnotherChassis = false;
  String anotherChassisClassName = '';
}

class FirstCharNotDigitFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isNotEmpty &&
        RegExp(r'^\d').hasMatch(newValue.text)) {
      return oldValue;
    }

    return newValue;
  }
}

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.onChanged,
    this.decoration,
    this.autofocus = false,
    this.previewTransformer,
  });

  final ValueChanged<String>? onChanged;
  final InputDecoration? decoration;
  final bool autofocus;
  final String Function(String)? previewTransformer;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  static final RegExp _allowedCharRegex = RegExp(r'[A-Za-z0-9_ ]');
  static final RegExp _digitRegex = RegExp(r'[0-9]');

  late final TextEditingController _controller;
  String _previewText = '';

  Timer? _errorTimer;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _controller.addListener(_updatePreview);
  }

  void _updatePreview() {
    if (widget.previewTransformer != null) {
      final newPreview = widget.previewTransformer!(_controller.text);
      if (_previewText != newPreview) {
        setState(() {
          _previewText = newPreview;
        });
      }
    }
  }

  void _showError(String message) {
    _errorTimer?.cancel();
    setState(() => _errorMessage = message);
    _errorTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _errorMessage = null);
    });
  }

  @override
  void dispose() {
    _errorTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDecoration = (widget.decoration ?? const InputDecoration()).copyWith(
      helperText: _previewText.isNotEmpty ? 'Generated Name: $_previewText' : null,
      helperStyle: const TextStyle(color: Colors.blueAccent),
      errorText: _errorMessage,
    );

    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      decoration: effectiveDecoration,
      onChanged: widget.onChanged,
      inputFormatters: [
        TextInputFormatter.withFunction((oldValue, newValue) {
          final text = newValue.text;

          for (final ch in text.split('')) {
            if (!_allowedCharRegex.hasMatch(ch)) {
              _showError('Character "$ch" is not allowed. Use English letters, digits, underscore and spaces only.');
              return oldValue;
            }
          }

          if (text.isNotEmpty && _digitRegex.hasMatch(text[0])) {
            _showError('Name cannot start with a digit.');
            return oldValue;
          }

          return newValue;
        }),
      ],
    );
  }
}

class AppTextFormField extends StatefulWidget {
  const AppTextFormField({
    super.key,
    this.controller,
    this.initialValue,
    this.validator,
    this.onChanged,
    this.decoration,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
    this.previewTransformer,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final InputDecoration? decoration;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int? maxLines;
  final String Function(String)? previewTransformer;

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  static final RegExp _allowedCharRegex = RegExp(r'[A-Za-z0-9_ ]');
  static final RegExp _digitRegex = RegExp(r'[0-9]');

  late final TextEditingController _controller;
  String _previewText = '';

  Timer? _errorTimer;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController(text: widget.initialValue);
    _updatePreview();
    _controller.addListener(_updatePreview);
  }

  void _updatePreview() {
    if (widget.previewTransformer != null) {
      final newPreview = widget.previewTransformer!(_controller.text);
      if (_previewText != newPreview) {
        setState(() {
          _previewText = newPreview;
        });
      }
    }
  }

  void _showError(String message) {
    _errorTimer?.cancel();
    setState(() => _errorMessage = message);
    _errorTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _errorMessage = null);
    });
  }

  @override
  void dispose() {
    _errorTimer?.cancel();
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDecoration = (widget.decoration ?? const InputDecoration()).copyWith(
      helperText: _previewText.isNotEmpty ? 'Generated Name: $_previewText' : null,
      helperStyle: const TextStyle(color: Colors.blueAccent),
      errorText: _errorMessage,
    );

    return TextFormField(
      controller: _controller,
      decoration: effectiveDecoration,
      validator: widget.validator,
      onChanged: widget.onChanged,
      keyboardType: widget.keyboardType,
      obscureText: widget.obscureText,
      maxLines: widget.maxLines,
      inputFormatters: [
        TextInputFormatter.withFunction((oldValue, newValue) {
          final text = newValue.text;

          for (final ch in text.split('')) {
            if (!_allowedCharRegex.hasMatch(ch)) {
              _showError('Character "$ch" is not allowed. Use English letters, digits, underscore and spaces only.');
              return oldValue;
            }
          }

          if (text.isNotEmpty && _digitRegex.hasMatch(text[0])) {
            _showError('Name cannot start with a digit.');
            return oldValue;
          }

          return newValue;
        }),
      ],
    );
  }
}

class DoubleTextFormField extends StatefulWidget {
  const DoubleTextFormField({
    super.key,
    this.controller,
    this.initialValue,
    this.validator,
    this.onChanged,
    this.decoration,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final InputDecoration? decoration;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int? maxLines;

  @override
  State<DoubleTextFormField> createState() => _DoubleTextFormFieldState();
}

class _Suggestion {
  const _Suggestion(this.insertText, {this.cursorOffsetFromEnd = 0});
  final String insertText;
  final int cursorOffsetFromEnd;
}

class _WordMatch {
  _WordMatch(this.start, this.end, this.suggestions);
  final int start;
  final int end;
  final List<_Suggestion> suggestions;
}

class _DoubleTextFormFieldState extends State<DoubleTextFormField> {
  static const List<_Suggestion> _knownTokens = [
    _Suggestion('Math.PI'),
    _Suggestion('Math.E'),
    _Suggestion('Math.toRadians()', cursorOffsetFromEnd: 1),
    _Suggestion('Double.POSITIVE_INFINITY'),
    _Suggestion('Double.NEGATIVE_INFINITY'),
  ];

  static final RegExp _wordCharRegex = RegExp(r'[A-Za-z_.]');
  static final RegExp _allowedCharRegex = RegExp(r'[0-9A-Za-z_.+\-*/() ]');

  static final RegExp _equationRegex = RegExp(
    r'^\s*(?:[(]*\s*[+\-]?\s*(?:(?:\d+(?:\.\d*)?|Math\.(?:PI|E)|Math\.toRadians\s*[(]*\s*[+\-]?\s*(?:\d+(?:\.\d*)?|Math\.(?:PI|E))\s*[)]*)\s*[)]*\s*[+*/\-]\s*[(]*\s*[+\-]?\s*)*(?:(?:\d+(?:\.\d*)?|Math\.(?:PI|E)|Math\.toRadians\s*[(]*\s*[+\-]?\s*(?:\d+(?:\.\d*)?|Math\.(?:PI|E))\s*[)]*)\s*[)]*\s*|M(?:a(?:t(?:h(?:\.(?:PI?|E|t(?:o(?:R(?:a(?:d(?:i(?:a(?:n(?:s(?:\s*[(]*\s*[+\-]?\s*(?:\d+(?:\.\d*)?|Math\.(?:PI|E))?\s*[)]*)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?|D(?:o(?:u(?:b(?:l(?:e(?:\.(?:P(?:O(?:S(?:I(?:T(?:I(?:V(?:E(?:_(?:I(?:N(?:F(?:I(?:N(?:I(?:T(?:Y?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?|N(?:E(?:G(?:A(?:T(?:I(?:V(?:E(?:_(?:I(?:N(?:F(?:I(?:N(?:I(?:T(?:Y?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)?)\s*$',
  );

  late final FocusNode _focusNode;
  late final TextEditingController _controller;

  Timer? _errorTimer;
  String? _errorMessage;
  _WordMatch? _currentWord;
  int _highlightedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController(text: widget.initialValue);
    _controller.addListener(_handleControllerChange);
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _errorTimer?.cancel();
    _controller.removeListener(_handleControllerChange);
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      _errorTimer?.cancel();
      setState(() {
        _currentWord = null;
        _errorMessage = null;
      });
    }
  }

  void _handleControllerChange() {
    setState(() {
      _currentWord = _findCurrentWord();
      _highlightedIndex = 0;
    });
  }

  _WordMatch? _findCurrentWord() {
    if (!_focusNode.hasFocus) return null;
    final selection = _controller.selection;
    if (!selection.isValid || !selection.isCollapsed) return null;

    final cursor = selection.start;
    final text = _controller.text;
    var start = cursor;
    while (start > 0 && _wordCharRegex.hasMatch(text[start - 1])) {
      start--;
    }
    final word = text.substring(start, cursor);
    if (word.isEmpty) return null;

    final matches = _knownTokens
        .where((s) => s.insertText.startsWith(word) && s.insertText != word)
        .toList();
    if (matches.isEmpty) return null;
    return _WordMatch(start, cursor, matches);
  }

  Map<ShortcutActivator, VoidCallback> _buildShortcutBindings() {
    final word = _currentWord;
    if (word == null || word.suggestions.isEmpty) {
      return const <ShortcutActivator, VoidCallback>{};
    }
    return <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.arrowDown): _moveHighlightDown,
      const SingleActivator(LogicalKeyboardKey.arrowUp): _moveHighlightUp,
      const SingleActivator(LogicalKeyboardKey.tab): _acceptHighlightedSuggestion,
      const SingleActivator(LogicalKeyboardKey.enter): _acceptHighlightedSuggestion,
      const SingleActivator(LogicalKeyboardKey.escape): _dismissSuggestions,
    };
  }

  void _moveHighlightDown() {
    final count = _currentWord?.suggestions.length ?? 0;
    if (count == 0) return;
    setState(() => _highlightedIndex = (_highlightedIndex + 1) % count);
  }

  void _moveHighlightUp() {
    final count = _currentWord?.suggestions.length ?? 0;
    if (count == 0) return;
    setState(() => _highlightedIndex = (_highlightedIndex - 1 + count) % count);
  }

  void _acceptHighlightedSuggestion() {
    final word = _currentWord;
    if (word == null || word.suggestions.isEmpty) return;
    _applySuggestion(word.suggestions[_highlightedIndex]);
  }

  void _dismissSuggestions() {
    setState(() => _currentWord = null);
  }

  void _applySuggestion(_Suggestion suggestion) {
    final word = _currentWord;
    if (word == null) return;

    final text = _controller.text;
    final newText = text.replaceRange(word.start, word.end, suggestion.insertText);
    final newCursor = word.start + suggestion.insertText.length - suggestion.cursorOffsetFromEnd;

    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
    widget.onChanged?.call(newText);

    setState(() => _currentWord = null);

    if (!_focusNode.hasFocus) {
      _focusNode.requestFocus();
    }
  }

  void _showError(String message) {
    _errorTimer?.cancel();
    setState(() => _errorMessage = message);
    _errorTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _errorMessage = null);
    });
  }

  static String _diffInserted(String oldText, String newText) {
    var prefix = 0;
    final minLen = oldText.length < newText.length ? oldText.length : newText.length;
    while (prefix < minLen && oldText[prefix] == newText[prefix]) {
      prefix++;
    }
    var oldEnd = oldText.length, newEnd = newText.length;
    while (oldEnd > prefix && newEnd > prefix && oldText[oldEnd - 1] == newText[newEnd - 1]) {
      oldEnd--;
      newEnd--;
    }
    return newText.substring(prefix, newEnd);
  }

  String _explainRejection(String oldText, String attemptedText) {
    final inserted = _diffInserted(oldText, attemptedText);

    if (inserted.isEmpty) {
      return 'This deletion would leave the expression invalid.';
    }

    for (final ch in inserted.split('')) {
      if (!_allowedCharRegex.hasMatch(ch)) {
        return 'Character "$ch" is not allowed in an equation.';
      }
    }

    var i = 0;
    while (i < oldText.length && i < attemptedText.length && oldText[i] == attemptedText[i]) {
      i++;
    }
    var wordStart = i;
    while (wordStart > 0 && _wordCharRegex.hasMatch(oldText[wordStart - 1])) {
      wordStart--;
    }
    final wordSoFar = oldText.substring(wordStart, i);
    if (wordSoFar.isNotEmpty) {
      for (final s in _knownTokens) {
        if (s.insertText.startsWith(wordSoFar) &&
            s.insertText.length > wordSoFar.length &&
            !s.insertText.startsWith(wordSoFar + inserted)) {
          return 'You typed "$wordSoFar" - did you mean "${s.insertText}"?';
        }
      }
    }

    return 'Adding "$inserted" here would make the expression invalid.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final word = _currentWord;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CallbackShortcuts(
          bindings: _buildShortcutBindings(),
          child: TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: widget.decoration,
            validator: widget.validator,
            onChanged: widget.onChanged,
            keyboardType: widget.keyboardType,
            obscureText: widget.obscureText,
            maxLines: widget.maxLines,
            inputFormatters: [
              TextInputFormatter.withFunction((oldValue, newValue) {
                final text = newValue.text;
                if (text.isEmpty || _equationRegex.hasMatch(text)) {
                  return newValue;
                }
                _showError(_explainRejection(oldValue.text, text));
                return oldValue;
              }),
            ],
          ),
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
            child: Text(
              _errorMessage!,
              style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
            ),
          ),
        if (word != null && word.suggestions.isNotEmpty)
          TextFieldTapRegion(
            child: Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: theme.dividerColor),
                boxShadow: const [
                  BoxShadow(blurRadius: 6, offset: Offset(0, 2), color: Color(0x33000000)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(word.suggestions.length, (index) {
                  final suggestion = word.suggestions[index];
                  final isHighlighted = index == _highlightedIndex;
                  return InkWell(
                    canRequestFocus: false,
                    onTap: () => _applySuggestion(suggestion),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      color: isHighlighted ? theme.colorScheme.primary.withOpacity(0.12) : null,
                      child: Text(
                        suggestion.insertText,
                        style: TextStyle(
                          fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
      ],
    );
  }
}

class ConstantPreset {
  const ConstantPreset({required this.label, required this.value, required this.javaCode});
 
  final String label;
  final String value;
  final String javaCode;
}
 
class Mk5nPresets {
  static const driveGearRatio = [
    ConstantPreset(label: 'Mk5n R1', value: '7.03', javaCode: 'Mk5nConstants.R1.driveGearRatio'),
    ConstantPreset(label: 'Mk5n R2', value: '6.03', javaCode: 'Mk5nConstants.R2.driveGearRatio'),
    ConstantPreset(label: 'Mk5n R3', value: '5.72', javaCode: 'Mk5nConstants.R3.driveGearRatio'),
  ];
 
  static const metersFrom360Degs = [
    ConstantPreset(label: 'Mk5n R1', value: '0.16', javaCode: 'Mk5nConstants.R1.metersFrom360Degs'),
    ConstantPreset(label: 'Mk5n R2', value: '0.19', javaCode: 'Mk5nConstants.R2.metersFrom360Degs'),
    ConstantPreset(label: 'Mk5n R3', value: '0.2', javaCode: 'Mk5nConstants.R3.metersFrom360Degs'),
  ];
 
  static const steerGearRatio = [
    ConstantPreset(label: 'Mk5n', value: '287.0 / 11.0', javaCode: 'Mk5nConstants.STEER_GEAR_RATIO'),
  ];
 
  static const wheelDiameter = [
    ConstantPreset(label: 'Mk5n', value: '4 * 0.0254', javaCode: 'Mk5nConstants.WHEEL_DIAMETER'),
  ];
}
 
class PresetNumberField extends StatelessWidget {
  const PresetNumberField({
    super.key,
    required this.label,
    required this.presets,
    required this.number,
    required this.constant,
    required this.onChanged,
  });
 
  final String label;
  final List<ConstantPreset> presets;
  final String number;
  final String? constant;
  final void Function(String number, String? constant) onChanged;
 
  ConstantPreset? get _selected {
    for (final preset in presets) {
      if (preset.javaCode == constant) return preset;
    }
    return null;
  }
 
  @override
  Widget build(BuildContext context) {
    final selected = _selected;
 
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            helperText: selected == null ? null : 'Generated Code: ${selected.javaCode}',
            helperStyle: const TextStyle(color: Colors.blueAccent),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ConstantPreset?>(
              value: selected,
              isDense: true,
              isExpanded: true,
              items: [
                const DropdownMenuItem<ConstantPreset?>(value: null, child: Text('Custom number')),
                for (final preset in presets)
                  DropdownMenuItem<ConstantPreset?>(
                    value: preset,
                    child: Text('${preset.label} (${preset.value})'),
                  ),
              ],
              onChanged: (preset) => onChanged(preset?.value ?? number, preset?.javaCode),
            ),
          ),
        ),
        if (selected == null) ...[
          const SizedBox(height: 8),
          DoubleTextFormField(
            initialValue: number,
            decoration: const InputDecoration(labelText: 'Number', border: OutlineInputBorder()),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              if (value.isNotEmpty) onChanged(value, null);
            },
          ),
        ],
      ],
    );
  }
}

// ==========================================
// MAIN APP
// ==========================================

class MechanismGeneratorApp extends StatelessWidget {
  const MechanismGeneratorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demacia 5635 Mechanism Generator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ==========================================
// CUSTOM WIDGETS
// ==========================================

class AutoCheckField extends StatefulWidget {
  final String label;
  final String initialValue;
  final String defaultValue;
  final bool? initialUse;
  final bool initialTodo;
  final Function(String) onChanged;
  final Function(bool)? onUseChanged;
  final Function(bool) onTodoChanged;

  const AutoCheckField({
    Key? key,
    required this.label,
    required this.initialValue,
    required this.defaultValue,
    this.initialUse,
    required this.initialTodo,
    required this.onChanged,
    this.onUseChanged,
    required this.onTodoChanged,
  }) : super(key: key);

  @override
  State<AutoCheckField> createState() => _AutoCheckFieldState();
}

class _AutoCheckFieldState extends State<AutoCheckField> {
  late bool isChecked;
  late bool isTodo;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    isChecked = widget.initialUse ?? true;
    isTodo = widget.initialTodo;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          if (widget.initialUse != null)
            Checkbox(
              value: isChecked,
              onChanged: (val) {
                setState(() => isChecked = val ?? false);
                widget.onUseChanged?.call(isChecked);
              },
            ),
          IconButton(
            icon: Icon(
              isTodo ? Icons.flag : Icons.outlined_flag,
              color: isTodo ? Colors.orange : Colors.grey,
            ),
            tooltip: 'Mark as TODO',
            onPressed: () {
              setState(() => isTodo = !isTodo);
              widget.onTodoChanged(isTodo);
            },
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.only(right: 8.0),
          ),
          Expanded(
            child: DoubleTextFormField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: widget.label,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              onChanged: (val) {
                widget.onChanged(val);
                
                bool changedFromDefault = double.tryParse(val) != double.tryParse(widget.defaultValue);
                if (changedFromDefault && !isChecked) {
                  setState(() => isChecked = true);
                  widget.onUseChanged?.call(true);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// CODE GENERATOR
// ==========================================

class JavaCodeGenerator {
  static String capitalize(String s) {
    if (s.isEmpty) return '';
    List<String> words = s.split(RegExp(r'[\s_\-]+'));
    String cap = words.map((word) {
      if (word.isEmpty) return '';
      return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    }).join('');
    
    if (RegExp(r'^[0-9]').hasMatch(cap)) {
      cap = 'M$cap'; 
    }
    return cap;
  }
  
  static String constantize(String s) {
    if (s.isEmpty) return '';
    String replaced = s.replaceAll(RegExp(r'[\s\-]+'), '_');
    replaced = replaced.replaceAllMapped(
      RegExp(r'(?<=[a-z])([A-Z])(?=[a-zA-Z])'), 
      (Match m) => '_${m.group(1)}'
    );
    return replaced.toUpperCase();
  }
  
  static String _todo(bool isTodo) => isTodo ? ' // TODO' : '';

  static Map<String, String> generateMechanismFiles(MechanismModel mech) {
    Map<String, String> files = {};
    
    if (mech.name.trim().isEmpty) return files;

    String mechNameLower = capitalize(mech.name)[0].toLowerCase() + capitalize(mech.name).substring(1);
    String mechNameCap = capitalize(mech.name);
    
    for (int i = 0; i < mech.motors.length; i++) {
      String name = mech.motors[i].name;
      if (name.isEmpty) {
        mech.motors[i].name = 'Unnamed Motor ${i + 1}';
      }
      if (name == mech.name) {
        mech.motors[i].name += ' motor';
        var limit = mech.limits.where((l) => l.motorName == name).firstOrNull;
        if (limit != null) {
          limit.motorName += ' motor';
        }
        var isReady = mech.isReadies.where((l) => l.motorName == name).firstOrNull;
        if (isReady != null) {
          isReady.motorName += ' motor';
        }
        var powerCommand = mech.powerCommands.where((p) => p.motorName == name).firstOrNull;
        if (powerCommand != null) {
          powerCommand.motorName += ' motor';
        }
        var cmdCal = mech.calibrationCommands.where((c) => c.motorName == name).firstOrNull;
        if (cmdCal != null) {
          cmdCal.motorName += ' motor';
        }
        var autoCal = mech.autoCalibrations.where((c) => c.motorName == name).firstOrNull;
        if (autoCal != null) {
          autoCal.motorName += ' motor';
        }
        if (mech.settersControlModes.containsKey(name)) {
          mech.settersControlModes['$name motor'] = mech.settersControlModes.remove(name)!;
        }
        if (mech.defaultControlModes.containsKey(name)) {
          mech.defaultControlModes['$name motor'] = mech.defaultControlModes.remove(name)!;
        }
        for (var state in mech.states) {
          if (state.motorValues.containsKey(name)) {
            state.motorValues['$name motor'] = state.motorValues.remove(name)!;
          }
        }
      }
    }

    for (int i = 0; i < mech.sensors.length; i++) {
      if (mech.sensors[i].name.isEmpty) {
        mech.sensors[i].name = 'Unnamed Sensor ${i + 1}';
      }
    }

    files['$mechNameLower/${mechNameCap}Constants.java'] = _generateConstants(mech, mechNameCap, mechNameLower);
    
    files['$mechNameLower/subsystems/$mechNameCap.java'] = _generateSubsystem(mech, mechNameCap, mechNameLower);
    
    if (mech.useStates) {
      files['$mechNameLower/commands/${mechNameCap}Command.java'] = _generateDefaultCommand(mech, mechNameCap, mechNameLower);
    }

    for (var calibration in mech.calibrationCommands) {
      if (calibration.motorName == 'No Motors Available') continue;
      String motorNameCap = capitalize(calibration.motorName);
      String cmdName = '${motorNameCap}CalibrationCommand';
      files['$mechNameLower/commands/$cmdName.java'] = _generateCalibrationCommand(mech, calibration, mechNameCap, mechNameLower, cmdName);
    }

    return files;
  }

  static String _generateConstants(MechanismModel mech, String mechNameCap, String mechNameLower) {
    StringBuffer sb = StringBuffer();
    String mechConstName = '${constantize(mech.name)}_NAME';

    sb.writeln('package frc.robot.$mechNameLower;');
    sb.writeln('');
    
    if (mech.useStates) {
      sb.writeln('import frc.demacia.utils.mechanisms.StateBaseMechanism.MechanismState;');
      if (mech.statesType == 'dynamic states') {
        sb.writeln('import frc.robot.$mechNameLower.subsystems.$mechNameCap;');
      }
    }

    bool hasCanBus = mech.motors.any((m) => m.motorType == 'TalonFX') ||
                     mech.sensors.any((s) => s.sensorType == 'Cancoder' || s.sensorType == 'Pigeon');
    
    if (hasCanBus) {
      sb.writeln('import frc.demacia.utils.motors.BaseMotorConfig.Canbus;');
    }

    Set<String> motorTypes = mech.motors.map((m) => m.motorType).toSet();
    for (String mt in motorTypes) {
      sb.writeln('import frc.demacia.utils.motors.${mt}Config;');
    }

    Set<String> sensorTypes = mech.sensors.map((s) => s.sensorType).toSet();
    for (String st in sensorTypes) {
      sb.writeln('import frc.demacia.utils.sensors.${st.replaceAll(' ', '')}Config;');
    }

    sb.writeln('');
    sb.writeln('public class ${mechNameCap}Constants {');
    sb.writeln('    public static final String $mechConstName = "${mech.name.toLowerCase()}";');
    sb.writeln('');

    // Motors Constants
    for (var motor in mech.motors) {
      String mConst = constantize(motor.name);
      String mClass = '${capitalize(motor.name)}Constants';
      
      sb.writeln('    public static final class $mClass {');
      sb.writeln('        public static final String ${mConst}_NAME = "${motor.name}";');
      sb.writeln('        public static final int ${mConst}_ID = ${motor.id.isEmpty ? '0' : motor.id};${_todo(motor.todoId)}');
      
      bool isCanMotor = motor.motorType == 'TalonFX';
      if (isCanMotor) {
        sb.writeln('        public static final Canbus ${mConst}_CANBUS = Canbus.${motor.canBus};${_todo(motor.todoCanBus)}');
      }
      
      sb.writeln('        public static final boolean ${mConst}_BRAKE = ${motor.brakeMode};${_todo(motor.todoBrakeMode)}');
      sb.writeln('        public static final boolean ${mConst}_INVERT = ${motor.inverted};${_todo(motor.todoInverted)}');
      
      sb.writeln('        public static final double ${mConst}_MAX_CURRENT = ${motor.maxCurrent};${_todo(motor.todoMaxCurrent)}');
      if (motor.useMaxVolt) {
        sb.writeln('        public static final double ${mConst}_MAX_VOLTAGE = ${motor.maxVolt};${_todo(motor.todoMaxVolt)}');
      }
      if (motor.useRampUpTime) {
        sb.writeln('        public static final double ${mConst}_RAMP_UP_TIME = ${motor.rampUpTime};${_todo(motor.todoRampUpTime)}');
      }

      if (motor.useRadiansMotor) {
        sb.writeln('        public static final double ${mConst}_GEAR_RATIO = ${motor.gearRatio};${_todo(motor.todoGearRatio)}');
      }
      if (motor.useMeterMotor) {
        sb.writeln('        public static final double ${mConst}_GEAR_RATIO = ${motor.gearRatio};${_todo(motor.todoGearRatio)}');
        sb.writeln('        public static final double ${mConst}_DIAMETER = ${motor.diameter};${_todo(motor.todoDiameter)}');
      }

      // PID & Advanced Control Constants
      if (motor.usePIDFF) {
        sb.writeln('        public static final double ${mConst}_KP = ${motor.kP};${_todo(motor.todoPIDFF)}');
        sb.writeln('        public static final double ${mConst}_KI = ${motor.kI};${_todo(motor.todoPIDFF)}');
        sb.writeln('        public static final double ${mConst}_KD = ${motor.kD};${_todo(motor.todoPIDFF)}');
        sb.writeln('        public static final double ${mConst}_KS = ${motor.kS};${_todo(motor.todoPIDFF)}');
        sb.writeln('        public static final double ${mConst}_KV = ${motor.kV};${_todo(motor.todoPIDFF)}');
        sb.writeln('        public static final double ${mConst}_KA = ${motor.kA};${_todo(motor.todoPIDFF)}');
        sb.writeln('        public static final double ${mConst}_KG = ${motor.kG};${_todo(motor.todoPIDFF)}');
        sb.writeln('        public static final double ${mConst}_KV2 = ${motor.kV2};${_todo(motor.todoPIDFF)}');
        sb.writeln('        public static final double ${mConst}_KCOS = ${motor.kCos};${_todo(motor.todoPIDFF)}');
      }
      if (motor.useMotionMagic) {
        sb.writeln('        public static final double ${mConst}_MAX_VELOCITY = ${motor.maxVelocity};${_todo(motor.todoMotionMagic)}');
        sb.writeln('        public static final double ${mConst}_MAX_ACCELERATION = ${motor.maxAcceleration};${_todo(motor.todoMotionMagic)}');
        sb.writeln('        public static final double ${mConst}_MAX_JERK = ${motor.maxJerk};${_todo(motor.todoMotionMagic)}');
      }
      sb.writeln('        public static final double ${mConst}_HIGH_CURRENT_THRESHOLD = ${motor.highCurrentThreshold};${_todo(motor.todoStallDetection)}');
      sb.writeln('        public static final double ${mConst}_LOW_VELOCITY_THRESHOLD = ${motor.lowVelocityThreshold};${_todo(motor.todoStallDetection)}');
      sb.writeln('        public static final double ${mConst}_STALL_CONFIRM_SECONDS = ${motor.stallConfirmSeconds};${_todo(motor.todoStallDetection)}');
      if (motor.useStuckDurationSeconds) {
        sb.writeln('        public static final double ${mConst}_STUCK_DURATION_SECONDS = ${motor.stuckDurationSeconds};${_todo(motor.todoStallDetection)}');
      }

      sb.writeln('');
      
      String configArgs = isCanMotor ? '${mConst}_NAME, ${mConst}_ID, ${mConst}_CANBUS' : '${mConst}_NAME, ${mConst}_ID';
      sb.writeln('        public static final ${motor.motorType}Config ${mConst}_CONFIG = new ${motor.motorType}Config($configArgs)');
      sb.writeln('            .withBrake(${mConst}_BRAKE)');
      sb.write('            .withInvert(${mConst}_INVERT)');

      sb.write('\n            .withCurrent(${mConst}_MAX_CURRENT)');
      if (motor.useMaxVolt) {
        sb.write('\n            .withVolts(${mConst}_MAX_VOLTAGE)');
      }
      if (motor.useRampUpTime) {
        sb.write('\n            .withRampTime(${mConst}_RAMP_UP_TIME)');
      }

      if (motor.useRadiansMotor) {
        sb.write('\n            .withRadiansMotor(${mConst}_GEAR_RATIO)');
      }
      if (motor.useMeterMotor) {
        sb.write('\n            .withMeterMotor(${mConst}_GEAR_RATIO, ${mConst}_DIAMETER)');
      }
      
      if (motor.usePIDFF) {
        sb.write('\n            .withPID(${mConst}_KP, ${mConst}_KI, ${mConst}_KD, ${mConst}_KS, ${mConst}_KV, ${mConst}_KA, ${mConst}_KG, ${mConst}_KCOS, ${mConst}_KV2)');
      }
      if (motor.useMotionMagic) {
         sb.write('\n            .withMotionParam(${mConst}_MAX_VELOCITY, ${mConst}_MAX_ACCELERATION, ${mConst}_MAX_JERK)');
      }
      sb.write('\n            .withDetectStall(${mConst}_HIGH_CURRENT_THRESHOLD, ${mConst}_LOW_VELOCITY_THRESHOLD, ${mConst}_STALL_CONFIRM_SECONDS${(motor.useStuckDurationSeconds) ? ', ${mConst}_STUCK_DURATION_SECONDS' : ''})');
      sb.writeln(';');
      sb.writeln('');

      // Limits Constants
      var limit = mech.limits.where((l) => l.motorName == motor.name).firstOrNull;
      if (limit != null) {
        sb.writeln('        public static final double ${mConst}_MIN_LIMIT = ${limit.minLimit};${_todo(limit.todoMinLimit)}');
        sb.writeln('        public static final double ${mConst}_MAX_LIMIT = ${limit.maxLimit};${_todo(limit.todoMaxLimit)}');
      }

      var isReady = mech.isReadies.where((l) => l.motorName == motor.name).firstOrNull;
      if (isReady != null) {
        sb.writeln('        public static final double ${mConst}_ALLOWED_ERROR = ${isReady.allowedError};${_todo(isReady.todoAllowedError)}');
      }

      var cmdCal = mech.calibrationCommands.where((c) => c.motorName == motor.name).firstOrNull;
      var autoCal = mech.autoCalibrations.where((c) => c.motorName == motor.name).firstOrNull;
      
      if (cmdCal != null) {
        sb.writeln('        public static final double ${mConst}_CALIBRATION_POWER = ${cmdCal.power};${_todo(cmdCal.todoPower)}');
        sb.writeln('        public static final double ${mConst}_CMD_CALIBRATION_RESET_POS = ${cmdCal.resetPos};${_todo(cmdCal.todoResetPos)}');
        if (cmdCal.useStartDelay) {
            sb.writeln('        public static final double ${mConst}_START_POWER = ${cmdCal.startPower};${_todo(cmdCal.todoStartPower)}');
            sb.writeln('        public static final double ${mConst}_START_DELAY_SEC = ${cmdCal.startDelaySec};${_todo(cmdCal.todoStartDelay)}');
        }
      }
      if (autoCal != null) {
        sb.writeln('        public static final double ${mConst}_AUTO_CALIBRATION_RESET_POS = ${autoCal.autoResetPos};${_todo(autoCal.todoResetPos)}');
      }
      
      sb.writeln('    }');
      sb.writeln('');
    }

    // Sensors Constants
    for (var sensor in mech.sensors) {
      String sBaseName = '${sensor.name} ${sensor.sensorType}';
      String sConst = constantize(sBaseName);
      String sClass = '${capitalize(sBaseName)}Constants';
      
      sb.writeln('    public static final class $sClass {');
      sb.writeln('        public static final String ${sConst}_NAME = "$sBaseName";');
      
      bool isCanSensor = sensor.sensorType == 'Cancoder' || sensor.sensorType == 'Pigeon';
      bool isColorSensor = sensor.sensorType == 'Color Sensor';
      
      if (!isColorSensor) {
        sb.writeln('        public static final int ${sConst}_ID = ${sensor.idOrPort.isEmpty ? '0' : sensor.idOrPort};${_todo(sensor.todoId)}');
      }
      
      if (isCanSensor) {
        sb.writeln('        public static final Canbus ${sConst}_CANBUS = Canbus.${sensor.canBus};${_todo(sensor.todoCanBus)}');
      }
      
      if (sensor.sensorType == 'Ultra Sonic Sensor') {
        sb.writeln('        public static final int ${sConst}_PING_CHANNEL = ${sensor.pingChannel.isEmpty ? '0' : sensor.pingChannel};${_todo(sensor.todoPingChannel)}');
      }
      
      bool hasInvert = sensor.sensorType != 'Color Sensor' && sensor.sensorType != 'Optical Sensor'&& sensor.sensorType != 'Ultra Sonic Sensor';
      if (hasInvert) {
        sb.writeln('        public static final boolean ${sConst}_INVERT = ${sensor.inverted};${_todo(sensor.todoInverted)}');
      }
      
      bool hasOffset = sensor.sensorType == 'Cancoder' || sensor.sensorType == 'Analog Encoder' || sensor.sensorType == 'Digital Encoder';
      if (hasOffset && sensor.useOffset) {
        sb.writeln('        public static final double ${sConst}_OFFSET = ${sensor.offset};${_todo(sensor.todoOffset)}');
      }
      
      bool hasRange = sensor.sensorType == 'Analog Encoder' || sensor.sensorType == 'Digital Encoder';
      if (hasRange) {
        if (sensor.useFullRange) sb.writeln('        public static final double ${sConst}_FULL_RANGE = ${sensor.fullRange};${_todo(sensor.todoFullRange)}');
        if (sensor.useMinRange) sb.writeln('        public static final double ${sConst}_MIN_RANGE = ${sensor.minRange};${_todo(sensor.todoMinRange)}');
        if (sensor.useMaxRange) sb.writeln('        public static final double ${sConst}_MAX_RANGE = ${sensor.maxRange};${_todo(sensor.todoMaxRange)}');
      }
      
      if (sensor.sensorType == 'Digital Encoder' && sensor.useFrequency) {
        sb.writeln('        public static final double ${sConst}_FREQUENCY = ${sensor.frequency};${_todo(sensor.todoFrequency)}');
      }
      
      if (sensor.sensorType == 'Pigeon') {
        if (sensor.useOffsets) {
          sb.writeln('        public static final double ${sConst}_PITCH_OFFSET = ${sensor.pitchOffset};${_todo(sensor.todoOffsets)}');
          sb.writeln('        public static final double ${sConst}_ROLL_OFFSET = ${sensor.rollOffset};${_todo(sensor.todoOffsets)}');
          sb.writeln('        public static final double ${sConst}_YAW_OFFSET = ${sensor.yawOffset};${_todo(sensor.todoOffsets)}');
        }
        if (sensor.useScalars) {
          sb.writeln('        public static final double ${sConst}_X_SCALAR = ${sensor.xScalar};${_todo(sensor.todoScalars)}');
          sb.writeln('        public static final double ${sConst}_Y_SCALAR = ${sensor.yScalar};${_todo(sensor.todoScalars)}');
          sb.writeln('        public static final double ${sConst}_Z_SCALAR = ${sensor.zScalar};${_todo(sensor.todoScalars)}');
        }
        sb.writeln('        public static final boolean ${sConst}_COMPASS = ${sensor.compass};${_todo(sensor.todoCompass)}');
        sb.writeln('        public static final boolean ${sConst}_TEMP_COMP = ${sensor.tempCompensation};${_todo(sensor.todoTempComp)}');
        sb.writeln('        public static final boolean ${sConst}_NO_MOTION_CALIBRATION = ${sensor.noMotionCalibration};${_todo(sensor.todoNoMotionCal)}');
      }
      
      // Construct configArgs correctly based on constructor definitions
      String configArgs;
      if (isCanSensor) {
        configArgs = '${sConst}_NAME, ${sConst}_ID, ${sConst}_CANBUS';
      } else if (sensor.sensorType == 'Color Sensor') {
        configArgs = '${sConst}_NAME';
      } else if (sensor.sensorType == 'Optical Sensor') {
        configArgs = '${sConst}_NAME, ${sConst}_ID';
      } else if (sensor.sensorType == 'Ultra Sonic Sensor') {
        configArgs = '${sConst}_NAME, ${sConst}_ID, ${sConst}_PING_CHANNEL';
      } else {
        configArgs = '${sConst}_NAME,${sConst}_ID';
      }
      
      sb.write('        public static final ${sensor.sensorType.replaceAll(' ', '')}Config ${sConst}_CONFIG = new ${sensor.sensorType.replaceAll(' ', '')}Config($configArgs)');
      
      if (hasInvert) {
        sb.write('\n            .withInvert(${sConst}_INVERT)');
      }
      
      if (hasOffset && sensor.useOffset) {
        sb.write('\n            .withOffset(${sConst}_OFFSET)');
      }
      
      if (hasRange) {
        if (sensor.useFullRange) {
          if (sensor.sensorType == 'Analog Encoder') sb.write('\n            .withFullRange(${sConst}_FULL_RANGE)');
          if (sensor.sensorType == 'DigitalEncoder') sb.write('\n            .withScalar(${sConst}_FULL_RANGE)');
        }
        if (sensor.useMinRange && sensor.useMaxRange) {
          sb.write('\n            .withRange(${sConst}_MIN_RANGE, ${sConst}_MAX_RANGE)');
        } else if (sensor.useMinRange) {
          sb.write('\n            .withMinRange(${sConst}_MIN_RANGE)');
        } else if (sensor.useMaxRange) {
          sb.write('\n            .withMaxRange(${sConst}_MAX_RANGE)');
        }
      }
      
      if (sensor.sensorType == 'Digital Encoder' && sensor.useFrequency) {
        sb.write('\n            .withFrequency(${sConst}_FREQUENCY)');
      }
      
      if (sensor.sensorType == 'Pigeon') {
        if (sensor.useOffsets) {
          sb.write('\n            .withPitchOffset(${sConst}_PITCH_OFFSET)');
          sb.write('\n            .withRollOffset(${sConst}_ROLL_OFFSET)');
          sb.write('\n            .withYawOffset(${sConst}_YAW_OFFSET)');
        }
        if (sensor.useScalars) {
          sb.write('\n            .withXScalar(${sConst}_X_SCALAR)');
          sb.write('\n            .withYScalar(${sConst}_Y_SCALAR)');
          sb.write('\n            .withZScalar(${sConst}_Z_SCALAR)');
        }
        sb.write('\n            .withCompass(${sConst}_COMPASS)');
        sb.write('\n            .withTemperatureCompensation(${sConst}_TEMP_COMP)');
        sb.write('\n            .withNoMotionCalibration(${sConst}_NO_MOTION_CALIBRATION)');
      }
      
      sb.writeln(';');
      sb.writeln('    }');
      sb.writeln('');
    }

    // States Enum
    if (mech.useStates) {
      sb.writeln('    public static enum ${mechNameCap}States implements MechanismState {');
      
      if (mech.states.isEmpty) {
        sb.writeln('        ;');
      }
      for (int i = 0; i < mech.states.length; i++) {
        var state = mech.states[i];
        String stateName = constantize(state.name.isEmpty ? 'STATE_${i + 1}' : state.name);
        
        if (mech.statesType == 'fixed states') {
          List<String> values = [];
          for (var motor in mech.motors) {
            values.add(state.motorValues[motor.name]?.toString() ?? '0.0');
          }
          sb.write('        $stateName(${values.join(', ')})');
        } else {
          sb.write('        $stateName');
        }
        sb.writeln(i == mech.states.length - 1 ? ';${_todo(state.todoMotorValues)}' : ',${_todo(state.todoMotorValues)}');
      }

      sb.writeln('');
      if (mech.statesType == 'fixed states') {
        sb.writeln('        private final double[] values;');
        List<String> params = [];
        List<String> argNames = [];
        for (var motor in mech.motors) {
          String? defaultMode = mech.defaultControlModes[motor.name];
          String suffix;
          if (defaultMode == null || defaultMode.isEmpty) {
            suffix = 'Value';
          } else {
            String mode = defaultMode;
            if (mode == 'DUTYCYCLE') {
              mode = 'POWER';
            } else if (mode == 'MAGIC_MOTION' || mode == 'POSITION_VOLTAGE') {
              mode = 'POSITION';
            }
            suffix = mode
                .split(RegExp(r'[\s_\-]+'))
                .where((part) => part.isNotEmpty)
                .map((part) => capitalize(part.toLowerCase()))
                .join();
          }
          String motorCamel = capitalize(motor.name);
          if (motorCamel.isNotEmpty) {
            motorCamel = motorCamel[0].toLowerCase() + motorCamel.substring(1);
          }
          String paramName = '$motorCamel$suffix';
          params.add('double $paramName');
          argNames.add(paramName);
        }
        sb.writeln('        private ${mechNameCap}States(${params.join(', ')}) { this.values = new double[] {${argNames.join(', ')}}; }');
        sb.writeln('        @Override public double[] getValues() { return values; }');
      } else {
        sb.writeln('        @Override public double[] getValues() {');
        sb.writeln('            return ${mechNameCap}.getInstance().get${mechNameCap}Values();');
        sb.writeln('        }');
      }
      sb.writeln('    }');
    }
    
    sb.writeln('}');
    return sb.toString();
  }

  static String _generateSubsystem(MechanismModel mech, String mechNameCap, String mechNameLower) {
    StringBuffer sb = StringBuffer();
    String mechConstName = '${constantize(mech.name)}_NAME';

    sb.writeln('package frc.robot.$mechNameLower.subsystems;');
    sb.writeln('');
    
    if (mech.useStates) {
      sb.writeln('import frc.demacia.utils.mechanisms.StateBaseMechanism;');
    } else {
      sb.writeln('import frc.demacia.utils.mechanisms.BaseMechanism;');
    }
    
    sb.writeln('import frc.demacia.utils.motors.MotorInterface;');
    sb.writeln('import frc.demacia.utils.sensors.SensorInterface;');
    
    Set<String> motorTypes = mech.motors.map((m) => m.motorType).toSet();
    for (String mt in motorTypes) {
      sb.writeln('import frc.demacia.utils.motors.${mt}Motor;');
    }
    
    Set<String> sensorTypes = mech.sensors.map((s) => s.sensorType).toSet();
    for (String st in sensorTypes) {
      sb.writeln('import frc.demacia.utils.sensors.${st.replaceAll(' ', '')};');
    }
    
    if (mech.powerCommands.isNotEmpty) {
      sb.writeln('import frc.robot.RobotContainer;');
    }

    sb.writeln('import static frc.robot.$mechNameLower.${mechNameCap}Constants.*;');

    if (mech.calibrationCommands.isNotEmpty) {
      sb.writeln('import edu.wpi.first.wpilibj.smartdashboard.SmartDashboard;');
      for (var cal in mech.calibrationCommands) {
        if (cal.motorName == 'No Motors Available') continue;
        sb.writeln('import frc.robot.$mechNameLower.commands.${capitalize(cal.motorName)}CalibrationCommand;');
      }
    }
    
    for (var motor in mech.motors) {
      String mClass = '${capitalize(motor.name)}Constants';
      sb.writeln('import static frc.robot.$mechNameLower.${mechNameCap}Constants.$mClass.*;');
    }
    for (var sensor in mech.sensors) {
      String sBaseName = '${sensor.name} ${sensor.sensorType}';
      String sClass = '${capitalize(sBaseName)}Constants';
      sb.writeln('import static frc.robot.$mechNameLower.${mechNameCap}Constants.$sClass.*;');
    }
    
    sb.writeln('');
    
    String parentClass = mech.useStates ? 'StateBaseMechanism' : 'BaseMechanism';
    
    sb.writeln('public class $mechNameCap extends $parentClass${mech.useStates ? '<${mechNameCap}States>' : ''} {');
    sb.writeln('    private static $mechNameCap instance;');
    sb.writeln('');
    sb.writeln('    private $mechNameCap() {');
    sb.writeln('        super($mechConstName, ');
    
    sb.writeln('        new MotorInterface[] {');
    for (var motor in mech.motors) {
      String mConst = constantize(motor.name);
      sb.writeln('            new ${motor.motorType}Motor(${mConst}_CONFIG),');
    }
    sb.writeln('        }, ');

    sb.writeln('        new SensorInterface[] {');
    if (mech.sensors.isNotEmpty) {
      for (var sensor in mech.sensors) {
        String sBaseName = '${sensor.name} ${sensor.sensorType}';
        String sConst = constantize(sBaseName);
        sb.writeln('            new ${sensor.sensorType.replaceAll(' ', '')}(${sConst}_CONFIG),');
      }
    }
    sb.writeln('        });');

    sb.writeln('');
    
    for (var limit in mech.limits) {
      if (limit.motorName == 'No Motors Available') continue;
      String mConst = constantize(limit.motorName);
      sb.writeln('        addLimit(${mConst}_NAME, ${mConst}_MIN_LIMIT, ${mConst}_MAX_LIMIT);');
    }

    for (var pc in mech.powerCommands) {
      if (pc.motorName == 'No Motors Available') continue;
      String mConst = constantize(pc.motorName);
      String supplierLogic = '0.0';
      switch (pc.supplier) {
        case 'Controller rightX': supplierLogic = 'RobotContainer.controller.getRightX()'; break;
        case 'Controller rightY': supplierLogic = 'RobotContainer.controller.getRightY()'; break;
        case 'Controller leftX': supplierLogic = 'RobotContainer.controller.getLeftX()'; break;
        case 'Controller leftY': supplierLogic = 'RobotContainer.controller.getLeftY()'; break;
      }
      sb.writeln('        withPowerCommand(${mConst}_NAME, () -> $supplierLogic);');
    }

    for (var autoCal in mech.autoCalibrations) {
      if (autoCal.motorName == 'No Motors Available') continue;
      String mConst = constantize(autoCal.motorName);
      String motorNameCap = capitalize(autoCal.motorName);

      bool reuseCmdMethod = false;
      var cmdCal = mech.calibrationCommands.where((c) => c.motorName == autoCal.motorName).firstOrNull;
      if (cmdCal != null && cmdCal.atResetPosMethod == autoCal.atResetPosMethod && cmdCal.sensorName == autoCal.sensorName) {
        reuseCmdMethod = true;
      }

      String methodName = reuseCmdMethod ? 'at${motorNameCap}ResetPos' : 'at${motorNameCap}AutoResetPos';

      sb.writeln('        withAutoCalibration(${mConst}_NAME, this::$methodName, ${mConst}_AUTO_CALIBRATION_RESET_POS);');
    }

    if (!mech.isReadies.isEmpty()) {
      sb.writeln('        //to initiolize the is ready so we can see it write in elastic without using any command');
    }
    for (final ready in mech.isReadies) {
      if (ready.motorName == 'No Motors Available') continue;

      sb.writeln('        is${capitalize(ready.motorName)}Ready();');
    }

    for (var cal in mech.calibrationCommands) {
      if (cal.motorName == 'No Motors Available') continue;
      String mConst = constantize(cal.motorName);
      String mechNameConst = constantize(mech.name);
      sb.writeln('        SmartDashboard.putData(${mechNameConst}_NAME + "/" + ${mConst}_NAME + " Calibration Command", new ${capitalize(cal.motorName)}CalibrationCommand(this));');
    }

    sb.writeln('    }');
    sb.writeln('');

    sb.writeln('    public static $mechNameCap getInstance() {');
    sb.writeln('        if (instance == null) {');
    sb.writeln('            instance = new $mechNameCap();');
    sb.writeln('        }');
    sb.writeln('        return instance;');
    sb.writeln('    }');
    sb.writeln('');

    for (var motor in mech.motors) {
      String mConst = constantize(motor.name);
      String motorNameCap = capitalize(motor.name);
      List<String> modes = mech.settersControlModes[motor.name] ?? ['DUTYCYCLE'];

      bool hasPositionGetter = false;
      for (var mode in modes) {
        if (mode == 'DUTYCYCLE') {
          mode = 'POWER';
        }

        if (mode == 'MAGIC_MOTION') {
          mode = 'MOTION';
        }
        String modeCap = capitalize(mode.toLowerCase());

        sb.writeln('    public void set${motorNameCap}${modeCap}(double ${mode.toLowerCase()}) {');
        sb.writeln('        set${modeCap}(${mConst}_NAME, ${mode.toLowerCase()});');
        sb.writeln('    }');
        sb.writeln('');

        if (mode == 'POWER') {
          continue;
        }
        if (mode == 'POSITION_VOLTAGE' || mode == 'MOTION') {
          if (hasPositionGetter) {
            continue;
          }
          modeCap = 'Position';
          hasPositionGetter = true;
        }
        sb.writeln('    public double get${motorNameCap}${modeCap}() {');
        sb.writeln('        return getMotor(${mConst}_NAME).getCurrent${modeCap}();');
        sb.writeln('    }');
        sb.writeln('');
      }
    }

    String isMechReady = '';
    for (var isReady in mech.isReadies) {
      if (isReady.motorName == 'No Motors Available') continue;
      String mConst = constantize(isReady.motorName);
      String motorNameCap = capitalize(isReady.motorName);
      sb.writeln('    public boolean is${motorNameCap}Ready() {');
      sb.writeln('        return isReady(${mConst}_NAME, ${mConst}_ALLOWED_ERROR);');
      sb.writeln('    }');
      if (isMechReady.isNotEmpty) {
        isMechReady += ' && ';
      }
      isMechReady += 'is${motorNameCap}Ready()';
    }

    if (isMechReady.isNotEmpty) {
      sb.writeln('    public boolean is${mechNameCap}Ready() {');
      sb.writeln('        return $isMechReady;');
      sb.writeln('    }');
      sb.writeln('');
    }

    for (var motor in mech.motors) {
      String mConst = constantize(motor.name);
      String motorNameCap = capitalize(motor.name);
      sb.writeln('    public boolean isStuck${motorNameCap}() {');
      sb.writeln('        return getMotor(${mConst}_NAME).isStuck();');
      sb.writeln('    }');
    }
    
    if (mech.useStates && mech.statesType == 'dynamic states') {
      sb.writeln('    public double[] get${mechNameCap}Values() {');
      sb.writeln('        switch ((${mechNameCap}States) state) {');
      for (var state in mech.states) {
        String sName = constantize(state.name.isEmpty ? 'STATE' : state.name);
        sb.writeln('            case $sName:');
        sb.writeln('                break;');
      }
      sb.writeln('            default:');
      sb.writeln('                break;');
      sb.writeln('        }');
      sb.writeln('        ');
      sb.writeln('        return new double[] {}; // TODO: Unimplemented method \'get${mechNameCap}Values\'');
      sb.writeln('    }');
      sb.writeln('');
    }

    

    for (var sensor in mech.sensors) {
      if (sensor.name.isEmpty) continue;
      String sNameCap = capitalize(sensor.name);
      String sBaseName = '${sensor.name} ${sensor.sensorType}';
      String sConst = constantize(sBaseName);
      String sClass = sensor.sensorType.replaceAll(' ', '');

      if (sensor.sensorType == 'Limit Switch') {
        sb.writeln('    public boolean get${sNameCap}() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).get();');
        sb.writeln('    }');
        sb.writeln('');
      } else if (sensor.sensorType == 'Pigeon') {
        sb.writeln('    public double get${sNameCap}Yaw() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).getCurrentYaw();');
        sb.writeln('    }');
        sb.writeln('');
        sb.writeln('    public double get${sNameCap}Pitch() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).getCurrentPitch();');
        sb.writeln('    }');
        sb.writeln('');
        sb.writeln('    public double get${sNameCap}Roll() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).getCurrentRoll();');
        sb.writeln('    }');
        sb.writeln('');
      } else if (sensor.sensorType == 'Ultra Sonic Sensor') {
        sb.writeln('    public double get${sNameCap}Distance() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).get();');
        sb.writeln('    }');
        sb.writeln('');
      } else if (sensor.sensorType == 'Optical Sensor') {
        sb.writeln('    public double get${sNameCap}Voltage() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).get();');
        sb.writeln('    }');
        sb.writeln('');
      } else if (sensor.sensorType == 'Color Sensor') {
        sb.writeln('    public edu.wpi.first.wpilibj.util.Color get${sNameCap}Color() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).get();');
        sb.writeln('    }');
        sb.writeln('');
        sb.writeln('    public String get${sNameCap}MatchedColor() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).getMatchedColorName();');
        sb.writeln('    }');
        sb.writeln('');
        sb.writeln('    public int get${sNameCap}Proximity() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).getProximity();');
        sb.writeln('    }');
        sb.writeln('');
      } else {
        sb.writeln('    public double get${sNameCap}() {');
        sb.writeln('        return (($sClass) getSensor(${sConst}_NAME)).get();');
        sb.writeln('    }');
        sb.writeln('');
      }
    }

    void writeConditionMethod(String methodName, String methodType, String sensorName) {
      sb.writeln('    public boolean $methodName() {');
      if (methodType == 'when sensor true') {
        var sensor = mech.sensors.where((s) => s.name == sensorName).firstOrNull;
        if (sensor != null) {
          sb.writeln('        return get${capitalize(sensor.name)}();');
        } else {
          sb.writeln('        return false; // TODO Sensor not found');
        }
      } else {
        sb.writeln('        return false; // TODO Unimplemented method \'$methodName()\'");');
      }
      sb.writeln('    }');
      sb.writeln('');
    }

    for (var cmdCal in mech.calibrationCommands) {
      if (cmdCal.motorName == 'No Motors Available') continue;
      String motorNameCap = capitalize(cmdCal.motorName);
      writeConditionMethod('at${motorNameCap}ResetPos', cmdCal.atResetPosMethod, cmdCal.sensorName);
    }

    for (var autoCal in mech.autoCalibrations) {
      if (autoCal.motorName == 'No Motors Available') continue;
      String motorNameCap = capitalize(autoCal.motorName);
      
      var cmdCal = mech.calibrationCommands.where((cmd) => cmd.motorName == autoCal.motorName).firstOrNull;
      bool isDifferent = true;
      
      if (cmdCal != null && cmdCal.atResetPosMethod == autoCal.atResetPosMethod && cmdCal.sensorName == autoCal.sensorName) {
        isDifferent = false;
      }

      if (isDifferent) {
        writeConditionMethod('at${motorNameCap}AutoResetPos', autoCal.atResetPosMethod, autoCal.sensorName);
      }
    }

    sb.writeln('}');
    return sb.toString();
  }

  static String _generateDefaultCommand(MechanismModel mech, String mechNameCap, String mechNameLower) {
    StringBuffer sb = StringBuffer();
    sb.writeln('package frc.robot.$mechNameLower.commands;');
    sb.writeln('');
    sb.writeln('import static frc.robot.$mechNameLower.${mechNameCap}Constants.*;');
    for (var motor in mech.motors) {
      String mClass = '${capitalize(motor.name)}Constants';
      sb.writeln('import static frc.robot.$mechNameLower.${mechNameCap}Constants.$mClass.*;');
    }
    sb.writeln('import frc.demacia.utils.mechanisms.DefaultCommand;');
    sb.writeln('import frc.demacia.utils.motors.MotorInterface.ControlMode;');
    sb.writeln('import frc.robot.$mechNameLower.subsystems.$mechNameCap;');
    sb.writeln('');
    sb.writeln('public class ${mechNameCap}Command extends DefaultCommand<${mechNameCap}States> {');
    sb.writeln('    private final $mechNameCap ${mechNameCap.toLowerCase()} = $mechNameCap.getInstance();');
    sb.writeln('    ');
    sb.writeln('    public ${mechNameCap}Command() {');
    sb.writeln('        super($mechNameCap.getInstance(), new ControlMode[] {');
    
    for (int i = 0; i < mech.motors.length; i++) {
      var motor = mech.motors[i];
      String mode = mech.defaultControlModes[motor.name] ?? 'DUTYCYCLE';
      sb.write('            ControlMode.$mode');
      if (i < mech.motors.length - 1) sb.write(',');
      sb.writeln('');
    }
    
    sb.writeln('        });');
    sb.writeln('    }');
    sb.writeln('');
    sb.writeln('    // Called every time the scheduler runs while the command is scheduled.');
    sb.writeln('    @Override');
    sb.writeln('    public void execute() {');
    sb.writeln('        //if state is testing or idle then getState() is null and DefaultCommand execute will handle it');
    sb.writeln('        if (${mechNameCap.toLowerCase()}.getState() == null) {');
    sb.writeln('            super.execute();');
    sb.writeln('            return;');
    sb.writeln('        }');
    sb.writeln('');

    if (mech.useStates && mech.states.isNotEmpty) {
      List<String> stateNames = [];
      for (int i = 0; i < mech.states.length; i++) {
        var state = mech.states[i];
        stateNames.add(constantize(state.name.isEmpty ? 'STATE_${i + 1}' : state.name));
      }
      String allStates = stateNames.join(', ');

      sb.writeln('        switch (${mechNameCap.toLowerCase()}.getState()) {');
      sb.writeln('            case $allStates:');
      
      for (var motor in mech.motors) {
        String motorNameCap = capitalize(motor.name);
        String mConst = constantize(motor.name);
        
        String mode = mech.defaultControlModes[motor.name] ?? 'DUTYCYCLE';
        String modeCap;
        
        if (mode == 'DUTYCYCLE') {
          mode = 'POWER';
        }
        if (mode == 'MAGIC_MOTION') {
          mode = 'MOTION';
        }
        modeCap = capitalize(mode.toLowerCase());
        
        sb.writeln('                ${mechNameCap.toLowerCase()}.set$motorNameCap$modeCap(${mechNameCap.toLowerCase()}.getValue(${mConst}_NAME));');
      }
      
      sb.writeln('                break;');
      sb.writeln('            default:');
      sb.writeln('                break;');
      sb.writeln('        }');
    } else {
      sb.writeln('        super.execute();');
    }
    sb.writeln('    }');
    sb.writeln('}');
    return sb.toString();
  }

  static String _generateCalibrationCommand(MechanismModel mech, CalibrationCmdConfig calib, String mechNameCap, String mechNameLower, String cmdName) {
    StringBuffer sb = StringBuffer();
    String motorNameCap = capitalize(calib.motorName);
    String mClass = '${motorNameCap}Constants';
    String mConst = constantize(calib.motorName);
    
    sb.writeln('package frc.robot.$mechNameLower.commands;');
    sb.writeln('');
    sb.writeln('import frc.demacia.utils.mechanisms.CalibrationCommand;');
    sb.writeln('import frc.robot.$mechNameLower.subsystems.$mechNameCap;');
    sb.writeln('import static frc.robot.$mechNameLower.${mechNameCap}Constants.$mClass.*;');
    sb.writeln('');
    sb.writeln('public class $cmdName extends CalibrationCommand {');
    sb.writeln('');
    sb.writeln('    public $cmdName($mechNameCap mechanism) {');
    sb.writeln('        super(');
    sb.writeln('            mechanism, ');
    sb.writeln('            ${mConst}_NAME, ');
    sb.writeln('            ${mConst}_CALIBRATION_POWER,');
    sb.writeln('            mechanism::at${motorNameCap}ResetPos, ');
    sb.writeln('            ${mConst}_CMD_CALIBRATION_RESET_POS ${calib.useStartDelay ? ',' : ''}');
    if (calib.useStartDelay) {
        sb.writeln('            ${mConst}_START_POWER,');
        sb.writeln('            ${mConst}_START_DELAY_SEC');
    }
    sb.writeln('        );');
    sb.writeln('    }');
    sb.writeln('}');
    return sb.toString();
  }

  static String generateChassisConstants(ChassisModel chassis, VisionModel vision) {
    StringBuffer sb = StringBuffer();
    
    String className = '${capitalize(chassis.name)}ChassisConstants';
    String constName = '${chassis.name} Chassis';

    sb.writeln('package frc.robot.chassis;');
    sb.writeln('');
    sb.writeln('import org.ejml.simple.SimpleMatrix;');
    sb.writeln('import edu.wpi.first.math.Matrix;');
    sb.writeln('import edu.wpi.first.math.numbers.N1;');
    sb.writeln('import edu.wpi.first.math.numbers.N3;');
    sb.writeln('import edu.wpi.first.math.geometry.Translation2d;');
    sb.writeln('import frc.demacia.utils.motors.TalonFXConfig;');
    sb.writeln('import frc.demacia.utils.chassis.ChassisConfig;');
    if (chassis.steerGearRatioConstant != null ||
        chassis.driveGearRatioConstant != null ||
        chassis.wheelDiameterConstant != null ||
        chassis.metersFrom360DegsConstant != null) {
      sb.writeln('import frc.demacia.utils.chassis.Mk5nConstants;');
    }
    sb.writeln('import frc.demacia.utils.chassis.SwerveModuleConfig;');
    sb.writeln('import frc.demacia.utils.motors.BaseMotorConfig.Canbus;');
    sb.writeln('import frc.demacia.utils.sensors.CancoderConfig;');
    sb.writeln('import frc.demacia.utils.sensors.PigeonConfig;');
    sb.writeln('import edu.wpi.first.math.geometry.Rotation3d;');
    sb.writeln('import edu.wpi.first.math.geometry.Transform3d;');
    sb.writeln('import edu.wpi.first.math.geometry.Translation3d;');
    sb.writeln('import frc.demacia.RobotPose.Vision.VisionConfig;');

    bool hasLimelight2d = false;
    bool hasLimelight3d = false;
    bool hasQuest = false;

    for (var Source in vision.sources) {
      if (Source.type == 'Limelight 2D') hasLimelight2d = true;
      if (Source.type == 'Limelight 3D') hasLimelight3d = true;
      if (Source.type == 'Quest') hasQuest = true;
    }

    if (hasLimelight2d) {
      sb.writeln('import frc.demacia.RobotPose.Vision.visionConfigs.LimelightTagCamera2dConfig;');
    }
    if (hasLimelight3d) {
      sb.writeln('import frc.demacia.RobotPose.Vision.visionConfigs.LimelightTagCamera3dConfig;');
    }
    if (hasQuest) {
      sb.writeln('import frc.demacia.RobotPose.Vision.visionConfigs.QuestConfig;');
    }
    sb.writeln('');
    sb.writeln('public class $className {');
    sb.writeln('  public static final String NAME = "$constName";');
    sb.writeln('');
    sb.writeln('  public static final int PIGEON_ID = ${int.tryParse(chassis.pigeonId) ?? 0};${_todo(chassis.todoPigeonId)}');
    sb.writeln('  public static final Canbus CAN_BUS = Canbus.${chassis.canBus};${_todo(chassis.todoCanBus)}');
    sb.writeln('  public static final Canbus PIGEON_CAN_BUS = Canbus.${chassis.pigeonCanBus};${_todo(chassis.todoPigeonCanBus)}');
    sb.writeln('  public static final double STEER_GEAR_RATIO = ${chassis.steerGearRatioConstant ?? chassis.steerGearRatio};${_todo(chassis.todoSteerGearRatio)}');
    sb.writeln('  public static final double DRIVE_GEAR_RATIO = ${chassis.driveGearRatioConstant ?? chassis.driveGearRatio};${_todo(chassis.todoDriveGearRatio)}');
    sb.writeln('  public static final double WHEEL_DIAMETER = ${chassis.wheelDiameterConstant ?? chassis.wheelDiameter};${_todo(chassis.todoWheelDiameter)}');
    sb.writeln('  public static final double METERS_FROM_360_DEGS = ${chassis.metersFrom360DegsConstant ?? chassis.metersFrom360Degs};${_todo(chassis.todoMetersFrom360Degs)}');
    sb.writeln('  public static final double MAX_DRIVE_VELOCITY = ${chassis.maxDriveVelocity};${_todo(chassis.todoMaxDriveVelocity)}');
    sb.writeln('  public static final double RAMP_TIME_STEER = ${chassis.rampTimeSteer};${_todo(chassis.todoRampTimeSteer)}');
    sb.writeln('');
    sb.writeln('  public static final double STEER_KP = ${chassis.steerKP};${_todo(chassis.todoSteerPIDFF)}');
    sb.writeln('  public static final double STEER_KI = ${chassis.steerKI};${_todo(chassis.todoSteerPIDFF)}');
    sb.writeln('  public static final double STEER_KD = ${chassis.steerKD};${_todo(chassis.todoSteerPIDFF)}');
    sb.writeln('  public static final double STEER_KS = ${chassis.steerKS};${_todo(chassis.todoSteerPIDFF)}');
    sb.writeln('  public static final double STEER_KV = ${chassis.steerKV};${_todo(chassis.todoSteerPIDFF)}');
    sb.writeln('  public static final double STEER_KA = ${chassis.steerKA};${_todo(chassis.todoSteerPIDFF)}');
    sb.writeln('');
    sb.writeln('  public static final double DRIVE_KP = ${chassis.driveKP};${_todo(chassis.todoDrivePIDFF)}');
    sb.writeln('  public static final double DRIVE_KI = ${chassis.driveKI};${_todo(chassis.todoDrivePIDFF)}');
    sb.writeln('  public static final double DRIVE_KD = ${chassis.driveKD};${_todo(chassis.todoDrivePIDFF)}');
    sb.writeln('  public static final double DRIVE_KS = ${chassis.driveKS};${_todo(chassis.todoDrivePIDFF)}');
    sb.writeln('  public static final double DRIVE_KV = ${chassis.driveKV};${_todo(chassis.todoDrivePIDFF)}');
    sb.writeln('  public static final double DRIVE_KA = ${chassis.driveKA};${_todo(chassis.todoDrivePIDFF)}');
    sb.writeln('');
    sb.writeln('  public static final Translation2d[] MODULE_LOCATIONS = {');
    sb.writeln('    new Translation2d(${chassis.flX}, ${chassis.flY}), //FRONT LEFT${_todo(chassis.todoLocations)}');
    sb.writeln('    new Translation2d(${chassis.frX}, ${chassis.frY}), //FRONT RIGHT${_todo(chassis.todoLocations)}');
    sb.writeln('    new Translation2d(${chassis.blX}, ${chassis.blY}), //BACK LEFT${_todo(chassis.todoLocations)}');
    sb.writeln('    new Translation2d(${chassis.brX}, ${chassis.brY}), //BACK RIGHT${_todo(chassis.todoLocations)}');
    sb.writeln('  };');
    sb.writeln('');
    sb.writeln('  public static final SwerveModuleConfig[] modules = swerveModules(');
    sb.writeln('      new double[] {');
    sb.writeln('        ${chassis.flOffset}, //FRONT LEFT${_todo(chassis.todoOffsets)}');
    sb.writeln('        ${chassis.frOffset}, //FRONT RIGHT${_todo(chassis.todoOffsets)}');
    sb.writeln('        ${chassis.blOffset}, //BACK LEFT${_todo(chassis.todoOffsets)}');
    sb.writeln('        ${chassis.brOffset} //BACK RIGHT${_todo(chassis.todoOffsets)}');
    sb.writeln('      });');
    sb.writeln('');
    sb.writeln('  public static final PigeonConfig PIGEON_CONFIG = new PigeonConfig(NAME + " pigeon", PIGEON_ID, PIGEON_CAN_BUS);');
    sb.writeln('');
    sb.writeln('  public static final ChassisConfig CHASSIS_CONFIG = new ChassisConfig(');
    sb.writeln('      NAME,');
    sb.writeln('      modules,');
    sb.writeln('      PIGEON_CONFIG);');
    sb.writeln('');
    sb.writeln('  public static final Matrix<N3, N1> STATE_STD = new Matrix<>(new SimpleMatrix(new double[] { 0.05, 0.05, 0 }));');
    sb.writeln('');
    sb.writeln('  public static final SwerveModuleConfig[] swerveModules(double[] offsets) {');
    sb.writeln('    SwerveModuleConfig[] ans = new SwerveModuleConfig[4];');
    sb.writeln('    for (int i = 0; i < 4; i++) {');
    sb.writeln('      String name = "Error";');
    sb.writeln('      switch (i) {');
    sb.writeln('        case 0: name = "Front Left"; break;');
    sb.writeln('        case 1: name = "Front Right"; break;');
    sb.writeln('        case 2: name = "Back Left"; break;');
    sb.writeln('        case 3: name = "Back Right"; break;');
    sb.writeln('      }');
    sb.writeln('');
    sb.writeln('      ans[i] = new SwerveModuleConfig(');
    sb.writeln('          name,');
    sb.writeln('          new TalonFXConfig(name + " Steer", i * 3 + 2, CAN_BUS)');
    sb.writeln('              .withPID(STEER_KP, STEER_KI, STEER_KD, STEER_KS, STEER_KV, STEER_KA, 0, 0, 0)');
    sb.writeln('              .withBrake(true)');
    sb.writeln('              .withInvert(false) //TODO');
    sb.writeln('              .withCurrent(40)');
    sb.writeln('              .withRadiansMotor(STEER_GEAR_RATIO)');
    sb.writeln('              .withRampTime(RAMP_TIME_STEER),');
    sb.writeln('          new TalonFXConfig(name + " Drive", i * 3 + 1, CAN_BUS)');
    sb.writeln('              .withPID(DRIVE_KP, DRIVE_KI, DRIVE_KD, DRIVE_KS, DRIVE_KV, DRIVE_KA, 0, 0, 0)');
    sb.writeln('              .withBrake(true)');
    sb.writeln('              .withInvert(false) //TODO');
    sb.writeln('              .withCurrent(40)');
    sb.writeln('              .withMeterMotor(DRIVE_GEAR_RATIO, WHEEL_DIAMETER),');
    sb.writeln('          new CancoderConfig(name + " Cancoder", i * 3 + 3, CAN_BUS)');
    sb.writeln('            .withInvert(false)) //TODO');
    sb.writeln('          .withPosion(MODULE_LOCATIONS[i])');
    sb.writeln('          .withSteerOffset(offsets[i])');
    sb.writeln('          .withMetersFrom360Degs(METERS_FROM_360_DEGS);');
    sb.writeln('    }');
    sb.writeln('    return ans;');
    sb.writeln('  }');
    sb.writeln('  public class VisionConstants {');

    for (var source in vision.sources) {
      String constName = constantize(source.name);

      String type = 'LimelightTagCamera3d';

      if (source.type == 'Limelight 2D') {
        type = 'LimelightTagCamera2d';
      }
      if (source.type == 'Limelight 3D') {
        type = 'LimelightTagCamera3d';
      }
      if (source.type == 'Quest') {
        type = 'Quest';
      }

      sb.writeln('      public static final String ${constName}_NAME = "${source.name}";');
      sb.writeln('      public static final Transform3d ${constName}_OFFSET = new Transform3d(');
      sb.writeln('          new Translation3d(${source.offsetX}, ${source.offsetY}, ${source.offsetZ}),${_todo(source.todoOffsets)}');
      sb.writeln('          new Rotation3d(${source.offsetRoll}, ${source.offsetPitch}, ${source.offsetYaw}));${_todo(source.todoOffsets)}');
      sb.writeln('      public static final Matrix<N3, N1> ${constName}_STD = new Matrix<>(new SimpleMatrix(new double[] { ${source.stdX}, ${source.stdY}, ${source.stdZ} }));${_todo(source.todoStd)}');
      sb.writeln('      public static final ${type}Config ${constName}_CONFIG = new ${type}Config(${constName}_NAME, ${constName}_OFFSET, ${constName}_STD);');
      sb.writeln('');
    }

    sb.writeln('      public static final VisionConfig visionConfig = new VisionConfig()');
    for (var source in vision.sources) {
      String constName = constantize(source.name);
    
      sb.writeln('          .addSource(${constName}_CONFIG)');
    }
    sb.writeln('          ;');
    sb.writeln('  }');
    sb.writeln('}');

    return sb.toString();
  }

  static String generateRobotContainer(RobotContainerModel robotContainer, ChassisModel chassis, List<MechanismModel> mechanisms) {
    StringBuffer sb = StringBuffer();

    sb.writeln('package frc.robot;');
    sb.writeln('');
    sb.writeln('import edu.wpi.first.util.sendable.Sendable;');
    sb.writeln('import edu.wpi.first.util.sendable.SendableBuilder;');
    sb.writeln('import edu.wpi.first.wpilibj.smartdashboard.SmartDashboard;');
    sb.writeln('import frc.demacia.utils.controller.CommandController;');
    sb.writeln('import frc.demacia.utils.controller.CommandController.ControllerType;');
    sb.writeln('import edu.wpi.first.wpilibj2.command.Command;');
    sb.writeln('import frc.demacia.RobotPose.RobotPose;');
    if (chassis.makeChassis || robotContainer.useAnotherChassis) {
      sb.writeln('import frc.demacia.utils.chassis.Chassis;');
      sb.writeln('import frc.demacia.utils.chassis.DriveCommand;');
      sb.writeln('import frc.robot.chassis.${robotContainer.useAnotherChassis ? robotContainer.anotherChassisClassName : '${capitalize(chassis.name)}ChassisConstants'};');
    }
    for (var mech in mechanisms) {
      sb.writeln('import frc.robot.${capitalize(mech.name)[0].toLowerCase() + capitalize(mech.name).substring(1)}.subsystems.${capitalize(mech.name)};');
      if (mech.useStates) {
        sb.writeln('import frc.robot.${capitalize(mech.name)[0].toLowerCase() + capitalize(mech.name).substring(1)}.commands.${capitalize(mech.name)}Command;');
      }
    }
    sb.writeln('');
    sb.writeln('/**');
    sb.writeln(' * This class is where the bulk of the robot should be declared. Since');
    sb.writeln(' * Command-based is a');
    sb.writeln(' * "declarative" paradigm, very little robot logic should actually be handled in');
    sb.writeln(' * the {@link Robot}');
    sb.writeln(' * periodic methods (other than the scheduler calls). Instead, the structure of');
    sb.writeln('* the robot (including');
    sb.writeln(' * subsystems, commands, and trigger mappings) should be declared here.');
    sb.writeln(' */');
    sb.writeln('public class RobotContainer implements Sendable {');
    sb.writeln('');
    sb.writeln('  public static CommandController controller = new CommandController(0, ControllerType.k${robotContainer.controllerType});');
    sb.writeln('');
    for (var mech in mechanisms) {
      sb.writeln('  private ${capitalize(mech.name)} ${capitalize(mech.name)[0].toLowerCase() + capitalize(mech.name).substring(1)};');
    }
    if (chassis.makeChassis || robotContainer.useAnotherChassis) {
      sb.writeln('  public static DriveCommand driveCommand;');
    }
    sb.writeln('');
    sb.writeln('  /**');
    sb.writeln('   * The container for the robot. Contains subsystems, OI devices, and commands.');
    sb.writeln('   */');
    sb.writeln('  public RobotContainer() {');
    sb.writeln('    SmartDashboard.putData("RC", this);');
    if (chassis.makeChassis || robotContainer.useAnotherChassis) {
      sb.writeln('    Chassis.initialize(${robotContainer.useAnotherChassis ? robotContainer.anotherChassisClassName : '${capitalize(chassis.name)}ChassisConstants'}.CHASSIS_CONFIG);');
      sb.writeln('    driveCommand = new DriveCommand(Chassis.getInstance(), controller);');
    }
    for (var mech in mechanisms) {
      sb.writeln('    ${capitalize(mech.name)[0].toLowerCase() + capitalize(mech.name).substring(1)} = ${capitalize(mech.name)}.getInstance();');
    }
    sb.writeln('');
    sb.writeln('    RobotPose.initialize(');
    sb.writeln('      ${robotContainer.useAnotherChassis ? robotContainer.anotherChassisClassName : '${capitalize(chassis.name)}ChassisConstants'}.STATE_STD, ');
    sb.writeln('      ${robotContainer.useAnotherChassis ? robotContainer.anotherChassisClassName : '${capitalize(chassis.name)}ChassisConstants'}.VisionConstants.visionConfig);');
    sb.writeln('');
    sb.writeln('    configureBindings();');
    sb.writeln('    setDefaultCommands();');
    sb.writeln('    setController();');
    sb.writeln('  }');
    sb.writeln('');
    sb.writeln('  private void configureBindings() {');
    sb.writeln('');
    sb.writeln('  }');
    sb.writeln('');
    sb.writeln('  private void setDefaultCommands() {');
    if (chassis.makeChassis || robotContainer.useAnotherChassis) {
      sb.writeln('    Chassis.getInstance().setDefaultCommand(driveCommand);');
    }
    for (var mech in mechanisms) {
      if (mech.useStates) {
        sb.writeln('    ${capitalize(mech.name)[0].toLowerCase() + capitalize(mech.name).substring(1)}.setDefaultCommand(new ${capitalize(mech.name)}Command());');
      }
    }
    sb.writeln('  }');
    sb.writeln('');
    sb.writeln('  private void setController() {');
    sb.writeln('');
    sb.writeln('  }');
    sb.writeln('');
    sb.writeln('  @Override');
    sb.writeln('  public void initSendable(SendableBuilder builder) {');
    sb.writeln('');
    sb.writeln('  }');
    sb.writeln('');
    sb.writeln('  /**');
    sb.writeln('   * Use this to pass the autonomous command to the main {@link Robot} class.');
    sb.writeln('   *');
    sb.writeln('   * @return the command to run in autonomous');
    sb.writeln('   */');
    sb.writeln('  public Command getAutonomousCommand() {');
    sb.writeln('    return null;');
    sb.writeln('  }');
    sb.write('}');

    return sb.toString();
  }
}