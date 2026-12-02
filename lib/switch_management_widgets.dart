import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'appliance_models.dart';

class _LocalPalette {
  static const Color primary = Color(0xFF0B46C4);
  static const Color primaryDark = Color(0xFF062E86);
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color ink = Color(0xFF0F2A5C);
  static const Color inkSoft = Color(0xFF5B7396);
  static const Color background = Color(0xFFF2F7FF);
  static const Color cardBorder = Color(0xFFE3ECFB);
  static const Color red = Color(0xFFEF4444);
  static const Color green = Color(0xFF16A34A);
  static const Color orange = Color(0xFFF59E0B);
  static const Color indigo = Color(0xFF6366F1);
}

/// A modal bottom sheet for picking an appliance icon.
class ApplianceIconPickerDialog extends StatefulWidget {
  final String? initialIconKey;

  const ApplianceIconPickerDialog({super.key, this.initialIconKey});

  static Future<String?> show(BuildContext context, {String? initialIconKey}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) =>
          ApplianceIconPickerDialog(initialIconKey: initialIconKey),
    );
  }

  @override
  State<ApplianceIconPickerDialog> createState() =>
      _ApplianceIconPickerDialogState();
}

class _ApplianceIconPickerDialogState extends State<ApplianceIconPickerDialog> {
  String _selectedCategory = 'All';
  String? _selectedKey;
  String _searchQuery = '';

  final List<String> _categories = [
    'All',
    'Fans',
    'Lights',
    'Climate & Water',
    'Appliances',
    'Power & Control',
    'Smart Home',
  ];

  @override
  void initState() {
    super.initState();
    _selectedKey = widget.initialIconKey;
  }

  List<ApplianceIconInfo> get _filteredIcons {
    return kApplianceIconCatalog.where((info) {
      final matchesCategory =
          _selectedCategory == 'All' || info.category == _selectedCategory;
      final matchesSearch =
          _searchQuery.isEmpty ||
          info.label.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          info.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _LocalPalette.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.dashboard_customize_rounded,
                      color: _LocalPalette.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select Appliance Icon',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _LocalPalette.ink,
                          ),
                        ),
                        Text(
                          'Choose an icon for your switch',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: _LocalPalette.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            // Search field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search icons (e.g. Fan, Light, Pump)...',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: _LocalPalette.inkSoft,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: _LocalPalette.inkSoft,
                  ),
                  filled: true,
                  fillColor: _LocalPalette.background,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            // Categories Horizontal List
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat == _selectedCategory;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected ? Colors.white : _LocalPalette.ink,
                    ),
                    selectedColor: _LocalPalette.primary,
                    backgroundColor: _LocalPalette.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? Colors.transparent
                            : _LocalPalette.cardBorder,
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            // Icons Grid
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final textScaler = MediaQuery.textScalerOf(context);
                  // Each tile holds a 44px icon plus a two-line label. Size the
                  // tile from the actual text scale so larger device fonts do
                  // not overflow the fixed grid extent.
                  final labelHeight = textScaler.scale(10.5) * 1.1 * 2;
                  final tileExtent = (8 + 44 + 6 + labelHeight + 8 + 4)
                      .clamp(96.0, 220.0)
                      .toDouble();
                  final crossAxisCount = (constraints.maxWidth / 86)
                      .floor()
                      .clamp(3, 6)
                      .toInt();
                  return GridView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: tileExtent,
                    ),
                    itemCount: _filteredIcons.length,
                    itemBuilder: (context, index) {
                      final item = _filteredIcons[index];
                      final isSelected = item.key == _selectedKey;
                      return InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedKey = item.key);
                          Navigator.of(context).pop(item.key);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFEAF3FF)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? _LocalPalette.primary
                                  : _LocalPalette.cardBorder,
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: _LocalPalette.primary.withValues(
                                        alpha: 0.2,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : null,
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: isSelected
                                      ? const LinearGradient(
                                          colors: [
                                            _LocalPalette.primary,
                                            _LocalPalette.primaryLight,
                                          ],
                                        )
                                      : LinearGradient(
                                          colors: [
                                            _LocalPalette.primary.withValues(
                                              alpha: 0.08,
                                            ),
                                            _LocalPalette.primary.withValues(
                                              alpha: 0.04,
                                            ),
                                          ],
                                        ),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: isSelected
                                      ? Colors.white
                                      : _LocalPalette.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? _LocalPalette.primary
                                      : _LocalPalette.ink,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A dialog or sheet to Add or Edit a switch.
class AddEditSwitchSheet extends StatefulWidget {
  final ApplianceSwitch? initialSwitch;
  final String deviceId;
  final ValueChanged<ApplianceSwitch> onSave;
  final VoidCallback? onDelete;

  const AddEditSwitchSheet({
    super.key,
    this.initialSwitch,
    required this.deviceId,
    required this.onSave,
    this.onDelete,
  });

  static Future<void> show({
    required BuildContext context,
    ApplianceSwitch? initialSwitch,
    required String deviceId,
    required ValueChanged<ApplianceSwitch> onSave,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddEditSwitchSheet(
          initialSwitch: initialSwitch,
          deviceId: deviceId,
          onSave: onSave,
          onDelete: onDelete,
        ),
      ),
    );
  }

  @override
  State<AddEditSwitchSheet> createState() => _AddEditSwitchSheetState();
}

