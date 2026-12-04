extends AnimatedSprite2D
class_name InteractiveBook2D

@export var page_count : int = 6 # total pages in the book, keep this to at leat 5 if you want all animations to work

# - One entry per readable page (page 1 .. page_count - 1). Add or remove entries here to split the text into pages.
@export_multiline var pages : Array[String] = [
	"Day 41. The reactor hums a note nobody wrote. I keep telling myself it is the coolant lines. The coolant lines do not have a sense of rhythm.",
	"Found a door today that was not here yesterday. Behind it: a corridor, a vending machine, and a sign reading SECTION 9. The station only has eight sections.",
	"The slimes are getting bolder. One stole my lunch, then my wrench, then the concept of Tuesday. I have stopped keeping a calendar.",
	"Maintenance note: do not look directly at the portal. It looks back. If you must look, wear the good goggles. The bad goggles are for the spike pits.",
	"If you are reading this, the run went badly. Take the book. Read it again. The station resets, but the notes do not. - E.",
]

var current_page : int = 0 # tracks the current page the book is displaying

@onready var reader_popup : PanelContainer = $Reader/Popup
@onready var reader_body : RichTextLabel = $Reader/Popup/Column/Body
@onready var reader_page_label : Label = $Reader/Popup/Column/Footer/PageLabel
@onready var close_button : TextureButton = $Control/CloseButton

# - set the book to be closed when the scene is loaded
func _ready():
	current_page = 0
	go_to_page(current_page)
	update_reader()

# - Use this to always get a page number that is within the set page count
# - Cycles the number when a value outside the accepted range is provided
func clamp_current_page(new_page : int) -> int:
	# - negative values are interpreted as wanting to go to the last page
	if new_page < 0:
		new_page = page_count
	# - number greater than the page count are interpreted as wanting to go back to the first
	elif new_page > page_count:
		new_page = 0
	
	return new_page # return the updated number once in accepted range

# - Handles all the different conditions for playing a speciic animation on the book
# - Checks for invalid page values, and exits the method if it cannot go to the given page
# - When a valid page number is given, it first checks for all conditions where a unique animation is needed.
# - Unique animations are open book, close book, flip book, next / previous from first / last page
# - Correct unique animation played if matching criteria found
# - If no unqiue animation is needed, it plays a standard next or previous page animation
# - Which one it chooses is based on if the given number is higher or lower than the current page 
func go_to_page(page : int):
	# do nothing if already at the given page
	if current_page == page:
		return
	# do nothing if given a negative number or a number outside the page count
	if page < 0 or page > page_count:
		return
	# going to the first page - closed from front
	if page == 0:
		if current_page == 1: # on the first page
			play("close_from_first") # play animation for closing the book from the first page
		elif current_page == page_count: # book closed from back
			play("closed_front") # go directly to closed front animation. As if flipping the book
		else: # close from the middle otherwise
			play("close_from_middle")
	# going to the last page - closed from back
	elif page == page_count:
		if current_page == page_count - 1: # on the last page
			play("close_from_last") # play animation for closing the book from the last page
		elif current_page == 0: # book closed from front
			play("closed_back") # go directly to closed front animation. As if flipping the book
	# going to the first page
	elif page == 1:
		if current_page == 0: # currently closed from front
			play("open_to_first") # open the book to the first page
		elif current_page == 2: # on the second page
			play("previous_to_first") # go back to the first page
	# going to the last page
	elif page == page_count - 1:
		if current_page == page_count: # currently closed from back
			play("open_to_last") # open to the last page
		if current_page == page_count - 2: # on the second to last page
			play("next_to_last") # go to the last page
	# going to second page from fist
	elif page == 2 and current_page == 1:
		play("next_from_first")
	# going to second last page from last
	elif page == page_count - 2 && current_page == page_count - 1:
		play("previous_from_last")
	# going to any middle page
	else:
		if page > current_page: # play next page if next page number is greater
			play("next_page")
		elif page < current_page: # play previous page if next page number is lesser
			play("previous_page")
	
	current_page = page # set current page to the new page
	update_reader()

# - Shows the readable popup for open pages and hides it when the book is closed.
func update_reader():
	var is_open : bool = current_page > 0 and current_page < page_count
	reader_popup.visible = is_open
	close_button.visible = is_open
	if not is_open:
		return
	var page_index : int = current_page - 1
	reader_body.text = pages[page_index] if page_index < pages.size() else ""
	reader_page_label.text = "%d / %d" % [current_page, page_count - 1]

# - recieves signal from NextPageButton
func _on_next_page_button_button_down():
	go_to_page(clamp_current_page(current_page + 1))

# - recieves signal from PreviousPageButton
func _on_previous_page_button_button_down():
	go_to_page(clamp_current_page(current_page - 1))

# - recieves signal from CloseButton
func _on_close_button_button_down():
	go_to_page(clamp_current_page(0))

# - recieves signals from the visible reader popup buttons
func _on_reader_previous_pressed():
	_on_previous_page_button_button_down()

func _on_reader_next_pressed():
	_on_next_page_button_button_down()

func _on_reader_close_pressed():
	_on_close_button_button_down()
