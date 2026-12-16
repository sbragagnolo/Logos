"
I test the VerneLogosProvider round trip: a saved document announcement reaches the provider, the Verne loop runs with a stubbed language model, the dispatched actions update the book model, and the touched entities are flushed to disk.
"
Class {
	#name : 'VerneLogosProviderTest',
	#superclass : 'TestCase',
	#instVars : [
		'book',
		'stubVerne',
		'provider',
		'view'
	],
	#category : 'Verne-Logos-Tests-Core',
	#package : 'Verne-Logos-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
VerneLogosProviderTest >> setUp [

	super setUp.
	book := LogosBook newWutan.
	stubVerne := VerneLoopStub new.
	stubVerne maxIterations: 2.
	provider := VerneLogosProvider onBook: book.
	provider verne: stubVerne.
	provider asynchronous: false.
	provider verne toolRegistry registerProvider: provider.
	view := LogosEditorView basicNew.
	view initialize

]

{ #category : 'tests' }
VerneLogosProviderTest >> testAnnouncementThroughBrowserAppliesPlannedActionAndFlushes [

	| storeRoot browser theBrowserEditorView theAnnouncement theStub |
	stubVerne plannedResponses add: (Dictionary new
		add: 'response' -> '{"action": "add_biography_content", "target": "Li Shuwen", "value": "Se revela su linaje por el editor."}';
		yourself).
	storeRoot := (FileLocator temp / 'verne-logos-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		browser := LogosBrowser newApplication: (PulsarApplication running) model: book snapshot: PulsarNULLSnapshot new.
		browser enableAgents.
		browser agentProvider: provider.
		theBrowserEditorView := browser findPresenterClass: LogosEditorView.
		theBrowserEditorView eventChapterSelected: (LogosChapterSelected on: (book characters first) book: book).
		theBrowserEditorView saveFrom: 'biografia editada por el editor.'.
		self
			assert: ((book characters first) biography endsWith: 'Se revela su linaje por el editor.')
			description: 'la accion planificada no se aplico sobre el personaje'.
		self
			assert: (((storeRoot / 'characters' / '01-li-shuwen' / 'character.li-shuwen.md') readStreamDo: [ :eachStream | eachStream contents ]) endsWith: 'Se revela su linaje por el editor.')
			description: 'la entidad modificada no se volco a su archivo markdown' ]
		ensure: [ storeRoot ensureDeleteAll. browser withWindowDo: [ :eachWindow | eachWindow close ] ]

]

{ #category : 'tests' }
VerneLogosProviderTest >> testToolDispatchAddsBiographyContent [

	| storeRoot |
	storeRoot := (FileLocator temp / 'verne-logos-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		provider dispatchAction: (Dictionary new
			at: #action put: 'add_biography_content';
			at: #target put: 'li shuwen';
			at: #value put: 'Se revela su primer maestro.';
			yourself).
		self assert: ((book characters first) biography endsWith: 'Se revela su primer maestro.').
		self assert: (((storeRoot / 'characters' / '01-li-shuwen' / 'character.li-shuwen.md') readStreamDo: [ :eachStream | eachStream contents ]) endsWith: 'Se revela su primer maestro.') ]
		ensure: [ storeRoot ensureDeleteAll ]

]

{ #category : 'tests' }
VerneLogosProviderTest >> testToolDispatchCreatesCharacterAndFlushes [

	| storeRoot |
	storeRoot := (FileLocator temp / 'verne-logos-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		provider dispatchAction: (Dictionary new
			at: #action put: 'create_character';
			at: #target put: 'Liu Er';
			at: #value put: 'Aparece de joven en la escuela.';
			yourself).
		self assert: (book characters anySatisfy: [ :each | each name = 'Liu Er' ]).
		self assert: (storeRoot / 'characters' / '03-liu-er' / 'character.liu-er.ston') exists.
		self assert: ((storeRoot / 'characters' / '03-liu-er' / 'character.liu-er.md') readStreamDo: [ :eachStream | eachStream contents ]) equals: 'Aparece de joven en la escuela.' ]
		ensure: [ storeRoot ensureDeleteAll ]

]

{ #category : 'tests' }
VerneLogosProviderTest >> testToolDispatchUpdateEpisodeField [

	| storeRoot |
	storeRoot := (FileLocator temp / 'verne-logos-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		provider dispatchAction: (Dictionary new
			at: #action put: 'update_episode_field';
			at: #target put: 'Fundación de Wutan';
			at: #value put: 'impact=La escuela quedó instalada.';
			yourself).
		self assert: (book episodes first impact) equals: 'La escuela quedó instalada.' ]
		ensure: [ storeRoot ensureDeleteAll ]

]