class _AddEditSwitchSheetState extends State<AddEditSwitchSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _subtitleController;
  late TextEditingController _topicController;
  late String _iconKey;
  late String _room;
  late bool _isFavorite;

  bool get _isEditing => widget.initialSwitch != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialSwitch?.name ?? '',
    );
    _subtitleController = TextEditingController(
      text: widget.initialSwitch?.subtitle ?? '',
    );
    _topicController = TextEditingController(
      text: widget.initialSwitch?.topicSuffix ?? '',
    );
    _iconKey = widget.initialSwitch?.iconKey ?? 'ceiling_fan';
    _room = widget.initialSwitch?.room ?? 'General';
    _isFavorite = widget.initialSwitch?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    _topicController.dispose();
    super.dispose();
  }

  void _applyPreset(AppliancePreset preset) {
    HapticFeedback.selectionClick();
    setState(() {
      _nameController.text = preset.name;
      _subtitleController.text = preset.defaultSubtitle;
      _topicController.text = preset.defaultTopicSuffix;
      _iconKey = preset.iconKey;
      _room = preset.defaultRoom;
    });
  }

  Future<void> _pickIcon() async {
    final result = await ApplianceIconPickerDialog.show(
      context,
      initialIconKey: _iconKey,
    );
    if (result != null) {
      setState(() => _iconKey = result);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final id =
        widget.initialSwitch?.id ??
        'switch_${DateTime.now().millisecondsSinceEpoch}';
    final result = ApplianceSwitch(
      id: id,
      name: _nameController.text.trim(),
      subtitle: _subtitleController.text.trim(),
      topicSuffix: _topicController.text.trim(),
      iconKey: _iconKey,
      room: _room,
      isFavorite: _isFavorite,
    );

    widget.onSave(result);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final currentIcon = getApplianceIcon(_iconKey);
    final currentLabel = getApplianceIconLabel(_iconKey);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: _LocalPalette.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _isEditing
                        ? Icons.edit_rounded
                        : Icons.add_circle_outline_rounded,
                    color: _LocalPalette.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit Switch' : 'Add New Switch',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _LocalPalette.ink,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quick Preset Selector
            Row(
              children: [
                const Flexible(
                  child: Text(
                    'Quick Appliance Presets',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _LocalPalette.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _LocalPalette.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '1-15',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: _LocalPalette.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: k15AppliancePresets.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final preset = k15AppliancePresets[index];
                  final isSelected = _nameController.text == preset.name;
                  return ActionChip(
                    avatar: Icon(
                      preset.icon,
                      size: 16,
                      color: isSelected ? Colors.white : _LocalPalette.primary,
                    ),
                    label: Text(
                      '${preset.number}. ${preset.name}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected ? Colors.white : _LocalPalette.ink,
                      ),
                    ),
                    backgroundColor: isSelected
                        ? _LocalPalette.primary
                        : _LocalPalette.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected
                            ? Colors.transparent
                            : _LocalPalette.cardBorder,
                      ),
                    ),
                    onPressed: () => _applyPreset(preset),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Icon Selector Tile
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _LocalPalette.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _LocalPalette.cardBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          _LocalPalette.primary,
                          _LocalPalette.primaryLight,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: _LocalPalette.primary.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(currentIcon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Switch Icon',
                          style: TextStyle(
                            fontSize: 11,
                            color: _LocalPalette.inkSoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          currentLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _LocalPalette.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pickIcon,
                    icon: const Icon(Icons.edit_rounded, size: 16),
                    label: const Text('Change Icon'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _LocalPalette.primary,
                      side: const BorderSide(color: _LocalPalette.primaryLight),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Switch Name Input
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Switch Name *',
                hintText: 'e.g. Ceiling Fan, Water Pump, TV',
                prefixIcon: const Icon(
                  Icons.label_outline_rounded,
                  color: _LocalPalette.inkSoft,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _LocalPalette.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _LocalPalette.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: _LocalPalette.primary,
                    width: 1.6,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a switch name';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Room / Group Selector & Favorite Switch
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    value: kStandardRooms.contains(_room) ? _room : 'General',
                    decoration: InputDecoration(
                      labelText: 'Room / Group',
                      prefixIcon: const Icon(
                        Icons.room_preferences_rounded,
                        color: _LocalPalette.inkSoft,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: _LocalPalette.cardBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: _LocalPalette.cardBorder,
                        ),
                      ),
                    ),
                    items: kStandardRooms
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text(
                              r,
                              style: const TextStyle(fontSize: 13.5),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _room = val);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 58,
                    decoration: BoxDecoration(
                      color: _isFavorite
                          ? const Color(0xFFFFF9E6)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _isFavorite
                            ? _LocalPalette.orange
                            : _LocalPalette.cardBorder,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _isFavorite = !_isFavorite),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isFavorite
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: _isFavorite
                                  ? _LocalPalette.orange
                                  : _LocalPalette.inkSoft,
                              size: 22,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _isFavorite ? 'Favorite' : 'Pin Fav',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _isFavorite
                                    ? const Color(0xFFB45309)
                                    : _LocalPalette.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Subtitle / Label Input
            TextFormField(
              controller: _subtitleController,
              decoration: InputDecoration(
                labelText: 'Subtitle / Note (Optional)',
                hintText: 'e.g. Fan 1, Light 1, Master Bedroom',
                prefixIcon: const Icon(
                  Icons.short_text_rounded,
                  color: _LocalPalette.inkSoft,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _LocalPalette.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _LocalPalette.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: _LocalPalette.primary,
                    width: 1.6,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Topic Suffix Input
            TextFormField(
              controller: _topicController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'MQTT Topic Suffix *',
                hintText: 'e.g. fan_1, water_pump, light_1',
                prefixIcon: const Icon(
                  Icons.tag_rounded,
                  color: _LocalPalette.inkSoft,
                ),
                helperText: widget.deviceId.isNotEmpty
                    ? 'Publish topic: ${widget.deviceId}/${_topicController.text.trim().isEmpty ? '<suffix>' : _topicController.text.trim()}'
                    : 'Topic: ${_topicController.text.trim()}',
                helperStyle: const TextStyle(
                  fontSize: 11,
                  color: _LocalPalette.primaryDark,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _LocalPalette.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _LocalPalette.cardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: _LocalPalette.primary,
                    width: 1.6,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a topic suffix';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: _LocalPalette.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 2,
              ),
              child: Text(
                _isEditing ? 'Save Changes' : 'Add Switch',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            // Delete button if editing
            if (_isEditing && widget.onDelete != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete Switch?'),
                      content: Text(
                        'Are you sure you want to delete "${widget.initialSwitch?.name}"?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            Navigator.of(context).pop();
                            widget.onDelete!();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: _LocalPalette.red,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: _LocalPalette.red,
                ),
                label: const Text(
                  'Delete Switch',
                  style: TextStyle(
                    color: _LocalPalette.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A comprehensive bottom sheet to manage, reorder, search, edit, and reset all switches.
class ManageSwitchesSheet extends StatefulWidget {
  final List<ApplianceSwitch> switches;
  final String deviceId;
  final ValueChanged<List<ApplianceSwitch>> onReorder;
  final ValueChanged<ApplianceSwitch> onEdit;
  final ValueChanged<ApplianceSwitch> onDelete;
  final ValueChanged<ApplianceSwitch> onToggleFavorite;
  final VoidCallback onAdd;
  final VoidCallback onResetDefaults;

  const ManageSwitchesSheet({
    super.key,
    required this.switches,
    required this.deviceId,
    required this.onReorder,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleFavorite,
    required this.onAdd,
    required this.onResetDefaults,
  });

  static Future<void> show({
    required BuildContext context,
    required List<ApplianceSwitch> switches,
    required String deviceId,
    required ValueChanged<List<ApplianceSwitch>> onReorder,
    required ValueChanged<ApplianceSwitch> onEdit,
    required ValueChanged<ApplianceSwitch> onDelete,
    required ValueChanged<ApplianceSwitch> onToggleFavorite,
    required VoidCallback onAdd,
    required VoidCallback onResetDefaults,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.88,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => ManageSwitchesSheet(
          switches: switches,
          deviceId: deviceId,
          onReorder: onReorder,
          onEdit: onEdit,
          onDelete: onDelete,
          onToggleFavorite: onToggleFavorite,
          onAdd: onAdd,
          onResetDefaults: onResetDefaults,
        ),
      ),
    );
  }

  @override
  State<ManageSwitchesSheet> createState() => _ManageSwitchesSheetState();
}

class _ManageSwitchesSheetState extends State<ManageSwitchesSheet> {
  String _searchQuery = '';
  String _selectedRoom = 'All';

  List<ApplianceSwitch> get _filteredList {
    return widget.switches.where((item) {
      final matchesRoom = _selectedRoom == 'All' || item.room == _selectedRoom;
      final matchesSearch =
          _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.subtitle.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.room.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.topicSuffix.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesRoom && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredList;
    final isReorderingAllowed = _searchQuery.isEmpty && _selectedRoom == 'All';

    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 16, 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _LocalPalette.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: _LocalPalette.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manage Switches',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _LocalPalette.ink,
                      ),
                    ),
                    Text(
                      '${widget.switches.length} switches configured',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _LocalPalette.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: widget.onAdd,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add'),
                style: TextButton.styleFrom(
                  foregroundColor: _LocalPalette.primary,
                  backgroundColor: _LocalPalette.background,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Search Input
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
            decoration: InputDecoration(
              hintText: 'Search switches by name, room, or topic...',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: _LocalPalette.inkSoft,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: _LocalPalette.inkSoft,
              ),
              filled: true,
              fillColor: _LocalPalette.background,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // Room Filter Chips
        SizedBox(
          height: 44,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            scrollDirection: Axis.horizontal,
            children: ['All', ...kStandardRooms].map((room) {
              final isSelected = room == _selectedRoom;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  label: Text(room),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedRoom = room),
                  labelStyle: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : _LocalPalette.ink,
                  ),
                  selectedColor: _LocalPalette.primary,
                  backgroundColor: _LocalPalette.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: isSelected
                          ? Colors.transparent
                          : _LocalPalette.cardBorder,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const Divider(height: 1),

        // Switches List
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: _LocalPalette.inkSoft,
                      ),
                      const SizedBox(height: 12),
                      const Text('No switches match your filter'),
                      const SizedBox(height: 12),
                      if (widget.switches.isEmpty)
                        ElevatedButton(
                          onPressed: widget.onResetDefaults,
                          child: const Text('Load 15 Standard Appliances'),
                        ),
                    ],
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: filtered.length,
                  buildDefaultDragHandles: isReorderingAllowed,
                  onReorder: (oldIndex, newIndex) {
                    if (!isReorderingAllowed) return;
                    final list = List<ApplianceSwitch>.from(widget.switches);
                    if (oldIndex < newIndex) newIndex -= 1;
                    final item = list.removeAt(oldIndex);
                    list.insert(newIndex, item);
                    widget.onReorder(list);
                  },
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return Container(
                      key: ValueKey(item.id),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _LocalPalette.cardBorder),
                        boxShadow: [
                          BoxShadow(
                            color: _LocalPalette.primary.withValues(
                              alpha: 0.04,
                            ),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                _LocalPalette.primary,
                                _LocalPalette.primaryLight,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(item.icon, color: Colors.white, size: 22),
                        ),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: _LocalPalette.ink,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.isFavorite) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.star_rounded,
                                color: _LocalPalette.orange,
                                size: 16,
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          '${item.room} • ${item.subtitle.isNotEmpty ? '${item.subtitle} • ' : ''}${item.fullTopic(widget.deviceId)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: _LocalPalette.inkSoft,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // 48dp target for favorite
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 44,
                                height: 44,
                              ),
                              icon: Icon(
                                item.isFavorite
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: item.isFavorite
                                    ? _LocalPalette.orange
                                    : _LocalPalette.inkSoft,
                                size: 22,
                              ),
                              tooltip: item.isFavorite
                                  ? 'Unpin favorite'
                                  : 'Pin favorite',
                              onPressed: () => widget.onToggleFavorite(item),
                            ),
                            // 48dp target for edit
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 44,
                                height: 44,
                              ),
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: _LocalPalette.primary,
                                size: 20,
                              ),
                              tooltip: 'Edit switch',
                              onPressed: () => widget.onEdit(item),
                            ),
                            // 48dp target for delete
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 44,
                                height: 44,
                              ),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: _LocalPalette.red,
                                size: 20,
                              ),
                              tooltip: 'Delete switch',
                              onPressed: () => widget.onDelete(item),
                            ),
                            if (isReorderingAllowed)
                              const Icon(
                                Icons.drag_handle_rounded,
                                color: _LocalPalette.inkSoft,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Bottom Actions
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Reset Switches?'),
                          content: const Text(
                            'This will reset your switches list to the 15 standard home appliances with default rooms.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                widget.onResetDefaults();
                              },
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: const Text('Reset to 15 Presets'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _LocalPalette.inkSoft,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onAdd,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Switch'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _LocalPalette.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bottom sheet with one-tap actions for the whole home.
class QuickActionsSheet extends StatelessWidget {
  final VoidCallback onAllOff;
  final VoidCallback onNightMode;
  final VoidCallback onAwayMode;
  final VoidCallback onAllOn;

  const QuickActionsSheet({
    super.key,
    required this.onAllOff,
    required this.onNightMode,
    required this.onAwayMode,
    required this.onAllOn,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onAllOff,
    required VoidCallback onNightMode,
    required VoidCallback onAwayMode,
    required VoidCallback onAllOn,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (sheetContext) => QuickActionsSheet(
        onAllOff: onAllOff,
        onNightMode: onNightMode,
        onAwayMode: onAwayMode,
        onAllOn: onAllOn,
      ),
    );
  }

  void _run(BuildContext context, VoidCallback action) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: _LocalPalette.ink.withValues(alpha: 0.18),
              blurRadius: 30,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: _LocalPalette.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _LocalPalette.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: _LocalPalette.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _LocalPalette.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Control the whole home in one tap',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: _LocalPalette.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.power_settings_new_rounded,
                    label: 'All Off',
                    subtitle: 'Turn off all',
                    color: _LocalPalette.red,
                    onTap: () => _run(context, onAllOff),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.bedtime_rounded,
                    label: 'Night Mode',
                    subtitle: 'Lamp only',
                    color: _LocalPalette.indigo,
                    onTap: () => _run(context, onNightMode),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.directions_walk_rounded,
                    label: 'Away Mode',
                    subtitle: 'Essentials',
                    color: _LocalPalette.orange,
                    onTap: () => _run(context, onAwayMode),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.wb_sunny_rounded,
                    label: 'All On',
                    subtitle: 'Turn on all',
                    color: _LocalPalette.green,
                    onTap: () => _run(context, onAllOn),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.14),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _LocalPalette.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: _LocalPalette.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A modern Syncfusion Voltage Health dialog showing radial gauge with safety zones.
class VoltageHealthDialog extends StatelessWidget {
  final double voltage;
  final bool isConnected;

  const VoltageHealthDialog({
    super.key,
    required this.voltage,
    required this.isConnected,
  });

  static Future<void> show(
    BuildContext context, {
    required double voltage,
    required bool isConnected,
  }) {
    return showDialog(
      context: context,
      builder: (context) =>
          VoltageHealthDialog(voltage: voltage, isConnected: isConnected),
    );
  }

  String get _statusText {
    if (voltage == 0.0) return 'NO READING';
    if (voltage < 195.0) return 'CRITICAL LOW';
    if (voltage < 215.0) return 'LOW VOLTAGE';
    if (voltage <= 245.0) return 'NORMAL & SAFE';
    if (voltage <= 255.0) return 'HIGH VOLTAGE';
    return 'CRITICAL OVERVOLTAGE';
  }

  Color get _statusColor {
    if (voltage == 0.0) return _LocalPalette.inkSoft;
    if (voltage < 195.0) return _LocalPalette.red;
    if (voltage < 215.0) return _LocalPalette.orange;
    if (voltage <= 245.0) return _LocalPalette.green;
    if (voltage <= 255.0) return _LocalPalette.orange;
    return _LocalPalette.red;
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor;
    final statusText = _statusText;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.bolt_rounded, color: statusColor, size: 24),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Voltage Health Meter',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _LocalPalette.ink,
                        ),
                      ),
                      Text(
                        'Live home power supply',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: _LocalPalette.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Syncfusion Radial Gauge
            SizedBox(
              height: 220,
              child: SfRadialGauge(
                axes: <RadialAxis>[
                  RadialAxis(
                    minimum: 150,
                    maximum: 280,
                    startAngle: 160,
                    endAngle: 20,
                    showTicks: true,
                    showLabels: true,
                    axisLineStyle: const AxisLineStyle(
                      thickness: 12,
                      cornerStyle: CornerStyle.bothCurve,
                    ),
                    ranges: <GaugeRange>[
                      GaugeRange(
                        startValue: 150,
                        endValue: 200,
                        color: _LocalPalette.red.withValues(alpha: 0.8),
                        startWidth: 12,
                        endWidth: 12,
                      ),
                      GaugeRange(
                        startValue: 200,
                        endValue: 215,
                        color: _LocalPalette.orange.withValues(alpha: 0.8),
                        startWidth: 12,
                        endWidth: 12,
                      ),
                      GaugeRange(
                        startValue: 215,
                        endValue: 245,
                        color: _LocalPalette.green.withValues(alpha: 0.8),
                        startWidth: 12,
                        endWidth: 12,
                      ),
                      GaugeRange(
                        startValue: 245,
                        endValue: 255,
                        color: _LocalPalette.orange.withValues(alpha: 0.8),
                        startWidth: 12,
                        endWidth: 12,
                      ),
                      GaugeRange(
                        startValue: 255,
                        endValue: 280,
                        color: _LocalPalette.red.withValues(alpha: 0.8),
                        startWidth: 12,
                        endWidth: 12,
                      ),
                    ],
                    pointers: <GaugePointer>[
                      NeedlePointer(
                        value: voltage,
                        enableAnimation: true,
                        needleColor: _LocalPalette.ink,
                        needleLength: 0.65,
                        needleStartWidth: 1,
                        needleEndWidth: 4,
                        knobStyle: const KnobStyle(
                          knobRadius: 0.08,
                          color: _LocalPalette.primary,
                        ),
                      ),
                    ],
                    annotations: <GaugeAnnotation>[
                      GaugeAnnotation(
                        widget: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${voltage.toStringAsFixed(1)} V',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: _LocalPalette.ink,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                statusText,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        angle: 90,
                        positionFactor: 0.75,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Health Range Guide
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _LocalPalette.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _LocalPalette.cardBorder),
              ),
              child: const Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: _LocalPalette.primary,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Safe Operating Guide',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _LocalPalette.ink,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Standard household appliances run safest between 215V and 245V. Voltage below 200V or above 255V may damage compressor motors (AC/Fridge) and electronics.',
                    style: TextStyle(
                      fontSize: 11,
                      color: _LocalPalette.inkSoft,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
