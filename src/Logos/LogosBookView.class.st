"
I am the panelized book view of the Logos browser: I show the book parts and chapters in an easy tree and, when a chapter is selected, I announce it with a LogosChapterSelected so the editor panel loads it.
"
Class {
	#name : 'LogosBookView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'libraryPresenter',
		'commandButtons'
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

{ #category : 'book commands' }
LogosBookView >> exportThroughDialog [
	"Open the export dialog synchronously and run the export with the chosen options."
	| theBook dialog request exported |
	theBook := self model.
	theBook ifNil: [ ^ self ].
	dialog := LogosExportDialog new.
	dialog defaultFolder: (theBook rootFolder ifNil: [ LogosBook defaultBooksFolder ] ifNotNil: [ :theFolder | theFolder ]).
	dialog openModal.
	request := dialog exportRequest.
	request ifNil: [ ^ self ].
	exported := LogosExporter
		export: theBook
		format: (request at: #format)
		directory: (request at: #directory)
		book: (request at: #book)
		characters: (request at: #characters)
		episodes: (request at: #episodes).
	self informBookCommand: (exported size printString , ' files exported in ' , ((request at: #directory) pathString))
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
	super initializePresenters.
	self addStyle: 'logosBookView'.
	libraryPresenter := self newEasyTreeListView
	                    addStyle: 'stTree';
	                    roots: self treeRoots;
	                    children: [ :item | item treeChildren ];
	                    display: [ :item | item title ];
	                    whenSelectedItemChangedDo: [ :item | item ifNotNil: [ item activateOn: self ] ].
	self layout: (SpBoxLayout newTopToBottom
			 add: libraryPresenter expand: true;
			 yourself)
]

{ #category : 'accessing' }
LogosBookView >> libraryPresenter [

	^ libraryPresenter
]

{ #category : 'announcing' }
LogosBookView >> notifyChapterSelection: aLogosChapter [
	"Announce the selected chapter together with its book, so the editor can reach the persistence layer."

	self notificationCenter announce: (LogosChapterSelected on: aLogosChapter book: self model)

]

{ #category : 'book commands' }
LogosBookView >> openFromDisk [
	"Open synchronously in the UI process a directory chooser, load the book and pass it to the browser through the shared center (adopt is modal free)."
	| dialog folder loaded |
	dialog := StOpenDirectoryPresenter new.
	dialog title: 'Choose the folder of the book'.
	LogosBook defaultBooksFolder ifNotNil: [ :theDefault | dialog defaultFolder: theDefault ].
	dialog openModal.
	dialog cancelled ifTrue: [ ^ self ].
	folder := dialog selectedEntry.
	folder ifNil: [ ^ self ].
	((folder / 'book.ston') exists)
		ifFalse: [ ^ self informBookCommand: 'That folder is not a book folder (no book.ston).' ].
	loaded := LogosBook loadFrom: folder.
	self notificationCenter announce: (LogosBookCommand on: #adopt book: loaded).
	self informBookCommand: 'Book loaded from ' , folder pathString
]

{ #category : 'private' }
LogosBookView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self refreshTitle
]

{ #category : 'book commands' }
LogosBookView >> panelWidgetActions [
	"Answer the small panel header actions for the book file management (open, save, save in, export)."

	| group |
	group := SpActionGroup new
		         id: #bookFileActions;
		         yourself.
	group addActionWith: [ :action |
			action
				name: 'Open';
				description: 'Open a book from disk';
				action: [ self openFromDisk ] ].
	group addActionWith: [ :action |
			action
				name: 'Save';
				description: 'Save the book in its current folder';
				action: [ self saveToDisk ] ].
	group addActionWith: [ :action |
			action
				name: 'Save in';
				description: 'Choose where to keep the book and save it';
				action: [ self saveInFolderOfChoice ] ].
	group addActionWith: [ :action |
			action
				name: 'Export';
				description: 'Export the book, characters and episodes to Markdown or PDF';
				action: [ self exportThroughDialog ] ].
	^ group
]

{ #category : 'private' }
LogosBookView >> refreshTitle [

	self withPanelWidgetDo: [ :panel | panel title: 'Libro' ]
]

{ #category : 'book commands' }
LogosBookView >> saveInFolderOfChoice [
	"Choose the folder and save the book there, synchronously."
	| theBook folder |
	theBook := self model.
	theBook ifNil: [ ^ self ].
	folder := self chooseBookDirectoryOf: 'Choose the folder where the book will be kept'.
	folder ifNil: [ ^ self ].
	theBook saveTo: folder.
	self informBookCommand: 'Book saved under ' , folder pathString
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

{ #category : 'private' }
LogosBookView >> treeRoots [

	^ model isNil
		  ifTrue: [ #(  ) ]
		  ifFalse: [ model treeChildren ]
]

{ #category : 'updating' }
LogosBookView >> updatePresenter [

	super updatePresenter.
	libraryPresenter roots: self treeRoots
]
