"
Book library panel. It composes the command menu and the parts tree of the book; the panel owns the book commands, the tree roots and the announcing of the chapter selection to the shared notification center.
"
Class {
	#name : 'LogosBookView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'menuView',
		'treeView'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'defaults' }
LogosBookView class >> defaultPanelPosition [

	^ SpPanelPosition startArea
		  row: 1;
		  yourself
]

{ #category : 'book commands' }
LogosBookView >> addNewChapterToSelectedPart [
	"Add a new empty chapter inside the part selected in the tree, refresh and persist."
	| selectedItem newChapter |
	self model ifNil: [ ^ self ].
	selectedItem := self selectedTreeItem.
	(selectedItem isNil or: [ (selectedItem isKindOf: LogosPart) not ])
		ifTrue: [ ^ self ].
	newChapter := self model addNewChapterToPart: selectedItem.
	self refreshTree.
	self persistTree.
	^ newChapter
]

{ #category : 'book commands' }
LogosBookView >> addNewPart [
	"Add a new empty part to the book, refresh the tree and persist."
	| newPart |
	self model ifNil: [ ^ self ].
	newPart := self model addNewPart.
	self refreshTree.
	self persistTree.
	^ newPart
]

{ #category : 'book commands' }
LogosBookView >> bookTreeMenu [
	"Context menu for the book tree: new part, new chapter in the selected part, export check toggle."
	| menu |
	menu := SpMenuPresenter new.
	menu addItem: [ :eachItem |
		eachItem
			name: 'Add new part';
			description: 'Add a new empty part at the end of the book';
			action: [ self addNewPart ];
			yourself ].
	menu addItem: [ :eachItem |
		eachItem
			name: 'Add new chapter';
			description: 'Add a new empty chapter inside the selected part';
			action: [ self addNewChapterToSelectedPart ];
			yourself ].
	menu addItem: [ :eachItem |
		eachItem
			name: 'Toggle export checkbox';
			description: 'Include or exclude the selected part or chapter for export';
			action: [ self toggleExportOfSelected ];
			yourself ].
	^ menu
]

{ #category : 'book commands' }
LogosBookView >> chooseBookDirectoryOf: aTitle [
	"Directory chooser helper; answer the folder or nil."
	| dialog |
	dialog := StOpenDirectoryPresenter new.
	dialog title: aTitle.
	LogosBook defaultBooksFolder ifNotNil: [ :theDefault | dialog defaultFolder: theDefault ].
	dialog openModal.
	dialog cancelled ifTrue: [ ^ nil ].
	^ dialog selectedEntry
]

{ #category : 'accessing' }
LogosBookView >> commandButtons [

	^ menuView
]

{ #category : 'connecting' }
LogosBookView >> connectPresenters [

	super connectPresenters.
	treeView announcer when: LogosChapterSelected send: #forwardTreeChapterSelection: to: self
]

{ #category : 'book commands' }
LogosBookView >> exportThroughDialog [
	"Choose the export directory first (a single modal), then the dialog with format and documents. Feedback goes to the status bar, never as a nested modal."
	[ | theBook chooser folder dialog |
	theBook := self model.
	theBook ifNil: [ ^ self ].
	chooser := StOpenDirectoryPresenter newApplication: self application.
	chooser title: 'Choose the export folder'.
	theBook rootFolder ifNotNil: [ :theFolder | chooser defaultFolder: theFolder ].
	LogosBook defaultBooksFolder ifNotNil: [ :theDefault | chooser defaultFolder: theDefault ].
	chooser openModal.
	chooser cancelled ifTrue: [ ^ self ].
	folder := chooser selectedEntry.
	folder ifNil: [ ^ self ].
	dialog := LogosExportDialog newApplication: self application model: theBook.
	dialog destinationFolder: folder.
	dialog onAccept: [ :theDialog |
		| request exported |
		request := theDialog exportRequest.
		exported := LogosExporter
			export: theBook
			format: (request at: #format)
			directory: (request at: #directory)
			book: (request at: #book)
			characters: (request at: #characters)
			episodes: (request at: #episodes).
		self scheduleJob: [ :statusbar |
			statusbar pushMessage: ((exported size printString) , ' files exported in ' , ((request at: #directory) pathString)) ] ].
	((dialog) asModalWindow)
		owner: (self window);
		open ]
		on: Error, Deprecation
		do: [ :eachError |
			self scheduleJob: [ :statusbar |
				statusbar pushMessage: 'Export failed: ' , eachError description ] ]
]

{ #category : 'private' }
LogosBookView >> forwardTreeChapterSelection: anAnnouncement [
	"Re-announce the chapter selected in the tree through the notification center."

	self notifyChapterSelection: anAnnouncement chapter
]

{ #category : 'book commands' }
LogosBookView >> informBookCommand: aText [
	"Post aText quietly in every context."
	self notificationCenter
		ifNotNil: [ :eachCenter |
			[ eachCenter inform: aText ]
				on: Deprecation
				do: [ nil ] ]
]

{ #category : 'initialization' }
LogosBookView >> initializePresenters [
	"Compose the command menu and the book structure tree."

	super initializePresenters.
	self addStyle: 'logosBookView'.
	menuView := self instantiate: LogosBookMenuView.
	menuView commands: (Array
			 with: 'Open' -> [ self openFromDisk ]
			 with: 'Save' -> [ self saveToDisk ]
			 with: 'Save in' -> [ self saveInFolderOfChoice ]
			 with: 'Export' -> [ self exportThroughDialog ]).
	treeView := self instantiate: LogosPartsTreeView.
	treeView treeMenu: self bookTreeMenu.
	treeView book: self model.
	treeView showRoots: self treeRoots.
	self layout: (SpBoxLayout newTopToBottom
			 add: menuView withConstraints: [ :eachConstraint | eachConstraint height: 30 ];
			 add: treeView expand: true;
			 yourself)
]

{ #category : 'accessing' }
LogosBookView >> menuView [

	^ menuView
]

{ #category : 'announcing' }
LogosBookView >> notifyChapterSelection: aLogosChapter [
	"Announce the selected chapter together with its book, so the editor can reach the persistence layer."

	self notificationCenter announce: (LogosChapterSelected on: aLogosChapter book: self model)

]

{ #category : 'book commands' }
LogosBookView >> openFromDisk [
	"Open the directory chooser (single modal, application context) and load the chosen book. Feedback in the status bar."
	[ | chooser folder loaded |
	chooser := StOpenDirectoryPresenter newApplication: self application.
	chooser title: 'Choose the folder of the book'.
	LogosBook defaultBooksFolder ifNotNil: [ :theDefault | chooser defaultFolder: theDefault ].
	chooser openModal.
	chooser cancelled ifTrue: [ ^ self ].
	folder := chooser selectedEntry.
	folder ifNil: [ ^ self ].
	((folder / 'book.ston') exists)
		ifFalse: [ (self scheduleJob: [ :statusbar |
				statusbar pushMessage: 'That folder is not a book folder (no book.ston).' ]) value. ^ self ].
	loaded := LogosBook loadFrom: folder.
	self notificationCenter announce: (LogosBookCommand on: #adopt book: loaded).
	self scheduleJob: [ :statusbar |
		statusbar pushMessage: 'Book loaded from ' , folder pathString ] ]
		on: Error, Deprecation
		do: [ :eachError |
			(self scheduleJob: [ :statusbar |
				statusbar pushMessage: 'Open book failed: ' , eachError description ]) value ]
]

{ #category : 'private' }
LogosBookView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self refreshTitle
]

{ #category : 'book commands' }
LogosBookView >> persistTree [
	"Persist the parts (and chapters) of the book when it has a folder."
	self model ifNil: [ ^ self ].
	self model ensureRootFolder.
	(LogosStore on: self model) saveParts.
]

{ #category : 'private' }
LogosBookView >> refreshTitle [

	self withPanelWidgetDo: [ :panel | panel title: 'Libro' ]
]

{ #category : 'book commands' }
LogosBookView >> refreshTree [
	"Reload the library tree roots keeping the current selection."

	treeView refreshShowingRoots: self treeRoots
]

{ #category : 'book commands' }
LogosBookView >> saveInFolderOfChoice [
	"Choose the folder and save the book there. Feedback in the status bar."
	[ | theBook chooser folder |
	theBook := self model.
	theBook ifNil: [ ^ self ].
	chooser := StOpenDirectoryPresenter newApplication: self application.
	chooser title: 'Choose the folder where the book will be kept'.
	theBook rootFolder ifNotNil: [ :theFolder | chooser defaultFolder: theFolder ].
	chooser openModal.
	chooser cancelled ifTrue: [ ^ self ].
	folder := chooser selectedEntry.
	folder ifNil: [ ^ self ].
	theBook saveTo: folder.
	self scheduleJob: [ :statusbar |
		statusbar pushMessage: 'Book saved under ' , folder pathString ] ]
		on: Error, Deprecation
		do: [ :eachError |
			(self scheduleJob: [ :statusbar |
				statusbar pushMessage: 'Save failed: ' , eachError description ]) value ]
]

{ #category : 'book commands' }
LogosBookView >> saveToDisk [
	"Save the current book in its folder synchronously."
	| theBook |
	theBook := self model.
	theBook ifNil: [ ^ self ].
	theBook ensureRootFolder.
	(LogosStore on: theBook) saveBook.
	self informBookCommand: 'Book saved under ' , theBook rootFolder pathString
]

{ #category : 'book commands' }
LogosBookView >> selectedTreeItem [
	"Answer the currently selected item of the library tree, or nil."

	^ treeView selectedItem
]

{ #category : 'book commands' }
LogosBookView >> toggleExportOfSelected [
	"Toggle the export checkbox of the selected part or chapter, refresh and persist."
	| selectedItem |
	self model ifNil: [ ^ self ].
	selectedItem := self selectedTreeItem.
	((selectedItem isNil) or: [ (selectedItem respondsTo: #toggleIncludeForExport) not ])
		ifTrue: [ ^ self ].
	selectedItem toggleIncludeForExport.
	self refreshTree.
	self persistTree.
	^ selectedItem
]

{ #category : 'private' }
LogosBookView >> treeRoots [

	^ model isNil
		  ifTrue: [ #(  ) ]
		  ifFalse: [ model treeChildren ]
]

{ #category : 'accessing' }
LogosBookView >> treeView [

	^ treeView
]

{ #category : 'updating' }
LogosBookView >> updatePresenter [

	super updatePresenter.
	treeView book: self model.
	treeView showRoots: self treeRoots
]
