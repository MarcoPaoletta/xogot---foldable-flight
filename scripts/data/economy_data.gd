class_name EconomyData
extends Resource
## Every tuning number of the game. Edit in the Inspector, never in code.

@export_group("Fan")
@export var fan_range: PackedFloat32Array = PackedFloat32Array([90.0, 140.0, 200.0, 250.0])
@export var fan_prices: PackedInt32Array = PackedInt32Array([60, 200, 520])
@export var fan_scale: PackedFloat32Array = PackedFloat32Array([1.0, 1.2, 1.45, 1.75])
@export_group("Paper size")
@export var size_factor: PackedFloat32Array = PackedFloat32Array([1.0, 1.25, 1.5, 2.0])
@export var size_bonus: PackedFloat32Array = PackedFloat32Array([0.0, 0.03, 0.06, 0.10])
@export var size_radius: PackedFloat32Array = PackedFloat32Array([1.0, 1.2, 1.4, 1.7])
@export var size_prices: PackedInt32Array = PackedInt32Array([40, 110, 260])
@export_group("Hardness")
@export var hard_bonus: PackedFloat32Array = PackedFloat32Array([0.0, 0.02, 0.05])
@export var hard_stability: PackedFloat32Array = PackedFloat32Array([0.0, 10.0, 20.0])
@export var hard_prices: PackedInt32Array = PackedInt32Array([90, 240])
@export_group("Specialists")
@export var specialist_prices: PackedInt32Array = PackedInt32Array([35, 150, 380])
@export_group("Coins")
@export var coin_spacing: float = 4.0
@export var coin_start: float = 12.0
@export var band_ends: PackedFloat32Array = PackedFloat32Array([80.0, 160.0, 240.0])
@export var band_values: PackedInt32Array = PackedInt32Array([1, 3, 5])
@export var bonus_meters_per_coin: float = 10.0
@export_group("Flight")
@export var void_width: float = 240.0
@export var steer_half_width: float = 14.0
