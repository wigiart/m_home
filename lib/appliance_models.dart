import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Represents metadata for an appliance icon.
class ApplianceIconInfo {
  final String key;
  final String label;
  final String category;
  final IconData icon;

  const ApplianceIconInfo({
    required this.key,
    required this.label,
    required this.category,
    required this.icon,
  });
}

/// Catalog of all available appliance icons.
final List<ApplianceIconInfo> kApplianceIconCatalog = [
  // Fans
  ApplianceIconInfo(
    key: 'ceiling_fan',
    label: 'Ceiling Fan',
    category: 'Fans',
    icon: FontAwesomeIcons.fan.data,
  ),
  ApplianceIconInfo(
    key: 'exhaust_fan',
    label: 'Exhaust Fan',
    category: 'Fans',
    icon: Icons.air_rounded,
  ),
  ApplianceIconInfo(
    key: 'wind_power',
    label: 'Wind Fan',
    category: 'Fans',
    icon: Icons.wind_power_rounded,
  ),
  ApplianceIconInfo(
    key: 'cyclone',
    label: 'Turbo Fan',
    category: 'Fans',
    icon: Icons.cyclone_rounded,
  ),

  // Lights
  ApplianceIconInfo(
    key: 'tube_light',
    label: 'Tube Light',
    category: 'Lights',
    icon: Icons.fluorescent_rounded,
  ),
  ApplianceIconInfo(
    key: 'led_bulb',
    label: 'LED Bulb',
    category: 'Lights',
    icon: Icons.lightbulb_rounded,
  ),
  ApplianceIconInfo(
    key: 'bedroom_light',
    label: 'Bedroom Light',
    category: 'Lights',
    icon: Icons.bedroom_parent_rounded,
  ),
  ApplianceIconInfo(
    key: 'hall_light',
    label: 'Hall Light',
    category: 'Lights',
    icon: Icons.meeting_room_rounded,
  ),
  ApplianceIconInfo(
    key: 'kitchen_light',
    label: 'Kitchen Light',
    category: 'Lights',
    icon: Icons.kitchen_rounded,
  ),
  ApplianceIconInfo(
    key: 'night_lamp',
    label: 'Night Lamp',
    category: 'Lights',
    icon: Icons.nightlight_round,
  ),
  ApplianceIconInfo(
    key: 'outdoor_light',
    label: 'Outdoor Light',
    category: 'Lights',
    icon: Icons.yard_rounded,
  ),
  ApplianceIconInfo(
    key: 'decorative_light',
    label: 'Decorative Light',
    category: 'Lights',
    icon: Icons.auto_awesome_rounded,
  ),
  ApplianceIconInfo(
    key: 'bed_light',
    label: 'Bedside Light',
    category: 'Lights',
    icon: Icons.bed_rounded,
  ),
  ApplianceIconInfo(
    key: 'living_light',
    label: 'Living Room Light',
    category: 'Lights',
    icon: Icons.living_rounded,
  ),
  ApplianceIconInfo(
    key: 'desk_lamp',
    label: 'Desk Light',
    category: 'Lights',
    icon: Icons.light_rounded,
  ),
  ApplianceIconInfo(
    key: 'warm_bulb',
    label: 'Warm Bulb',
    category: 'Lights',
    icon: Icons.wb_incandescent_rounded,
  ),
  ApplianceIconInfo(
    key: 'tungsten',
    label: 'Tungsten Light',
    category: 'Lights',
    icon: Icons.tungsten_rounded,
  ),
  ApplianceIconInfo(
    key: 'spotlight',
    label: 'Spotlight',
    category: 'Lights',
    icon: Icons.flare_rounded,
  ),
  ApplianceIconInfo(
    key: 'garden_light',
    label: 'Garden Light',
    category: 'Lights',
    icon: Icons.park_rounded,
  ),
  ApplianceIconInfo(
    key: 'patio_light',
    label: 'Patio Light',
    category: 'Lights',
    icon: Icons.deck_rounded,
  ),
  ApplianceIconInfo(
    key: 'celebration_light',
    label: 'Festival Light',
    category: 'Lights',
    icon: Icons.celebration_rounded,
  ),

  // Climate & Water
  ApplianceIconInfo(
    key: 'water_pump',
    label: 'Water Pump',
    category: 'Climate & Water',
    icon: Icons.water_drop_rounded,
  ),
  ApplianceIconInfo(
    key: 'geyser',
    label: 'Geyser',
    category: 'Climate & Water',
    icon: Icons.whatshot_rounded,
  ),
  ApplianceIconInfo(
    key: 'ac',
    label: 'Air Conditioner',
    category: 'Climate & Water',
    icon: Icons.ac_unit_rounded,
  ),
  ApplianceIconInfo(
    key: 'water_motor',
    label: 'Water Motor',
    category: 'Climate & Water',
    icon: Icons.waves_rounded,
  ),
  ApplianceIconInfo(
    key: 'thermostat',
    label: 'Thermostat',
    category: 'Climate & Water',
    icon: Icons.thermostat_rounded,
  ),
  ApplianceIconInfo(
    key: 'hot_water',
    label: 'Hot Water',
    category: 'Climate & Water',
    icon: Icons.hot_tub_rounded,
  ),
  ApplianceIconInfo(
    key: 'shower',
    label: 'Shower Heater',
    category: 'Climate & Water',
    icon: Icons.shower_rounded,
  ),

  // Appliances
  ApplianceIconInfo(
    key: 'tv',
    label: 'TV',
    category: 'Appliances',
    icon: Icons.tv_rounded,
  ),
  ApplianceIconInfo(
    key: 'microwave',
    label: 'Microwave',
    category: 'Appliances',
    icon: Icons.microwave_rounded,
  ),
  ApplianceIconInfo(
    key: 'washing_machine',
    label: 'Washing Machine',
    category: 'Appliances',
    icon: Icons.wash_rounded,
  ),
  ApplianceIconInfo(
    key: 'countertop',
    label: 'Kitchen Appliance',
    category: 'Appliances',
    icon: Icons.countertops_rounded,
  ),

  // Power & Control
  ApplianceIconInfo(
    key: 'socket',
    label: 'Power Socket',
    category: 'Power & Control',
    icon: Icons.electrical_services_rounded,
  ),
  ApplianceIconInfo(
    key: 'power_plug',
    label: 'Power Plug',
    category: 'Power & Control',
    icon: Icons.power_rounded,
  ),
  ApplianceIconInfo(
    key: 'outlet',
    label: 'Wall Outlet',
    category: 'Power & Control',
    icon: Icons.outlet_rounded,
  ),
  ApplianceIconInfo(
    key: 'toggle_switch',
    label: 'General Switch',
    category: 'Power & Control',
    icon: Icons.toggle_on_rounded,
  ),
  ApplianceIconInfo(
    key: 'solar',
    label: 'Solar Inverter',
    category: 'Power & Control',
    icon: Icons.solar_power_rounded,
  ),

  // Smart & Electronics
  ApplianceIconInfo(
    key: 'router',
    label: 'WiFi Router',
    category: 'Smart Home',
    icon: Icons.router_rounded,
  ),
  ApplianceIconInfo(
    key: 'speaker',
    label: 'Smart Speaker',
    category: 'Smart Home',
    icon: Icons.speaker_rounded,
  ),
  ApplianceIconInfo(
    key: 'gaming',
    label: 'Gaming Device',
    category: 'Smart Home',
    icon: Icons.videogame_asset_rounded,
  ),
  ApplianceIconInfo(
    key: 'security',
    label: 'Security Device',
    category: 'Smart Home',
    icon: Icons.security_rounded,
  ),
  ApplianceIconInfo(
    key: 'garage',
    label: 'Garage Gate',
    category: 'Smart Home',
    icon: Icons.garage_rounded,
  ),
];

