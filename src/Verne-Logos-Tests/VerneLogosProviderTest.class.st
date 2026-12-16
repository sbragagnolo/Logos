"
I test the VerneLogosProvider round trip: a saved document announcement reaches the provider, the Verne loop runs with a stubbed language model, the dispatched actions update the book model, and the touched entities are flushed to disk.
"
Class {
	#name : 'VerneLogosProviderTest',
	#superclass : 'TestCase',
	#instVars : [
		'book',
		'stubVerne',
		'provider'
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
	provider verne toolRegistry registerProvider: provider
]

{ #category : 'tests' }
VerneLogosProviderTest >> testSavedAnnouncementRunsVerneLoopRoundTrip [

	| storeRoot theAnnouncement theChar |
	provider subscribeToLogosEvents.
	storeRoot := (FileLocator temp / 'verne-logos-tests' / (UUID new asString)) ensureCreateDirectory.
	theChar := book characters first.
	stubVerne plannedResponses add: (Dictionary new
		add: 'response' -> '{"action": "add_biography_content", "target": "Li Shuwen", "value": "Se revela su linaje secreto."}';
		yourself).
	theAnnouncement := LogosDocumentSaved on: theChar book: book oldContent: '' newContent: 'texto nuevo del capitulo.'.
	LogosEventsHub current announce: theAnnouncement.
	self
		assert: (theChar biography endsWith: 'Se revela su linaje secreto.')
		description: 'la biografia quedo: <' , (theChar biography printString) , '>'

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
