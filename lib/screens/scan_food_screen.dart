import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/food_scan_service.dart';
import '../theme/palette.dart';

enum _Stage { idle, analyzing, result }

class ScanFoodScreen extends StatefulWidget {
  const ScanFoodScreen({super.key});

  @override
  State<ScanFoodScreen> createState() => _ScanFoodScreenState();
}

class _ScanFoodScreenState extends State<ScanFoodScreen> {
  final _service = FoodScanService();
  final _picker = ImagePicker();
  final _searchCtrl = TextEditingController();

  _Stage _stage = _Stage.idle;
  File? _image;
  List<String> _labels = [];
  String? _selected;
  FoodNutrition? _food;
  double _grams = 100;
  String? _error;
  bool _lookingUp = false;

  double get _factor => _grams / 100;
  int get _kcal =>
      _food == null ? 0 : (_food!.kcalPer100g * _factor).round();

  @override
  void dispose() {
    _service.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ actions
  Future<void> _pick(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() {
      _image = File(picked.path);
      _labels = [];
      _error = null;
      _stage = _Stage.analyzing;
    });

    try {
      final outcome = await _service.detectFoods(_image!);
      if (!mounted) return;

      if (!outcome.looksLikeFood) {
        setState(() {
          _stage = _Stage.idle;
          _error = 'No food found in this photo. Keep the food in the '
              'middle of the frame and try again.';
        });
        return;
      }
      if (outcome.candidates.isEmpty) {
        setState(() {
          _stage = _Stage.idle;
          _error = 'That looks like food, but I can’t tell which one. '
              'Type its name below.';
        });
        return;
      }

      setState(() => _labels = outcome.candidates);
      final food = await _service.lookupAny(outcome.candidates);
      if (!mounted) return;

      if (food == null) {
        setState(() {
          _stage = _Stage.idle;
          _error = 'I couldn’t find calories for what I saw. '
              'Type the food name below.';
        });
        return;
      }
      setState(() {
        _food = food;
        _selected = food.query;
        _grams = 100;
        _stage = _Stage.result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _Stage.idle;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  /// Looks up calories. [fromResult] keeps the result page visible
  /// while a different suggestion is loading.
  Future<void> _lookup(String name,
      {bool fromResult = false, bool strict = false}) async {
    setState(() {
      _error = null;
      _selected = name;
      if (fromResult) {
        _lookingUp = true;
      } else {
        _stage = _Stage.analyzing;
      }
    });

    try {
      final food = await _service.lookup(name, strict: strict);
      if (!mounted) return;
      if (food == null) {
        setState(() {
          _lookingUp = false;
          _error = 'No calorie data found for “$name”.';
          _stage = _food == null ? _Stage.idle : _Stage.result;
        });
        return;
      }
      setState(() {
        _food = food;
        _grams = 100;
        _lookingUp = false;
        _stage = _Stage.result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _lookingUp = false;
        _error = e.toString().replaceFirst('Exception: ', '');
        _stage = _food == null ? _Stage.idle : _Stage.result;
      });
    }
  }

  void _search(String value) {
    final text = value.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    _image = _stage == _Stage.result ? _image : null;
    _lookup(text, fromResult: _stage == _Stage.result);
  }

  void _addToToday() {
    final food = _food;
    if (food == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final text = '${food.name} (${_grams.round()} g) · $_kcal kcal added';
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // -------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.background,
      appBar: AppBar(
        backgroundColor: Palette.background,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text('Scan food', style: Fonts.display(30)),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: switch (_stage) {
            _Stage.idle => _buildIdle(),
            _Stage.analyzing => _buildAnalyzing(),
            _Stage.result => _buildResult(),
          },
        ),
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: _searchCtrl,
      textInputAction: TextInputAction.search,
      onSubmitted: _search,
      style: Fonts.body(14, weight: FontWeight.w500),
      cursorColor: Palette.lime,
      decoration: InputDecoration(
        hintText: 'Or type a food, e.g. banana',
        hintStyle:
        Fonts.body(14, color: Palette.muted, weight: FontWeight.w500),
        prefixIcon: const Icon(Icons.search_rounded, color: Palette.muted),
        filled: true,
        fillColor: Palette.surface,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Palette.lime, width: 1.5),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- idle
  Widget _buildIdle() {
    return ListView(
      key: const ValueKey('idle'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        _PreviewBox(
          height: 260,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Palette.limeTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.photo_camera_rounded,
                    color: Palette.lime, size: 34),
              ),
              const SizedBox(height: 18),
              Text('Scan your meal', style: Fonts.display(30)),
              const SizedBox(height: 6),
              Text(
                'Take a photo of your food to see\nits calories and nutrition.',
                textAlign: TextAlign.center,
                style: Fonts.body(13,
                    color: Palette.muted, weight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            onPressed: () => _pick(ImageSource.camera),
            icon: const Icon(Icons.photo_camera_rounded, size: 20),
            label: Text('Take photo',
                style: Fonts.body(15,
                    color: Colors.black, weight: FontWeight.w800)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Palette.lime,
              foregroundColor: Colors.black,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 54,
          child: OutlinedButton.icon(
            onPressed: () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined,
                size: 20, color: Colors.white),
            label: Text('Choose from gallery',
                style: Fonts.body(14, weight: FontWeight.w700)),
            style: OutlinedButton.styleFrom(
              backgroundColor: Palette.surface,
              side: const BorderSide(color: Palette.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _searchField(),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!,
              style: Fonts.body(12,
                  color: Palette.coral, weight: FontWeight.w600)),
        ],
      ],
    );
  }

  // ----------------------------------------------------------- analyzing
  Widget _buildAnalyzing() {
    return Padding(
      key: const ValueKey('analyzing'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: _PreviewBox(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                strokeWidth: 3.5,
                color: Palette.lime,
              ),
            ),
            const SizedBox(height: 20),
            Text('Analyzing your food...', style: Fonts.display(28)),
            const SizedBox(height: 6),
            Text('Identifying the food and its calories',
                style: Fonts.body(12,
                    color: Palette.muted, weight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------- result
  Widget _buildResult() {
    final food = _food;
    if (food == null) return _buildIdle();

    String macro(double? v) =>
        v == null ? '–' : '${(v * _factor).toStringAsFixed(1)} g';

    return ListView(
      key: const ValueKey('result'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (_lookingUp)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: LinearProgressIndicator(
              color: Palette.lime,
              backgroundColor: Palette.surfaceHigh,
            ),
          ),
        Container(
          height: 150,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Palette.border),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF232A25), Color(0xFF0B0D0C)],
            ),
          ),
          child: _image != null
              ? Image.file(_image!, fit: BoxFit.cover, width: double.infinity)
              : const Center(
            child: Icon(Icons.restaurant_rounded,
                size: 56, color: Color(0x33FFFFFF)),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0x66C6F432)),
                color: const Color(0x331C2309),
              ),
              child: Text(_image != null ? 'DETECTED' : 'SEARCH',
                  style: Fonts.body(9,
                      color: Palette.lime,
                      weight: FontWeight.w800,
                      letterSpacing: 1.1)),
            ),
            const SizedBox(width: 10),
            Text('USDA FoodData Central',
                style: Fonts.body(11,
                    color: Palette.muted, weight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          food.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Fonts.display(34),
        ),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('$_kcal', style: Fonts.display(64, color: Palette.lime)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text('kcal',
                  style: Fonts.body(15,
                      color: Palette.muted, weight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text('PORTION',
                style: Fonts.body(10,
                    color: Palette.muted,
                    weight: FontWeight.w700,
                    letterSpacing: 1.4)),
            const Spacer(),
            Text('${_grams.round()} g',
                style: Fonts.body(14, weight: FontWeight.w800)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Palette.lime,
            inactiveTrackColor: Palette.surfaceHigh,
            thumbColor: Palette.lime,
            overlayColor: const Color(0x33C6F432),
          ),
          child: Slider(
            value: _grams,
            min: 10,
            max: 500,
            divisions: 49,
            onChanged: (v) => setState(() => _grams = v),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
                child: _MacroTile(label: 'Carbs', value: macro(food.carbs))),
            const SizedBox(width: 10),
            Expanded(
                child:
                _MacroTile(label: 'Protein', value: macro(food.protein))),
            const SizedBox(width: 10),
            Expanded(child: _MacroTile(label: 'Fat', value: macro(food.fat))),
          ],
        ),
        if (_labels.length > 1) ...[
          const SizedBox(height: 20),
          Text('Not right? Pick the food:',
              style: Fonts.body(12,
                  color: Palette.muted, weight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final label in _labels)
                ChoiceChip(
                  label: Text(label),
                  selected: label == _selected,
                  showCheckmark: false,
                  onSelected:
                  _lookingUp ? null : (_) =>
                      _lookup(label, fromResult: true, strict: true),
                  selectedColor: Palette.limeTint,
                  backgroundColor: Palette.surface,
                  side: BorderSide(
                    color: label == _selected ? Palette.lime : Palette.border,
                  ),
                  labelStyle: Fonts.body(12,
                      color: label == _selected ? Palette.lime : Colors.white,
                      weight: FontWeight.w700),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _searchField(),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!,
              style: Fonts.body(12,
                  color: Palette.coral, weight: FontWeight.w600)),
        ],
        const SizedBox(height: 8),
        Text(
          'Estimate only. Photo recognition is approximate.',
          style: Fonts.body(11, color: Palette.dim, weight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: _addToToday,
            style: ElevatedButton.styleFrom(
              backgroundColor: Palette.lime,
              foregroundColor: Colors.black,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text('Add to today',
                style: Fonts.body(15,
                    color: Colors.black, weight: FontWeight.w800)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 54,
          child: OutlinedButton(
            onPressed: () => setState(() {
              _stage = _Stage.idle;
              _image = null;
              _labels = [];
              _food = null;
              _selected = null;
              _error = null;
              _searchCtrl.clear();
            }),
            style: OutlinedButton.styleFrom(
              backgroundColor: Palette.surface,
              side: const BorderSide(color: Palette.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text('Scan again',
                style: Fonts.body(14, weight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}

class _PreviewBox extends StatelessWidget {
  const _PreviewBox({required this.child, this.height});

  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Palette.border),
      ),
      child: child,
    );
  }
}

class _MacroTile extends StatelessWidget {
  const _MacroTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: Fonts.body(11,
                  color: Palette.muted, weight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(value, style: Fonts.display(22)),
        ],
      ),
    );
  }
}