/// Helper to get an icon by key with fallback to toggle switch.
IconData getApplianceIcon(String? key) {
  if (key == null || key.isEmpty) return Icons.toggle_on_rounded;
  for (final item in kApplianceIconCatalog) {
    if (item.key == key) return item.icon;
  }
  return Icons.toggle_on_rounded;
}

/// Helper to get an icon label by key.
String getApplianceIconLabel(String? key) {
  if (key == null || key.isEmpty) return 'Standard Switch';
  for (final item in kApplianceIconCatalog) {
    if (item.key == key) return item.label;
  }
  return 'Standard Switch';
}

/// Predefined standard room categories.
const List<String> kStandardRooms = [
  'Living Room',
  'Bedroom',
  'Kitchen',
  'Bathroom',
  'Outdoor',
  'General',
];

/// Represents one of the 15 standard appliance presets.
class AppliancePreset {
  final int number;
  final String name;
  final String defaultSubtitle;
  final String defaultTopicSuffix;
  final String iconKey;
  final String defaultRoom;

  const AppliancePreset({
    required this.number,
    required this.name,
    required this.defaultSubtitle,
    required this.defaultTopicSuffix,
    required this.iconKey,
    this.defaultRoom = 'General',
  });

  IconData get icon => getApplianceIcon(iconKey);
}

