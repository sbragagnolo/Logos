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

{ #category : 'accessing' }
VerneLogosProviderTest >> provider [

	^ provider
]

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

	| storeRoot browser theBrowserEditorView theSavedText |
	stubVerne plannedResponses add: (Dictionary new
		add: 'response' -> '{"action": "add_biography_content", "target": "Li Shuwen", "value": "Se revela su linaje por el editor."}';
		yourself).
	storeRoot := (FileLocator temp / 'verne-logos-tests' / (UUID new asString)) ensureCreateDirectory.
	theSavedText := 'biografia editada por el editor.'.
	[ book saveTo: storeRoot.
		browser := LogosBrowser newApplication: (PulsarApplication running) model: book snapshot: PulsarNULLSnapshot new.
		browser enableAgents.
		browser agentProvider: provider.
		theBrowserEditorView := browser findPresenterClass: LogosEditorView.
		theBrowserEditorView eventChapterSelected: (LogosChapterSelected on: (book characters first) book: book).
		theBrowserEditorView saveFrom: theSavedText.
		self
			assert: ((book characters first) biography includesSubstring: 'Se revela su linaje por el editor.')
			description: 'la biografia quedo: ' , ((book characters first) biography printString) ]
		ensure: [ storeRoot ensureDeleteAll. browser withWindowDo: [ :eachWindow | eachWindow close ] ]

]

{ #category : 'tests' }
VerneLogosProviderTest >> testGrammarCheckToolDetectsIssues [

	| result |
	result := self provider grammarCheck: 'El texto tiene la palabra palabra repetida y doble puntuacion en el final..'.
	self
		assert: (result includesSubstring: 'palabra repetida')
		description: 'debe detectar la palabra repetida'.
	self
		assert: (result includesSubstring: 'doble puntuacion')
		description: 'debe detectar la doble puntuacion'

]

{ #category : 'tests' }
VerneLogosProviderTest >> testGrammarCheckToolOnCleanText [

	self assert: ((self provider grammarCheck: 'Un texto limpio, sin problemas de puntuacion.')) equals: 'sin hallazgos gramaticales'

]

{ #category : 'tests' }
VerneLogosProviderTest >> testLiveEditorSaveWithRealEndpointDoesNotOpenDebuggers [

	| browser theEditor theSaveResult |
	browser := LogosBrowser newApplication: PulsarApplication running model: book snapshot: PulsarNULLSnapshot new.
	browser enableAgents.
	browser agentProvider: provider.
	provider asynchronous: false.
	provider configureVerneWithLlmUrl: 'http://localhost:9999/fake-llm' modelName: 'stub-model'.
	theEditor := browser findPresenterClass: LogosEditorView.
	theEditor eventChapterSelected: (LogosChapterSelected on: (book characters first) book: book).
	theSaveResult := 'ok'.
	[ theEditor saveFrom: 'texto del save de prueba.' ] on: Exception do: [ :e | theSaveResult := 'FALLO: ' , (e printString) ].
	self assert: theSaveResult equals: 'ok'.
	browser withWindowDo: [ :eachWindow | eachWindow close ]

]

{ #category : 'tests' }
VerneLogosProviderTest >> testLoopWithInvalidLLMResponseDoesNotRaise [

	| theError theState theSavedText theRoundTripHeld theLoopException |
	book rootFolder: ((FileLocator temp / 'verne-invalid-llm' / (UUID new asString)) ensureCreateDirectory).
	stubVerne plannedResponses add: (Dictionary new add: 'error' -> 'respuesta sin la clave response'; yourself).
	theError := nil.
	theSavedText := ''.
	theRoundTripHeld := false.
	theState := provider stateFor: (LogosDocumentSaved on: (book characters first) book: book oldContent: '' newContent: 'texto nuevo.').
	stubVerne seenStates removeAll.
	[ stubVerne loopOnState: theState ] on: Exception do: [ :e | theError := e ].
	theError
		ifNil: [
			theSavedText := ((theState at: #lastActionResult ifAbsent: [ Dictionary new ]) printString).
			theRoundTripHeld := ((theSavedText includesSubstring: 'accion invalida') or: [ theSavedText includesSubstring: 'sin accion' ]) ]
		ifNotNil: [
			theLoopException := theError.
			theSavedText := (theLoopException messageText printString).
			theRoundTripHeld := (theSavedText includesSubstring: 'accion invalida') or: [ theSavedText includesSubstring: 'sin accion' ] ].
	self
		assert: theRoundTripHeld
		description: 'el bucle debe manejar la respuesta invalida con un resumen; quedo: ' , (theSavedText printString)

]

{ #category : 'tests' }
VerneLogosProviderTest >> testRecognizeEntitiesToolDetectsKnownPersonYearAndRelation [

	| result |
	result := self provider recognizePeopleMomentsAndRelationsIn: 'Li Shuwen fue maestro de Liu Yunqiao. En 1902 llegaron a la escuela.'.
	self
		assert: (result includesSubstring: 'Li Shuwen')
		description: 'debe detectar el personaje conocido'.
	self
		assert: (result includesSubstring: '1902')
		description: 'debe detectar el anio como momento'.
	self
		assert: (result includesSubstring: 'maestro de')
		description: 'debe detectar la relacion maestro de'

]

{ #category : 'tests' }
VerneLogosProviderTest >> testRegistryToleratesNilAction [

	| dispatchResult |
	dispatchResult := stubVerne toolRegistry dispatchAction: nil.
	self assert: (dispatchResult at: #isError).
	self assert: ((dispatchResult at: #summary) includesSubstring: 'sin accion')

]

{ #category : 'tests' }
VerneLogosProviderTest >> testRegistryToleratesStateArrayFromLLM [

	| dispatchResult |
	dispatchResult := stubVerne toolRegistry dispatchAction: { (Dictionary new add: 'kind' -> 'episodio'; add: 'newText' -> 'texto'; yourself) }.
	self assert: (dispatchResult at: #isError).
	self assert: ((dispatchResult at: #summary) includesSubstring: 'accion invalida')

]

{ #category : 'tests' }
VerneLogosProviderTest >> testRegistryToleratesUnknownAction [

	| dispatchResult |
	dispatchResult := stubVerne toolRegistry dispatchAction: (Dictionary new add: #action -> 'accion_inexistente'; yourself).
	self assert: (dispatchResult at: #isError).
	self assert: ((dispatchResult at: #summary) includesSubstring: 'no hay proveedor')

]

{ #category : 'tests' }
VerneLogosProviderTest >> testSpellCheckToolDetectsRepeatedLetters [

	| result |
	result := self provider spellCheck: 'Hubo una explosion con un sonido mmmm estruendoso.'.
	self
		assert: (result includesSubstring: 'repeticion de letra')
		description: 'debe detectar letras repetidas'

]

{ #category : 'tests' }
VerneLogosProviderTest >> testSpellCheckToolOnCleanText [

	self assert: ((self provider spellCheck: 'Todo el texto esta bien escrito.')) equals: 'sin posibles errores de tipeo'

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
	storeRoot := (FileLocator temp / 'verne-logos-tests' / UUID new asString) ensureCreateDirectory.
	[
		book saveTo: storeRoot.
		provider dispatchAction: (Dictionary new
				 at: #action put: 'update_episode_field';
				 at: #target put: 'Founding of Wutan';
				 at: #value put: 'impact=La escuela quedó instalada.';
				 yourself).
		self assert: book episodes first impact equals: 'La escuela quedó instalada.' ] ensure: [ storeRoot ensureDeleteAll ]
]
