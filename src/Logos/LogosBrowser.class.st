"
I am the Pulsar browser window of the Logos project: I host a LogosBookView with the book tree and a LogosEditorView with the markdown editor, connected through LogosChapterSelected announcements. I am created inside the running Pulsar with openOn:; I never snapshot or start the image.
"
Class {
	#name : 'LogosBrowser',
	#superclass : 'PulsarBaseBrowser',
	#instVars : [
		'agentsEnabled',
		'agentProvider'
	],
	#category : 'Logos-Browser',
	#package : 'Logos',
	#tag : 'Browser'
}

{ #category : 'instance creation' }
LogosBrowser class >> openOn: aLogosBook [
	"Open a Logos browser inside the running Pulsar on the given book. The browser is held in a temp (not cascaded) so Open goes to the browser instance and not to this class."

	| browser |
	browser := self newApplication: PulsarApplication running model: aLogosBook snapshot: PulsarNULLSnapshot new.
	^ browser open
]

{ #category : 'book commands' }
LogosBrowser >> adoptBook: aLogosBook [
	"Install aLogosBook as the book of the browser and refresh every panel."
	self model: aLogosBook.
	(self findPresenterClass: LogosBookView)
		ifNotNil: [ :theLibrary | theLibrary model: aLogosBook. theLibrary updatePresenter ].
	(self findPresenterClass: LogosCastView)
		ifNotNil: [ :theCast | theCast model: aLogosBook. theCast updatePresenter ].
	(self findPresenterClass: LogosEditorView)
		ifNotNil: [ :theEditor | theEditor detachFromDocument ].
	(self findPresenterClass: LogosSheetView)
		ifNotNil: [ :theSheet | theSheet detachFromDocument ]
]

{ #category : 'agent' }
LogosBrowser >> agentProvider [

	^ agentProvider

]

{ #category : 'agent' }
LogosBrowser >> agentProvider: aProvider [
	agentProvider := aProvider

]

{ #category : 'agent' }
LogosBrowser >> agentsEnabled [

	^ agentsEnabled ifNil: [ agentsEnabled := false ]
]

{ #category : 'book commands' }
LogosBrowser >> bookCommandRequested: aLogosBookCommand [
	"React to a book level command raised by the library panel."
	aLogosBookCommand command = #open ifTrue: [ ^ self openBookFromDisk ].
	aLogosBookCommand command = #save ifTrue: [ ^ self saveBook: aLogosBookCommand book ].
	aLogosBookCommand command = #saveIn ifTrue: [ ^ self saveBookInNewFolder: aLogosBookCommand book ].
	aLogosBookCommand command = #export ifTrue: [ ^ self exportBook: aLogosBookCommand book ]
]

{ #category : 'book commands' }
LogosBrowser >> chooseBookDirectory: aTitle [
	"Open a directory chooser; answer the chosen folder or nil."
	| dialog |
	dialog := StOpenDirectoryPresenter new.
	dialog title: aTitle.
	LogosBook defaultBooksFolder
		ifNotNil: [ :theDefault | dialog defaultFolder: theDefault ].
	dialog openModal.
	dialog cancelled
		ifTrue: [ ^ nil ].
	^ dialog selectedEntry
]

{ #category : 'agent' }
LogosBrowser >> configureAgentWithLlmUrl: aUrlString modelName: aModelNameString [
	"Enable agents and configure the language model endpoint of the provider (created lazily)."

	self enableAgents.
	^ (self ensureAgentProvider) configureVerneWithLlmUrl: aUrlString modelName: aModelNameString

]

{ #category : 'agent' }
LogosBrowser >> disableAgents [

	agentsEnabled := false

]

{ #category : 'agent' }
LogosBrowser >> documentSaved: aLogosDocumentSaved [
	"The browser owns the agent configuration: when agents are enabled, lazily create a provider for the book on the first save and hand it the document event."

	self agentsEnabled ifFalse: [ ^ nil ].
	^ self ensureAgentProvider documentSaved: aLogosDocumentSaved
]

{ #category : 'agent' }
LogosBrowser >> enableAgents [

	agentsEnabled := true

]

{ #category : 'agent' }
LogosBrowser >> ensureAgentProvider [

	agentProvider
		ifNil: [
			agentProvider := VerneLogosProvider onBook: self model.
			agentProvider verne toolRegistry registerProvider: agentProvider ].
	^ agentProvider

]

{ #category : 'book commands' }
LogosBrowser >> exportBook: aLogosBook [
	"Open the export dialog and run the export with the chosen options."
	| dialog request exported |
	aLogosBook ifNil: [ ^ self ].
	dialog := LogosExportDialog new.
	dialog defaultFolder: (aLogosBook rootFolder ifNil: [ LogosBook defaultBooksFolder ] ifNotNil: [ :theFolder | theFolder ]).
	dialog openModal.
	request := dialog exportRequest.
	request ifNil: [ ^ self ].
	exported := LogosExporter
		export: aLogosBook
		format: (request at: #format)
		directory: (request at: #directory)
		book: (request at: #book)
		characters: (request at: #characters)
		episodes: (request at: #episodes).
	self informSafely: (exported size printString , ' files exported in ' , ((request at: #directory) pathString))
]

{ #category : 'book commands' }
LogosBrowser >> informSafely: aMessage [
	"Show aString in the notification center when one is present; deprecated level implementations are ignored."
	self notificationCenter
		ifNotNil: [ :eachCenter |
			[ eachCenter inform: aMessage ]
				on: Deprecation
				do: [ nil ] ]
]

{ #category : 'initialization' }
LogosBrowser >> initializeDefaultWorkspace [

	super initializeDefaultWorkspace.
	self addPresenterClass: LogosBookView model: self model.
	self addPresenterClass: LogosCastView model: self model.
	self addPresenterClass: LogosEditorView.
	self addPresenterClass: LogosSheetView.
	self wireDocumentSavedMonitoring

]

{ #category : 'initialization' }
LogosBrowser >> initializeSnapshot: aSnapshot [
	"PulsarBaseBrowser initializes a snapshot without a default workspace; the Logos browser always needs its two views, so restore the default workspace explicitly."

	super initializeSnapshot: aSnapshot.
	self initializeDefaultWorkspace
]

{ #category : 'initialization' }
LogosBrowser >> initializeWorkspace [

	super initializeWorkspace.
	self startWidth: 260
]

{ #category : 'book commands' }
LogosBrowser >> openBookFolder: aFolder [
	| loaded |
	"Load a book from aFolder (validating it holds book.ston) and adopt it in every panel; answer the loaded book or nil."
	((aFolder / 'book.ston') exists) ifFalse: [ ^ nil ].
	loaded := LogosBook loadFrom: aFolder.
	self adoptBook: loaded.
	^ loaded
]

{ #category : 'book commands' }
LogosBrowser >> openBookFromDisk [
	"Choose a book folder, load it and adopt it in every panel."
	| dialog folder loaded |
	dialog := StOpenDirectoryPresenter new.
	dialog title: 'Choose the folder of the book'.
	dialog openModal.
	dialog cancelled
		ifTrue: [ ^ self ].
	folder := dialog selectedEntry.
	folder isNil
		ifTrue: [ ^ self ].
	loaded := self openBookFolder: folder.
	loaded ifNil: [ ^ self informSafely: 'That folder is not a book folder (no book.ston).' ].
	self informSafely: 'Book loaded from ' , folder pathString
]

{ #category : 'events' }
LogosBrowser >> registerToEvents [
	super registerToEvents.
	(self findPresenterClass: LogosEditorView)
		ifNotNil: [ :theEditorView |
			theEditorView announcer
				when: LogosDocumentSaved send: #documentSaved: to: self ].
	self notificationCenter
		when: LogosBookCommand send: #bookCommandRequested: to: self
]

{ #category : 'book commands' }
LogosBrowser >> saveBook: aLogosBook [
	"Save the current book in its folder (the default folder is taken when the book has none)."
	aLogosBook ifNil: [ ^ self ].
	aLogosBook ensureRootFolder.
	(LogosStore on: aLogosBook) saveBook.
	self adoptBook: aLogosBook.
	self informSafely: 'Book saved under ' , aLogosBook rootFolder pathString
]

{ #category : 'book commands' }
LogosBrowser >> saveBookInNewFolder: aLogosBook [
	"Choose the folder where the book is kept and save the complete book there."
	| folder |
	folder := self chooseBookDirectory: 'Choose the folder where the book will be kept'.
	folder ifNil: [ ^ self ].
	aLogosBook saveTo: folder.
	self adoptBook: aLogosBook.
	self informSafely: 'Book saved under ' , folder pathString
]

{ #category : 'initialization' }
LogosBrowser >> wireDocumentSavedMonitoring [

	(self findPresenterClass: LogosEditorView)
		ifNotNil: [ :theEditorView |
			theEditorView announcer
				when: LogosDocumentSaved
				send: #documentSaved:
				to: self ]

]