/// The 15 standard appliances requested:
/// 1 Ceiling Fan Fan 1
/// 2 Tube Light Light 1
/// 3 LED Bulb Light 2
/// 4 Bedroom Light Bedroom Light
/// 5 Hall Light Hall Light
/// 6 Kitchen Light Kitchen Light
/// 7 Exhaust Fan Exhaust Fan
/// 8 Water Pump Water Pump
/// 9 TV TV
/// 10 Air Conditioner AC
/// 11 Geyser Geyser
/// 12 Night Lamp Night Lamp
/// 13 Outdoor Light Outdoor Light
/// 14 Decorative Light Decoration Light
/// 15 Socket Power Socket
const List<AppliancePreset> k15AppliancePresets = [
  AppliancePreset(
    number: 1,
    name: 'Ceiling Fan',
    defaultSubtitle: 'Fan 1',
    defaultTopicSuffix: 'fan_1',
    iconKey: 'ceiling_fan',
    defaultRoom: 'Living Room',
  ),
  AppliancePreset(
    number: 2,
    name: 'Tube Light',
    defaultSubtitle: 'Light 1',
    defaultTopicSuffix: 'light_1',
    iconKey: 'tube_light',
    defaultRoom: 'Living Room',
  ),
  AppliancePreset(
    number: 3,
    name: 'LED Bulb',
    defaultSubtitle: 'Light 2',
    defaultTopicSuffix: 'light_2',
    iconKey: 'led_bulb',
    defaultRoom: 'Living Room',
  ),
  AppliancePreset(
    number: 4,
    name: 'Bedroom Light',
    defaultSubtitle: 'Bedroom Light',
    defaultTopicSuffix: 'bedroom_light',
    iconKey: 'bedroom_light',
    defaultRoom: 'Bedroom',
  ),
  AppliancePreset(
    number: 5,
    name: 'Hall Light',
    defaultSubtitle: 'Hall Light',
    defaultTopicSuffix: 'hall_light',
    iconKey: 'hall_light',
    defaultRoom: 'Living Room',
  ),
  AppliancePreset(
    number: 6,
    name: 'Kitchen Light',
    defaultSubtitle: 'Kitchen Light',
    defaultTopicSuffix: 'kitchen_light',
    iconKey: 'kitchen_light',
    defaultRoom: 'Kitchen',
  ),
  AppliancePreset(
    number: 7,
    name: 'Exhaust Fan',
    defaultSubtitle: 'Exhaust Fan',
    defaultTopicSuffix: 'exhaust_fan',
    iconKey: 'exhaust_fan',
    defaultRoom: 'Kitchen',
  ),
  AppliancePreset(
    number: 8,
    name: 'Water Pump',
    defaultSubtitle: 'Water Pump',
    defaultTopicSuffix: 'water_pump',
    iconKey: 'water_pump',
    defaultRoom: 'Outdoor',
  ),
  AppliancePreset(
    number: 9,
    name: 'TV',
    defaultSubtitle: 'TV',
    defaultTopicSuffix: 'tv',
    iconKey: 'tv',
    defaultRoom: 'Living Room',
  ),
  AppliancePreset(
    number: 10,
    name: 'Air Conditioner',
    defaultSubtitle: 'AC',
    defaultTopicSuffix: 'ac',
    iconKey: 'ac',
    defaultRoom: 'Bedroom',
  ),
  AppliancePreset(
    number: 11,
    name: 'Geyser',
    defaultSubtitle: 'Geyser',
    defaultTopicSuffix: 'geyser',
    iconKey: 'geyser',
    defaultRoom: 'Bathroom',
  ),
  AppliancePreset(
    number: 12,
    name: 'Night Lamp',
    defaultSubtitle: 'Night Lamp',
    defaultTopicSuffix: 'night_lamp',
    iconKey: 'night_lamp',
    defaultRoom: 'Bedroom',
  ),
  AppliancePreset(
    number: 13,
    name: 'Outdoor Light',
    defaultSubtitle: 'Outdoor Light',
    defaultTopicSuffix: 'outdoor_light',
    iconKey: 'outdoor_light',
    defaultRoom: 'Outdoor',
  ),
  AppliancePreset(
    number: 14,
    name: 'Decorative Light',
    defaultSubtitle: 'Decoration Light',
    defaultTopicSuffix: 'decoration_light',
    iconKey: 'decorative_light',
    defaultRoom: 'Living Room',
  ),
  AppliancePreset(
    number: 15,
    name: 'Socket',
    defaultSubtitle: 'Power Socket',
    defaultTopicSuffix: 'power_socket',
    iconKey: 'socket',
    defaultRoom: 'General',
  ),
];

