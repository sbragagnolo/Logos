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

{ #category : 'accessing' }
LogosBookView >> commandButtons [

	^ commandButtons
]

{ #category : 'initialization' }
LogosBookView >> initializeCommandButtons [

	commandButtons := self instantiate: SpPresenter.
	commandButtons layout: (SpBoxLayout newLeftToRight
			 add: (self newButtonLabeled: 'Open...' action: [ self requestOpenBook ]);
			 add: (self newButtonLabeled: 'Save' action: [ self requestSaveBook ]);
			 add: (self newButtonLabeled: 'Save in...' action: [ self requestSaveBookInFolder ]);
			 add: (self newButtonLabeled: 'Export...' action: [ self requestExport ]);
			 yourself)
]

{ #category : 'initialization' }
LogosBookView >> initializePresenters [

	super initializePresenters.
	self addStyle: 'logosBookView'.
	self initializeCommandButtons.
	libraryPresenter := self newEasyTreeListView
		                    addStyle: 'stTree';
		                    roots: self treeRoots;
		                    children: [ :item | item treeChildren ];
		                    display: [ :item | item title ];
		                    whenSelectedItemChangedDo: [ :item | item ifNotNil: [ item activateOn: self ] ].
	self layout: (SpBoxLayout newTopToBottom
			 add: commandButtons;
			 add: libraryPresenter expand: true;
			 yourself)
]

{ #category : 'accessing' }
LogosBookView >> libraryPresenter [

	^ libraryPresenter
]

{ #category : 'private' }
LogosBookView >> newButtonLabeled: aText action: aBlock [
	"Answer a new button presenter wired with aText and aBlock."

	^ (self instantiate: SpButtonPresenter)
		  label: aText;
		  action: aBlock;
		  yourself
]

{ #category : 'announcing' }
LogosBookView >> notifyChapterSelection: aLogosChapter [
	"Announce the selected chapter together with its book, so the editor can reach the persistence layer."

	self notificationCenter announce: (LogosChapterSelected on: aLogosChapter book: self model)

]

{ #category : 'private' }
LogosBookView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self refreshTitle
]

{ #category : 'private' }
LogosBookView >> refreshTitle [

	self withPanelWidgetDo: [ :panel | panel title: 'Libro' ]
]

{ #category : 'private' }
LogosBookView >> requestExport [
	"Ask the browser to open the export dialog (Markdown or PDF)."
	self notificationCenter announce: (LogosBookCommand on: #export book: self model)
]

{ #category : 'private' }
LogosBookView >> requestOpenBook [
	"Ask the browser to open a book from disk."
	self notificationCenter announce: (LogosBookCommand on: #open book: self model)
]

{ #category : 'private' }
LogosBookView >> requestSaveBook [
	"Ask the browser to save the current book in its folder."
	self notificationCenter announce: (LogosBookCommand on: #save book: self model)
]

{ #category : 'private' }
LogosBookView >> requestSaveBookInFolder [
	"Ask the browser to choose the folder where the book is kept and save it there."
	self notificationCenter announce: (LogosBookCommand on: #saveIn book: self model)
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
