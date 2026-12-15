extends CanvasLayer

@export var board_manager: ArenaBoardManager
@export var wave_spawner: WaveSpawner

@onready var wave_label: Label = $TopBar/WaveLabel
@onready var chips_label: Label = $TopBar/ChipsLabel
@onready var hand_status_label: Label = $TopBar/HandStatusLabel
@onready var draw_button: Button = $BottomBar/DrawButton
@onready var hand_container: HBoxContainer = $BottomBar/HandContainer
@onready var fusion_button: Button = $BottomBar/FusionButton

var deck: Array[CardData] = []
var hand: Array[CardData] = []

func _ready() -> void:
	_build_starter_deck()
	draw_button.pressed.connect(_on_draw_pressed)
	fusion_button.pressed.connect(board_manager.execute_royal_fusion)
	
	board_manager.hand_evaluated.connect(_on_hand_evaluated)
	board_manager.merge_executed.connect(_on_merge_executed)
	wave_spawner.wave_changed.connect(func(w, m): wave_label.text = "WAVE %d/%d" % [w, m])
	wave_spawner.chips_changed.connect(func(c): chips_label.text = "GOLD: %d" % c)
	
	fusion_button.disabled = true
	for i in range(5):
		_draw_one_card()

func _build_starter_deck() -> void:
	deck.clear()
	var suit_names := {
		CardData.Suit.SPADE: "Wyvern",
		CardData.Suit.HEART: "Phoenix",
		CardData.Suit.CLUB: "Golem",
		CardData.Suit.DIAMOND: "Archer"
	}
	for suit in suit_names.keys():
		for rank in range(2, 15):
			var c := CardData.new()
			c.suit = suit
			c.rank = rank
			c.card_name = suit_names[suit]
			deck.append(c)
	
	# Add 2 Wild Court Jesters to the deck!
	for j in range(2):
		var joker := CardData.new()
		joker.is_joker = true
		joker.rank = 14
		joker.card_name = "Jester"
		deck.append(joker)
	deck.shuffle()

func _draw_one_card() -> void:
	if hand.size() >= 5:
		return
	if deck.is_empty():
		_build_starter_deck()
	var card: CardData = deck.pop_back()
	hand.append(card)
	_rebuild_hand_ui()

func _rebuild_hand_ui() -> void:
	for child in hand_container.get_children():
		child.queue_free()
	
	for i in range(hand.size()):
		var card := hand[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(72, 84)
		btn.text = "%s %s\n%s" % [card.get_rank_label(), card.get_suit_symbol(), card.card_name]
		btn.pressed.connect(_on_card_clicked.bind(i))
		hand_container.add_child(btn)

func _on_card_clicked(hand_index: int) -> void:
	var card := hand[hand_index]
	if board_manager.summon_card_to_slot(card):
		hand.remove_at(hand_index)
		_rebuild_hand_ui()

func _on_draw_pressed() -> void:
	if hand.size() < 5 and wave_spawner.spend_chips(10):
		_draw_one_card()

func _on_hand_evaluated(result: Dictionary) -> void:
	var hand_name: String = result["name"]
	hand_status_label.text = "BOARD: " + hand_name
	fusion_button.disabled = (result["hand_type"] == PokerEvaluator.HandType.NONE)
	fusion_button.modulate = Color(1.4, 1.2, 0.3) if not fusion_button.disabled else Color.WHITE

func _on_merge_executed(hand_name: String) -> void:
	hand_status_label.text = "FUSED: " + hand_name + "!"