/// Data model representing a user-customizable switch.
class ApplianceSwitch {
  final String id;
  final String name;
  final String subtitle;
  final String topicSuffix;
  final String iconKey;
  final String room;
  final bool isFavorite;

  const ApplianceSwitch({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.topicSuffix,
    required this.iconKey,
    this.room = 'General',
    this.isFavorite = false,
  });

  IconData get icon => getApplianceIcon(iconKey);

  /// Computes the full MQTT topic using the device ID.
  String fullTopic(String deviceId) {
    if (deviceId.isEmpty) return topicSuffix;
    if (topicSuffix.startsWith('$deviceId/')) return topicSuffix;
    return '$deviceId/$topicSuffix';
  }

  ApplianceSwitch copyWith({
    String? name,
    String? subtitle,
    String? topicSuffix,
    String? iconKey,
    String? room,
    bool? isFavorite,
  }) {
    return ApplianceSwitch(
      id: id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      topicSuffix: topicSuffix ?? this.topicSuffix,
      iconKey: iconKey ?? this.iconKey,
      room: room ?? this.room,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'subtitle': subtitle,
    'topicSuffix': topicSuffix,
    'iconKey': iconKey,
    'room': room,
    'isFavorite': isFavorite,
  };

  factory ApplianceSwitch.fromJson(Map<String, dynamic> json) {
    return ApplianceSwitch(
      id:
          json['id'] as String? ??
          'switch_${DateTime.now().microsecondsSinceEpoch}',
      name: json['name'] as String? ?? 'Switch',
      subtitle: json['subtitle'] as String? ?? '',
      topicSuffix: json['topicSuffix'] as String? ?? 'switch',
      iconKey: json['iconKey'] as String? ?? 'toggle_switch',
      room: json['room'] as String? ?? 'General',
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  /// Create from preset.
  factory ApplianceSwitch.fromPreset(AppliancePreset preset, [String? id]) {
    return ApplianceSwitch(
      id: id ?? 'switch_${preset.defaultTopicSuffix}',
      name: preset.name,
      subtitle: preset.defaultSubtitle,
      topicSuffix: preset.defaultTopicSuffix,
      iconKey: preset.iconKey,
      room: preset.defaultRoom,
      isFavorite: false,
    );
  }
}

/// Generates the initial 15 default switches.
List<ApplianceSwitch> getDefaultSwitches() {
  return k15AppliancePresets
      .map((preset) => ApplianceSwitch.fromPreset(preset))
      .toList();
}
