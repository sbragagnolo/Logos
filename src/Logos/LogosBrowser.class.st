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

	agentsEnabled
		ifFalse: [ ^ nil ].
	^ (self ensureAgentProvider) documentSaved: aLogosDocumentSaved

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

{ #category : 'initialization' }
LogosBrowser >> registerToEvents [

	super registerToEvents.
	(self findPresenterClass: LogosEditorView)
		ifNotNil: [ :theEditorView |
			theEditorView announcer
				when: LogosDocumentSaved
				send: #documentSaved:
				to: self ]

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
