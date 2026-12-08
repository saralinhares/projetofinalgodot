extends Control

const MENU_PRINCIPAL := "res://entidades/menu_principal.tscn"

# Arraste a sua fonte pixelada para este campo no Inspetor
@export var fonte: Font
@export var cor_fundo := Color(0.06, 0.07, 0.12)
@export var cor_destaque := Color(1.0, 0.82, 0.25)

const LINHAS: Array = [
	{"teclas": ["W", "SETA CIMA", "ESPAÇO"], "acao": "Pular"},
	{"teclas": ["A", "SETA ESQ."], "acao": "Ir para a esquerda"},
	{"teclas": ["D", "SETA DIR."], "acao": "Ir para a direita"},
	{"teclas": ["S", "SETA BAIXO"], "acao": "Abaixar"},
	{"teclas": ["ESC"], "acao": "Pausar o jogo"},
	{"teclas": ["ENTER", "ESC"], "acao": "Continuar (jogo pausado)"},
]

func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for filho in get_children():
		filho.queue_free()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_montar()

func _montar() -> void:
	var fundo := ColorRect.new()
	fundo.color = cor_fundo
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	var margem := MarginContainer.new()
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 10)
	add_child(margem)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 6)
	margem.add_child(coluna)

	var titulo := _label("COMO JOGAR", 16, cor_destaque)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(titulo)

	var centro := CenterContainer.new()
	centro.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(centro)

	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 14)
	grade.add_theme_constant_override("v_separation", 4)
	centro.add_child(grade)

	for linha in LINHAS:
		var teclas := HBoxContainer.new()
		teclas.add_theme_constant_override("separation", 3)
		teclas.size_flags_horizontal = Control.SIZE_SHRINK_END
		for t in linha["teclas"]:
			teclas.add_child(_tecla(t))
		grade.add_child(teclas)

		var acao := _label(linha["acao"], 8, Color.WHITE)
		acao.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		grade.add_child(acao)

	var voltar := Button.new()
	voltar.text = "VOLTAR"
	voltar.custom_minimum_size = Vector2(80, 0)
	voltar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if fonte:
		voltar.add_theme_font_override("font", fonte)
	voltar.add_theme_font_size_override("font_size", 8)
	voltar.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	voltar.add_theme_color_override("font_hover_color", cor_destaque)
	voltar.add_theme_stylebox_override("normal", _estilo(Color(0, 0, 0, 0.5)))
	voltar.add_theme_stylebox_override("hover", _estilo(Color(0, 0, 0, 0.75)))
	voltar.add_theme_stylebox_override("pressed", _estilo(Color(0, 0, 0, 0.9)))
	voltar.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	voltar.pressed.connect(_on_voltar_pressed)
	coluna.add_child(voltar)

func _tecla(texto: String) -> PanelContainer:
	var painel := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.16, 0.18, 0.28)
	estilo.border_color = Color(0.5, 0.55, 0.75)
	estilo.set_border_width_all(1)
	estilo.border_width_bottom = 3
	estilo.set_corner_radius_all(2)
	estilo.set_content_margin_all(3)
	estilo.content_margin_left = 5
	estilo.content_margin_right = 5
	painel.add_theme_stylebox_override("panel", estilo)
	painel.add_child(_label(texto, 8, Color.WHITE))
	return painel

func _estilo(cor: Color) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = cor
	estilo.set_corner_radius_all(4)
	estilo.set_content_margin_all(4)
	return estilo

func _label(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	if fonte:
		l.add_theme_font_override("font", fonte)
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	return l

func _on_voltar_pressed() -> void:
	Transition.change_scene(MENU_PRINCIPAL)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_voltar_pressed()
