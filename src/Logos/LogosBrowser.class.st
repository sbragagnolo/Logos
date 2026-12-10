"
I am the Pulsar browser window of the Logos project: I host a LogosBookView with the book tree and a LogosEditorView with the markdown editor, connected through LogosChapterSelected announcements. I am created inside the running Pulsar with openOn:; I never snapshot or start the image.
"
Class {
	#name : 'LogosBrowser',
	#superclass : 'PulsarBaseBrowser',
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

{ #category : 'initialization' }
LogosBrowser >> initializeDefaultWorkspace [

	super initializeDefaultWorkspace.
	self addPresenterClass: LogosBookView model: self model.
	self addPresenterClass: LogosCastView model: self model.
	self addPresenterClass: LogosEditorView.
	self addPresenterClass: LogosSheetView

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
